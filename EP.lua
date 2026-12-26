-- FreeBiS - EP: reads an item, adds its stats at the weight of the build, compares with what is worn, ranks each slot.
-- Gains are a share of the EP of the worn gear, never damage: the addon does not know the damage a rotation deals.

local ADDON, ns = ...

-- slot keys in the order of the window; inv: the game's equipment slots
ns.SLOTS = {
    { key = "head", name = "Head", inv = { 1 } }, { key = "neck", name = "Neck", inv = { 2 } }, { key = "shoulder", name = "Shoulder", inv = { 3 } },
    { key = "back", name = "Back", inv = { 15 } }, { key = "chest", name = "Chest", inv = { 5 } }, { key = "wrist", name = "Wrist", inv = { 9 } },
    { key = "hands", name = "Hands", inv = { 10 } }, { key = "waist", name = "Waist", inv = { 6 } }, { key = "legs", name = "Legs", inv = { 7 } },
    { key = "feet", name = "Feet", inv = { 8 } }, { key = "finger", name = "Finger", inv = { 11, 12 } }, { key = "trinket", name = "Trinket", inv = { 13, 14 } },
    { key = "mh", name = "Main hand", inv = { 16 } }, { key = "oh", name = "Off hand", inv = { 17 } }, { key = "ranged", name = "Ranged", inv = { 18 } },
}
ns.SLOT, ns.SLOT_OF_INV = {}, {}
for _, s in ipairs(ns.SLOTS) do ns.SLOT[s.key] = s; for _, i in ipairs(s.inv) do ns.SLOT_OF_INV[i] = s.key end end
local BY_TYPE = { "head", "neck", "shoulder", "back", "chest", "wrist", "hands", "waist", "legs", "feet", "finger", "trinket" }
ns.SLOT_OF_TYPE = BY_TYPE

-- the simulator's stat numbers that a weight can carry, in the order they are listed
ns.STATS = {
    { 1, "Agility" }, { 0, "Strength" }, { 3, "Intellect" }, { 13, "Spirit" }, { 14, "Attack Power" }, { 15, "Ranged Attack Power" }, { 16, "Feral Attack Power" },
    { 5, "Spell Damage" }, { 4, "Healing" }, { 6, "Arcane Damage" }, { 7, "Fire Damage" }, { 8, "Frost Damage" }, { 9, "Holy Damage" }, { 10, "Nature Damage" }, { 11, "Shadow Damage" },
    { 31, "Mana per 5 sec" }, { 17, "Hit" }, { 18, "Crit" }, { 19, "Haste" }, { 21, "Expertise" }, { 20, "Armor Penetration" }, { 37, "Physical damage" }, { 12, "Spell Piercing" },
    { 22, "Defense" }, { 25, "Dodge" }, { 26, "Parry" }, { 23, "Block" }, { 24, "Block Value" }, { 27, "Armor" }, { 28, "Bonus Armor" }, { 38, "Base Armor" }, { 2, "Stamina" }, { 29, "Health" }, { 30, "Mana" }, { 39, "Health per 5 sec" },
}
ns.HANDS = { { "mh", "Main hand DPS" }, { "oh", "Off hand DPS" }, { "ranged", "Ranged DPS" } }

-- ------------------------------------------------------------ classes and builds
local ARMOR = { WARRIOR = 4, PALADIN = 4, HUNTER = 3, SHAMAN = 3, ROGUE = 2, DRUID = 2, PRIEST = 1, MAGE = 1, WARLOCK = 1 }
local CLASS_ID = { WARRIOR = 1, PALADIN = 2, HUNTER = 3, ROGUE = 4, PRIEST = 5, SHAMAN = 7, MAGE = 8, WARLOCK = 9, DRUID = 11 }
ns.CLASS_ID = CLASS_ID
local RANGED = { WARRIOR = { 1, 2, 3, 4 }, ROGUE = { 1, 2, 3, 4 }, HUNTER = { 1, 2, 3 }, PRIEST = { 5 }, MAGE = { 5 }, WARLOCK = { 5 }, DRUID = { 6 }, PALADIN = { 7 }, SHAMAN = { 8 } }
local WEAPON = { "axe", "dagger", "fist", "mace", "offhand", "polearm", "shield", "staff", "sword" }
local OFF, SHIELD = 5, 7
local builds = {}                                        -- class -> list
ns.BUILD = {}

function ns.AddBuild(b)
    local list = builds[b.class] or {}
    builds[b.class] = list
    if ns.BUILD[b.key] then for i, o in ipairs(list) do if o.key == b.key then table.remove(list, i) break end end end
    ns.BUILD[b.key] = b
    list[#list + 1] = b
    table.sort(list, function(x, y) return (x.order or 9) < (y.order or 9) end)
end
function ns.Class() local _, c = ns.Call(UnitClass, "player"); return c end
function ns.BuildsOf(class) return builds[class or ""] or {} end
function ns.Builds() return ns.BuildsOf(ns.Class()) end

-- ------------------------------------------------------------ items
local FLAG = { p = "proc", u = "use", e = "effect", s = "situational", k = "weapon skill", t = "set" }
local parsed = {}
-- the item of the simulator's list with this number, or nil
function ns.Item(id)
    local it = parsed[id]
    if it ~= nil then return it or nil end
    local row = ns.ITEMS[id]
    if not row then parsed[id] = false; return nil end
    local f, n = {}, 0
    for v in (row .. ";"):gmatch("([^;]*);") do n = n + 1; f[n] = v end
    it = { id = id, type = tonumber(f[1]), armor = tonumber(f[2]) or 0, weapon = tonumber(f[3]) or 0, hand = tonumber(f[4]) or 0, rtype = tonumber(f[5]) or 0,
           side = tonumber(f[7]), quality = tonumber(f[8]) or 0, ilvl = tonumber(f[9]) or 0, level = tonumber(f[10]) or 0, flags = f[11], points = tonumber(f[12]),
           dps = tonumber(f[13]), speed = tonumber(f[14]), stats = {}, src = f[16] }
    if f[6] ~= "" then it.classes = {}; for c in f[6]:gmatch("%d+") do it.classes[tonumber(c)] = true end end
    for k, v in f[15]:gmatch("(%d+):(%-?[%d%.]+)") do it.stats[tonumber(k)] = tonumber(v) end
    local miss = {}
    for c in it.flags:gmatch("%a") do if FLAG[c] then miss[#miss + 1] = FLAG[c] end end
    it.miss = miss
    it.fx = it.flags:find("[pue]") ~= nil                -- an effect that EP cannot score
    it.raid, it.later, it.prof = it.flags:find("r") ~= nil, it.flags:find("l") ~= nil, it.flags:find("f") ~= nil
    parsed[id] = it
    return it
end
function ns.ItemID(link)
    if type(link) == "number" then return link end
    return type(link) == "string" and tonumber(link:match("item:(%d+)")) or nil
end
-- the item of a link, with the stats of its random suffix ("of the Tiger")
function ns.ItemOf(link)
    local it = ns.Item(ns.ItemID(link) or 0)
    if not it or not it.points or type(link) ~= "string" then return it end
    local suffix = tonumber((link:match("item:%d+:%-?%d*:%-?%d*:%-?%d*:%-?%d*:%-?%d*:(%-?%d+)")))
    local add = suffix and ns.SUFFIX[math.abs(suffix)]
    if not add then return it end
    local own = setmetatable({ stats = {}, suffix = math.abs(suffix) }, { __index = it })
    for k, v in pairs(it.stats) do own.stats[k] = v end
    for k, v in pairs(add) do own.stats[k] = (own.stats[k] or 0) + math.floor(v * it.points / 10000) end
    return own
end

-- where an item comes from, for this character's side: { kind, dungeon =, boss =, text =, n =, kills = }
function ns.Sources(it)
    local side = ns.Call(UnitFactionGroup, "player") == "Alliance" and "a" or "h"
    if it.from and it.fromSide == side then return it.from end
    local out = {}
    for s in it.src:gmatch("[^|]+") do
        local kind, who, rest = s:match("^(%a)(%a?)~(.*)$")
        if kind and (who == "" or who == side) then
            if kind == "d" then
                local d, b, n, kills = rest:match("^(%w+)~(%d+)~?(%d*)~?(%d*)")
                out[#out + 1] = { kind = "d", dungeon = d, boss = ns.TEXTS[tonumber(b)], n = tonumber(n), kills = tonumber(kills) }
            else out[#out + 1] = { kind = kind, text = ns.TEXTS[tonumber(rest)] } end
        end
    end
    local base = getmetatable(it) and getmetatable(it).__index or it
    base.from, base.fromSide = out, side
    return out
end
ns.KINDS = { { "d", "Dungeon" }, { "q", "Quest" }, { "c", "Crafted" }, { "v", "Vendor" }, { "p", "PvP" }, { "w", "World drop" } }
ns.KIND = {}
for _, k in ipairs(ns.KINDS) do ns.KIND[k[1]] = k[2] end
ns.KIND.u = "Source unknown"                             -- only in a list of the player's own
function ns.SourceText(s, it)
    if not s and it and it.side and it.side ~= (ns.Call(UnitFactionGroup, "player") == "Alliance" and 1 or 2) then return it.side == 1 and "Alliance only" or "Horde only" end
    if not s then return "Source unknown" end
    return s.kind == "d" and ns.DUNGEONS[s.dungeon].name .. ", " .. s.boss or s.text
end
-- the source to show first: one of the kinds left on, a dungeon if there is one
function ns.MainSource(it)
    local on, first, any = ns.P().src, nil, ns.Sources(it)
    for _, s in ipairs(any) do
        if on[s.kind] then if s.kind == "d" then return s end first = first or s end
    end
    return first or any[1]
end

-- ------------------------------------------------------------ who can wear what
local function ClassWears(it, class)
    if it.classes and not it.classes[CLASS_ID[class]] then return false end
    if it.side and it.side ~= (ns.Call(UnitFactionGroup, "player") == "Alliance" and 1 or 2) then return false end
    return true
end
local NONE = {}
-- the slots of the window an item can go to for a build
function ns.SlotsOf(b, it)
    it = getmetatable(it) and getmetatable(it).__index or it
    it.slots = it.slots or {}
    local out = it.slots[b.key]
    if out then return out end
    out = NONE
    if ClassWears(it, b.class) then
        local t = it.type
        if t == 2 or t == 4 or t == 11 or t == 12 then out = { BY_TYPE[t] }
        elseif t <= 10 then if it.armor >= 1 and it.armor <= ARMOR[b.class] then out = { BY_TYPE[t] } end
        elseif t == 14 then for _, r in ipairs(RANGED[b.class]) do if r == it.rtype then out = { "ranged" } end end
        elseif t == 13 then
            local w, name, list = b.weapons, WEAPON[it.weapon], {}
            if name then
                if it.hand == 4 then if w.twohand and w.twohand[name] then list[1] = "mh" end
                elseif it.weapon == OFF or it.weapon == SHIELD then
                    if w.oh and w.oh[name] or it.weapon == SHIELD and w.shield then list[1] = "oh" end
                else
                    if it.hand ~= 3 and w.mh and w.mh[name] then list[#list + 1] = "mh" end
                    if it.hand ~= 1 and w.oh and w.oh[name] then list[#list + 1] = "oh" end
                end
            end
            out = list
        end
    end
    it.slots[b.key] = out
    return out
end
function ns.Wearable(it)
    for _, b in ipairs(ns.Builds()) do if #ns.SlotsOf(b, it) > 0 then return true end end
    return false
end

-- ------------------------------------------------------------ weights and EP
local plain = false                                      -- true while the base weights are asked for
function ns.Weights(b) return not plain and ns.Char().weights[b.key] or b end
-- what the simulator measured for the effects of an item in a build, in EP; nil when it measured nothing that stands out
function ns.Measured(b, slot, it)
    local f = ns.FX[b.key]
    if not f then return nil end
    if slot == "oh" and f.oh and it.type == 13 then return f.oh[it.id] end
    return f[it.id]
end
-- an effect that neither the weights nor the simulator scored
function ns.Unscored(b, it) return it.fx and not (b and (ns.Measured(b, nil, it) or ns.Measured(b, "oh", it))) end
-- an item's EP in a slot: every stat at its weight, a weapon's DPS at the weight of its hand, and its effects as measured
function ns.EP(b, slot, it)
    if not it then return 0 end
    local w = ns.Weights(b)
    local v, sw = ns.Measured(b, slot, it) or 0, w.w
    for k, x in pairs(it.stats) do
        if k == 114 or k == 115 then                     -- crit in percent on the item: spells for a build that gains nothing from attack power
            if (k == 115) == (b.w[14] == nil and b.w[15] == nil) then v = v + x * (sw[18] or 0) end
        elseif k == 124 then if b.class == "HUNTER" then v = v + x * (sw[17] or 0) end     -- hit with ranged weapons only
        else v = v + x * (sw[k] or 0) end
    end
    local p = it.dps and it.speed and b.pace and b.pace[slot]
    if p and (b[slot] or 0) ~= 0 then                    -- the speed counts too; the player's own weights move it as they move the weapon's DPS
        return v + (it.dps * p[1] + it.dps * it.speed * p[2] + it.speed * p[3] + p[4] / it.speed + p[5]) * (w[slot] or 0) / b[slot]
    end
    if it.dps and (slot == "mh" or slot == "oh" or slot == "ranged") then v = v + it.dps * (w[slot] or 0) end
    return v
end

-- everything worked out from the gear, the weights and the filters is kept until one of them changes
local memo = {}
function ns.Forget() memo = {} end
local function Memo(kind, key, make)
    local m = memo[kind]
    if not m then m = {}; memo[kind] = m end
    local v = m[key]
    if v == nil then v = make(); if v == nil then v = false end m[key] = v end
    return v or nil
end

-- ------------------------------------------------------------ the spec being played
-- the talent ranks, as { definition number = rank }
local function Ranks()
    if not (C_Traits and C_Traits.GetConfigInfo) then return nil end
    local config = C_ClassTalents and ns.Call(C_ClassTalents.GetActiveConfigID)
    if not config and C_SpecializationInfo then
        config = ns.Call(C_SpecializationInfo.GetCombatConfigIDForSpecGroup, ns.Call(C_SpecializationInfo.GetActiveSpecGroup) or 1)
    end
    local info = config and ns.Call(C_Traits.GetConfigInfo, config)
    if type(info) ~= "table" or not info.treeIDs then return nil end
    local out = {}
    for _, tree in ipairs(info.treeIDs) do
        for _, id in ipairs(ns.Call(C_Traits.GetTreeNodes, tree) or {}) do
            local node = ns.Call(C_Traits.GetNodeInfo, config, id)
            local rank = ns.Field(node, "currentRank") or ns.Field(node, "ranksPurchased") or 0
            if rank > 0 and node.activeEntry then
                local e = ns.Call(C_Traits.GetEntryInfo, config, node.activeEntry.entryID)
                if ns.Field(e, "definitionID") then out[e.definitionID] = rank end
            end
        end
    end
    return out
end
-- talents: the simulator's string, and the points in each tree
function ns.Talents()
    local trees, ranks = ns.TALENTS[ns.Class() or ""], Ranks()
    if not trees or not ranks then return nil end
    local parts, points = {}, {}
    for t, ids in ipairs(trees) do
        local s, n = {}, 0
        for i, id in ipairs(ids) do s[i] = tostring(ranks[id] or 0); n = n + (ranks[id] or 0) end
        parts[t], points[t] = table.concat(s):gsub("0+$", ""), n
    end
    return (table.concat(parts, "-"):gsub("%-+$", "")), points
end
local function Allowed(b, slot)
    local link = ns.Call(GetInventoryItemLink, "player", slot == "mh" and 16 or 17)
    local it = link and ns.ItemOf(link)
    if not it then return true end
    for _, s in ipairs(ns.SlotsOf(b, it)) do if s == slot then return true end end
    return false
end
-- how close two talent strings are, from 0 to 1
local function Alike(a, b)
    if not a or not b then return 0 end
    local function read(s) local t, n = {}, 0; for tree in (s .. "-"):gmatch("([^-]*)-") do n = n + 1; for i = 1, #tree do t[n * 100 + i] = tonumber(tree:sub(i, i)) or 0 end end return t end
    local x, y, same, all = read(a), read(b), 0, 0
    for k, v in pairs(y) do same = same + math.min(v, x[k] or 0); all = all + v end
    return all > 0 and same / all or 0
end
ns.Alike = Alike
local function Count(t) if type(t) ~= "table" then return 9 end local n = 0; for _ in pairs(t) do n = n + 1 end return n end
-- the build that fits the talents and the weapons in hand; among several, the pickiest about weapons
function ns.Active()
    return Memo("active", 1, function()
        local list = ns.Builds()
        local chosen = ns.BUILD[ns.P().spec]
        if chosen and chosen.class == ns.Class() then return chosen end
        local own, points = ns.Talents()
        local top
        if points and points[1] + points[2] + points[3] > 0 then top = 1; for t = 2, 3 do if points[t] > points[top] then top = t end end end
        local best, score
        for _, b in ipairs(list) do
            local s = (top and b.tree == top and 100 or 0) + (Allowed(b, "mh") and 20 or 0) + (Allowed(b, "oh") and 10 or 0) + Alike(own, b.talents) * 8 - Count(b.weapons.mh) * 0.1 - (b.order or 9) * 0.01
            if not score or s > score then best, score = b, s end
        end
        return best
    end)
end
-- the build shown in the window: the one clicked, or the one being played
function ns.View() local b = ns.view and ns.BUILD[ns.view]; return b and b.class == ns.Class() and b or ns.Active() end

-- ------------------------------------------------------------ what is worn
local reading = {}
-- the worn gear, kept under the spec being played, so each spec is compared with the last gear worn in it
function ns.ReadGear()
    local b = ns.Active()
    if not b then return end
    local gear, any = {}, false
    for i = 1, 18 do if i ~= 4 then gear[i] = ns.Call(GetInventoryItemLink, "player", i); any = any or gear[i] ~= nil end end
    if any or ns.gearRead then ns.Char().gear[b.key] = gear; reading = gear end
    ns.gearRead = true
end
function ns.Gear(b)
    local a = ns.Active()
    if a and a.key == b.key then return reading end
    return ns.Char().gear[b.key] or reading
end
function ns.EverWorn(b) return b == ns.Active() or ns.Char().gear[b.key] ~= nil end
-- the worn links of a slot, the weakest first
function ns.Worn(b, slot)
    return Memo("worn", b.key .. slot, function()
        local out = {}
        for _, i in ipairs(ns.SLOT[slot].inv) do local l = ns.Gear(b)[i]; if l then out[#out + 1] = { link = l, id = ns.ItemID(l), ep = ns.EP(b, slot, ns.ItemOf(l)) } end end
        table.sort(out, function(x, y) return x.ep < y.ep end)
        return out
    end)
end
function ns.Total(b)
    return Memo("total", b.key, function()
        local v = 0
        for _, s in ipairs(ns.SLOTS) do for _, w in ipairs(ns.Worn(b, s.key)) do v = v + w.ep end end
        if v < 1 then for _, s in ipairs(ns.SLOTS) do local it = ns.Item(ns.Picks(b, s.key)[1] or 0); v = v + ns.EP(b, s.key, it) * #s.inv end end
        return math.max(v, 1)
    end)
end
-- the EP to beat: the worn item, or the weaker of the two rings or trinkets (nothing worn in one of them: 0)
function ns.Base(b, slot, it)
    local worn = ns.Worn(b, slot)
    if #worn < #ns.SLOT[slot].inv then
        if #worn == 0 and (slot == "oh") then            -- a two-handed weapon also fills the off hand
            local main = ns.Worn(b, "mh")[1]
            local m = main and ns.ItemOf(main.link)
            if m and m.hand == 4 then return main.ep * (1 - ns.Share(b)) end
        end
        return 0
    end
    local v = worn[1].ep
    if slot == "mh" and it and it.hand ~= 4 then         -- one hand of the two that the worn weapon takes
        local m = ns.ItemOf(worn[1].link)
        if m and m.hand == 4 then return v * ns.Share(b) end
    end
    if slot == "mh" and it and it.hand == 4 then local off = ns.Worn(b, "oh")[1]; if off then v = v + off.ep end end
    return v
end
-- the gain of an item in a slot, in percent of the worn gear's EP
function ns.Gain(b, slot, it) return (ns.EP(b, slot, it) - ns.Base(b, slot, it)) / ns.Total(b) * 100 end

-- numbers of the items worn in any slot, in the bags, or marked as owned
local function Carried()
    return Memo("bags", 1, function()
        local out = {}
        for bag = 0, NUM_BAG_SLOTS or 4 do
            for slot = 1, ns.Call(C_Container and C_Container.GetContainerNumSlots, bag) or 0 do
                local id = ns.Call(C_Container.GetContainerItemID, bag, slot)
                if id then out[id] = true end
            end
        end
        return out
    end)
end
function ns.IsWorn(b, id) for _, l in pairs(ns.Gear(b)) do if ns.ItemID(l) == id then return true end end return false end
function ns.Has(b, id) return ns.IsWorn(b, id) or ns.Char().owned[id] == true or Carried()[id] == true end

-- ------------------------------------------------------------ the ranking of a slot
-- every item worth listing for a build: level 40 and more, rare or better, in this phase, with a known source and without
-- a random suffix. What the site puts in a set for the build is listed too, whatever its level, quality or source
local LEVEL = 40
local function Sorted(b)
    local bySlot = {}
    for _, s in ipairs(ns.SLOTS) do bySlot[s.key] = {} end
    ns.listed = ns.listed or {}
    local ids = ns.listed[b.class]
    if not ids then                                  -- once a session: the rows that can matter, without reading each one in full
        ids = {}
        for id, row in pairs(ns.ITEMS) do
            local q, lvl = row:match("^[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;[^;]*;(%d*);[^;]*;(%d*);")
            if (tonumber(q) or 0) >= 3 and (lvl == "" and 55 or tonumber(lvl)) >= LEVEL then
                local it = ns.Item(id)
                if not it.points and not it.later and not it.prof and ClassWears(it, b.class) then ids[#ids + 1] = id end
            end
        end
        ns.listed[b.class] = ids
    end
    for _, id in ipairs(ids) do
        local it = ns.Item(id)
        if #ns.Sources(it) > 0 and not ns.InSets(b, id) then for _, s in ipairs(ns.SlotsOf(b, it)) do bySlot[s][#bySlot[s] + 1] = { it = it, id = id, ep = ns.EP(b, s, it) } end end
    end
    for id, which in pairs(ns.SetItems(b)) do
        local it = ns.Item(id)
        if it and not it.points and not it.prof then
            for _, s in ipairs(ns.SlotsOf(b, it)) do bySlot[s][#bySlot[s] + 1] = { it = it, id = id, ep = ns.EP(b, s, it), sourceless = #ns.Sources(it) == 0, pre = which.pre } end
        end
    end
    local one, off = 0, bySlot.oh[1] and 0
    for _, e in ipairs(bySlot.mh) do if e.it.hand ~= 4 then one = math.max(one, e.ep) end end
    for _, e in ipairs(bySlot.oh) do off = math.max(off, e.ep) end
    bySlot.share = off and one + off > 0 and one > 0 and one / (one + off) or 1
    for _, e in ipairs(bySlot.mh) do if e.it.hand == 4 then e.ep = e.ep * bySlot.share end end
    for _, s in ipairs(ns.SLOTS) do table.sort(bySlot[s.key], function(x, y) if x.ep ~= y.ep then return x.ep > y.ep end return x.id < y.id end) end
    return bySlot
end
local function Candidates(b) return Memo("cand", b.key, function() return Sorted(b) end) end
-- the part of a two-handed weapon that stands for the main hand: the best one-hander against the best pair. It lets a
-- staff be ranked among one-handers, and a one-hander or an off hand be compared with a worn staff
function ns.Share(b) return Candidates(b).share end
function ns.Score(b, slot, it) return ns.EP(b, slot, it) * (slot == "mh" and it.hand == 4 and ns.Share(b) or 1) end
-- the items of a slot that pass the filters, best EP first
function ns.Pool(b, slot)
    return Memo("pool", b.key .. slot, function()
        local on, raid, out = ns.P().src, ns.P().phase == "raid", {}
        for _, e in ipairs(Candidates(b)[slot]) do
            if e.sourceless then if raid or e.pre then out[#out + 1] = e end
            elseif raid or not e.it.raid then
                for _, s in ipairs(ns.Sources(e.it)) do
                    if on[s.kind] and (raid or s.kind ~= "d" or not ns.DUNGEONS[s.dungeon].raid) then out[#out + 1] = e; break end
                end
            end
        end
        return out
    end)
end
-- ------------------------------------------------------------ any class, by the base weights
-- The full ranking of a build: nothing of the player in it, no weights of their own, no filter, no gear. Kept for the
-- session. slot key -> { { it, id, ep, rank, gap }, ... }, gap: what it loses to the first one, in percent of the best set
local boards = {}
function ns.Board(b, raid)
    local key = b.key .. (raid and "raid" or "pre")
    if boards[key] then return boards[key] end
    plain = true
    local ok, by = pcall(Sorted, b)
    plain = false
    if not ok then error(by, 0) end
    local out, total = {}, 0
    for _, s in ipairs(ns.SLOTS) do
        local list = {}
        for _, e in ipairs(by[s.key]) do
            local open = raid or e.sourceless and e.pre
            if not raid and not e.it.raid then for _, x in ipairs(ns.Sources(e.it)) do if x.kind ~= "d" or not ns.DUNGEONS[x.dungeon].raid then open = true end end end
            if open then list[#list + 1] = e end
        end
        for i, e in ipairs(list) do e.rank = i > 1 and e.ep == list[i - 1].ep and list[i - 1].rank or i end
        for i = 1, #s.inv do total = total + (list[i] and list[i].ep or 0) end
        out[s.key] = list
    end
    for _, list in pairs(out) do for _, e in ipairs(list) do e.gap = (e.ep - list[1].ep) / math.max(total, 1) * 100 end end
    boards[key] = out
    return out
end
local CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }
ns.CLASSES = CLASSES
-- makes one missing ranking at a time, so the first look does not freeze the game; true when an item has all it needs
function ns.Warm(it)
    local raid = it.raid or ns.P().phase == "raid"
    for _, class in ipairs(CLASSES) do
        for _, b in ipairs(ns.BuildsOf(class)) do
            if not boards[b.key .. (raid and "raid" or "pre")] and #ns.SlotsOf(b, it) > 0 then ns.Board(b, raid); return false end
        end
    end
    return true
end
-- where an item stands for every build of every class, best rank first: { { b, slot, rank, gap }, ... }; or nil and why it has no rank
function ns.Standing(it)
    if it.points then return nil, "Random stats, not ranked" end
    if it.prof then return nil, "Needs a profession, not ranked" end
    local set = false
    for _, b in pairs(ns.BUILD) do if ns.InSets(b, it.id) then set = true break end end
    if it.later and not set then return nil, "Of a later phase, not ranked" end
    if not set and (it.quality < 3 or (it.level > 0 and it.level or 55) < LEVEL) then return nil, "Too low to be ranked" end
    local raid, out = it.raid or ns.P().phase == "raid", {}
    for _, class in ipairs(CLASSES) do
        for _, b in ipairs(ns.BuildsOf(class)) do
            local best
            for _, s in ipairs(ns.SlotsOf(b, it)) do
                for _, e in ipairs(ns.Board(b, raid)[s]) do if e.id == it.id then if not best or e.rank < best.rank then best = { b = b, slot = s, rank = e.rank, gap = e.gap } end break end end
            end
            if best then out[#out + 1] = best; best.i = #out end
        end
    end
    if #out == 0 then return nil, "No source known, not ranked" end
    table.sort(out, function(x, y) if x.rank ~= y.rank then return x.rank < y.rank end return x.i < y.i end)
    return out, nil, raid
end

local function PickKey(b) return b.key .. ":" .. ns.P().phase end
function ns.OwnPicks(b, slot) local p = ns.Char().picks[PickKey(b)]; return p and p[slot] end
-- the top 3 of a slot: the player's own, or the best three by EP. With a set from WoWSims in use: its items
function ns.Picks(b, slot)
    return Memo("picks", b.key .. slot, function()
        if ns.Goal(b) then local out = {}; for i, it in ipairs(ns.GoalItems(b, slot)) do out[i] = it.id end return out end
        local own = ns.OwnPicks(b, slot)
        if own then return own end
        local out = {}
        for i, e in ipairs(ns.Pool(b, slot)) do if i > 3 then break end out[i] = e.id end
        return out
    end)
end
function ns.SetPick(b, slot, id, rank)
    local list = {}
    for _, i in ipairs(ns.Picks(b, slot)) do if i ~= id then list[#list + 1] = i end end
    table.insert(list, math.min(rank, #list + 1), id)
    while #list > 3 do table.remove(list) end
    local c, k = ns.Char(), PickKey(b)
    c.picks[k] = c.picks[k] or {}
    c.picks[k][slot] = list
    ns.Changed()
end
function ns.ResetPicks(b, slot) local p = ns.Char().picks[PickKey(b)]; if p then p[slot] = nil end ns.Changed() end

-- the slot where a build gains most from an item, then the slots after it
function ns.BestSlot(b, it)
    local best, gain
    for _, s in ipairs(ns.SlotsOf(b, it)) do local g = ns.Gain(b, s, it); if not gain or g > gain then best, gain = s, g end end
    return best, gain
end
function ns.Rank(b, it)
    local id = it.id
    if ns.Goal(b) then for _, s in ipairs(ns.SLOTS) do if ns.InGoal(b, s.key, it) then return 1 end end return 0 end
    if it.suffix then return 0 end
    local best = 0
    for _, s in ipairs(ns.SlotsOf(b, it)) do for i, p in ipairs(ns.Picks(b, s)) do if p == id and (best == 0 or i < best) then best = i end end end
    return best
end
-- the best reading of an item: itself, or the piece it is handed in for ({ it, slot, gain, rank, via })
function ns.Read(b, it)
    local slot, gain = ns.BestSlot(b, it)
    if not slot then return nil end
    local r = { it = it, slot = slot, gain = gain, rank = ns.Rank(b, it) }
    -- the piece it can be handed in for: the best one for this build, when the class has several
    local up = ns.HANDIN[it.id]
    for i = 2, up and #up or 0 do
        local next = ns.Item(up[i])
        local s, g
        if next then s, g = ns.BestSlot(b, next) end
        if s and (not r.next or g > r.next.gain) then r.next = { it = next, slot = s, gain = g, rank = ns.Rank(b, next), set = up[1] } end
    end
    return r
end
-- the reading to show in one glance: the item itself when the player's list asks for it, else the better of the two
function ns.BestRead(b, it)
    local r = ns.Read(b, it)
    if r and r.next and r.next.gain > r.gain and not (ns.Goal(b) and r.rank > 0) then return r.next end
    return r
end
local EPS = 0.05
ns.EPS = EPS
-- an item to get: a gain, or an effect the player ranked by hand
function ns.IsUpgrade(b, slot, it)
    if ns.Goal(b) and ns.InGoal(b, slot, it) then return not ns.GoalHas(b, it) end
    if ns.Has(b, it.id) then return false end
    if ns.Gain(b, slot, it) > EPS then return true end
    if ns.Unscored(b, it) then for _, id in ipairs(ns.OwnPicks(b, slot) or {}) do if id == it.id then return true end end end
    return false
end
function ns.Percent(v) if math.abs(v) < EPS then return "0.0%" end return (v > 0 and "+" or "") .. ("%.1f%%"):format(v) end
-- what to write for a gain: an effect that nothing scored shows a question mark instead of a loss
function ns.Counted(b, it, v) return ns.Unscored(b, it) and v < EPS and 0 or v end
function ns.GainText(b, it, v, has) if ns.Unscored(b, it) and v < EPS and not has then return "?" end return ns.Percent(v) end

-- ------------------------------------------------------------ dungeons
-- what each dungeon still has for a build: list of { key, items, gain, bosses }, then the other sources by kind
function ns.Dungeons(b)
    return Memo("dungeons", b.key, function()
        local P, by, list, other = ns.P(), {}, {}, {}
        local goal = ns.Goal(b) ~= nil                   -- a set: every source counts, and every item of it
        local Gain = goal and ns.GoalGain or ns.Gain
        for _, S in ipairs(ns.SLOTS) do
            local slot, seen, all = S.key, {}, {}
            if goal then for i, it in ipairs(ns.GoalItems(b, slot)) do all[i] = { it = it, rank = 1 } end
            else for i, id in ipairs(ns.Picks(b, slot)) do local it = ns.Item(id); if it then seen[id] = true; all[#all + 1] = { it = it, rank = i } end end end
            if P.scope == "all" and not goal then for _, e in ipairs(ns.Pool(b, slot)) do if not seen[e.id] then all[#all + 1] = { it = e.it, rank = 0 } end end end
            for _, a in ipairs(all) do
                if ns.IsUpgrade(b, slot, a.it) then
                    local inDungeon = false
                    for _, s in ipairs(ns.Sources(a.it)) do
                        if s.kind == "d" and (goal or P.src.d and (P.phase == "raid" or not ns.DUNGEONS[s.dungeon].raid)) then
                            inDungeon = true
                            local d = by[s.dungeon]
                            if not d then d = { key = s.dungeon, items = {}, has = {}, bosses = {}, at = {} }; by[s.dungeon] = d; list[#list + 1] = d end
                            local e = d.has[a.it.id .. slot]
                            if not e then
                                -- a one-hand weapon listed for both hands counts once
                                e = { it = a.it, slot = slot, gain = Gain(b, slot, a.it), rank = a.rank, goal = goal, b = b }
                                d.has[a.it.id .. slot] = e
                                local twin = d.has[a.it.id]
                                if not twin then d.has[a.it.id] = e; d.items[#d.items + 1] = e
                                elseif e.gain > twin.gain then twin.slot, twin.gain, twin.rank = slot, e.gain, e.rank > 0 and e.rank or twin.rank end
                                e = d.has[a.it.id]
                            else e = d.has[a.it.id] end
                            local boss = d.at[s.boss]
                            if not boss then boss = { name = s.boss, items = {}, has = {} }; d.at[s.boss] = boss; d.bosses[#d.bosses + 1] = boss end
                            if not boss.has[a.it.id] then boss.has[a.it.id] = true; boss.items[#boss.items + 1] = { e = e, n = s.n, kills = s.kills } end
                        end
                    end
                    if not inDungeon then
                        local s = ns.MainSource(a.it)
                        local kind = s and s.kind or goal and "u"
                        if kind then
                            local o = other[kind]
                            if not o then o = { key = kind, items = {}, has = {} }; other[kind] = o end
                            if not o.has[a.it.id] then o.has[a.it.id] = true; o.items[#o.items + 1] = { it = a.it, slot = slot, gain = Gain(b, slot, a.it), rank = a.rank, goal = goal, b = b } end
                        end
                    end
                end
            end
        end
        local function order(x, y)
            local rx, ry = x.rank > 0 and x.rank or 9, y.rank > 0 and y.rank or 9
            if rx ~= ry then return rx < ry end
            if x.gain ~= y.gain then return x.gain > y.gain end
            return x.it.id < y.it.id
        end
        for _, d in ipairs(list) do
            -- one item a slot is worn in the end: the best of each slot counts
            local best, two = {}, 0
            for _, e in ipairs(d.items) do
                if e.slot == "mh" and e.it.hand == 4 then two = math.max(two, e.gain) else best[e.slot] = math.max(best[e.slot] or 0, e.gain) end
            end
            if two > (best.mh or 0) + (best.oh or 0) then best.mh, best.oh = two, nil end      -- a two-hander, or the pair
            d.gain = 0
            if goal then for _, e in ipairs(d.items) do d.gain = d.gain + ns.Counted(b, e.it, e.gain) end      -- all of them will be worn
            else for _, g in pairs(best) do d.gain = d.gain + g end end
            table.sort(d.items, order)
            for _, bo in ipairs(d.bosses) do table.sort(bo.items, function(x, y) return order(x.e, y.e) end) end
            table.sort(d.bosses, function(x, y) if #x.items ~= #y.items then return #x.items > #y.items end return x.name < y.name end)
        end
        for _, o in pairs(other) do table.sort(o.items, order) end
        table.sort(list, function(x, y)
            if P.sort == "count" and #x.items ~= #y.items then return #x.items > #y.items end
            if x.gain ~= y.gain then return x.gain > y.gain end
            return x.key < y.key
        end)
        return { list = list, other = other }
    end)
end

-- ------------------------------------------------------------ what the client knows of an item: name, picture, colour
local asked = {}
function ns.Look(it)
    local name, link = ns.Call(C_Item.GetItemInfo, it.link or it.id)
    local icon = ns.Call(C_Item.GetItemIconByID, it.id)
    if not name and not asked[it.id] then
        asked[it.id] = true
        ns.Call(C_Item.RequestLoadItemDataByID, it.id)
    end
    local q = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[it.quality]
    return name or "Loading", icon or "Interface\\Icons\\INV_Misc_QuestionMark", q and { q.r, q.g, q.b } or { 1, 1, 1 }, link
end

local waiting = false
local function Later()
    if waiting then return end
    waiting = true
    C_Timer.After(0.2, function() waiting = false; ns.ReadGear(); ns.Changed() end)
end
ns.On("PLAYER_LOGIN", function() C_Timer.After(1, function() ns.Forget(); ns.ReadGear(); ns.Changed() end) end)
ns.On("PLAYER_EQUIPMENT_CHANGED", function() ns.Forget(); Later() end)
ns.On("BAG_UPDATE_DELAYED", function() ns.Changed() end)
for _, e in ipairs({ "TRAIT_CONFIG_UPDATED", "PLAYER_TALENT_UPDATE", "ACTIVE_TALENT_GROUP_CHANGED", "CHARACTER_POINTS_CHANGED" }) do ns.On(e, function() ns.Forget(); Later() end) end
ns.On("GET_ITEM_INFO_RECEIVED", function(id) if id and asked[id] == true then asked[id] = "read"; ns.Repaint() end end)
