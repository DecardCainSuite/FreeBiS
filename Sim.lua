-- FreeBiS - the round trip with WoWSims Forever: a link that opens the site with your gear, talents and rotation, and the
-- "Pawn EP" text the site gives back. Nothing leaves the game on its own: the link is copied and pasted by the player.

local ADDON, ns = ...
local floor, char = math.floor, string.char
local SITE = "https://www.wowsims.com/forever/"

-- ------------------------------------------------------------ link: protobuf, in a zlib block that is not compressed, in base64
local function Int(n)
    local o = ""
    while n > 127 do o = o .. char(n % 128 + 128); n = floor(n / 128) end
    return o .. char(n)
end
local function Part(field, bytes) return Int(field * 8 + 2) .. Int(#bytes) .. bytes end
local function Number(field, n) return Int(field * 8) .. Int(n) end
local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
function ns.Base64(s)
    local out = {}
    for i = 1, #s, 3 do
        local a, b, c = s:byte(i, i + 2)
        local n = a * 65536 + (b or 0) * 256 + (c or 0)
        local function at(k) local x = floor(n / k) % 64 + 1; return B64:sub(x, x) end
        out[#out + 1] = at(262144) .. at(4096) .. (b and at(64) or "=") .. (c and at(1) or "=")
    end
    return table.concat(out)
end
local function Zlib(s)
    local a, b = 1, 0
    for i = 1, #s do a = (a + s:byte(i)) % 65521; b = (b + a) % 65521 end
    local n = #s
    return char(0x78, 1, 1, n % 256, floor(n / 256), 255 - n % 256, 255 - floor(n / 256)) .. s .. char(floor(b / 256), b % 256, floor(a / 256), a % 256)
end
local ORDER = { 1, 2, 3, 15, 5, 9, 10, 6, 7, 8, 11, 12, 13, 14, 16, 17, 18 }      -- the simulator's order of the equipment
-- nil when the site cannot simulate the build, or when its talents are not known and it is not the one being played
function ns.SimLink(b)
    if b.sim == false then return nil end
    local own, points = ns.Talents()
    local played = b == ns.Active() or not b.talents and points and points[b.tree] == math.max(unpack(points)) and points[b.tree] > 0
    if not b.talents and not played then return nil end
    local gear, eq = ns.Gear(b), ""
    for _, i in ipairs(ORDER) do
        local link, one = gear[i], ""
        local id = ns.ItemID(link)
        if id then
            one = Number(1, id)
            if type(link) == "string" then
                local enchant, suffix = link:match("item:%d+:(%d*):%-?%d*:%-?%d*:%-?%d*:%-?%d*:(%-?%d*)")
                suffix, enchant = math.abs(tonumber(suffix) or 0), tonumber(enchant) or 0
                if ns.SUFFIX[suffix] then one = one .. Number(2, suffix) end
                if enchant > 0 then one = one .. Number(3, enchant) end
            end
        end
        eq = eq .. Part(1, one)
    end
    local talents = played and own or nil
    if not talents or talents == "" then talents = b.talents end
    local player = Part(3, eq) .. Part(39, talents or "")
    if b.rotation then player = player .. Part(44, Number(3, 2) .. Part(4, Part(1, b.rotation))) end
    return SITE .. b.path .. "/?i=gtr#" .. ns.Base64(Zlib(Part(3, player)))
end

-- ------------------------------------------------------------ the text of Export > Pawn EP
-- name in the text -> stat number, and the rating that makes one percent (the site writes those per percent)
local PAWN = {
    Strength = { 0 }, Agility = { 1 }, Stamina = { 2 }, Intellect = { 3 }, Healing = { 4 }, SpellDamage = { 5 }, ArcaneSpellDamage = { 6 }, FireSpellDamage = { 7 }, FrostSpellDamage = { 8 },
    HolySpellDamage = { 9 }, NatureSpellDamage = { 10 }, ShadowSpellDamage = { 11 }, SpellPenetration = { 12 }, Spirit = { 13 }, Ap = { 14 }, Rap = { 15 }, FeralAp = { 16 }, HitRating = { 17, 10 },
    CritRating = { 18, 14 }, HasteRating = { 19, 10 }, ArmorPenetration = { 20 }, ExpertiseRating = { 21, 10 }, DefenseRating = { 22 }, BlockRating = { 23, 5 }, BlockValue = { 24 }, DodgeRating = { 25, 12 },
    ParryRating = { 26, 15 }, Armor = { 27 }, Mp5 = { 31 }, ArcaneResist = { 32 }, FireResist = { 33 }, FrostResist = { 34 }, NatureResist = { 35 }, ShadowResist = { 36 },
}
-- reads the text for a build: the weights, or nil and what is wrong
function ns.ReadPawn(b, text)
    local body = type(text) == "string" and text:match("%(%s*Pawn:%s*v1:%s*\"[^\"]*\":%s*([^)]*)%)")
    if not body and type(text) == "string" and (text:find("^%s*{") or text:find("wowsims", 1, true)) then return nil, "This is a set of gear: it goes in Gear > My list." end
    if not body then return nil, "This is not the Pawn EP text of the site." end
    local v = {}
    for k, x in body:gmatch("([%w]+)%s*=%s*([^,%s]+)") do v[k] = x end
    local class = (v.Class or ""):gsub("%s", ""):upper()
    if class ~= "" and class ~= b.class then return nil, "These weights are for another class (" .. v.Class:sub(1, 12):gsub("[^%a]", "") .. ")." end
    local w, n = {}, 0
    for name, to in pairs(PAWN) do
        local x = tonumber(v[name])
        if x and x == x and math.abs(x) < 1e5 then w[to[1]] = x / (to[2] or 1); n = n + 1 end
    end
    if n == 0 then return nil, "No weight in this text." end
    -- attack power already holds the ranged part in the text; the off hand is written as what it differs by from the main hand
    if w[15] and w[14] then w[14] = w[14] - w[15] end
    local own = { w = w, mh = tonumber(v.MeleeDps) or 0, oh = 0, ranged = tonumber(v.RangedDps) or 0, from = "site" }
    if v.OffHandDps then own.oh = (tonumber(v.OffHandDps) or 0) + own.mh elseif b.oh ~= 0 then own.oh = own.mh end
    -- stats the text cannot carry keep the base weight, in proportion to the stat the others are measured in
    local ratio = 1
    for _, k in ipairs({ 14, 5, 4, 15, 1 }) do if (b.w[k] or 0) ~= 0 and (w[k] or 0) ~= 0 then ratio = w[k] / b.w[k]; break end end
    for _, k in ipairs({ 28, 29, 30, 37, 38, 39 }) do if b.w[k] then w[k] = b.w[k] * ratio end end
    return own
end
-- takes the text into use; returns how many of the slots changed their top 3, or nil and what is wrong
function ns.ImportPawn(b, text)
    local own, why = ns.ReadPawn(b, text)
    if not own then return nil, why end
    local function tops() ns.Forget(); local t = {}; for i, s in ipairs(ns.SLOTS) do t[i] = table.concat(ns.Picks(b, s.key), ",") end return t end
    local before = tops()
    ns.Char().weights[b.key] = own
    local after, n = tops(), 0
    for i = 1, #after do if after[i] ~= before[i] then n = n + 1 end end
    ns.Changed()
    return n
end
function ns.SetWeight(b, stat, value)
    local c = ns.Char()
    local own = c.weights[b.key]
    if not own then
        own = { w = {}, mh = b.mh or 0, oh = b.oh or 0, ranged = b.ranged or 0, from = "hand" }
        for k, v in pairs(b.w) do own.w[k] = v end
        c.weights[b.key] = own
    end
    if type(stat) == "number" then own.w[stat] = value else own[stat] = value end
    ns.Changed()
end
function ns.ResetWeights(b) ns.Char().weights[b.key] = nil; ns.Changed() end
