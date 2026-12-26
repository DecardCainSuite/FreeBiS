local n, bad = 0, 0
local function ok(v, what) n = n + 1; if not v then bad = bad + 1; io.write("FAILED  " .. what .. "\n") end end
local function eq(a, b, what) ok(a == b, what .. ": " .. tostring(a) .. " instead of " .. tostring(b)) end
local function near(a, b, tol, what) ok(type(a) == "number" and math.abs(a - b) <= tol, what .. ": " .. tostring(a) .. " instead of about " .. tostring(b)) end
local function NoErrors(what) local e = ns.Store().errors or {}; ok(#e == 0, what .. ": " .. (e[1] and e[1].where .. ": " .. e[1].msg or "")); ns.Store().errors = nil end
local PAWN_DAGGERS = '( Pawn: v1: "Rogue WoWSims Weights": Class=Rogue,Strength=1.100,Agility=1.847,SpellPenetration=0.221,Ap=1.000,HitRating=21.415,CritRating=20.836,HasteRating=11.745,ArmorPenetration=0.333,ExpertiseRating=18.376,MeleeDps=7.576,OffHandDps=-3.529 )'

Login("FreeBiS"); Advance(1); NoErrors("login")
local swords, daggers = ns.BUILD.ROGUE_swords, ns.BUILD.ROGUE_daggers

-- ------------------------------------------------ items
for id in pairs(ns.ITEMS) do local it = ns.Item(id); if not it or type(it.quality) ~= "number" or not it.stats and not it.w then ok(it and it.quality, "item " .. id .. " reads") end end
local cap = ns.Item(16707); eq(cap.quality, 3, "Shadowcraft Cap is rare"); eq(ns.SlotsOf(swords, cap)[1], "head", "a helmet")
eq(ns.ItemID("|cff0070dd|Hitem:16707:0:0|h[x]|h|r"), 16707, "number of a link"); eq(ns.ItemOf("item:6948"), nil, "no gear"); eq(ns.ItemOf("battlepet:1"), nil, "not an item link")
eq(ns.HANDIN[16707][2], 226829, "Shadowcraft Cap becomes Darkmantle Cap")
for _, b in ipairs(ns.Builds()) do for _, s in ipairs(ns.SLOTS) do ok(#ns.Pool(b, s.key) > 5, b.key .. " has items for " .. s.key); for i, id in ipairs(ns.Picks(b, s.key)) do ok(ns.Item(id), "top " .. i) end end end

-- ------------------------------------------------ the spec being played
eq(ns.Active(), swords, "swords in hand"); eq((ns.Talents()), swords.talents, "talents read back")
local main, off = WORN[15], WORN[16]
TALENTS, WORN[15], WORN[16] = "005303002-3203030202012321351-005", 14024, 24222
Fire("PLAYER_EQUIPMENT_CHANGED", 16); Fire("TRAIT_CONFIG_UPDATED", 7); Advance(2); ns.Changed()
eq(ns.Active(), daggers, "daggers in hand"); ok(ns.EverWorn(swords), "the swords gear is kept"); eq(ns.ItemID(ns.Gear(swords)[16]), main, "and compared with")
eq(ns.SimLink(daggers), "https://www.wowsims.com/forever/rogue/dps/?i=gtr#eAEBvQBC/xq6ARpgCgQIs4oBCgMI+WYKAwilWwoECIHyEAoDCK1yCgQIyoIBCgQIyY8BCgQIyZABCgQI+pEBCgMIsXIKBAj+jgEKAwi9aAoECNCUAQoECO6KAQoDCMhtCgQInr0BCgQIspIBugIhMDA1MzAzMDAyLTMyMDMwMzAyMDIwMTIzMjEzNTEtMDA14gIxGAIiLQoreyJ1c2VCYWNrc3RhYiI6dHJ1ZSwidXNlU2xpY2VBbmREaWNlIjp0cnVlfTuFMc4=", "link of a gear the site was tested with")
TALENTS, WORN[15], WORN[16] = swords.talents, main, off
Fire("PLAYER_EQUIPMENT_CHANGED", 16); Fire("TRAIT_CONFIG_UPDATED", 7); Advance(2); ns.Changed(); eq(ns.Active(), swords, "swords again")
eq(ns.SimLink(swords), "https://www.wowsims.com/forever/rogue/dps/?i=gtr#eAEBqQBW/xqmARphCgQIs4oBCgMI+WYKAwilWwoECIHyEAoDCK1yCgQIyoIBCgQIyY8BCgQIyZABCgQI+pEBCgMIsXIKBAj+jgEKAwi9aAoECNCUAQoECO6KAQoECPCuAQoECNuFEQoECLKSAboCHzAwNTMwMzIwMjAxLTMyMDAxMzIyMDIwMTIzMjE1NTHiAh4YAiIaChh7InVzZVNsaWNlQW5kRGljZSI6dHJ1ZX2p1irR", "and with swords")
NoErrors("spec")

-- ------------------------------------------------ gains, as in the prototype
near(ns.Gain(swords, "head", cap), 2.08, 0.06, "Shadowcraft Cap"); near(ns.Read(swords, cap).next.gain, 4.61, 0.06, "Darkmantle Cap")
eq(ns.Picks(swords, "head")[2], 226829, "Darkmantle Cap is second"); near(ns.Gain(swords, "head", ns.Item(17715)), 0, 0.001, "the worn helmet gains nothing")
ok(ns.Has(swords, 17715), "worn"); ok(ns.Has(swords, 16707), "in the bags"); ok(not ns.IsUpgrade(swords, "head", cap), "what you have is not to get")
local d = ns.Dungeons(swords); local by = {}; for _, x in ipairs(d.list) do by[x.key] = x end
eq(#by.scholo.items, 3, "Scholomance: three items"); near(by.scholo.gain, 8.36, 0.06, "and their gain")
for i = 2, #d.list do ok(#d.list[i - 1].items >= #d.list[i].items, "sorted by count") end
for _, x in ipairs(d.list) do ok(not ns.DUNGEONS[x.key].raid, x.key .. " is no raid") end
for _, s in ipairs(ns.SLOTS) do for _, e in ipairs(ns.Pool(swords, s.key)) do if e.id == 18404 then ok(false, "a reward for Onyxia's head is no pre-raid item") end end end
ns.P().sort = "gain"; ns.Changed(); d = ns.Dungeons(swords); for i = 2, #d.list do ok(d.list[i - 1].gain >= d.list[i].gain, "sorted by EP") end
ns.P().sort = "count"; ns.Changed()
ns.P().src.d = false; ns.Changed(); eq(#ns.Dungeons(swords).list, 0, "dungeons left out"); ns.P().src.d = true; ns.Changed()

-- ------------------------------------------------ picks and items owned
local pool = ns.Pool(swords, "head")
ns.SetPick(swords, "head", pool[6].id, 1); eq(ns.Picks(swords, "head")[1], pool[6].id, "picked first"); eq(#ns.Picks(swords, "head"), 3, "still three")
ns.ResetPicks(swords, "head"); eq(ns.Picks(swords, "head")[1], pool[1].id, "back to the ranking")
ns.Char().owned[226829] = true; ns.Changed(); by = {}; for _, x in ipairs(ns.Dungeons(swords).list) do by[x.key] = x end
eq(#by.scholo.items, 2, "ticked: no longer to get"); ns.Char().owned[226829] = nil; ns.Changed()

-- ------------------------------------------------ weights from the site
local w = ns.ReadPawn(daggers, PAWN_DAGGERS)
near(w.w[17], 2.1415, 1e-6, "hit per point"); near(w.w[18], 20.836 / 14, 1e-6, "crit per point"); near(w.w[21], 1.8376, 1e-6, "expertise per point"); near(w.w[1], 1.847, 1e-6, "agility")
near(w.mh, 7.576, 1e-6, "main hand"); near(w.oh, 4.047, 1e-6, "off hand")
eq((ns.ReadPawn(daggers, "hello")), nil, "some other text"); eq((ns.ReadPawn(daggers, (PAWN_DAGGERS:gsub("Rogue,", "Mage,")))), nil, "another class"); eq((ns.ReadPawn(daggers, nil)), nil, "nothing")
eq((ns.ReadPawn(daggers, '( Pawn: v1: "x": Class=Rogue )')), nil, "no weight")
ok(ns.ImportPawn(swords, "  \n" .. PAWN_SWORDS .. "\n"), "imported"); near(ns.Weights(swords).w[1], 1.882, 1e-6, "used"); eq(ns.Weights(daggers), daggers, "the other spec keeps its own")
ns.SetWeight(swords, 1, 3); eq(ns.Weights(swords).w[1], 3, "typed"); ok(swords.w[1] ~= 3, "the base is untouched"); ns.ResetWeights(swords); eq(ns.Weights(swords), swords, "reset")

-- ------------------------------------------------ tooltips, marks, rolls
local title, lines, note = ns.TooltipLines("item:16707"); eq(title, "EP vs equipped", "title"); eq(#lines, 5, "four specs and the line above"); eq(note, "Not counted: set", "note")
ns.P().tooltipMode = "ONE"; eq(#select(2, ns.TooltipLines("item:16707")), 2, "this spec only"); ns.P().tooltipMode = "ALL"
eq(ns.TooltipLines("item:6948"), nil, "nothing on a hearthstone"); eq((ns.TooltipLines("item:17715")), "Best left for this slot", "a worn item")
local calls = {}
FreeChatItemRolls = { Register = function(k, fn) calls[k] = fn end, Refresh = function() calls.n = (calls.n or 0) + 1 end }
Fire("PLAYER_LOGIN"); ok(calls.FreeBiS, "known to Free Chat")
local host = CreateFrame("Frame", nil, UIParent); host:SetSize(300, 10)
eq(calls.FreeBiS(host, "item:16707", 300), 26, "a strip for an item"); eq(calls.FreeBiS(host, "item:6948", 300), nil, "none for a hearthstone")
ns.P().loot = false; ns.Changed(); Advance(0.1); ok(calls.n, "asked again"); eq(calls.FreeBiS(host, "item:16707", 300), nil, "switched off"); ns.P().loot = true; ns.Changed()
GroupLootFrame1 = CreateFrame("Frame", nil, UIParent); GroupLootFrame1:SetSize(260, 80); GroupLootFrame1.rollID = 1; GroupLootFrame1:Show(); Fire("START_LOOT_ROLL", 1, 60000); Advance(1)
NoErrors("in the game")

-- ------------------------------------------------ windows
for _, p in ipairs({ "gear", "dungeons", "weights" }) do ns.Open(p); Advance(0.3); Settle(); NoErrors("page " .. p) end
for _, b in ipairs(FindAll(ns.window, function(f) return f._kind == "Button" and f:IsVisible() end)) do b:Click() end
NoErrors("every button of the weights page"); ns.Open("gear"); Settle()
for _, b in ipairs(FindAll(ns.window, function(f) return f._kind == "Button" and f:IsVisible() end)) do if b:IsVisible() then b:Click() end end
NoErrors("every button of the gear page"); ns.ResetPicks(swords, "head")
ns.BuildOptions(); ns.hub.frame:Show(); ns.hub:Refresh(); NoErrors("options")
do  -- windows opened from the options come in front of Free Hub
    local own, front = FreeHub, {}; FreeHub = { BringToFront = function(_, f) front[#front + 1] = f end }
    local function press(f, text) for _, c in ipairs({ f:GetChildren() }) do if c.label and c.label:GetText() == text then c:Click() return true end if press(c, text) then return true end end end
    ok(press(ns.hub.frame, "Open the window") and front[1] == ns.window and ns.window, "the window in front")
    ns.hub:Select("ingame"); press(ns.hub.frame, "Show an example"); ok(#front == 2 or #front == 3, "the examples in front: " .. #front)
    FreeHub = own; ns.window:Hide(); ns.hub:Select("general"); NoErrors("in front of Free Hub")
end
local said = 0; ns.Diagnose(function() said = said + 1 end); ok(said > 3, "diag answers")
SlashCmdList.FREEBIS(""); SlashCmdList.FREEBIS("options"); SlashCmdList.FREEBIS("test"); SlashCmdList.FREEBIS("diag"); NoErrors("commands")

-- ------------------------------------------------ the other classes
local ORDER = { "WARRIOR", "PALADIN", "HUNTER", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }
local ICONS = {}; for _, x in pairs(NAMES) do ICONS[x[2]] = true end
for _, class in ipairs(ORDER) do
    CLASS, WORN, TALENTS = class, {}, ""
    ns.view = nil; ns.gearRead = nil
    ns.Changed(); Advance(0.1)
    local list = ns.Builds(); ok(#list >= 3, class .. " has its builds")
    for _, b in ipairs(list) do
        -- its talents and its best gear, worn
        if b.talents then
            for t, part in ipairs({ (b.talents .. "--"):match("^([^-]*)-([^-]*)-([^-]*)") }) do ok(#part <= #ns.TALENTS[class][t], b.key .. " talents fit tree " .. t) end
        end
        TALENTS, WORN = b.talents or "", {}
        local own = {}
        for _, s in ipairs(ns.SLOTS) do
            local pool = ns.Pool(b, s.key)
            if not (s.key == "oh" and not b.weapons.oh and not b.weapons.shield) then ok(#pool >= 3, b.key .. " has items for " .. s.key .. ": " .. #pool) end
            own[s.key] = pool[1] and pool[1].it
        end
        if SHOW then io.write(b.key, ": "); for _, s in ipairs(ns.SLOTS) do local it = own[s.key]; io.write(it and (NAMES[it.id] or { "?" })[1] or "-", " / ") end io.write(("share %.2f\n"):format(ns.Share(b))) end
        local two = own.mh and own.mh.hand == 4
        for i, k in ipairs({ "head", "neck", "shoulder", "back", "chest", "wrist", "hands", "waist", "legs", "feet", "finger", "finger", "trinket", "trinket", "mh", "oh", "ranged" }) do WORN[i] = own[k] and not (k == "oh" and two) and own[k].id or 0 end
        ns.Changed(); Fire("TRAIT_CONFIG_UPDATED", 7); Advance(2); ns.Changed(); Advance(0.1); Fire("PLAYER_EQUIPMENT_CHANGED", 16); Advance(2)
        if b.talents then eq((ns.Active() or {}).key, b.key, "spec found from its own talents and gear") end
        ns.view = b.key; ns.Changed()
        ok(ns.Total(b) > 50, b.key .. " total")
        for _, s in ipairs(ns.SLOTS) do for _, e in ipairs(ns.Pool(b, s.key)) do if e.it.hand ~= 4 or s.key ~= "mh" then local g = ns.Gain(b, s.key, e.it); if g > 0.3 and s.key ~= "finger" and s.key ~= "trinket" and s.key ~= "mh" and s.key ~= "oh" then ok(false, b.key .. " gains over its best " .. s.key .. ": " .. g) break end end end end
        local link = ns.SimLink(b); eq(link ~= nil, b.sim ~= false and b.talents ~= nil, b.key .. " link")
        for _, p in ipairs({ "gear", "dungeons", "weights" }) do ns.Open(p); Settle() end
        for _, id in ipairs({ 16707, 16731, 16727, 16677, 16693, 16667, 16686, 16698, 16720 }) do GameTooltip:SetHyperlink("item:" .. id); ns.Read(b, ns.Item(id)) end
        NoErrors(b.key)
    end
end
-- a staff against a pair: the pair gains exactly what it scores more than the staff
CLASS = "MAGE"; local mage = ns.BUILD.MAGE_frost; ns.view = nil; ns.Changed()
local staff; for _, e in ipairs(ns.Pool(mage, "mh")) do if e.it.hand == 4 then staff = e.it break end end
local one, off; for _, e in ipairs(ns.Pool(mage, "mh")) do if e.it.hand ~= 4 then one = e.it break end end off = ns.Pool(mage, "oh")[1].it
WORN = { [15] = staff.id }; TALENTS = mage.talents; Fire("PLAYER_EQUIPMENT_CHANGED", 16); Advance(2); ns.Changed()
near((ns.Gain(mage, "mh", one) + ns.Gain(mage, "oh", off)) * ns.Total(mage) / 100, ns.EP(mage, "mh", one) + ns.EP(mage, "oh", off) - ns.EP(mage, "mh", staff), 1e-6, "pair against staff")
CLASS = "DRUID"; ns.Changed(); local cat, heal = ns.Read(ns.BUILD.DRUID_cat, ns.Item(16720)), ns.Read(ns.BUILD.DRUID_resto, ns.Item(16720))
ok(cat.next and heal.next and cat.next.it.id ~= heal.next.it.id, "each spec is handed its own piece")
-- a build without known talents: the link comes with the player's own, when they are in its tree
CLASS = "PRIEST"; TALENTS = "-33505003030121531-"; ns.view = nil; ns.Changed(); ok(ns.SimLink(ns.BUILD.PRIEST_smite), "Smite link for a holy priest")
CLASS = "ROGUE"
-- ------------------------------------------------ looking at the other classes
WORN = { 17715, 13177, 11685, 276737, 14637, 16714, 18377, 18505, 18682, 14641, 18302, 13373, 19024, 17774, main, off, 18738 }; TALENTS = swords.talents
ns.view = nil; Fire("PLAYER_EQUIPMENT_CHANGED", 16); Advance(2); ns.Changed(); Advance(0.1)
local before = { ns.Active().key, table.concat(ns.Picks(swords, "head"), ","), ns.Total(swords) }
for _, class in ipairs(ns.CLASSES) do for _, b in ipairs(ns.BuildsOf(class)) do for _, raid in ipairs({ false, true }) do
    local board = ns.Board(b, raid)
    for _, sl in ipairs(ns.SLOTS) do
        for i, e in ipairs(board[sl.key]) do if i == 1 and (e.rank ~= 1 or e.gap ~= 0) or i > 1 and (e.gap > board[sl.key][i - 1].gap or e.rank < board[sl.key][i - 1].rank) then ok(false, b.key .. " board " .. sl.key) break end end
    end
end end end
local all, why, raid = ns.Standing(ns.Item(16707)); ok(all and not raid, "Shadowcraft Cap has ranks"); eq(all[1].b.class, "ROGUE", "a rogue's first")
ok(table.concat(select(3, ns.RankLines("item:16707")), " "):find("Handed in for Darkmantle: #2", 1, true), "and the piece it becomes")
all = ns.Standing(ns.Item(12640)); eq(all[1].rank, 1, "Lionheart Helm is a best item"); local who = {}; for _, x in ipairs(all) do if x.rank == 1 then who[x.b.class] = true end end
ok(who.WARRIOR and who.PALADIN and not who.MAGE, "for warriors and paladins")
ns.SetWeight(swords, 1, 50); eq(ns.Weights(swords).w[1], 50, "own weights stay in use"); ns.ResetWeights(swords)
for id, row in pairs(ns.ITEMS) do local it = ns.Item(id); if it.points then local none, text = ns.Standing(it); eq(none, nil, "random stats"); ok(text, "and says why") break end end
eq(ns.RankLines("item:6948"), nil, "a hearthstone")
-- what each class can wear, from the class rules of WoWSims: one-handed types, two-handed types, ranged slot (1 bow to 8 totem), heaviest armor
local CAN = {
    WARRIOR = { "axe dagger fist mace sword", "axe mace polearm staff sword", "1 2 3 4", 4 }, PALADIN = { "axe mace sword", "axe mace polearm sword", "7", 4 },
    HUNTER = { "axe dagger fist sword", "axe polearm staff sword", "1 2 3", 3 }, ROGUE = { "axe dagger fist mace sword", "", "1 2 3 4", 2 },
    PRIEST = { "dagger mace", "staff", "5", 1 }, SHAMAN = { "axe dagger fist mace", "axe mace staff", "8", 3 }, MAGE = { "dagger sword", "staff", "5", 1 },
    WARLOCK = { "dagger sword", "staff", "5", 1 }, DRUID = { "dagger fist mace", "mace polearm staff", "6", 2 },
}
local HOLD = { "axe", "dagger", "fist", "mace", [6] = "polearm", [8] = "staff", [9] = "sword" }
local ARMORED = { head = true, shoulder = true, chest = true, wrist = true, hands = true, waist = true, legs = true, feet = true }
local function Has(list, x) return (" " .. list .. " "):find(" " .. tostring(x) .. " ", 1, true) ~= nil end
local function Forbidden(class, slot, it)
    local can = CAN[class]
    if ARMORED[slot] then return it.armor > can[4] and "armor " .. it.armor end
    if it.type == 14 then return not Has(can[3], it.rtype) and "ranged type " .. it.rtype end
    if it.type ~= 13 then return false end
    if it.weapon == 7 then return class ~= "WARRIOR" and class ~= "PALADIN" and class ~= "SHAMAN" and "shield" end
    local name = HOLD[it.weapon]
    return name and not Has(can[it.hand == 4 and 2 or 1], name) and (it.hand == 4 and "two-handed " or "") .. name
end
ok(Forbidden("SHAMAN", "mh", { type = 13, weapon = 6, hand = 4 }) and not Forbidden("SHAMAN", "mh", { type = 13, weapon = 4, hand = 4 }), "a shaman holds maces, not polearms")
for _, class in ipairs(ns.CLASSES) do for _, b in ipairs(ns.BuildsOf(class)) do
    local wrong
    for _, raid in ipairs({ false, true }) do for slot, list in pairs(ns.Board(b, raid)) do if type(list) == "table" then for _, e in ipairs(list) do
        local why = Forbidden(class, slot, e.it); if why then wrong = wrong or e.it.id .. ", " .. why end
    end end end end
    ok(not wrong, b.key .. " is shown what it cannot wear: " .. tostring(wrong))
    ok(b.weapons.twohand == nil or type(b.weapons.twohand) == "table", b.key .. " names its two-handers")
end end
ok(not ns.Item(279260).raid, "a crafted axe is no raid drop")
-- two-handers of the enhancement shaman with raids, Horde: the order the site shows (seen on 26/12/2026)
do
    -- the site's list counts no effect: the same order is asked of the addon without what was measured
    local fx, list, at, last = ns.FX, {}, {}, 0; ns.FX = {}
    for _, e in ipairs(ns.Board(ns.BUILD.SHAMAN_enh, true).mh) do list[#list + 1] = { it = e.it, ep = ns.Score(ns.BUILD.SHAMAN_enh, "mh", e.it) } end
    ns.FX = fx; table.sort(list, function(x, y) if x.ep ~= y.ep then return x.ep > y.ep end return x.it.id < y.it.id end)
    for i, e in ipairs(list) do at[e.it.id] = i end
    for _, id in ipairs({ 278669, 278427, 278477, 272682, 278217, 280206, 272593, 278229, 228166, 279260, 18538, 278671, 280056, 19323, 278664, 272603, 287046, 278991, 18420, 280018, 1263, 250617, 12776 }) do
        ok((at[id] or 0) > last, "site order, item " .. id); last = at[id] or last
    end
end
-- a hunter's own weights keep the part of the weapon's speed
do
    local mm = ns.BUILD.HUNTER_mm; local bow = ns.Board(mm, true).ranged[1].it; local base = ns.EP(mm, "ranged", bow)
    ns.SetWeight(mm, 2, mm.w[2]); near(ns.EP(mm, "ranged", bow), base, 0.001, "same weights, same EP")
    ns.SetWeight(mm, "ranged", mm.ranged * 2); ok(ns.EP(mm, "ranged", bow) > base * 1.5, "a higher DPS weight counts"); ns.ResetWeights(mm)
end
-- Alt on a tooltip
ALT = false; function IsAltKeyDown() return ALT end
GameTooltip:SetHyperlink("item:12640"); GameTooltip:Show(); ok(not FreeBiSRanks or not FreeBiSRanks:IsShown(), "nothing without Alt")
ALT = true; Fire("MODIFIER_STATE_CHANGED", "LALT", 1); Advance(3); ok(FreeBiSRanks and FreeBiSRanks:IsShown(), "the ranks with Alt")
GameTooltip:Hide(); Advance(0.3); ok(not FreeBiSRanks:IsShown(), "gone with the tooltip")
GameTooltip:SetHyperlink("item:12640"); GameTooltip:Show(); Advance(0.3); ok(FreeBiSRanks:IsShown(), "back"); ALT = false; Fire("MODIFIER_STATE_CHANGED", "LALT", 0); ok(not FreeBiSRanks:IsShown(), "gone with Alt")
ns.P().altRanks = false; ALT = true; Fire("MODIFIER_STATE_CHANGED", "LALT", 1); ok(not FreeBiSRanks:IsShown(), "switched off"); ns.P().altRanks = true; ALT = false; GameTooltip:Hide()
-- the window
ns.Open("dungeons"); ns.LookAt("MAGE"); Settle(); eq(ns.guest.class, "MAGE", "looking at the mage")
for _, class in ipairs(ns.CLASSES) do for _, b in ipairs(ns.BuildsOf(class)) do if class ~= "ROGUE" then ns.LookAt(class, b.key); eq(ns.guest, b, "guest") end end end
ns.LookAt("ROGUE"); eq(ns.guest, nil, "own class: back"); ns.LookAt("DRUID"); ns.Open("weights"); eq(ns.guest, nil, "a tab leads back"); Settle()
eq(ns.Active().key, before[1], "spec unchanged"); eq(table.concat(ns.Picks(swords, "head"), ","), before[2], "picks unchanged"); eq(ns.Total(swords), before[3], "gear unchanged")
NoErrors("other classes")
-- a set of gear made on WoWSims: texts copied from the live site on 26/12/2026
do
    local function ids(x) local o = {}; for i, v in ipairs(x.items) do o[i] = v.id or 0 end return table.concat(o, " ") end
    local WANT = {
        rogue_dps = { "ROGUE", "17715 13177 11685 276737 14637 16714 18377 18505 18682 14641 18302 13373 19024 17774 22384 279259 18738" },
        shaman_enhancement = { "SHAMAN", "280957 279498 280956 278539 280955 278948 278941 278308 280954 280953 278921 278311 22321 19289 278217 0 272432" },
        mage_dps = { "MAGE", "226935 22403 226936 272411 14152 226929 226930 18405 226933 226931 272406 12543 22268 13968 22383 19315 13938" },
        rogue_custom = { "ROGUE", "16707 15411 16708 13340 16721 10223 0 16713 16709 16711 18500 17713 13965 11815 22384 0 18738", "rogue/dps" }, rogue_gearonly = { "ROGUE", "16707 15411 16708 13340 16721 10223 0 16713 16709 16711 18500 17713 13965 11815 22384 0 18738", "rogue/dps" },
        paladin_retribution = { "PALADIN", "278488 279498 278915 278446 278452 278948 279503 278989 278932 278459 278921 280212 11815 22321 278678 0 23203" },
        hunter_dps = { "HUNTER", "252605 15411 272640 13340 252483 18375 15063 272397 15062 272496 272408 19325 22321 13965 12784 0 280020" },
    }
    for file, text in pairs(EXPORTS) do
        local name = file:match("^[%a_]+"); local want, x, why = WANT[name], ns.ReadExport(text)
        if want then
            ok(x, file .. ": " .. tostring(why)); eq(x.class, want[1], file .. " class"); if want[3] then eq(x.items[6].suffix, 12718, file .. " random stats") end; if file ~= "rogue_gearonly.json" then eq(x.path, want[3] or (name:gsub("_", "/")), file .. " spec") end; eq(ids(x), want[2], file .. " items")
        else ok(not x and why:find("No item"), file .. " is empty: " .. tostring(why)) end
    end
    eq(ns.ReadExport(EXPORTS["rogue_dps.link.txt"]).talents, TALENTS, "talents of the link"); eq(ns.ReadExport(EXPORTS["rogue_dps.json"]).talents, TALENTS, "talents of the JSON")
    WORN[16] = 279259; Fire("PLAYER_EQUIPMENT_CHANGED", 17); Advance(2); ns.Changed()
    eq(ids(ns.ReadExport(ns.SimLink(swords))), WANT.rogue_dps[2], "our own link too")
    -- each of them taken into use by a character of its class
    for file, text in pairs(EXPORTS) do
        local want = WANT[file:match("^[%a_]+")]
        if want then
            CLASS = want[1]; TALENTS = ""; ns.view = nil; Fire("PLAYER_EQUIPMENT_CHANGED", 16); Advance(2); ns.Changed()
            local b, what = ns.ImportGear(text); Settle()
            ok(b and b.class == want[1], file .. " import: " .. tostring(what)); eq(b.path, want[3] or (file:match("^[%a_]+"):gsub("_", "/")), file .. " build")
            local n, order = 0, {}; for _, S in ipairs(ns.SLOTS) do for _, it in ipairs(ns.GoalItems(b, S.key)) do n = n + 1; ok(not it.unknown, file .. " unknown " .. it.id); order[it.id] = S.key; if it.type <= 12 and it.type > 0 then eq(S.key, ns.SLOT_OF_TYPE[it.type], file .. " slot of " .. it.id) end end end
            local m = 0; for id in want[2]:gmatch("%d+") do if id ~= "0" then m = m + 1; ok(order[tonumber(id)], file .. " kept " .. id) end end eq(n, m, file .. " count")
            for _, page in ipairs({ "gear", "dungeons" }) do ns.Open(page); Settle() end NoErrors(file)
            ns.Char().goals = {}
        end
    end
    CLASS = "ROGUE"; TALENTS = swords.talents; ns.view = nil; Fire("PLAYER_EQUIPMENT_CHANGED", 16); Advance(2); ns.Changed(); Settle()
    -- what cannot be read says why
    local link, json = EXPORTS["mage_dps.link.txt"], EXPORTS["rogue_dps.json"]
    for _, t in ipairs({ { link:sub(1, 700), "not complete" }, { link:sub(1, -9), "not complete" }, { link:gsub("eJ", "eK", 1), "not complete" }, { json:sub(1, 1500), "not complete" }, { "{}", "no character" }, { "hello there, no", "not an export" },
        { PAWN_DAGGERS, "Pawn EP" }, { "https://www.wowsims.com/classic/mage/#eJabc", "another version" }, { "https://www.wowsims.com/forever/rogue/dps/", "not an export" }, { "", "not an export" } }) do
        local x, why = ns.ReadExport(t[1]); ok(not x and why:find(t[2], 1, true), t[2] .. ": " .. tostring(why))
    end
    for i = 1, 300 do pcall(ns.ReadExport, "https://wowsims.com/forever/x#eJ" .. link:sub(60 + i, 200 + i * 3)) end      -- damaged links end, whatever is in them
    ok(select(2, ns.ImportPawn(swords, link)):find("My list", 1, true), "a set on the weights page: said")

    ns.Open("gear"); ns.view = "ROGUE_swords"; ns.Changed(); Settle()
    ns.SetPick(swords, "head", 13404, 1); Settle()
    local picks, total, w = table.concat(ns.Picks(swords, "head"), ","), ns.Total(swords), ns.Weights(swords)
    eq(ns.ImportGear(link), nil, "a mage's set on a rogue"); ok(select(2, ns.ImportGear(link)):find("for a Mage", 1, true), "says for whom"); ok(not ns.Goal(swords), "and changes nothing")
    -- a list with worn items, dungeon drops, a raid drop, a green with random stats, one without source, one unknown, two rings of one dungeon
    local function set(list) local o = {}; for i = 1, 17 do local v = list[i] or 0; o[i] = v == 0 and "{}" or type(v) == "table" and ('{"id":%d,"randomSuffix":%d}'):format(v[1], v[2]) or '{"id":' .. v .. "}" end
        return '{"player":{"class":"ClassRogue","equipment":{"items":[' .. table.concat(o, ",") .. ']},"rogue":{}}}' end
    local green, suffix; for id in pairs(ns.ITEMS) do local it = ns.Item(id); if it.points and it.type == 6 and it.armor == 2 and it.quality == 2 and (not green or id < green) then green = id end end
    for id in pairs(ns.SUFFIX) do if not suffix or id < suffix then suffix = id end end
    local b, what = ns.ImportGear(set({ 16707, 13177, 999999, 0, 14637, { green, suffix }, 0, 0, 0, 0, 18500, 18302, 266153, 0, 278669, 0, 0 })); Settle()
    eq(b, swords, "for the spec in the window"); ok(what:find("9 items for", 1, true) and what:find("1 without a value", 1, true), what); eq(ns.Shown(), "list", "shown")
    eq(ns.Picks(swords, "head")[1], 16707, "the list is the target"); eq(#ns.Picks(swords, "back"), 0, "an empty slot stays empty"); eq(ns.Rank(swords, ns.Item(16707)), 1, "a target"); eq(ns.Rank(swords, ns.Item(13404)), 0, "no other item is")
    eq(ns.GoalItems(swords, "wrist")[1].suffix, suffix, "random stats kept"); ok(not ns.GoalHas(swords, ns.GoalItems(swords, "wrist")[1]), "not had"); ok(ns.GoalItems(swords, "shoulder")[1].unknown, "unknown item kept")
    local d = ns.Dungeons(swords); local found = {}
    for _, x in ipairs(d.list) do for _, e in ipairs(x.items) do found[e.it.id] = true; ok(e.goal, "only the list") end end
    for _, o in pairs(d.other) do for _, e in ipairs(o.items) do found[e.it.id] = true; ok(e.goal, "only the list, elsewhere") end end
    ok(found[278669], "a raid drop is listed in Pre-raid"); ok(d.other.u and #d.other.u.items >= 1 and found[999999], "source unknown is a place of its own"); ok(not found[13177], "what is worn is not to get"); ok(not found[13404], "a pick of the ranking is not")
    for _, page in ipairs({ "gear", "dungeons", "weights", "gear" }) do ns.Open(page); Settle() end
    for _, k in ipairs({ "u", "d" }) do ns.ShowDungeon(k); Settle() end
    eq(ns.BestRead(swords, ns.Item(16707)).it.id, 16707, "the piece asked for, not what it becomes"); eq(ns.MarkOf("item:16707"), "goal", "a target in the bags")
    ns.TooltipLines("item:16707"); ns.TooltipLines("item:18302"); ns.MarkOf("item:16707"); ns.EntranceDemo(); ns.LootDemo(); NoErrors("with a list")
    if FreeBiSEntrance then FreeBiSEntrance:Hide() end FreeBiSLootDemo:Hide()
    eq(ns.Total(swords), total, "worn gear unchanged"); eq(ns.Weights(swords), w, "weights unchanged")
    -- back and forth, a second import, undo, remove
    ns.Show("top"); Settle(); eq(table.concat(ns.Picks(swords, "head"), ","), picks, "the picks come back"); ns.Show("list"); eq(ns.Picks(swords, "head")[1], 16707, "and the list too")
    ns.ImportGear(EXPORTS["rogue_dps.link.txt"]); Settle(); eq(ns.Picks(swords, "head")[1], 17715, "another list"); eq(#ns.Dungeons(swords).list, 0, "all worn: nothing left")
    ns.UndoGoal(swords); eq(ns.Picks(swords, "head")[1], 16707, "undone"); ns.DropGoal(swords); Settle(); ok(not ns.HasGoal(swords) and ns.goalOpen, "removed"); ns.UndoGoal(swords); ok(ns.Goal(swords), "back again")
    ns.Show("bis"); eq(ns.Char().aim, "bis", "the site's raid set"); ok(ns.Goal(swords).preset == "bis" and ns.HasGoal(swords), "the list waits"); ns.Show("top"); ok(not ns.Goal(swords), "and so does the top 3")
    -- two rings: both are worn in the end, against two different worn ones
    ns.ImportGear(set({ [11] = 18500, [12] = 13098 })); local worn, sum = ns.Worn(swords, "finger"), 0
    for _, id in ipairs({ 18500, 13098 }) do sum = sum + ns.GoalGain(swords, "finger", ns.Item(id)) end
    near(sum, (ns.EP(swords, "finger", ns.Item(18500)) + ns.EP(swords, "finger", ns.Item(13098)) - worn[1].ep - worn[2].ep) / ns.Total(swords) * 100, 0.001, "two rings add up")
    -- pasted in the window, letter by letter, as the game gives it
    ns.DropGoal(swords); Settle(); local box; for _, f in ipairs(FindAll(ns.window, function(f) return f._kind == "EditBox" end)) do if f:GetScript("OnChar") then box = f end end
    ok(box, "a place to paste"); local text = EXPORTS["rogue_dps.link.txt"]; for i = 1, #text do box:GetScript("OnChar")(box, text:sub(i, i)) end
    Advance(0.5); Settle(); ok(ns.Goal(swords), "the paste is read"); eq(ns.Picks(swords, "mh")[1], 22384, "and used")
    ns.ResetPicks(swords, "head"); ns.Char().goals = {}; ns.goalOpen, ns.view = nil, nil; ns.Changed(); Settle(); NoErrors("a list from WoWSims")
end
-- the sets of WoWSims, for every build
do
    local none, both, keys = 0, 0, { "head", "neck", "shoulder", "back", "chest", "wrist", "hands", "waist", "legs", "feet", "finger", "trinket", "mh", "oh", "ranged" }
    local function names(b, which) local o = {}; for _, k in ipairs(keys) do for _, it in ipairs(ns.GoalItems(b, k, ns.Preset(b, which))) do o[#o + 1] = NAMES[it.id][1] end end return table.concat(o, "|") end
    eq(names(ns.BUILD.ROGUE_swords, "bis"), "Thaloruun, Crown of the Wild King|Locket of Forbidden Love|Grimstitch Spaulders|Eskhandar's Pelt|Grimstitch Chestpiece|Nightwarden Bindings|Grimstitch Gloves|Moonsplitter Cord|Grimstitch Pants|Grimstitch Boots|The Uncertain Circle|Band of Fallen Ambition|Heart of Wyrmthalak|Darkmoon Card: Maelstrom|Deathbringer|Rumination|Wraithfang Knives", "the site's Sinister Strike BiS")
    for _, class in ipairs(ns.CLASSES) do
        for _, b in ipairs(ns.BuildsOf(class)) do
            CLASS = class; TALENTS = b.talents; ns.view = b.key; Fire("PLAYER_EQUIPMENT_CHANGED", 16); Advance(2); ns.Changed(); Settle()
            local pre, bis = ns.Preset(b, "pre"), ns.Preset(b, "bis")
            if not pre then none = none + 1 elseif bis then both = both + 1 end
            for _, which in ipairs({ "pre", "bis" }) do
                local g = ns.Preset(b, which)
                ns.Show(which); Settle()
                if g then
                    ok(ns.Goal(b) == g, b.key .. " aims for " .. which)
                    for _, S in ipairs(ns.SLOTS) do
                        ok(#ns.GoalItems(b, S.key) <= #S.inv, b.key .. " too many in " .. S.key)
                        for _, it in ipairs(ns.GoalItems(b, S.key)) do
                            ok(not it.unknown, b.key .. " unknown " .. it.id)
                            if not it.side then local fits = false; for _, s in ipairs(ns.SlotsOf(b, it)) do fits = fits or s == S.key end ok(fits, b.key .. " cannot wear " .. NAMES[it.id][1] .. " in " .. S.key) end
                            if which == "pre" then ok(not it.raid, b.key .. " raid item before raids: " .. it.id) end
                            if it.link then eq((ns.ItemOf(it.link) or {}).id, it.id, "the link of " .. it.id) end
                        end
                    end
                else ok(not ns.Goal(b), b.key .. " has no " .. which) end
                ns.Open("dungeons"); Settle(); ns.Open("gear"); Settle(); ns.LootDemo(); ns.EntranceDemo(); ns.TooltipLines("item:18204")
                NoErrors(b.key .. " " .. which)
            end
        end
    end
    eq(none, 5, "specs without a set"); eq(both, 29, "specs with both sets")
    -- the top 3 comes back as it was, and another class can be looked at in each view
    CLASS = "ROGUE"; TALENTS = ns.BUILD.ROGUE_swords.talents; ns.view = nil; Fire("PLAYER_EQUIPMENT_CHANGED", 16); Advance(2); ns.Show("top"); Settle()
    ns.LookAt("MAGE")
    for _, what in ipairs({ "pre", "bis", "top" }) do ns.Show(what); eq(ns.Shown(), what, "guest view"); Settle() end
    eq(ns.Char().aim, "top", "looking changes nothing"); ns.LookAt(nil); NoErrors("looking at sets")
    -- what the simulator measured
    local b, it = ns.BUILD.ROGUE_swords, ns.Item(17068)
    ok(ns.Measured(b, "mh", it), "Deathbringer is measured"); ok(not ns.Unscored(b, it), "and counted"); eq(#ns.LeftOut(b, it), 0, "nothing left out")
    local plain = 0; for k, v in pairs(it.stats) do plain = plain + v * (b.w[k] or 0) end
    near(ns.EP(b, "mh", it), plain + it.dps * b.mh + ns.FX.ROGUE_swords[17068], 0.01, "its EP")
    ok(not ns.Measured(ns.BUILD.SHAMAN_resto, nil, it), "healers have none")
    -- from 0.4.0: a list in use stays in use
    local c = ns.Char(); c.aim = nil; c.goals = { ROGUE_swords = { on = true, n = 1, slots = { head = { "item:16707" } } } }; ns.Changed(); Settle()
    eq(ns.Char().aim, "list", "an old list stays in use"); eq(ns.Picks(b, "head")[1], 16707, "with its items"); ns.Char().goals = {}; ns.Show("top"); Settle(); NoErrors("the end")
end
io.write(("%d checks, %d failed\n"):format(n, bad))
