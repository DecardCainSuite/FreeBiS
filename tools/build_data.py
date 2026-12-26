"""Writes ItemData.lua (every item of WoWSims Forever: stats, flags, sources) and tests/names.lua.

  python3 tools/build_data.py <clone of wowsims/forever> [Efficient Games counts, json]

Items, stats and sources: WoWSims Forever (MIT). Kill counts: Efficient Games (CC BY 4.0).
"""
import json, os, re, sys
R = sys.argv[1]
HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
db = json.load(open(os.path.join(R, "assets/database/db.json")))
I = {i["id"]: i for i in db["items"]}
EG = {v[2]: v for v in json.load(open(sys.argv[2]))["R"].values()} if len(sys.argv) > 2 else {}
N = {x["id"]: x["name"].strip() for x in db["npcs"]}
F = {x["id"]: x["name"] for x in db["factions"]}
Zn = {x["id"]: x["name"] for x in db["zones"]}
Zt = {x["id"]: x.get("instanceType") for x in db["zones"]}
# Wings that share one zone in the database are told apart by their bosses.
LBRS={'Highlord Omokk',"Shadow Hunter Vosh'gajin",'War Master Voone','Mother Smolderweb','Urok Doomhowl','Quartermaster Zigris','Halycon','Gizrul the Slavener','Overlord Wyrmthalak','Bannok Grimaxe','Ghok Bashguud','Spirestone Butcher','Spirestone Battle Lord','Spirestone Lord Magus','Crystal Fang','Burning Felguard','Mor Grayhoof'}
SL={'Archivist Galford','Balnazzar','Cannon Master Willey','Crimson Hammersmith','Ezra Grimm','Hearthsinger Forresten','Malor the Zealous','Postmaster Malown','Skul','Stonespine','The Unforgiven','Timmy the Cruel','Grand Crusader Dathrohan','Fras Siabi','Risen Hammersmith'}
DE={'Pusillin','Lethtendris','Pimgib','Hydrospawn','Zevrim Thornhoof','Alzzin the Wildshaper','Isalien'}
DW={'Tendris Warpwood','Illyanna Ravenoak','Magister Kalendris','Tsu\'zee',"Immol'thar","Lord Hel'nurath",'Prince Tortheldrin'}
# key: name, levels, raid, picture (Interface\\EncounterJournal\\UI-EJ-DUNGEONBUTTON-x, or an icon), instance map
D = {
 "scholo": ("Scholomance", "58-60", 0, "Scholomance", 289), "brd": ("Blackrock Depths", "52-60", 0, "BlackrockDepths", 230),
 "lbrs": ("Lower Blackrock Spire", "55-60", 0, "BlackrockSpire", 229), "ubrs": ("Upper Blackrock Spire", "58-60", 0, "UpperBlackrockSpire", 229),
 "sl": ("Stratholme: Live", "58-60", 0, "Stratholme", 329), "su": ("Stratholme: Undead", "58-60", 0, "Stratholme", 329),
 "dme": ("Dire Maul: East", "54-60", 0, "DireMaul", 429), "dmw": ("Dire Maul: West", "58-60", 0, "DireMaul", 429), "dmn": ("Dire Maul: North", "58-60", 0, "DireMaul", 429),
 "blackmaw": ("Blackmaw Hold", "55-60", 0, "@achievement_reputation_timbermaw", 0), "shaper": ("The Shaper's Terrace", "58-60", 0, "@achievement_zone_ungorocrater_01", 0),
 "st": ("Sunken Temple", "50-60", 0, "SunkenTemple", 109), "alcaz": ("Alcaz Prison", "48-53", 0, "@inv_misc_key_10", 0), "mara": ("Maraudon", "46-55", 0, "Maraudon", 349),
 "zf": ("Zul'Farrak", "", 0, "ZulFarrak", 209), "zg": ("Zul'Gurub", "60", 1, "ZulGurub", 309),
 "hyjal": ("Hyjal Summit", "60", 1, "@achievement_zone_mount hyjal", 0), "barrow": ("The Barrow Deeps", "60", 1, "@spell_nature_sleep", 0), "ony": ("Onyxia's Lair", "60", 1, "Onyxia", 249),
 "bwl": ("Blackwing Lair", "60", 1, "BlackwingLair", 469), "aq40": ("Ahn'Qiraj", "60", 1, "TempleofAhnQiraj", 531), "aq20": ("Ruins of Ahn'Qiraj", "60", 1, "RuinsofAhnQiraj", 509), "naxx": ("Naxxramas", "60", 1, "Naxxramas", 533),
}
DUN = {2057: "scholo", 1584: "brd", 16554: "blackmaw", 16667: "shaper", 1477: "st", 16620: "alcaz", 2100: "mara", 1176: "zf", 1977: "zg", 16597: "hyjal", 16871: "barrow",
       2159: "ony", 2677: "bwl", 3428: "aq40", 3429: "aq20", 3456: "naxx"}
PROF={2:'Blacksmithing',3:'Enchanting',4:'Engineering',8:'Leatherworking',11:'Tailoring',1:'Alchemy'}
HONOR={'Kelm Hargunth','Creeg Bothunk','Rutherford Twing','Grunnda Wolfheart','Jekyll Flandring','Gaelden Hammersmith','Thanthaldis Snowgleam','Illiyana Moonblaze'}
# Dungeon set 2 pieces are quest upgrades: the dungeon set 1 piece of the same slot is handed in, for one of the pieces of
# the class. Two guides agree (method.gg, warcrafttavern.com); the database calls them vendor items.
SETS = [("Battlegear of Valor", "Battlegear of Heroism", "Heroism"), ("Lightforge Armor", "Soulforge Armor", "Soulforge"), ("Beaststalker Armor", "Beastmaster Armor", "Beastmaster"),
        ("Vestments of the Devout", "Vestments of the Virtuous", "Virtuous"), ("The Elements", "The Five Thunders", "Five Thunders"), ("Magister's Regalia", "Sorcerer's Regalia", "Sorcerer"),
        ("Dreadmist Raiment", "Deathmist Raiment", "Deathmist"), ("Wildheart Raiment", "Feralheart Raiment", "Feralheart"), ("Shadowcraft Armor", "Darkmantle Armor", "Darkmantle")]
UP, HANDIN = {}, {}                               # new piece -> old piece; old piece -> (short name of the new set, its pieces)
for old, new, short in SETS:
    for a in db["items"]:
        if a.get("setName") == old:
            got = sorted(b["id"] for b in db["items"] if b.get("setName") == new and b["type"] == a["type"])
            HANDIN[a["id"]] = (short, got)
            for b in got: UP[b] = a["id"]
assert len(HANDIN) == 72 and all(g for _, g in HANDIN.values())

texts, at = [], {}
def T(s):
    s = s.replace(";", ",").replace("|", "/").replace("~", "-")
    if s not in at: texts.append(s); at[s] = len(texts)
    return at[s]

def count(boss, item):
    e = EG.get(boss)
    return "~%d~%d" % (e[1].get(str(item), 0), e[0]) if e and e[0] >= 5 else ""

def sources(i):
    """kind + side (a, h or nothing) + ~ + fields. Kinds: d dungeon, q quest, c crafted, v vendor, p PvP, w world."""
    if i["id"] in UP:
        return sources(I[UP[i["id"]]])
    out = []
    for x in i.get("sources", []):
        k, v = next(iter(x.items()))
        side = {1: "a", 2: "h"}.get(v.get("faction") or v.get("factionId"), "")
        if k == "drop":
            z, b = v.get("zoneId"), N.get(v.get("npcId")) or v.get("otherName") or "Unknown"
            d = DUN.get(z)
            if z == 1583: d = "lbrs" if b in LBRS or not v.get("npcId") else "ubrs"
            if z == 2017: d = "sl" if b in SL else "su"
            if z == 2557: d = "dme" if b in DE else "dmw" if b in DW else "dmn"
            if d: s = "d%s~%s~%d%s" % (side, d, T(b), count(b, i["id"]))
            else: s = "w%s~%d" % (side, T(Zn[z] + ", " + b if z in Zn else "World drop"))
        elif k == "quest": s = "q%s~%d" % (side, T(", ".join(t for t in (v.get("name") or "Quest", Zn.get(v.get("zoneId"))) if t)))
        elif k == "crafted": s = "c%s~%d" % (side, T(PROF.get(v.get("profession"), "Crafted")))
        elif k == "rep":
            lv = v.get("repLevel", 0)
            s = "v%s~%d" % (side, T(", ".join(t for t in (F.get(v["repFactionId"], "Reputation"), ["", "", "", "", "Friendly", "Honored", "Revered", "Exalted"][lv] if lv < 8 else "") if t)))
        elif k == "pvp": s = "p%s~%d" % (side, T("PvP reward"))
        else: s = "%s%s~%d" % ("p" if v.get("npcName") in HONOR else "v", side, T(", ".join(t for t in (v.get("npcName", "Vendor"), Zn.get(v.get("zoneId"))) if t)))
        if s not in out: out.append(s)
    return out

RAIDS = {16597, 16871, 2159, 2717, 2677, 1977, 3429, 3428, 3456}
RAID_QUESTS = {7491, 7496, 7509}                 # they ask for the head of Onyxia, or a fight with her
def raid(i):
    if i.get("sources") and all("quest" in x and x["quest"].get("id") in RAID_QUESTS for x in i["sources"]): return True
    d = [x["drop"].get("zoneId") for x in i.get("sources", []) if "drop" in x]
    return "raid" in i.get("icon", "").lower() and not i.get("sources") or (len(d) == len(i.get("sources", [])) and bool(d) and all(z in RAIDS for z in d))
def flags(i):
    """What the weights leave out: p proc, u use, e effect, s situational, k weapon skill, t set. r raid, l later phase, f needs a profession."""
    s, o = i["scalingOptions"]["0"], ""
    ps = i.get("pseudoStats") or []
    for e in i.get("itemEffects", []): o += "u" if "onUse" in e else "p" if "proc" in e else "e"
    if ps and all(not v or n in (14, 15) for n, v in enumerate(ps)): o = o.replace("e", "")
    elif any(ps): o += "e"
    if s.get("mobTypeStats") or s.get("areaStats"): o += "s"
    if s.get("weaponSkills"): o += "k"
    if i.get("setName"): o += "t"
    if raid(i): o += "r"
    if i["phase"] != 1: o += "l"
    if i.get("requiredProfession"): o += "f"
    return "".join(sorted(set(o)))
g = lambda v: ("%.3f" % v).rstrip("0").rstrip(".")
# the pictures of the tests also need the names of what the sets of the site hold
f = os.path.join(HERE, "SetData.lua")
IN_SETS = {int(x) for x in re.findall(r"(?<![:\d])(\d{3,6})(?=[:,\"])", open(f).read())} if os.path.exists(f) else set()
rows, names = [], []
for i in sorted(I.values(), key=lambda x: x["id"]):
    if not i.get("type") or i["type"] > 14: continue
    s = i["scalingOptions"]["0"]
    st = {int(k): v for k, v in (s.get("stats") or {}).items() if v}
    ps = i.get("pseudoStats") or [0] * 46
    if ps[14]: st[114] = ps[14] * 14            # melee critical strike in percent, 14 rating each
    if ps[15]: st[115] = ps[15] * 14            # the same for spells
    if ps[24]: st[124] = ps[24] * 10            # hit in percent with ranged weapons only, 10 rating each
    dps = (s["weaponDamageMin"] + s["weaponDamageMax"]) / 2 / i["weaponSpeed"] if s.get("weaponDamageMin") and i.get("weaponSpeed") else 0
    suf = i.get("randomSuffixOptions")
    f = [i["type"], i.get("armorType", 0), i.get("weaponType", 0), i.get("handType", 0), i.get("rangedWeaponType", 0),
         ".".join(map(str, i.get("classAllowlist") or [])), i.get("factionRestriction", ""), i["quality"], s.get("ilvl", 0), i.get("reqLvl", 0), flags(i),
         s.get("randPropPoints", 0) if suf else "", g(dps) if dps else "", g(i["weaponSpeed"]) if i.get("weaponSpeed") else "",
         ",".join("%d:%s" % (k, g(v)) for k, v in sorted(st.items())), "|".join(sources(i))]
    rows.append("[%d]=%s" % (i["id"], json.dumps(";".join(str(x) if x != 0 else "" for x in f), ensure_ascii=False)))
    if i["quality"] >= 3 and i.get("reqLvl", 55) >= 40 or i["id"] in IN_SETS:
        names.append("[%d]={%s,%s,%d}" % (i["id"], json.dumps(i["name"]), json.dumps(i.get("icon", "")), i["quality"]))
suffix = ["[%d]={%s}" % (x["id"], ",".join("[%d]=%s" % (k, g(v)) for k, v in enumerate(x["unitStats"]["stats"]) if v)) for x in db["randomSuffixes"]]
suffix = [x for x in suffix if not x.endswith("{}")]
up = ["[%d]={%s,%s}" % (k, json.dumps(n), ",".join(map(str, g))) for k, (n, g) in HANDIN.items()]
q = lambda s: json.dumps(s, ensure_ascii=False)
with open(os.path.join(HERE, "ItemData.lua"), "w", encoding="utf-8", newline="\n") as f:
    f.write("""-- FreeBiS - items, written by tools/build_data.py. Do not edit by hand.
-- Items, stats and sources: WoWSims Forever, https://github.com/wowsims/forever (MIT, see LICENSE-WoWSims.txt).
-- Kill counts: Efficient Games (CC BY 4.0).
-- item: type;armor;weapon;hand;ranged;classes;side;quality;ilvl;level;flags;suffix points;dps;speed;stats;sources

local _, ns = ...
""")
    f.write("ns.DUNGEONS = {\n" + "".join("%s={name=%s,levels=%s,raid=%s,art=%s,map=%d},\n" % (k, q(a), q(b), "true" if r else "false", q(t), m) for k, (a, b, r, t, m) in D.items()) + "}\n")
    f.write("ns.HANDIN = {" + ",".join(up) + "}\n")
    f.write("ns.SUFFIX = {" + ",".join(suffix) + "}\n")
    f.write("ns.TEXTS = {\n" + "".join(q(t) + ",\n" for t in texts) + "}\n")
    f.write("ns.ITEMS = {\n" + "".join(r + ",\n" for r in rows) + "}\n")
open(os.path.join(HERE, "tests", "names.lua"), "w", encoding="utf-8").write("-- names, icons and quality of the items, for the tests (the game gives them)\nNAMES = {\n" + "".join(n + ",\n" for n in names) + "}\n")
print(len(rows), "items", len(texts), "texts", len(names), "names")

# Talents by TraitDefinition, in the order of the simulator's talent strings.
order = ["druid", "hunter", "mage", "paladin", "priest", "rogue", "shaman", "warlock", "warrior"]
with open(os.path.join(HERE, "TalentData.lua"), "w", encoding="utf-8", newline="\n") as f:
    f.write("-- FreeBiS - talent order of the simulator, written by tools/build_data.py from WoWSims Forever (MIT).\n\nlocal _, ns = ...\nns.TALENTS = {\n")
    for c in order:
        t = json.load(open(os.path.join(R, "ui/sim/talents/trees/%s.json" % c)))
        f.write("%s={%s},\n" % (c.upper(), ",".join("{%s}" % ",".join(str(x["definitionId"]) for x in tree["talents"]) for tree in t)))
    f.write("}\n")
