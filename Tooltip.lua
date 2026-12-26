-- FreeBiS - item tooltips: the gain of the item for each spec, against the gear last worn in it.

local ADDON, ns = ...
local C = ns.C

local function Chip(b, rank) return rank and rank > 0 and ("|T%s:13:13|t"):format(ns.Badge(b, rank)) or "" end
local function Colored(b, it, gain) local t = ns.GainText(b, it, gain); return ns.Hex(gain > ns.EPS and C.up or C.muted) .. t .. "|r" end
local function Icon(b) return ("|T%s:14:14:0:0:64:64:5:59:5:59|t "):format(ns.Icon(b.icon)) end
local function Name(b) return Icon(b) .. ns.Hex(b == ns.Active() and C.ink or C.dim) .. b.name .. "|r" end

-- the lines for an item: title, { { left, right }, ... }, note. Nil when the item is not gear for this class.
function ns.TooltipLines(link)
    local P, it = ns.P(), ns.ItemOf(link)
    if not it or not ns.Wearable(it) then return nil end
    local mode, active = P.tooltipMode, ns.Active()
    local lines, title = {}, "EP vs equipped"
    if ns.IsWorn(active, it.id) then
        -- a worn item: what could still replace it
        title = "Best left for this slot"
        local slot
        for i, l in pairs(ns.Gear(active)) do if ns.ItemID(l) == it.id then slot = ns.SLOT_OF_INV[i] end end
        for _, b in ipairs(ns.Builds()) do
            if mode ~= "ONE" or b == active then
                local best, gain, rank
                for i, id in ipairs(ns.Picks(b, slot)) do
                    local p = ns.Item(id)
                    if p and not ns.Has(b, id) and ns.IsUpgrade(b, slot, p) then
                        local g = ns.Gain(b, slot, p)
                        if not gain or g > gain then best, gain, rank = p, g, i end
                    end
                end
                if best then lines[#lines + 1] = { Icon(b) .. ns.Hex(ns.QualityColor(best.quality)) .. (ns.Look(best)) .. "|r", Chip(b, rank) .. "  " .. Colored(b, best, gain) } end
            end
        end
        if #lines == 0 then lines[1] = { ns.Hex(C.muted) .. (ns.Goal(active) and "Nothing left in " .. ns.AimName() .. "|r" or "Nothing better in your top 3|r"), "" } end
        return title, lines
    end
    local handed
    for _, b in ipairs(ns.Builds()) do
        if mode ~= "ONE" or b == active then
            local r = ns.Read(b, it)
            local n = r and r.next
            if not r then if mode ~= "UP" then lines[#lines + 1] = { Name(b), ns.Hex(C.low) .. "-|r" } end
            elseif mode ~= "UP" or r.gain > ns.EPS or n and n.gain > ns.EPS then
                local right = Chip(b, n and n.rank > 0 and n.rank or r.rank) .. "  " .. Colored(b, it, r.gain)
                if n then handed = n; right = right .. "    " .. Colored(b, n.it, n.gain) end
                lines[#lines + 1] = { Name(b), right }
            end
        end
    end
    if #lines == 0 then lines[1] = { ns.Hex(C.muted) .. "No upgrade|r", "" } end
    if handed then
        table.insert(lines, 1, { " ", ns.Hex(C.muted) .. "Now|r    " .. ns.Hex(ns.QualityColor(handed.it.quality)) .. handed.set .. "|r" })
    end
    -- the sets of the site that ask for it, and what no build could count
    local sets, left = {}, it.miss
    for _, b in ipairs(ns.Builds()) do
        if mode ~= "ONE" or b == active then
            local w = ns.InSets(b, it.id)
            if w then sets[#sets + 1] = Icon(b) .. (w.pre and w.bis and "both" or w.pre and "Pre-raid" or "Raid") end
            local out = ns.LeftOut(b, it)
            if #out < #left then left = out end
        end
    end
    if #sets > 0 then lines[#lines + 1] = { ns.Hex(C.muted) .. "WoWSims BiS|r", ns.Hex(C.dim) .. table.concat(sets, "  ") .. "|r" } end
    return title, lines, #left > 0 and "Not counted: " .. table.concat(left, ", ") or nil
end

local function OnItem(tip)
    if tip ~= GameTooltip and tip ~= ItemRefTooltip then return end
    if not ns.ready or not ns.P().tooltip or not tip.GetItem then return end
    local _, link = ns.Call(tip.GetItem, tip)
    if type(link) ~= "string" then return end
    if ns.AltRanks then ns.AltRanks() end
    local title, lines, note = ns.TooltipLines(link)
    if not title then return end
    tip:AddLine(" ")
    tip:AddDoubleLine("FreeBiS", title, C.accent[1], C.accent[2], C.accent[3], C.muted[1], C.muted[2], C.muted[3])
    for _, l in ipairs(lines) do tip:AddDoubleLine(l[1], l[2], 1, 1, 1, 1, 1, 1) end
    if note then tip:AddLine(note, C.note[1], C.note[2], C.note[3]) end
    if ns.P().tooltipSource then
        local it, n = ns.ItemOf(link), 0
        for _, s in ipairs(ns.Sources(it)) do n = n + 1; if n <= 2 then tip:AddLine(ns.SourceText(s), C.muted[1], C.muted[2], C.muted[3]) end end
        if n > 2 then tip:AddLine(("and %d more"):format(n - 2), C.low[1], C.low[2], C.low[3]) end
    end
    tip:Show()
end

if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tip) ns.Safe("tooltip", OnItem, tip) end)
else
    for _, name in ipairs({ "GameTooltip", "ItemRefTooltip" }) do
        local tip = _G[name]
        if tip and tip.HasScript and tip:HasScript("OnTooltipSetItem") then tip:HookScript("OnTooltipSetItem", function(t) ns.Safe("tooltip", OnItem, t) end) end
    end
end
