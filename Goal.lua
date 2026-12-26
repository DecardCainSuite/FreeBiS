-- FreeBiS - what the player aims for: the top 3 of each slot, the Pre-raid BiS or Raid BiS set that WoWSims Forever gives
-- for the spec, or a list of their own made on the site (Export > Link or Export > JSON). A set or a list is the target
-- everywhere: Gear, Dungeons, tooltips, marks and loot. The picks and the weights are touched by none of them.

local ADDON, ns = ...
local floor, char = math.floor, string.char

-- ------------------------------------------------------------ the link: base64 of a zlib block of protobuf
local VALUE = {}
for i = 1, 64 do VALUE[("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"):byte(i)] = i - 1 end
VALUE[45], VALUE[95] = 62, 63                            -- "-" and "_", as links are sometimes written
local function Unbase64(s)
    local out, n, bits = {}, 0, 0
    for i = 1, #s do
        local v = VALUE[s:byte(i)]
        if v then
            n, bits = n * 64 + v, bits + 6
            if bits >= 8 then
                bits = bits - 8
                local p = 2 ^ bits
                out[#out + 1] = char(floor(n / p)); n = n % p
            end
        end
    end
    return table.concat(out)
end

local LEN = { 3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258 }
local LENX = { 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0 }
local DIST = { 1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33, 49, 65, 97, 129, 193, 257, 385, 513, 769, 1025, 1537, 2049, 3073, 4097, 6145, 8193, 12289, 16385, 24577 }
local ORDER = { 16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15 }
local MOST = 1e6                                         -- a set of gear is a few thousand bytes: anything far bigger is no export
-- a Huffman table from the code lengths: first code, count and symbols of each length
local function Codes(lengths, n)
    local count, symbols, start = {}, {}, {}
    for l = 0, 15 do count[l] = 0 end
    for i = 0, n - 1 do count[lengths[i]] = count[lengths[i]] + 1 end
    count[0] = 0
    local at = 0
    for l = 1, 15 do start[l] = at; at = at + count[l] end
    for i = 0, n - 1 do local l = lengths[i]; if l > 0 then symbols[start[l]] = i; start[l] = start[l] + 1 end end
    return { count = count, symbols = symbols }
end
-- the bytes of a zlib block; raises an error when it is damaged or cut
local function Inflate(s)
    if #s < 6 or s:byte(1) % 16 ~= 8 or (s:byte(1) * 256 + s:byte(2)) % 31 ~= 0 then error("no zlib block") end
    local pos, hold, held = 3, 0, 0
    local function bits(n)
        while held < n do
            local b = s:byte(pos)
            if not b then error("cut") end
            hold = hold + b * 2 ^ held; held = held + 8; pos = pos + 1
        end
        local p = 2 ^ n
        local v = hold % p
        hold = (hold - v) / p; held = held - n
        return v
    end
    local function symbol(t)
        local code, first, at = 0, 0, 0
        for l = 1, 15 do
            code = code + bits(1)
            local c = t.count[l]
            if code - c < first then return t.symbols[at + code - first] end
            at = at + c; first = (first + c) * 2; code = code * 2
        end
        error("bad code")
    end
    local out, n = {}, 0
    local function add(b) n = n + 1; if n > MOST then error("too long") end out[n] = b end
    repeat
        local last, kind = bits(1), bits(2)
        if kind == 0 then
            bits(held % 8)
            local size = bits(16); bits(16)
            for _ = 1, size do add(bits(8)) end
        elseif kind < 3 then
            local lit, dist
            if kind == 1 then
                local l, d = {}, {}
                for i = 0, 287 do l[i] = i < 144 and 8 or i < 256 and 9 or i < 280 and 7 or 8 end
                for i = 0, 29 do d[i] = 5 end
                lit, dist = Codes(l, 288), Codes(d, 30)
            else
                local nl, nd, nc = bits(5) + 257, bits(5) + 1, bits(4) + 4
                local l = {}
                for i = 1, 19 do l[ORDER[i]] = i <= nc and bits(3) or 0 end
                local t, i = Codes(l, 19), 0
                l = {}
                while i < nl + nd do
                    local v, again = symbol(t), 1
                    if v == 16 then if i == 0 then error("bad code") end v, again = l[i - 1], bits(2) + 3
                    elseif v == 17 then v, again = 0, bits(3) + 3
                    elseif v == 18 then v, again = 0, bits(7) + 11 end
                    for _ = 1, again do l[i] = v; i = i + 1 end
                end
                local d = {}
                for k = 0, nd - 1 do d[k] = l[nl + k] end
                lit, dist = Codes(l, nl), Codes(d, nd)
            end
            while true do
                local v = symbol(lit)
                if v < 256 then add(v)
                elseif v == 256 then break
                else
                    v = v - 256
                    if not LEN[v] then error("bad code") end
                    local size = LEN[v] + bits(LENX[v])
                    local d = symbol(dist)
                    if not DIST[d + 1] then error("bad code") end
                    d = DIST[d + 1] + bits(d < 4 and 0 or floor(d / 2) - 1)
                    if d > n then error("bad code") end
                    for _ = 1, size do add(out[n - d + 1]) end
                end
            end
        else error("bad block") end
    until last == 1
    local a, b, text = 1, 0, {}
    for i = 1, n do a = (a + out[i]) % 65521; b = (b + a) % 65521; text[i] = char(out[i]) end
    local w, x, y, z = s:byte(pos - floor(held / 8), pos - floor(held / 8) + 3)
    if not z or w * 256 + x ~= b or y * 256 + z ~= a then error("cut") end
    return table.concat(text)
end

-- calls fn(field, number or bytes) for each part of a protobuf message
local function Parts(s, fn)
    local pos = 1
    local function int()
        local v, p = 0, 1
        while true do
            local b = s:byte(pos)
            if not b then error("cut") end
            pos = pos + 1
            v = v + b % 128 * p
            if b < 128 then return v end
            p = p * 128
        end
    end
    while pos <= #s do
        local key = int()
        local kind, field = key % 8, floor(key / 8)
        if kind == 0 then fn(field, int())
        elseif kind == 2 then local size = int(); if pos + size - 1 > #s then error("cut") end fn(field, s:sub(pos, pos + size - 1)); pos = pos + size
        elseif kind == 1 then pos = pos + 8
        elseif kind == 5 then pos = pos + 4
        else error("bad field") end
    end
end

-- ------------------------------------------------------------ the JSON text
local ESCAPE = { b = "\b", f = "\f", n = "\n", r = "\r", t = "\t" }
local function Json(s)
    local pos, depth = 1, 0
    local value
    local function skip() pos = s:find("[^%s]", pos) or #s + 1 end
    local function text()
        local out = {}
        pos = pos + 1
        while true do
            local a = s:find('["\\]', pos)
            if not a then error("cut") end
            out[#out + 1] = s:sub(pos, a - 1)
            if s:byte(a) == 34 then pos = a + 1; return table.concat(out) end
            local e = s:sub(a + 1, a + 1)
            if e == "u" then out[#out + 1] = "?"; pos = a + 6 else out[#out + 1] = ESCAPE[e] or e; pos = a + 2 end
        end
    end
    local function many(close, one)
        depth = depth + 1
        if depth > 100 then error("too deep") end
        pos = pos + 1; skip()
        if s:sub(pos, pos) == close then pos = pos + 1; depth = depth - 1; return end
        while true do
            one(); skip()
            local c = s:sub(pos, pos)
            pos = pos + 1
            if c == close then depth = depth - 1; return end
            if c ~= "," then error("cut") end
            skip()
        end
    end
    function value()
        skip()
        local c = s:sub(pos, pos)
        if c == "{" then
            local t = {}
            many("}", function()
                if s:sub(pos, pos) ~= '"' then error("no name") end
                local k = text(); skip()
                if s:sub(pos, pos) ~= ":" then error("no value") end
                pos = pos + 1
                t[k] = value()
            end)
            return t
        elseif c == "[" then
            local t, n = {}, 0
            many("]", function() n = n + 1; t[n] = value() end)
            t.n = n
            return t
        elseif c == '"' then return text() end
        local w = s:match("^[%w%+%-%.]+", pos)
        if not w then error("cut") end
        pos = pos + #w
        if w == "true" then return true elseif w == "false" or w == "null" then return false end
        return tonumber(w) or error("no number")
    end
    return value()
end

-- ------------------------------------------------------------ what the export says
-- the spec of the simulator: its number in the link, its name in the JSON, its page on the site
local SPECS = {
    { 12, "balanceDruid", "druid/balance" }, { 13, "feralCatDruid", "druid/feralcat" }, { 53, "feralBearDruid", "druid/feralbear" }, { 14, "restorationDruid", "druid/restoration" },
    { 17, "hunter", "hunter/dps" }, { 20, "mage", "mage/dps" }, { 21, "holyPaladin", "paladin/holy" }, { 22, "protectionPaladin", "paladin/protection" },
    { 23, "retributionPaladin", "paladin/retribution" }, { 24, "dpsPriest", "priest/dps" }, { 55, "healerPriest", "priest/healer" }, { 29, "rogue", "rogue/dps" },
    { 30, "elementalShaman", "shaman/elemental" }, { 31, "enhancementShaman", "shaman/enhancement" }, { 32, "restorationShaman", "shaman/restoration" },
    { 35, "warlock", "warlock/dps" }, { 37, "dpsWarrior", "warrior/dps" }, { 38, "protectionWarrior", "warrior/protection" },
}
local function FromLink(hash)
    local data, player = Inflate(Unbase64(hash)), nil
    Parts(data, function(f, v) if f == 3 and type(v) == "string" then player = v end end)
    local out = { items = {} }
    Parts(player or "", function(f, v)
        if f == 2 then for class, id in pairs(ns.CLASS_ID) do if id == v then out.class = class end end
        elseif f == 39 then out.talents = v
        elseif f == 3 and type(v) == "string" then
            Parts(v, function(g, one)
                if g ~= 1 or type(one) ~= "string" then return end
                local item = {}
                Parts(one, function(k, x) if k == 1 then item.id = x elseif k == 2 then item.suffix = x end end)
                out.items[#out.items + 1] = item
            end)
        end
        for _, s in ipairs(SPECS) do if s[1] == f then out.path = s[3] end end
    end)
    return out
end
local function FromJson(text)
    local t = Json(text)
    local p = type(t) == "table" and type(t.player) == "table" and t.player
    if not p then return nil end
    local out = { items = {}, talents = type(p.talentsString) == "string" and p.talentsString or nil }
    if type(p.class) == "string" then out.class = p.class:gsub("^Class", ""):upper() end
    for _, s in ipairs(SPECS) do if p[s[2]] then out.path = s[3] end end
    local list = type(p.equipment) == "table" and type(p.equipment.items) == "table" and p.equipment.items or { n = 0 }
    for i = 1, list.n or 0 do local x = type(list[i]) == "table" and list[i] or {}; out.items[i] = { id = tonumber(x.id), suffix = tonumber(x.randomSuffix) } end
    return out
end
-- reads what was pasted: { class, path, talents, items = { { id, suffix }, ... } }, or nil and what is wrong
function ns.ReadExport(text)
    text = (text or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if text:find("Pawn:", 1, true) then return nil, "This is the Pawn EP text: it goes on the EP weights page." end
    local ok, out
    if text:find("^{") then
        ok, out = pcall(FromJson, text)
        if not ok then return nil, "This JSON is not complete. Use the Copy button of the site." end
        if not out then return nil, "This JSON holds no character. Use Export > JSON on the site." end
    else
        local site, hash = text:match("^(%S-)#(%S+)")
        if not site or not site:lower():find("wowsims", 1, true) then return nil, "This is not an export of WoWSims. Use Export > Link on the site." end
        if not site:lower():find("/forever/", 1, true) then return nil, "This link is for another version of the game. Use wowsims.com/forever." end
        ok, out = pcall(FromLink, (hash:gsub("%%(%x%x)", function(h) return char(tonumber(h, 16)) end)))
        if not ok then return nil, "This link is not complete. Use the Copy button of the site." end
        out.path = site:lower():match("/forever/(%a+/%a+)") or out.path
    end
    local any = false
    for _, x in ipairs(out.items) do if (x.id or 0) > 0 then any = true end end
    if not any then return nil, "No item in this export. Fill the gear on the site, and keep Gear ticked." end
    return out
end

-- ------------------------------------------------------------ the list of a spec
local PLACE = { "head", "neck", "shoulder", "back", "chest", "wrist", "hands", "waist", "legs", "feet", "finger", "finger", "trinket", "trinket", "mh", "oh", "ranged" }
local undo = {}
-- a set of the site for a build ("pre" or "bis"), in the shape of a list; nil when the site has none
local presets = {}
function ns.Preset(b, which)
    local key = b.key .. which
    if presets[key] == nil then
        local text, g = ns.SETS[b.key] and ns.SETS[b.key][which], false
        if text then
            g = { slots = {}, n = 0, preset = which, rough = ns.SETS[b.key].rough == which }
            local i = 0
            for x in (text .. ","):gmatch("([^,]*),") do
                i = i + 1
                local id, enchant, suffix = x:match("^(%d+):?(%d*):?(%d*)$")
                if id then
                    local link = "item:" .. id
                    if suffix ~= "" then link = ("item:%s:%s:::::%s"):format(id, enchant, suffix) elseif enchant ~= "" then link = "item:" .. id .. ":" .. enchant end
                    g.slots[PLACE[i]] = g.slots[PLACE[i]] or {}
                    table.insert(g.slots[PLACE[i]], link); g.n = g.n + 1
                end
            end
        end
        presets[key] = g
    end
    return presets[key] or nil
end
-- item number -> { pre =, bis = }: every item of the two sets of a build
local inSets = {}
function ns.SetItems(b)
    local t = inSets[b.key]
    if not t then
        t = {}
        for _, which in ipairs({ "pre", "bis" }) do
            local g = ns.Preset(b, which)
            for _, links in pairs(g and g.slots or {}) do
                for _, link in ipairs(links) do local id = ns.ItemID(link); t[id] = t[id] or {}; t[id][which] = true end
            end
        end
        inSets[b.key] = t
    end
    return t
end
function ns.InSets(b, id) return ns.SetItems(b)[id] end
-- the set or the list aimed for in a build, nil when that is the top 3, or when there is none for this spec
function ns.Goal(b)
    local aim = b and ns.Char().aim
    if not aim or aim == "top" then return nil end
    if aim == "list" then return ns.Char().goals[b.key] end
    return ns.Preset(b, aim)
end
ns.AIMS = { { "top", "Top 3" }, { "pre", "Pre-raid BiS" }, { "bis", "Raid BiS" }, { "list", "My list" } }
function ns.AimName(aim) aim = aim or ns.Char().aim; if aim == "list" then return "your list" end for _, a in ipairs(ns.AIMS) do if a[1] == aim then return a[2] end end end
function ns.HasGoal(b) return b ~= nil and ns.Char().goals[b.key] ~= nil end
-- an item of a list. One that the item data does not know is kept too, without a value
local strangers = {}
function ns.GoalItem(link)
    local it = ns.ItemOf(link)
    if not it then
        local id = ns.ItemID(link) or 0
        strangers[id] = strangers[id] or { id = id, quality = 1, type = 0, stats = {}, flags = "", src = "", miss = { "not in the item data" }, fx = true, unknown = true }
        return strangers[id]
    end
    if it.suffix then it.link = link end
    local enchant = tonumber(link:match("^item:%d+:(%d+)"))
    if enchant then
        if not it.suffix then it = setmetatable({ link = link }, { __index = it }) end
        it.enchant = ns.ENCHANTS[enchant]
    end
    return it
end
function ns.GoalItems(b, slot, set)
    local g, out = set or ns.Goal(b), {}
    for i, link in ipairs(g and g.slots[slot] or {}) do out[i] = ns.GoalItem(link) end
    return out
end
function ns.InGoal(b, slot, it)
    for _, x in ipairs(ns.GoalItems(b, slot)) do if x.id == it.id and x.suffix == it.suffix then return true end end
    return false
end
-- "of the Bear" is not "of the Eagle": such an item must be worn with the right stats, or marked as owned
function ns.GoalHas(b, it)
    if not it.suffix then return ns.Has(b, it.id) end
    for _, l in pairs(ns.Gear(b)) do if ns.ItemID(l) == it.id and (ns.ItemOf(l) or {}).suffix == it.suffix then return true end end
    return ns.Char().owned[it.id] == true
end
-- what an item of the list brings. Two rings or trinkets each take the place of a different worn one, so gains add up
function ns.GoalGain(b, slot, it)
    local inv = ns.SLOT[slot].inv
    if #inv == 1 then return ns.Gain(b, slot, it) end
    local free, left = {}, {}
    for _, x in ipairs(ns.GoalItems(b, slot)) do left[#left + 1] = { it = x, ep = ns.EP(b, slot, x) } end
    for _, w in ipairs(ns.Worn(b, slot)) do
        local aimed
        for i, x in ipairs(left) do if x.it.id == w.id then aimed = i break end end
        if aimed then table.remove(left, aimed) else free[#free + 1] = w.ep end
    end
    for _ = 1, #inv - #ns.Worn(b, slot) do table.insert(free, 1, 0) end
    table.sort(left, function(x, y) if x.ep ~= y.ep then return x.ep > y.ep end return x.it.id < y.it.id end)
    for i, x in ipairs(left) do if x.it.id == it.id then return (x.ep - (free[i] or 0)) / ns.Total(b) * 100 end end
    return 0
end

-- the build a set is for: the one in the window when the site's page fits it, else the nearest by talents and weapons
local function BuildFor(x, slots)
    local view, list = ns.View(), {}
    for _, b in ipairs(ns.Builds()) do if not x.path or b.path == x.path then list[#list + 1] = b end end
    if #list == 0 then return view end
    local best, score
    for _, b in ipairs(list) do
        local s = (b == view and 100 or 0) + ns.Alike(x.talents, b.talents) * 10
        for _, slot in ipairs({ "mh", "oh" }) do
            for _, link in ipairs(slots[slot] or {}) do
                local it = ns.ItemOf(link)
                for _, k in ipairs(it and ns.SlotsOf(b, it) or {}) do if k == slot then s = s + 5 end end
            end
        end
        if not score or s > score then best, score = b, s end
    end
    return best
end
local function Slots(items)
    local slots, n, lost = {}, 0, 0
    local whole = #items == #PLACE
    local function put(slot, link) slots[slot] = slots[slot] or {}; table.insert(slots[slot], link); n = n + 1 end
    for i, x in ipairs(items) do
        if (x.id or 0) > 0 then
            local suffix = x.suffix and ns.SUFFIX[x.suffix] and x.suffix
            local link = suffix and ("item:%d::::::%d"):format(x.id, suffix) or "item:" .. x.id
            local it = ns.Item(x.id)
            local slot = whole and PLACE[i]
            if not slot and it then slot = ns.SLOT_OF_TYPE[it.type] or it.type == 14 and "ranged" or (it.hand == 3 or it.weapon == 5 or it.weapon == 7 or slots.mh) and "oh" or "mh" end
            if not it then lost = lost + 1 end
            if slot then put(slot, link) end
        end
    end
    return slots, n, lost
end
-- takes an export into use as the list of a spec; returns the build and what to say, or nil and what is wrong
function ns.ImportGear(text)
    local x, why = ns.ReadExport(text)
    if not x then return nil, why end
    local class = ns.Class()
    if x.class and x.class ~= class then
        return nil, ("This gear is for a %s. Import it on that character."):format(ns.CLASS_NAME[x.class] or x.class:lower())
    end
    local slots, n, lost = Slots(x.items)
    local b = BuildFor(x, slots)
    if not b then return nil, "No stat weights for your class." end
    local c = ns.Char()
    undo[b.key] = { c.goals[b.key] or false }
    c.goals[b.key] = { slots = slots, n = n }
    c.aim = "list"
    ns.view, ns.guest, ns.goalOpen = b.key, nil, nil
    ns.Changed()
    return b, ("%d items for %s"):format(n, b.name) .. (lost > 0 and (", %d without a value"):format(lost) or "")
end
function ns.DropGoal(b)
    local c = ns.Char()
    undo[b.key] = { c.goals[b.key] or false }
    c.goals[b.key] = nil
    ns.goalOpen = true
    ns.Changed()
end
function ns.CanUndoGoal(b) return undo[b.key] ~= nil end
function ns.UndoGoal(b)
    local u = undo[b.key]
    if not u then return end
    undo[b.key] = nil
    ns.Char().goals[b.key] = u[1] or nil
    ns.goalOpen = nil
    ns.Changed()
end

-- ------------------------------------------------------------ what the window shows: "top", "pre", "bis" or "list"
function ns.Shown()
    if ns.guest then return ns.guestAim end
    return ns.goalOpen and "list" or ns.Char().aim
end
function ns.Show(what)
    if ns.guest and what ~= "list" then ns.guestAim = what; ns.DrawWindow(); return end
    local c, b = ns.Char(), ns.View()
    ns.guest, ns.goalOpen = nil, nil
    if what == "list" and b and not c.goals[b.key] then ns.Open("gear"); ns.goalOpen = true      -- the place to paste one: the aim stays until then
    else c.aim = what end
    ns.Changed()
end
