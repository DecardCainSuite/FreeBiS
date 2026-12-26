-- FreeBiS - the box at the entrance of a dungeon: what is left to get there. It leaves on its own, or with a click.

local ADDON, ns = ...
local C = ns.C
local W, ROWS, ROW = 270, 6, 36
local box, rows = nil, {}

-- the dungeons of the place the player is in: wings of one place are shown together
function ns.HereDungeons()
    local name, kind, _, _, _, _, _, map = ns.Call(GetInstanceInfo)
    if kind ~= "party" and kind ~= "raid" then return nil end
    local out = {}
    for key, d in pairs(ns.DUNGEONS) do if d.map > 0 and d.map == map or d.name == name then out[key] = true end end
    if not next(out) and type(name) == "string" then         -- "Stratholme - Main Gate" and the like
        for key, d in pairs(ns.DUNGEONS) do if name:find(d.name, 1, true) or d.name:find(name, 1, true) then out[key] = true end end
    end
    return next(out) and out or nil, name
end

local function Build()
    box = CreateFrame("Frame", "FreeBiSEntrance", UIParent)
    box.window = box
    box:SetSize(W, 100); box:SetFrameStrata("MEDIUM"); box:SetClampedToScreen(true); box:SetMovable(true); box:EnableMouse(true)
    ns.Fill(box, C.bg, 0.95):SetAllPoints(); ns.Border(box, C.line)
    local head = CreateFrame("Button", nil, box)
    head:SetPoint("TOPLEFT", 1, -1); head:SetPoint("TOPRIGHT", -1, -1); head:SetHeight(28)
    ns.Fill(head, C.panel):SetAllPoints(); ns.Rule(head, "BOTTOM")
    local logo = head:CreateTexture(nil, "ARTWORK"); logo:SetTexture(ns.MEDIA .. "icon"); logo:SetSize(16, 16); logo:SetPoint("LEFT", 9, 0)
    box.gain = ns.Text(head, 13, C.up, "RIGHT"); box.gain:SetPoint("RIGHT", -28, 0)
    box.name = ns.Text(head, 13, C.ink); box.name:SetPoint("LEFT", logo, "RIGHT", 7, 0); box.name:SetPoint("RIGHT", box.gain, "LEFT", -6, 0)
    head:RegisterForDrag("LeftButton")
    head:SetScript("OnDragStart", function() if not ns.P().locked then box:StartMoving() end end)
    head:SetScript("OnDragStop", function()
        box:StopMovingOrSizing()
        local point, _, _, x, y = box:GetPoint(1)
        ns.P().pos.entrance = { point, x, y }
    end)
    head:SetScript("OnClick", function() if box.key then ns.ShowDungeon(box.key) end end)
    local close = CreateFrame("Button", nil, head); close:SetSize(24, 24); close:SetPoint("RIGHT", -2, 0)
    local cross = close:CreateTexture(nil, "ARTWORK"); cross:SetTexture(ns.MEDIA .. "close"); cross:SetSize(10, 10); cross:SetPoint("CENTER"); cross:SetVertexColor(unpack(C.muted))
    close:SetScript("OnClick", function() box:Hide() end)
    for i = 1, ROWS do
        rows[i] = ns.ItemRow(box, ROW)
        rows[i].window = box
        rows[i].icon.window = box
        rows[i]:SetPoint("TOPLEFT", 1, -30 - (i - 1) * ROW); rows[i]:SetPoint("RIGHT", -1, 0)
    end
    -- stays while the mouse is on it
    box:SetScript("OnUpdate", function(self, dt)
        if self.left and not self:IsMouseOver() then self.left = self.left - dt; if self.left <= 0 then self:Hide() end end
    end)
    box:Hide()
end

function ns.ShowEntrance(keys, name)
    local b = ns.Active()
    if not b then return end
    local items, seen, gain, first = {}, {}, 0, nil
    for _, d in ipairs(ns.Dungeons(b).list) do
        if keys[d.key] then
            first = first or d.key
            gain = gain + d.gain
            for _, bo in ipairs(d.bosses) do for _, x in ipairs(bo.items) do if not seen[x.e.it.id] then seen[x.e.it.id] = true; items[#items + 1] = { e = x.e, boss = bo.name } end end end
        end
    end
    if #items == 0 then if box then box:Hide() end return end
    table.sort(items, function(x, y)
        local rx, ry = x.e.rank > 0 and x.e.rank or 9, y.e.rank > 0 and y.e.rank or 9
        if rx ~= ry then return rx < ry end
        if x.e.gain ~= y.e.gain then return x.e.gain > y.e.gain end
        return x.e.it.id < y.e.it.id
    end)
    if not box then Build() end
    local pos = ns.P().pos.entrance
    box:ClearAllPoints()
    if pos then box:SetPoint(pos[1], UIParent, pos[1], pos[2], pos[3]) else box:SetPoint("RIGHT", -16, 120) end
    box.key = first
    box.name:SetText(name or ns.DUNGEONS[first].name)
    -- wings share slots, so their gains do not add up: the total is only shown for one dungeon
    local n = 0
    for _ in pairs(keys) do n = n + 1 end
    box.gain:SetText(n == 1 and ns.Percent(gain) or #items)
    for i, r in ipairs(rows) do
        local x = items[i]
        r:SetShown(x ~= nil)
        if x then r:Set(x.e, x.boss) end
    end
    box:SetHeight(32 + math.min(#items, ROWS) * ROW)
    box.left = ns.P().entranceTime
    box:Show()
end
function ns.EntranceDemo() ns.ShowEntrance({ scholo = true }, "Scholomance") end

local last
local function Check()
    local keys, name = ns.HereDungeons()
    if not keys then last = nil; if box then box:Hide() end return end
    if last == name then return end
    last = name
    if ns.P().entrance then ns.ShowEntrance(keys, name) end
end
ns.On("PLAYER_ENTERING_WORLD", function() C_Timer.After(3, function() ns.Safe("entrance", Check) end) end)
ns.On("PLAYER_REGEN_DISABLED", function() if box then box:Hide() end end)
