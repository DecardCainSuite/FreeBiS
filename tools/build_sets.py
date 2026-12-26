"""Writes SetData.lua: the sets of gear that WoWSims Forever publishes for each build, their enchants, and what the
simulator measured for the effects that stat weights cannot score.

  python3 tools/build_sets.py <clone of wowsims/forever> <folder of converted sets> [effects.json]

The clone holds the sets as .gear.json or .siml. The .siml ones are converted once with the site's own command line,
built with "-tags with_db", into <folder>/<path with __ for />.json. Sets: WoWSims Forever (MIT).
"""
import json, os, re, sys
R, GS = sys.argv[1], sys.argv[2]
HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
db = json.load(open(os.path.join(R, "assets/database/db.json")))
I = {i["id"]: i for i in db["items"]}
E = {e["effectId"]: e["name"] for e in db["enchants"]}
PROF = {2: "Blacksmithing", 3: "Enchanting", 4: "Engineering", 8: "Leatherworking", 11: "Tailoring", 1: "Alchemy"}

ro, hu, ma, wl = ("%s/dps/gear_sets/" % c for c in ("rogue", "hunter", "mage", "warlock"))
wd, wp, pr, pp = "warrior/dps/gear_sets/", "warrior/protection/gear_sets/", "paladin/retribution/gear_sets/", "paladin/protection/gear_sets/"
# build -> its pre-raid set, its raid set, None where the site shows none. The site's page for healing priests has a set
# only in its developer build, so it is not here.
SETS = {
    "ROGUE_swords": (ro + "sinister/sinister_preraid.gear.json", ro + "sinister/sinister_ar.gear.json"),
    "ROGUE_daggers": (ro + "backstab/backstab_preraid.gear.json", ro + "backstab/backstab.gear.json"),
    "ROGUE_mutilate": (ro + "muti/muti_preraid.gear.json", ro + "muti/muti.gear.json"),
    "ROGUE_subtlety": (ro + "hemo/hemo_preraid.gear.json", ro + "hemo/hemo.gear.json"),
    "WARRIOR_arms": (wd + "prebis_arms.gear.json", wd + "bis_arms.gear.json"),
    "WARRIOR_fury": (wd + "prebis_fury.gear.json", wd + "bis_fury.gear.json"),
    "WARRIOR_prot_balanced": (wp + "prebis_balanced.gear.json", wp + "bis_balanced.gear.json"),
    "WARRIOR_prot_offensive": (wp + "prebis_offensive.gear.json", wp + "bis_offensive.gear.json"),
    "PALADIN_ret": (pr + "default.gear.siml", pr + "p1_unsealed_wrath.gear.siml"),
    "PALADIN_ret_shock": (pr + "holy_shock.gear.siml", pr + "p1_holy_shock.gear.siml"),
    "PALADIN_prot": (pp + "default.gear.siml", pp + "balanced_bis.gear.siml"),
    "PALADIN_holy": ("paladin/holy/gear_sets/default.gear.json", None),
    "HUNTER_bm": (hu + "prebis_turret.gear.siml", hu + "bis_turret.gear.siml"),
    "HUNTER_mm": (hu + "prebis_turret.gear.siml", hu + "bis_turret.gear.siml"),
    "HUNTER_sv": (hu + "prebis_turret.gear.siml", hu + "bis_turret.gear.siml"),
    "HUNTER_sv_weave": (hu + "prebis_weave.gear.siml", hu + "bis_weave.gear.siml"),
    "HUNTER_sv_melee": (hu + "prebis_melee.gear.siml", hu + "bis_melee.gear.siml"),
    "PRIEST_shadow": ("priest/dps/gear_sets/pre_raid.gear.siml", "priest/dps/defaults.siml"),
    "SHAMAN_ele": ("shaman/elemental/gear_sets/pre_raid.gear.siml", "shaman/elemental/defaults.siml"),
    "SHAMAN_enh": ("shaman/enhancement/gear_sets/pre_raid.gear.siml", "shaman/enhancement/defaults.siml"),
    "MAGE_arcane": (ma + "preraid.gear.json", ma + "raidArcane.gear.json"),
    "MAGE_arcane_fire": (ma + "preraid.gear.json", ma + "raidArcane.gear.json"),
    "MAGE_fire": (ma + "preraidFire.gear.json", ma + "raidFire.gear.json"),
    "MAGE_frostfire": (ma + "preraidFire.gear.json", ma + "raidFire.gear.json"),
    "MAGE_frost": (ma + "preraidFrost.gear.json", ma + "raidFrost.gear.json"),
    "WARLOCK_aff": (wl + "aff_wrack_preraid.gear.json", wl + "aff_wrack.gear.json"),
    "WARLOCK_demo_fire": (wl + "demo_fire_brand_preraid.gear.json", wl + "demo_fire_brand.gear.json"),
    "WARLOCK_demo_shadow": (wl + "demo_shadow_brand_preraid.gear.json", wl + "demo_shadow_brand.gear.json"),
    "WARLOCK_destro": (wl + "destro_preraid.gear.json", wl + "destro.gear.json"),
    "DRUID_balance": ("druid/balance/gear_sets/pre_raid.gear.siml", "druid/balance/defaults.siml"),
    "DRUID_cat": ("druid/feralcat/gear_sets/cat.gear.siml", None),
    "DRUID_bear": ("druid/feralbear/gear_sets/bear.gear.siml", None),
}
# sets that the site itself calls placeholders
ROUGH = {"PALADIN_prot": "pre", "PALADIN_holy": "pre"}


def load(path):
    f = os.path.join(R, "ui/specs", path)
    if path.endswith(".siml"):
        f = os.path.join(GS, path.replace("/", "__") + ".json")
    d = json.load(open(f))
    d = d["player"]["equipment"] if "player" in d else d
    return d["items"] + [{}] * (17 - len(d["items"]))


def short(name):
    """'Enchant 2H Weapon - Agility' -> 'Agility'"""
    return re.sub(r"^Enchant [^-]+ - ", "", name)


if __name__ == "__main__":
    used, ids, lines = {}, set(), []
    for key, pair in SETS.items():
        out = []
        for name, path in zip(("pre", "bis"), pair):
            if not path:
                continue
            row = []
            for x in load(path):
                t = str(x.get("id", ""))
                if t:
                    ids.add(x["id"])
                    e, s = x.get("enchant"), x.get("randomSuffix")
                    if e:
                        used[e] = short(E[e])
                    if e or s:
                        t += ":" + str(e or "") + (":" + str(s) if s else "")
                row.append(t)
            assert len(row) == 17, key
            out.append('%s="%s"' % (name, ",".join(row)))
        if key in ROUGH:
            out.append('rough="%s"' % ROUGH[key])
        lines.append("%s={%s}," % (key, ",".join(out)))
    needs = {i: PROF[I[i]["requiredProfession"]] for i in ids if I[i].get("requiredProfession")}
    o = ["-- FreeBiS - generated by tools/build_sets.py: the sets of gear of WoWSims Forever (MIT licence, see LICENSE-WoWSims.txt).",
         "local _, ns = ...",
         "-- build -> set -> its 17 places in the order of the simulator: item[:enchant[:random suffix]]",
         "ns.SETS = {"] + lines + ["}",
         "ns.ENCHANTS = {" + ",".join('[%d]="%s"' % (k, used[k]) for k in sorted(used)) + "}",
         "-- items of these sets that only one profession can wear",
         "ns.NEEDS = {" + ",".join('[%d]="%s"' % (k, needs[k]) for k in sorted(needs)) + "}"]
    fx = json.load(open(sys.argv[3])) if len(sys.argv) > 3 else {}
    o += ["-- What the simulator measured for procs, uses, effects and weapon speed, in EP of the build: the item in the site's set,",
          "-- its plain stats taken off, against the same set without it. Only what stands out of the simulator's own noise is here.",
          "ns.FX = {"]
    for key in SETS:
        if fx.get(key):
            def part(d):
                return ",".join("[%s]=%g" % (i, round(d[i], 1)) for i in sorted(d, key=int))
            oh = part(fx[key].get("oh", {}))
            o.append("%s={%s%s}," % (key, part(fx[key].get("any", {})), ",oh={" + oh + "}" if oh else ""))
    o.append("}")
    open(os.path.join(HERE, "SetData.lua"), "w").write("\n".join(o) + "\n")
    print(len(lines), "builds,", len(ids), "items,", len(used), "enchants,", len(needs), "with a profession")
