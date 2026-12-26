-- FreeBiS - the strip under an item to roll on: the rank and the gain for each spec. It sits inside Free Chat's roll
-- windows, between the item and the rolls, or under the game's own roll windows when Free Chat does not replace them.

local ADDON, ns = ...
local C = ns.C
local H = 26

-- draws the strip for an item in a frame; false when the item is no gear for this class
local function Strip(parent)
    local s = CreateFrame("Frame", nil, parent)
    s:SetHeight(H)
    ns.Fill(s, C.bg, 0.95):SetAllPoints(); ns.Border(s, { 0, 0, 0 })
    s.cells = {}
    function s:Set(link, width)
        local it = ns.ItemOf(link)
        if not it or not ns.Wearable(it) or not ns.P().loot then self:Hide(); return false end
        local list = ns.Builds()
        local w = width / #list
        self:SetWidth(width)
        for i, b in ipairs(list) do
            local c = self.cells[i]
            if not c then
                c = CreateFrame("Frame", nil, self)
                c.icon = c:CreateTexture(nil, "ARTWORK"); c.icon:SetSize(15, 15); c.icon:SetPoint("LEFT", 5, 0)
                c.rank = c:CreateTexture(nil, "OVERLAY"); c.rank:SetSize(12, 12); c.rank:SetPoint("LEFT", 23, 0)
                c.gain = ns.Text(c, 12, C.up, "RIGHT"); c.gain:SetPoint("RIGHT", -4, 0)
                c.line = ns.Rule(c, "LEFT")
                self.cells[i] = c
            end
            c:ClearAllPoints(); c:SetPoint("LEFT", (i - 1) * w, 0); c:SetSize(w, H); c:Show()
            c.line:SetShown(i > 1)
            ns.SetIcon(c.icon, ns.Icon(b.icon))
            -- narrow cells: the rank sits on the corner of the picture
            c.rank:ClearAllPoints()
            if w < 70 then c.rank:SetSize(10, 10); c.rank:SetPoint("CENTER", c.icon, "BOTTOMRIGHT", 0, 1) else c.rank:SetSize(12, 12); c.rank:SetPoint("LEFT", 23, 0) end
            local best = ns.BestRead(b, it)
            c.rank:SetShown(best ~= nil and best.rank > 0)
            if best and best.rank > 0 then c.rank:SetTexture(ns.Badge(b, best.rank)) end
            local good = best and best.gain > ns.EPS
            c.gain:SetText(best and ns.GainText(b, best.it, best.gain) or "-")
            ns.Paint(c.gain, good and C.up or C.muted)
            c.icon:SetAlpha((good or best and ns.Unscored(b, best.it)) and 1 or 0.45)
        end
        for i = #list + 1, #self.cells do self.cells[i]:Hide() end
        self:Show()
        return true
    end
    return s
end

-- Free Chat asks for the strip of each window it opens: returns the height used, or nil for nothing
local mine = {}
local function ForFreeChat(host, link, width)
    if not ns.ready or #ns.Builds() == 0 then return nil end
    local s = mine[host]
    if not s then s = Strip(host); s:SetPoint("TOPLEFT"); mine[host] = s end
    return s:Set(link, width) and H or nil
end

-- the game's own roll windows
local native = {}
local function ForGame()
    for i = 1, 4 do
        local f = _G["GroupLootFrame" .. i]
        if f and f:IsShown() and f.rollID then
            local link = ns.Call(GetLootRollItemLink, f.rollID)
            local s = native[f]
            if not s then s = Strip(f); s:SetPoint("TOP", f, "BOTTOM", 0, 6); native[f] = s end
            if type(link) == "string" then s:Set(link, math.max(240, (f:GetWidth() or 260) - 10)) else s:Hide() end
        end
    end
end

ns.On("PLAYER_LOGIN", function()
    local host = _G.FreeChatItemRolls
    if host and host.Register then host.Register("FreeBiS", function(...) local h; ns.Safe("loot strip", function(...) h = ForFreeChat(...) end, ...); return h end) end
end)
ns.On("START_LOOT_ROLL", function() C_Timer.After(0, function() ns.Safe("loot strip", ForGame) end) end)
ns.OnChange(function()
    if _G.FreeChatItemRolls and FreeChatItemRolls.Refresh then FreeChatItemRolls.Refresh() end
    ForGame()
end)

-- an example, to see it without a dungeon
local demo
function ns.LootDemo()
    local b = ns.Active()
    if not b then return end
    if not demo then
        demo = CreateFrame("Frame", "FreeBiSLootDemo", UIParent)
        demo.window = demo
        demo:SetSize(300, 78); demo:SetPoint("CENTER", 0, 180); demo:SetFrameStrata("DIALOG"); demo:EnableMouse(true)
        ns.Fill(demo, C.bg, 0.95):SetAllPoints(); ns.Border(demo, C.line)
        demo.icon = ns.ItemIcon(demo, 34); demo.icon.window = demo; demo.icon:SetPoint("TOPLEFT", 8, -8)
        demo.name = ns.Text(demo, 13, C.ink); demo.name:SetPoint("TOPLEFT", 50, -10)
        demo.sub = ns.Text(demo, 11, C.muted); demo.sub:SetPoint("TOPLEFT", 50, -27); demo.sub:SetText("Example. Click to close")
        demo.strip = Strip(demo); demo.strip:SetPoint("BOTTOMLEFT")
        demo:SetScript("OnMouseUp", function(self) self:Hide() end)
    end
    local top = ns.Pool(b, "head")[1]
    local it = b.class == "ROGUE" and ns.Item(16707) or top and top.it
    if not it then return end
    demo.icon:Set(it)
    demo.name:SetText((ns.Look(it))); ns.Paint(demo.name, ns.QualityColor(it.quality))
    demo.strip:Set("item:" .. it.id, 300)
    demo:Show()
end
