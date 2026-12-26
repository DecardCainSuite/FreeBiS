-- FreeBiS - the other classes: hold Alt on an item to see where it stands for every spec, by the base weights. A small
-- box of our own beside the game's tooltip, so the tooltip itself stays as it is.

local ADDON, ns = ...
local C = ns.C
local TOP, SHOWN, W, LINE = 10, 8, 270, 17
local box

ns.CLASS_NAME = { WARRIOR = "Warrior", PALADIN = "Paladin", HUNTER = "Hunter", ROGUE = "Rogue", PRIEST = "Priest", SHAMAN = "Shaman", MAGE = "Mage", WARLOCK = "Warlock", DRUID = "Druid" }
-- the name of a class in its colour
function ns.ClassName(class)
    local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    local name = ns.CLASS_NAME[class] or class
    return c and ns.Hex({ c.r, c.g, c.b }) .. name .. "|r" or name
end

-- the rows for an item: title, { { build, rank, gap }, ... }, notes. Nil when it is no gear.
function ns.RankLines(link)
    local it = ns.ItemOf(link)
    if not it then return nil end
    local all, why, raid = ns.Standing(it)
    if not all then return "Every class", {}, { why } end
    local rows, notes, more, rough = {}, {}, 0, false
    for i, s in ipairs(all) do
        if s.rank <= TOP then
            if #rows < SHOWN then rows[#rows + 1] = s; rough = rough or s.b.trust == "low" else more = more + 1 end
        end
    end
    if more > 0 then notes[1] = "and " .. more .. " more in the top " .. TOP end
    if #rows == 0 then rows[1] = all[1]; rough = all[1].b.trust == "low"; notes[1] = "In no top " .. TOP .. ". Its best rank is above" end
    local left = ns.LeftOut(rows[1].b, it)
    if #left > 0 then notes[#notes + 1] = "Not counted: " .. table.concat(left, ", ") .. ". It may deserve better" end
    local up, best = ns.HANDIN[it.id], nil
    for i = 2, up and #up or 0 do local x = ns.Standing(ns.Item(up[i])); if x and (not best or x[1].rank < best.rank) then best = x[1] end end
    if best then notes[#notes + 1] = ("Handed in for %s: #%d, %s"):format(up[1], best.rank, best.b.name) end
    if rough then notes[#notes + 1] = "~ rough weights" end
    return ns.SLOT[rows[1].slot].name .. (raid and ", with raids" or ", pre-raid"), rows, notes
end

local function Build()
    box = CreateFrame("Frame", "FreeBiSRanks", UIParent)
    box:SetFrameStrata("TOOLTIP"); box:SetClampedToScreen(true); box:SetWidth(W); box:Hide()
    ns.Fill(box, C.bg, 0.97):SetAllPoints(); ns.Border(box, C.line)
    box.title = ns.Text(box, 12, C.accent); box.title:SetPoint("TOPLEFT", 8, -7); box.title:SetText("Rank by base EP")
    box.slot = ns.Text(box, 11, C.muted, "RIGHT"); box.slot:SetPoint("TOPRIGHT", -8, -8)
    box.rows, box.notes = {}, {}
end
local function Row(i)
    local r = box.rows[i]
    if r then return r end
    r = CreateFrame("Frame", nil, box); r:SetSize(W - 16, LINE); r:SetPoint("TOPLEFT", 8, -24 - (i - 1) * LINE)
    r.icon = r:CreateTexture(nil, "ARTWORK"); r.icon:SetSize(14, 14); r.icon:SetPoint("LEFT")
    r.name = ns.Text(r, 12, C.dim); r.name:SetPoint("LEFT", 19, 0); r.name:SetWidth(150)
    r.gap = ns.Text(r, 11, C.muted, "RIGHT"); r.gap:SetPoint("RIGHT", -40, 0)
    r.rank = ns.Text(r, 13, C.ink, "RIGHT"); r.rank:SetPoint("RIGHT")
    box.rows[i] = r
    return r
end
local function Note(i)
    local t = box.notes[i]
    if not t then t = ns.Text(box, 11, C.muted); t:SetWidth(W - 16); box.notes[i] = t end
    return t
end

-- draws the box for an item under a tooltip, or above it when there is no room; false when the item is no gear
function ns.ShowRanks(link, tip)
    local title, rows, notes = ns.RankLines(link)
    if not title then return false end
    if not box then Build() end
    box.slot:SetText(title)
    for i, s in ipairs(rows) do
        local r = Row(i)
        ns.SetIcon(r.icon, ns.Icon(s.b.icon))
        r.name:SetText(ns.ClassName(s.b.class) .. " " .. s.b.name)
        r.gap:SetText(s.gap > -ns.EPS and "" or ns.Percent(s.gap))
        r.rank:SetText((s.b.trust == "low" and "~" or "") .. "#" .. s.rank)
        ns.Paint(r.rank, s.rank <= #ns.SLOT[s.slot].inv and C.up or s.rank <= 3 and C.accent or C.dim)
        r:Show()
    end
    for i = #rows + 1, #box.rows do box.rows[i]:Hide() end
    local y = 24 + #rows * LINE + 3
    for i, text in ipairs(notes) do local t = Note(i); t:ClearAllPoints(); t:SetPoint("TOPLEFT", 8, -y); t:SetText(text); t:Show(); y = y + 14 end
    for i = #notes + 1, #box.notes do box.notes[i]:Hide() end
    box:SetHeight(y + 5)
    box:ClearAllPoints()
    local low = (tip:GetBottom() or 0) * tip:GetEffectiveScale() < (y + 10) * box:GetEffectiveScale()
    if low then box:SetPoint("BOTTOMRIGHT", tip, "TOPRIGHT", 0, 3) else box:SetPoint("TOPLEFT", tip, "BOTTOMLEFT", 0, -3) end
    box:Show()
    return true
end

-- the item of the tooltip on screen: the one under the mouse, or the one opened from a chat link
local function Current()
    for _, tip in ipairs({ GameTooltip, ItemRefTooltip }) do
        if tip and tip.IsShown and tip:IsShown() and tip.GetItem then
            local _, link = ns.Call(tip.GetItem, tip)
            link = ns.Plain(link)
            if type(link) == "string" then return tip, link end
        end
    end
end
local shown, warming
function ns.AltRanks()
    local tip, link
    if ns.ready and ns.P().altRanks and ns.Call(IsAltKeyDown) then tip, link = Current() end
    if not tip then warming = false; if box then box:Hide() end shown = nil; return end
    if shown == tip:GetName() .. link and box and box:IsShown() then return end
    local it = ns.ItemOf(link)
    warming = it ~= nil and not ns.Warm(it)
    if warming then if box then box:Hide() end return end
    shown = tip:GetName() .. link
    if not ns.ShowRanks(link, tip) and box then box:Hide() end
end
local ticker = CreateFrame("Frame")
local wait = 0
ticker:Hide()
ticker:SetScript("OnUpdate", function(self, elapsed)     -- only while Alt is held: the mouse moves to another item, or leaves
    wait = wait + elapsed
    if wait < 0.1 and not warming then return end
    wait = 0
    ns.Safe("ranks", ns.AltRanks)
    if not ns.Call(IsAltKeyDown) then self:Hide() end
end)
ns.On("MODIFIER_STATE_CHANGED", function(key)
    if key ~= "LALT" and key ~= "RALT" then return end
    ns.Safe("ranks", ns.AltRanks)
    ticker:SetShown(ns.Call(IsAltKeyDown) and true or false)
end)
