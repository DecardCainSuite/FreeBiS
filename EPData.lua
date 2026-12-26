-- FreeBiS - builds and their base stat weights, all nine classes. One ns.AddBuild per build. Written by build_ep.py.
-- Weights in EP per point of stat, numbered as in the simulator (see STATS in EP.lua); mh, oh and ranged per point of weapon DPS.
-- source: "wowsims"  = preset published by WoWSims Forever, https://github.com/wowsims/forever (MIT, see LICENSE-WoWSims.txt)
--         "computed" = run by us with the WoWSims Forever simulator
--         "sixtysim" = SixtySim, https://sixtysim.com, free to use with credit
-- pace: per hand { DPS, average hit, speed, attacks a second, constant }, replaces mh, oh and ranged where present
-- trust: "high", "medium" or "low". The how, the set and the other weights of each build are in ep.json.
local _, ns = ...
local ANY = { axe = true, dagger = true, fist = true, mace = true, sword = true }
local DAGGER = { dagger = true }

-- Rogue

-- Rogue
ns.AddBuild({ key = "ROGUE_swords", class = "ROGUE", order = 1, name = "Combat, swords", icon = "inv_sword_39", path = "rogue/dps", tree = 2,
    w = { [0] = 1.1, [1] = 1.96, [2] = 0.01, [12] = 0.19, [14] = 1, [17] = 2.42, [18] = 1.7, [19] = 1.72, [20] = 0.41, [21] = 2.55, [37] = 7.97 },
    mh = 10.57, oh = 2.93, ranged = 0, weapons = { mh = ANY, oh = ANY },
    talents = "00530320201-3200132202012321551", rotation = '{"useSliceAndDice":true}', source = "wowsims" })
ns.AddBuild({ key = "ROGUE_daggers", class = "ROGUE", order = 2, name = "Combat, daggers", icon = "ability_backstab", path = "rogue/dps", tree = 2,
    w = { [0] = 1.1, [1] = 1.95, [2] = 0.01, [12] = 0.21, [14] = 1, [17] = 2.35, [18] = 1.68, [19] = 1.7, [20] = 0.43, [21] = 2.21, [37] = 9.9 },
    mh = 10.18, oh = 2.97, ranged = 0, weapons = { mh = DAGGER, oh = ANY },
    talents = "005303002-3203030202012321351-005", rotation = '{"useBackstab":true,"useSliceAndDice":true}', source = "wowsims" })
ns.AddBuild({ key = "ROGUE_mutilate", class = "ROGUE", order = 3, name = "Mutilate", icon = "ability_rogue_shadowstrikes", path = "rogue/dps", tree = 1,
    w = { [0] = 1.1, [1] = 2.06, [2] = 0.01, [12] = 0.65, [14] = 1, [17] = 2.8, [18] = 2.02, [19] = 1.93, [20] = 0.4, [21] = 2.77, [37] = 10.55 },
    mh = 8.44, oh = 4.16, ranged = 0, weapons = { mh = DAGGER, oh = DAGGER },
    talents = "00530311231251031-32030302020103-001", rotation = '{"useSliceAndDice":true}', source = "wowsims" })
ns.AddBuild({ key = "ROGUE_subtlety", class = "ROGUE", order = 4, name = "Subtlety, Hemo", icon = "ability_stealth", path = "rogue/dps", tree = 3,
    w = { [0] = 1.1, [1] = 1.93, [2] = 0.01, [12] = 0.16, [14] = 1, [17] = 2.12, [18] = 1.63, [19] = 1.43, [20] = 0.33, [21] = 2.42, [37] = 6.83 },
    mh = 10.47, oh = 2.27, ranged = 0, weapons = { mh = ANY, oh = ANY },
    talents = "0053031121135102-02-0052030313210001", rotation = '{"useSliceAndDice":true}', source = "wowsims" })
-- Warrior
ns.AddBuild({ key = "WARRIOR_arms", class = "WARRIOR", order = 1, name = "Arms", icon = "ability_warrior_savageblow", path = "warrior/dps", tree = 1,
    w = { [0] = 2.2, [1] = 1.76, [14] = 1, [17] = 5.03, [18] = 2.32, [19] = 1.29, [20] = 0.46, [21] = 1.57 },
    mh = 16.71, oh = 0, ranged = 0, weapons = { mh = {}, twohand = { axe = true, mace = true, polearm = true, staff = true, sword = true } },
    talents = "30303213132215201-05050005012-1", rotation = '{"spec":"DpsWarriorSpecArms","useOverpower":true,"sunderArmor":"WarriorSunderHelp","useRend":true,"useStanceDance":true,"useHamstring":true}', source = "wowsims", trust = "high" })
ns.AddBuild({ key = "WARRIOR_fury", class = "WARRIOR", order = 2, name = "Fury", icon = "ability_warrior_innerrage", path = "warrior/dps", tree = 2,
    w = { [0] = 2.2, [1] = 1.7, [14] = 1, [17] = 1.69, [18] = 2.26, [19] = 1.76, [20] = 0.39, [21] = 2.35 },
    mh = 12.59, oh = 2.66, ranged = 0, weapons = { mh = { axe = true, dagger = true, fist = true, mace = true, sword = true }, oh = { axe = true, dagger = true, fist = true, mace = true, sword = true } },
    talents = "30303213102-050530035122100231", rotation = '{"spec":"DpsWarriorSpecFury","useOverpower":true,"sunderArmor":"WarriorSunderHelp","useRend":true,"useStanceDance":true,"useHamstring":true}', source = "wowsims", trust = "high" })
ns.AddBuild({ key = "WARRIOR_prot_balanced", class = "WARRIOR", order = 3, name = "Protection, balanced", icon = "ability_warrior_defensivestance", path = "warrior/protection", tree = 3,
    w = { [0] = 0.62, [1] = 0.56, [2] = 1.15, [14] = 0.27, [17] = 0.04, [18] = 0.44, [19] = 0.27, [20] = 0.11, [21] = 2.16, [22] = 0.32, [24] = 0.74, [25] = 0.09, [26] = 0.11, [27] = 0.07, [28] = 0.07, [38] = 0.07, [39] = 0.07 },
    mh = 1.39, oh = 0, ranged = 0, weapons = { mh = { axe = true, dagger = true, fist = true, mace = true, sword = true }, shield = true },
    talents = "04-05050005-050530120301021351", source = "wowsims", trust = "high" })
ns.AddBuild({ key = "WARRIOR_prot_offensive", class = "WARRIOR", order = 4, name = "Protection, offensive", icon = "inv_shield_05", path = "warrior/protection", tree = 3,
    w = { [0] = 0.62, [1] = 0.6, [2] = 1.15, [14] = 0.27, [17] = 0.07, [18] = 0.44, [19] = 0.27, [20] = 0.11, [21] = 3.55, [22] = 0.54, [24] = 0.78, [25] = 0.11, [26] = 0.17, [27] = 0.09, [28] = 0.09, [38] = 0.09, [39] = 0.13 },
    mh = 1.41, oh = 0, ranged = 0, weapons = { mh = { axe = true, dagger = true, fist = true, mace = true, sword = true }, shield = true },
    talents = "103-0505000500-050032120331021351", source = "wowsims", trust = "high" })
-- Paladin
ns.AddBuild({ key = "PALADIN_ret", class = "PALADIN", order = 1, name = "Retribution", icon = "spell_holy_auraoflight", path = "paladin/retribution", tree = 3,
    w = { [0] = 2.4, [1] = 1.79, [3] = 1.11, [5] = 1.46, [9] = 1.46, [12] = 0.17, [14] = 1, [17] = 6.726, [18] = 2.458, [19] = 2.067, [20] = 0.25, [21] = 5.341, [31] = 0.03 },
    mh = 14.25, oh = 0, ranged = 0, weapons = { mh = {}, twohand = { axe = true, mace = true, polearm = true, sword = true } },
    talents = "050050002-503-05233011201301351", source = "wowsims", trust = "high" })
ns.AddBuild({ key = "PALADIN_ret_shock", class = "PALADIN", order = 2, name = "Retribution, Holy Shock", icon = "spell_holy_searinglight", path = "paladin/retribution", tree = 3,
    w = { [0] = 2.4, [1] = 1.64, [3] = 0.97, [5] = 1.76, [9] = 1.76, [12] = 0.17, [14] = 1, [17] = 5.958, [18] = 2.457, [19] = 1.603, [20] = 0.24, [21] = 4.614, [31] = 0.3 },
    mh = 14.36, oh = 0, ranged = 0, weapons = { mh = {}, twohand = { axe = true, mace = true, polearm = true, sword = true } },
    talents = "05025210221021--0523300121130133", source = "wowsims", trust = "high" })
ns.AddBuild({ key = "PALADIN_prot", class = "PALADIN", order = 3, name = "Protection", icon = "spell_holy_devotionaura", path = "paladin/protection", tree = 2,
    w = { [0] = 0.202, [1] = 0.35, [2] = 1.857, [5] = 0.374, [9] = 0.374, [14] = 0.085, [17] = 0.683, [18] = 0.282, [19] = 0.273, [20] = 0.014, [21] = 1.454, [22] = 1.454, [23] = 0.561, [24] = 0.4, [26] = 0.105, [27] = 0.085, [28] = 0.085, [38] = 0.077, [39] = 0.128 },
    mh = 1.188, oh = 0, ranged = 0, weapons = { mh = { axe = true, mace = true, sword = true }, shield = true },
    talents = "-05302102313501531-50233000201", source = "computed", trust = "medium" })
ns.AddBuild({ key = "PALADIN_holy", class = "PALADIN", order = 4, name = "Holy", icon = "spell_holy_holybolt", path = "paladin/holy", tree = 1,
    w = { [3] = 2.04, [4] = 1, [13] = 0.692, [18] = 1.296, [19] = 0.268, [31] = 2.849 },
    mh = 0, oh = 0, ranged = 0, weapons = { mh = { axe = true, mace = true, sword = true }, oh = { offhand = true }, twohand = { axe = true, mace = true, polearm = true, sword = true }, shield = true },
    talents = "55320015022101251-503020005001", source = "computed", trust = "low" })
-- Hunter
ns.AddBuild({ key = "HUNTER_bm", class = "HUNTER", order = 1, name = "Beast Mastery", icon = "ability_hunter_pet_cat", path = "hunter/dps", tree = 1,
    w = { [1] = 1, [3] = 0.81, [13] = 0.21, [15] = 0.34, [17] = 1.32, [18] = 0.87, [19] = 0.84, [20] = 0.12, [31] = 0.66 },
    mh = 0, oh = 0, ranged = 3.323, weapons = { mh = {}, twohand = { axe = true, polearm = true, staff = true, sword = true } },
    pace = { ranged = { 2.63, 0.21, 0, 120.86, -36.624 } },
    talents = "5320001505101251-00530502014", rotation = '{"pullRange":25,"playstyle":"Turret","useAimed":true,"useArcane":true,"useSniper":true,"useHawk":true}', source = "wowsims", trust = "medium" })
ns.AddBuild({ key = "HUNTER_mm", class = "HUNTER", order = 2, name = "Marksmanship", icon = "ability_marksmanship", path = "hunter/dps", tree = 2,
    w = { [1] = 1, [3] = 0.81, [13] = 0.21, [15] = 0.34, [17] = 1.32, [18] = 0.87, [19] = 0.84, [20] = 0.12, [31] = 0.66 },
    mh = 0, oh = 0, ranged = 3.323, weapons = { mh = {}, twohand = { axe = true, polearm = true, staff = true, sword = true } },
    pace = { ranged = { 2.63, 0.21, 0, 120.86, -36.624 } },
    talents = "502-0053552501520051-5", rotation = '{"pullRange":25,"playstyle":"Turret","useAimed":true,"useArcane":true,"useSniper":true}', source = "wowsims", trust = "high" })
ns.AddBuild({ key = "HUNTER_sv", class = "HUNTER", order = 3, name = "Survival, ranged", icon = "ability_hunter_snipershot", path = "hunter/dps", tree = 3,
    w = { [1] = 1, [3] = 0.81, [13] = 0.21, [15] = 0.34, [17] = 1.32, [18] = 0.87, [19] = 0.68, [20] = 0.12, [31] = 0.66 },
    mh = 0, oh = 0, ranged = 3.323, weapons = { mh = {}, twohand = { axe = true, polearm = true, staff = true, sword = true } },
    pace = { ranged = { 2.63, 0.21, 0, 120.86, -36.624 } },
    talents = "3-00510503113-52225303000021004", rotation = '{"pullRange":25,"playstyle":"Turret","useAimed":true,"useArcane":true,"useSniper":true}', source = "wowsims", trust = "medium" })
ns.AddBuild({ key = "HUNTER_sv_weave", class = "HUNTER", order = 4, name = "Survival, weave", icon = "ability_hunter_swiftstrike", path = "hunter/dps", tree = 3,
    w = { [0] = 0.22, [1] = 1, [3] = 0.44, [13] = 0.03, [14] = 0.2, [15] = 0.19, [17] = 1.43, [18] = 0.83, [19] = 0.52, [20] = 0.14, [21] = 0.64, [31] = 0.1 },
    mh = 2.318, oh = 0, ranged = 1.86, weapons = { mh = {}, twohand = { axe = true, polearm = true, staff = true, sword = true } },
    pace = { mh = { 0, 0.61, 60.9, 0, -231.42 }, ranged = { 0.31, 0.5, 0, -264.77, 85.41 } },
    talents = "-00530501114-500230230050221051", rotation = '{"pullRange":25,"playstyle":"Weave","useAimed":true,"useMulti":true,"useArcane":true}', source = "wowsims", trust = "high" })
ns.AddBuild({ key = "HUNTER_sv_melee", class = "HUNTER", order = 5, name = "Survival, melee", icon = "ability_dualwield", path = "hunter/dps", tree = 3,
    w = { [0] = 0.38, [1] = 1, [3] = 0.69, [14] = 0.34, [15] = 0.14, [17] = 2.32, [18] = 1.13, [19] = 1.14, [20] = 0.15, [21] = 1.84, [31] = 0.22 },
    mh = 4.368, oh = 1.123, ranged = 0.3, weapons = { mh = { axe = true, dagger = true, fist = true, sword = true }, oh = { axe = true, dagger = true, fist = true, sword = true } },
    pace = { mh = { 2.28, 0.72, 22.43, 0, -65.047 }, oh = { 1.11, 0.01, -60.4, 0, 78.52 }, ranged = { 0.06, 0.1, 0, 113.12, -47.133 } },
    talents = "53200005001-005005-5002302300500221", rotation = '{"pullRange":25,"playstyle":"Melee","useHawk":true}', source = "wowsims", trust = "high" })
-- Priest
ns.AddBuild({ key = "PRIEST_shadow", class = "PRIEST", order = 1, name = "Shadow", icon = "spell_shadow_shadowwordpain", path = "priest/dps", tree = 3,
    w = { [3] = 0.26, [5] = 1, [11] = 1, [12] = 2.49, [17] = 1.2, [18] = 0.99, [31] = 0.01 },
    mh = 0, oh = 0, ranged = 0, weapons = { mh = { dagger = true, mace = true }, oh = { offhand = true }, twohand = { staff = true } },
    talents = "00530200103-3-50042201251312051", source = "wowsims", trust = "high" })
ns.AddBuild({ key = "PRIEST_disc", class = "PRIEST", order = 2, name = "Discipline", icon = "spell_holy_powerwordshield", path = "priest/healer", tree = 1,
    w = { [3] = 0.2, [4] = 1, [13] = 0.15, [18] = 0.7, [19] = 0.15, [31] = 0.4 },
    mh = 0, oh = 0, ranged = 0, weapons = { mh = { dagger = true, mace = true }, oh = { offhand = true }, twohand = { staff = true } },
    talents = "005005031330011531-335020030301", source = "wowsims", trust = "low" })
ns.AddBuild({ key = "PRIEST_holy", class = "PRIEST", order = 3, name = "Holy", icon = "spell_holy_renew", path = "priest/healer", tree = 2,
    w = { [3] = 0.3, [4] = 1, [13] = 0.25, [18] = 0.23, [19] = 0.48, [31] = 0.6 },
    mh = 0, oh = 0, ranged = 0, weapons = { mh = { dagger = true, mace = true }, oh = { offhand = true }, twohand = { staff = true } },
    talents = "00500502103-33505003030121531", source = "wowsims", trust = "low" })
ns.AddBuild({ key = "PRIEST_smite", class = "PRIEST", order = 4, name = "Smite", icon = "spell_holy_holysmite", path = "priest/dps", tree = 2,
    w = { [3] = 0.58, [5] = 1, [9] = 0.81, [11] = 0.19, [13] = 0.57, [17] = 0.37, [18] = 0.32, [19] = 0.43, [31] = 1.46 },
    mh = 0, oh = 0, ranged = 0, weapons = { mh = { dagger = true, mace = true }, oh = { offhand = true }, twohand = { staff = true } },
    source = "wowsims", trust = "medium" })
-- Shaman
ns.AddBuild({ key = "SHAMAN_ele", class = "SHAMAN", order = 1, name = "Elemental", icon = "spell_nature_lightning", path = "shaman/elemental", tree = 1,
    w = { [3] = 0.19, [5] = 1, [7] = 0.31, [10] = 0.69, [12] = 1.81, [13] = 0.02, [17] = 1.18, [18] = 0.61, [19] = 1.23, [31] = 0.04 },
    mh = 0, oh = 0, ranged = 0, weapons = { mh = { axe = true, dagger = true, fist = true, mace = true }, oh = { offhand = true }, twohand = { axe = true, mace = true, staff = true }, shield = true },
    talents = "3500331023101351-04-053150001001", source = "wowsims", trust = "medium" })
ns.AddBuild({ key = "SHAMAN_enh", class = "SHAMAN", order = 2, name = "Enhancement", icon = "spell_nature_lightningshield", path = "shaman/enhancement", tree = 2,
    w = { [0] = 2.2, [1] = 1.54, [3] = 2.21, [5] = 1.38, [7] = 0.69, [10] = 0.69, [12] = 3.09, [13] = 0.28, [14] = 1, [17] = 7.7, [18] = 2.91, [19] = 2.52, [20] = 0.39, [21] = 5.02 },
    mh = 14.44, oh = 0, ranged = 0, weapons = { mh = {}, twohand = { axe = true, mace = true, staff = true } },
    talents = "053303102-055030110051212151-01", source = "wowsims", trust = "high" })
ns.AddBuild({ key = "SHAMAN_resto", class = "SHAMAN", order = 3, name = "Restoration", icon = "spell_nature_magicimmunity", path = "shaman/restoration", tree = 3,
    w = { [3] = 1.93, [4] = 1, [13] = 0.74, [18] = 0.93, [19] = 0.4, [31] = 2.21 },
    mh = 0, oh = 0, ranged = 0, weapons = { mh = { axe = true, dagger = true, fist = true, mace = true }, oh = { offhand = true }, twohand = { axe = true, mace = true, staff = true }, shield = true },
    talents = "--5533523315513151", source = "sixtysim", trust = "low" })
-- Mage
ns.AddBuild({ key = "MAGE_arcane", class = "MAGE", order = 1, name = "Arcane", icon = "spell_holy_magicalsentry", path = "mage/dps", tree = 1,
    w = { [3] = 0.991, [5] = 1, [6] = 0.894, [7] = 0.106, [12] = 3.181, [13] = 0.241, [17] = 1.513, [18] = 0.678, [19] = 1.198, [30] = 0.027, [31] = 0.291 },
    mh = 0, oh = 0, ranged = 0, weapons = { mh = { dagger = true, sword = true }, oh = { offhand = true }, twohand = { staff = true } },
    talents = "050205223101311531-5500003-003", source = "computed", trust = "high" })
ns.AddBuild({ key = "MAGE_arcane_fire", class = "MAGE", order = 2, name = "Arcane, Fire", icon = "spell_arcane_blast", path = "mage/dps", tree = 1,
    w = { [3] = 1.005, [5] = 1, [6] = 0.616, [7] = 0.384, [12] = 2.888, [13] = 0.376, [17] = 1.639, [18] = 0.802, [19] = 0.656, [30] = 0.02, [31] = 0.428 },
    mh = 0, oh = 0, ranged = 0, weapons = { mh = { dagger = true, sword = true }, oh = { offhand = true }, twohand = { staff = true } },
    talents = "050205203100311531-525000012001-003", source = "computed", trust = "high" })
ns.AddBuild({ key = "MAGE_fire", class = "MAGE", order = 3, name = "Fire", icon = "spell_fire_flamebolt", path = "mage/dps", tree = 2,
    w = { [3] = 0.408, [5] = 1, [6] = 0.12, [7] = 0.88, [12] = 2.362, [13] = 0.069, [17] = 1.523, [18] = 0.87, [19] = 0.995, [30] = 0.004, [31] = 0.127 },
    mh = 0, oh = 0, ranged = 0, weapons = { mh = { dagger = true, sword = true }, oh = { offhand = true }, twohand = { staff = true } },
    talents = "0502052001001-55500001230133031-003", source = "computed", trust = "high" })
ns.AddBuild({ key = "MAGE_frostfire", class = "MAGE", order = 4, name = "Frostfire", icon = "ability_mage_frostfirebolt", path = "mage/dps", tree = 2,
    w = { [3] = 0.333, [5] = 1, [7] = 1, [12] = 3.328, [13] = 0.063, [17] = 1.425, [18] = 0.985, [19] = 1.095, [31] = 0.094 },
    mh = 0, oh = 0, ranged = 0, weapons = { mh = { dagger = true, sword = true }, oh = { offhand = true }, twohand = { staff = true } },
    talents = "-5550000123011303-2035010311013002", source = "computed", trust = "high" })
ns.AddBuild({ key = "MAGE_frost", class = "MAGE", order = 5, name = "Frost", icon = "spell_frost_frostbolt02", path = "mage/dps", tree = 3,
    w = { [3] = 0.198, [5] = 1, [8] = 1, [12] = 4.612, [13] = 0.013, [17] = 1.437, [18] = 0.694, [19] = 1.968, [31] = 0.037 },
    mh = 0, oh = 0, ranged = 0, weapons = { mh = { dagger = true, sword = true }, oh = { offhand = true }, twohand = { staff = true } },
    talents = "203205-3-053500031121331251", source = "computed", trust = "high" })
-- Warlock
ns.AddBuild({ key = "WARLOCK_aff", class = "WARLOCK", order = 1, name = "Affliction", icon = "spell_shadow_deathcoil", path = "warlock/dps", tree = 1,
    w = { [3] = 0.351, [5] = 1, [11] = 1, [12] = 0.336, [13] = 0.041, [17] = 0.691, [18] = 0.752, [19] = 0.404, [31] = 0.31 },
    mh = 0, oh = 0, ranged = 0, weapons = { mh = { dagger = true, sword = true }, oh = { offhand = true }, twohand = { staff = true } },
    talents = "25500020135201351-0050203001-05", rotation = '{"rotation":"WarlockRotationAffWrack"}', source = "computed", trust = "high" })
ns.AddBuild({ key = "WARLOCK_demo_fire", class = "WARLOCK", order = 2, name = "Demonology, fire", icon = "spell_shadow_metamorphosis", path = "warlock/dps", tree = 2,
    w = { [3] = 0.319, [5] = 1, [7] = 0.742, [11] = 0.258, [12] = 1.498, [13] = 0.07, [17] = 1.229, [18] = 0.604, [19] = 0.953, [31] = 0.274 },
    mh = 0, oh = 0, ranged = 0, weapons = { mh = { dagger = true, sword = true }, oh = { offhand = true }, twohand = { staff = true } },
    talents = "011-0305003201220301351-0050055003", rotation = '{"rotation":"WarlockRotationDemoFireBrand"}', source = "computed", trust = "high" })
ns.AddBuild({ key = "WARLOCK_demo_shadow", class = "WARLOCK", order = 3, name = "Demonology, shadow", icon = "spell_shadow_shadowbolt", path = "warlock/dps", tree = 2,
    w = { [3] = 0.357, [5] = 1, [7] = 0.091, [11] = 0.909, [12] = 1.403, [13] = 0.134, [17] = 1.296, [18] = 0.732, [19] = 0.999, [31] = 0.352 },
    mh = 0, oh = 0, ranged = 0, weapons = { mh = { dagger = true, sword = true }, oh = { offhand = true }, twohand = { staff = true } },
    talents = "011-0005003231220301351-0550005003", rotation = '{"rotation":"WarlockRotationDemoShadowBrand"}', source = "computed", trust = "high" })
ns.AddBuild({ key = "WARLOCK_destro", class = "WARLOCK", order = 4, name = "Destruction", icon = "spell_shadow_rainoffire", path = "warlock/dps", tree = 3,
    w = { [3] = 0.348, [5] = 1, [7] = 0.651, [11] = 0.349, [12] = 2.662, [13] = 0.158, [17] = 1.031, [18] = 0.711, [19] = 0.863, [31] = 0.294 },
    mh = 0, oh = 0, ranged = 0, weapons = { mh = { dagger = true, sword = true }, oh = { offhand = true }, twohand = { staff = true } },
    talents = "2550002013--0050355103101351", rotation = '{"rotation":"WarlockRotationDestro"}', source = "computed", trust = "high" })
-- Druid
ns.AddBuild({ key = "DRUID_balance", class = "DRUID", order = 1, name = "Balance", icon = "spell_nature_starfall", path = "druid/balance", tree = 1,
    w = { [3] = 0.23, [5] = 1, [6] = 0.62, [10] = 0.38, [13] = 0.02, [17] = 1.15, [18] = 0.72, [19] = 1, [31] = 0.08 },
    mh = 0, oh = 0, ranged = 0, weapons = { mh = { dagger = true, fist = true, mace = true }, oh = { offhand = true }, twohand = { mace = true, polearm = true, staff = true } },
    talents = "5532220115001321--5553", source = "wowsims", trust = "high" })
ns.AddBuild({ key = "DRUID_cat", class = "DRUID", order = 2, name = "Feral, cat", icon = "ability_druid_catform", path = "druid/feralcat", tree = 2,
    w = { [0] = 0.598, [1] = 0.677, [3] = 0.051, [13] = 0.021, [14] = 0.245, [17] = 0.575, [18] = 0.53, [19] = 0.207, [20] = 0.083, [21] = 0.55, [31] = 0.072, [37] = 1.884 },
    mh = 2.168, oh = 0, ranged = 0, weapons = { mh = {}, twohand = { mace = true, polearm = true, staff = true } },
    talents = "050021-53200032123012125001-055", source = "wowsims", trust = "high" })
ns.AddBuild({ key = "DRUID_bear", class = "DRUID", order = 3, name = "Feral, bear", icon = "ability_racial_bearform", path = "druid/feralbear", tree = 2,
    w = { [0] = 0.459, [1] = 0.44, [2] = 1.111, [3] = 0.001, [14] = 0.209, [17] = 0.733, [18] = 0.345, [19] = 0.149, [20] = 0.073, [21] = 2.149, [22] = 1.871, [25] = 0.223, [27] = 0.202, [28] = 0.202, [29] = 0.052, [37] = 1.047, [38] = 0.044, [39] = 0.052 },
    mh = 2.923, oh = 0, ranged = 0, weapons = { mh = {}, twohand = { mace = true, polearm = true, staff = true } },
    talents = "-50230332123110125511-055", source = "wowsims", trust = "high" })
ns.AddBuild({ key = "DRUID_resto", class = "DRUID", order = 4, name = "Restoration", icon = "spell_nature_healingtouch", path = "druid/restoration", tree = 3,
    w = { [3] = 1.43, [4] = 1, [13] = 1.11, [18] = 0.7, [19] = 0.59, [31] = 1.71 },
    mh = 0, oh = 0, ranged = 0, weapons = { mh = { dagger = true, fist = true, mace = true }, oh = { offhand = true }, twohand = { mace = true, polearm = true, staff = true } },
    source = "sixtysim", trust = "low" })


-- What the site needs: no healing spells for the druid there, and the mage page always opens on the Arcane rotation.
ns.BUILD.DRUID_resto.sim = false
for _, key in ipairs({ "MAGE_arcane_fire", "MAGE_fire", "MAGE_frostfire", "MAGE_frost" }) do ns.BUILD[key].pick = true end
