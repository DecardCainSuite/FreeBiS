"""Measures with the simulator what stat weights cannot score, procs, uses, effects and weapon speed, for every damage
build, and writes tools/effects.json, which build_sets.py turns into ns.FX.

  1. in a clone of wowsims/forever: tools/effects/extract.test.ts writes the request of each build and set (vitest), and
     tools/effects/main.go is built there with "go build -tags with_db"
  2. python3 tools/build_effects.py jobs <clone> <converted sets> <requests> jobs.json
  3. <the program> 1500 jobs.json results.json
  4. python3 tools/build_effects.py read results.json jobs.json

Each item is put in the site's raid set of the build (the pre-raid one when there is no other) with its plain stats taken
off, and compared with an empty place, or for a weapon with a plain one in the same hand. The rest is its effect, in
EP. What is under three times the noise is left out, so the addon keeps saying that it is not counted. So is an item used
once in more than ten minutes: a fight of three minutes would count its use every time.
"""
import json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
REQ = {
    "ROGUE_swords": "rogue_dps__Combat_Sinister_Strike_BiS__SINISTER_BIS_GEAR", "ROGUE_daggers": "rogue_dps__Combat_Backstab_BiS__BACKSTAB_BIS_GEAR",
    "ROGUE_mutilate": "rogue_dps__Mutilate_BiS__MUTI_BIS_GEAR", "ROGUE_subtlety": "rogue_dps__Hemo_Seal_Fate_BiS__HEMO_BIS_GEAR",
    "WARRIOR_arms": "warrior_dps__Arms_BiS__BiSArmsGear", "WARRIOR_fury": "warrior_dps__Fury_BiS__BiSFuryGear",
    "PALADIN_ret": "paladin_retribution___Unsealed_Wrath__P1UnsealedWrathGearPreset", "PALADIN_ret_shock": "paladin_retribution___Holy_Shock__P1HolyShockGearPreset",
    "HUNTER_bm": "hunter_dps___BM__BisTurretGear", "HUNTER_mm": "hunter_dps___MM__BisTurretGear", "HUNTER_sv": "hunter_dps___SV__BisTurretGear",
    "HUNTER_sv_weave": "hunter_dps___SV_Weave__BisWeaveGear", "HUNTER_sv_melee": "hunter_dps___SV_Melee__BisMeleeGear",
    "PRIEST_shadow": "priest_dps___Shadow__Phase1BisGear", "SHAMAN_ele": "shaman_elemental___Default__Phase1BisGear", "SHAMAN_enh": "shaman_enhancement___Default__Phase1BisGear",
    "MAGE_arcane": "mage_dps__Arcane_Arcane__RaidArcaneGear", "MAGE_arcane_fire": "mage_dps__Arcane_Arcane_Fire__RaidArcaneGear", "MAGE_fire": "mage_dps__Fire_Fire__RaidFireGear",
    "MAGE_frostfire": "mage_dps__FFB_FFB__RaidFireGear", "MAGE_frost": "mage_dps__Frost_Frost_Incin__RaidFrostGear",
    "WARLOCK_aff": "warlock_dps___Aff_Wrack___AffWrackGear", "WARLOCK_demo_fire": "warlock_dps___Demo_Fire_Brand___DemoFireBrandGear",
    "WARLOCK_demo_shadow": "warlock_dps___Demo_Shadow_Brand___DemoShadowBrandGear", "WARLOCK_destro": "warlock_dps___Destro__DestroGear",
    "DRUID_balance": "druid_balance___Default__Phase1BisGear", "DRUID_cat": "druid_feralcat__DEFAULT__CatGear"}
PLACE = dict(head=0, neck=1, shoulder=2, back=3, chest=4, wrist=5, hands=6, waist=7, legs=8, feet=9, finger=10, trinket=12, mh=14, oh=15, ranged=16)


def addon():
    """the addon in its stand-in for the game, without what was measured before"""
    src = open(os.path.join(ROOT, "tests", "run_tests.py")).read()
    env = {"__file__": os.path.join(ROOT, "tests", "run_tests.py"), "__name__": "addon"}
    exec(compile(src[:src.index("G.EXPORTS")], "run_tests", "exec"), env)
    env["G"].Login("FreeBiS"); env["G"].Advance(1)
    env["rt"].execute("ns.FX = {}")
    return env["rt"], env["G"], env["ns"]


def jobs(clone, converted, requests, out):
    sys.argv = ["", clone, converted]
    sys.path.insert(0, HERE)
    import build_sets
    rt, G, ns = addon()
    db = build_sets.I
    # what can go in each place: the ranking of the build, and what any set of the site holds
    cand = rt.eval("""function(key, known)
        local b, out, n = ns.BUILD[key], {}, 0
        -- what the addon counts in its EP and the simulator's bonus stats cannot take off; and the EP of the weapon alone
        local function add(slot, it, pos)
            local bare = setmetatable({ stats = { [114] = it.stats[114], [115] = it.stats[115], [124] = it.stats[124] }, dps = false }, { __index = it })
            local rest = ns.EP(b, slot, bare)
            bare.stats, bare.dps = {}, it.dps
            n = n + 1; out[n] = { slot, it.id, it.flags, it.hand, it.dps or 0, rest, ns.EP(b, slot, bare), pos }
        end
        local board = ns.Board(b, true)
        for _, S in ipairs(ns.SLOTS) do
            local seen = {}
            for i, e in ipairs(board[S.key]) do seen[e.id] = true; add(S.key, e.it, i) end
            for id in pairs(known) do
                local it = ns.Item(id)
                if it and not seen[id] then for _, s in ipairs(ns.SlotsOf(b, it)) do if s == S.key then add(S.key, it, 0) end end end
            end
        end
        return out, b.w, b.mh or 0, b.oh or 0, b.ranged or 0
    end""")
    known = rt.table_from({x["id"]: True for pair in build_sets.SETS.values() for p in pair if p for x in build_sets.load(p) if x.get("id")})
    todo, total = [], 0
    for key, req in REQ.items():
        G.CLASS = key.split("_")[0]
        rows, w, mh, oh, ranged = cand(key, known)
        w = dict(w.items())
        file = os.path.join(requests, req + ".json")
        gear = [x.get("id", 0) for x in json.load(open(file))["raid"]["parties"][0]["players"][0]["equipment"]["items"]]
        own = {x.get("id") for p in build_sets.SETS[key] if p for x in build_sets.load(p)}      # what its sets hold is always measured
        sets = {db[x].get("setId") for x in gear if x in db} - {None, 0}
        ref = 1 if key.startswith("HUNTER") else next((i for i in (14, 5) if abs(w.get(i, 0) - 1) < 1e-9), 14)
        runs = [{"Name": "own", "Slots": {}, "Stats": {}}, {"Name": "ref", "Slots": {}, "Stats": {str(ref): 150}}]
        items, plain, want, bases = [], {}, [], set()
        for r in rows.values():
            slot, id, flags, hand, dps, rest, alone, pos = (r[i] for i in range(1, 9))
            hands = 2 if hand == 4 else 1
            fx = any(c in flags for c in "pue")
            melee = bool(dps) and {"mh": mh, "oh": oh, "ranged": ranged}.get(slot, 0) > 0
            hand = slot in ("mh", "oh", "ranged")
            if hand and not fx and "k" not in flags and "s" not in flags and pos and (slot, hands) not in plain: plain[slot, hands] = (id, alone)
            if not (fx or melee and (pos <= 30 or id in own)): continue
            if any((e.get("onUse") or {}).get("cooldownMs", 0) > 600000 for e in db[id].get("itemEffects", [])): continue
            if id not in own and pos > (999 if slot == "trinket" else 60 if melee else 35): continue      # too far down for its effect to matter
            if "t" in flags and db[id].get("setId") in sets: continue          # its set bonus would be measured with it
            want.append((slot, id, hands, hand, melee, rest, alone))
        stats = lambda id: {k: -v for k, v in (db[id]["scalingOptions"]["0"].get("stats") or {}).items() if int(k) < 40}
        for slot, id, hands, hand, melee, rest, alone in want:
            i = PLACE[slot]
            clear = {str(k): 0 for k in ((i, i + 1) if slot in ("finger", "trinket") or slot == "mh" and hands == 2 else (i,))}
            base = "%s%d:base" % (slot, hands)
            p = plain.get((slot, hands)) if hand else None
            if base not in bases:
                bases.add(base)
                runs.append({"Name": base, "Slots": {**clear, str(i): p[0]} if p else clear, "Stats": stats(p[0]) if p else {}})
            runs.append({"Name": "%s:%d" % (slot, id), "Slots": {**clear, str(i): id}, "Stats": stats(id), "Bare": not p})
            items.append({"slot": slot, "id": id, "base": base, "weapon": melee, "counted": rest + (alone - p[1] if p else 0)})
        todo.append({"Key": key, "Req": file, "Runs": runs, "Items": items, "Weight": w.get(ref, 0)})
        total += len(runs)
    json.dump(todo, open(out, "w"))
    print(len(todo), "builds,", total, "simulations")


def read(results, todo):
    R, out, kept, seen = json.load(open(results)), {}, 0, 0
    for j in json.load(open(todo)):
        r = R[j["Key"]]
        ep = j["Weight"] / ((r["ref"]["Dps"] - r["own"]["Dps"]) / 150)         # EP for one point of damage per second
        d = out[j["Key"]] = {"any": {}, "oh": {}}
        for x in j["Items"]:
            a, b = r["%s:%d" % (x["slot"], x["id"])], r[x["base"]]
            seen += 1
            if a["Err"] or b["Err"]:
                print(j["Key"], x["slot"], x["id"], a["Err"] or b["Err"]); continue
            v = (a["Dps"] - b["Dps"]) * ep - x["counted"]
            noise = (a["Se"] ** 2 + b["Se"] ** 2) ** 0.5 * ep
            if abs(v) < 3 * noise or v < 0 and not x["weapon"]: continue
            d["oh" if x["slot"] == "oh" else "any"][str(x["id"])] = round(v, 1)
            kept += 1
    json.dump(out, open(os.path.join(HERE, "effects.json"), "w"), indent=0)
    print(kept, "effects kept of", seen)


if __name__ == "__main__":
    (jobs if sys.argv[1] == "jobs" else read)(*sys.argv[2:])
