-- FreeBiS - the window: three tabs, the builds of the class on the right, one page. The class picture opens the other
-- classes, to look at only: ns.guest is the build looked at, and nothing of the player changes. 580 x 472, the same on every tab.

local ADDON, ns = ...
local C = ns.C
local W, H, HEAD, BAR = 580, 472, 32, 36
local frame, bar, pages, order, tabs, specs, kinds = nil, nil, {}, {}, {}, {}, {}
local current = "gear"

-- page = { build = function(frame), draw = function(build), bar = true when the filters show above it }
function ns.AddPage(key, label, page) page.label = label; pages[key] = page; order[#order + 1] = key end

local function Set(key) return function(v) ns.P()[key] = v; ns.Changed() end end
local function Get(key) return function() return ns.P()[key] end end

local function Build()
    frame = CreateFrame("Frame", "FreeBiSWindow", UIParent)
    ns.window = frame
    frame:SetSize(W, H)
    frame:SetFrameStrata("HIGH"); frame:SetToplevel(true); frame:SetClampedToScreen(true); frame:SetMovable(true); frame:EnableMouse(true)
    local pos = ns.P().pos.window
    if pos then frame:SetPoint(pos[1], UIParent, pos[1], pos[2], pos[3]) else frame:SetPoint("CENTER") end
    frame:Hide()
    tinsert(UISpecialFrames, "FreeBiSWindow")
    ns.Fill(frame, C.bg):SetAllPoints()
    ns.Border(frame, C.line)

    local head = CreateFrame("Frame", nil, frame)
    head:SetPoint("TOPLEFT", 1, -1); head:SetPoint("TOPRIGHT", -1, -1); head:SetHeight(HEAD)
    ns.Fill(head, C.panel):SetAllPoints(); ns.Rule(head, "BOTTOM")
    head:EnableMouse(true); head:RegisterForDrag("LeftButton")
    head:SetScript("OnDragStart", function() if not ns.P().locked then frame:StartMoving() end end)
    head:SetScript("OnDragStop", function()
        frame:StopMovingOrSizing()
        local point, _, _, x, y = frame:GetPoint(1)
        ns.P().pos.window = { point, x, y }
    end)
    local logo = head:CreateTexture(nil, "ARTWORK"); logo:SetTexture(ns.MEDIA .. "icon"); logo:SetSize(18, 18); logo:SetPoint("LEFT", 9, 0)
    local name = ns.Text(head, 14, C.ink); name:SetPoint("LEFT", logo, "RIGHT", 6, 0); name:SetText("FreeBiS")
    local x = 90
    for _, key in ipairs(order) do
        local t = ns.Flat(head, pages[key].label, 13, function() ns.Open(key) end)
        t:SetSize(t.label:GetStringWidth() + 20, HEAD); t:SetPoint("LEFT", x, 0)
        t.mark = ns.Fill(t, C.accent, 1, "OVERLAY"); t.mark:SetHeight(2); t.mark:SetPoint("BOTTOMLEFT"); t.mark:SetPoint("BOTTOMRIGHT")
        tabs[key] = t
        x = x + t:GetWidth()
    end
    local close = CreateFrame("Button", nil, head)
    close:SetSize(24, 24); close:SetPoint("RIGHT", -4, 0)
    local cross = close:CreateTexture(nil, "ARTWORK"); cross:SetTexture(ns.MEDIA .. "close"); cross:SetSize(11, 11); cross:SetPoint("CENTER"); cross:SetVertexColor(unpack(C.muted))
    close:SetScript("OnEnter", function() cross:SetVertexColor(unpack(C.ink)) end)
    close:SetScript("OnLeave", function() cross:SetVertexColor(unpack(C.muted)) end)
    close:SetScript("OnClick", function() frame:Hide() end)
    local options = ns.Flat(head, "Options", 13, function() ns.ToggleOptions() end)
    options:SetSize(options.label:GetStringWidth() + 14, HEAD); options:SetPoint("RIGHT", close, "LEFT", -2, 0)
    frame.specs = CreateFrame("Frame", nil, head)
    frame.specs:SetPoint("RIGHT", options, "LEFT", -6, 0); frame.specs:SetSize(1, HEAD)

    -- the class looked at, and the nine to choose from
    local function ClassButton(parent, size)
        local b = CreateFrame("Button", nil, parent)
        b:SetSize(size, size)
        b.tex = b:CreateTexture(nil, "ARTWORK"); b.tex:SetTexture("Interface\\TargetingFrame\\UI-Classes-Circles"); b.tex:SetPoint("TOPLEFT", 1, -1); b.tex:SetPoint("BOTTOMRIGHT", -1, 1)
        function b:Set(class) self.class = class; local t = CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[class]; if t then self.tex:SetTexCoord(unpack(t)) end end
        return b
    end
    frame.class = ClassButton(head, 24)
    ns.Says(frame.class, "Look at another class")
    local menu = CreateFrame("Frame", nil, frame)
    menu:SetSize(9 * 30 + 8, 38); menu:SetPoint("TOP", frame.class, "BOTTOM", 0, -4); menu:SetFrameLevel(frame:GetFrameLevel() + 40); menu:EnableMouse(true); menu:Hide()
    ns.Fill(menu, C.panel):SetAllPoints(); ns.Border(menu, C.line)
    for i, class in ipairs(ns.CLASSES) do
        local b = ClassButton(menu, 26); b:Set(class); b:SetPoint("LEFT", 6 + (i - 1) * 30, 0)
        ns.Says(b, ns.CLASS_NAME[class])
        b:SetScript("OnClick", function() menu:Hide(); ns.LookAt(class) end)
    end
    frame.menu = menu
    frame.class:SetScript("OnClick", function() menu:SetShown(not menu:IsShown()) end)
    frame:SetScript("OnHide", function() menu:Hide() end)

    bar = CreateFrame("Frame", nil, frame)
    bar:SetPoint("TOPLEFT", 1, -HEAD - 1); bar:SetPoint("TOPRIGHT", -1, -HEAD - 1); bar:SetHeight(BAR); ns.Rule(bar, "BOTTOM")
    bar.phase = ns.Segments(bar, { { "pre", "Pre-raid" }, { "raid", "With raids" }, { "list", "My list" } }, ns.Shown, ns.Show); bar.phase:SetPoint("LEFT", 9, 0)
    bar.scope = ns.Segments(bar, { { "top", "Top 3" }, { "all", "All" } }, Get("scope"), Set("scope")); bar.scope:SetPoint("LEFT", bar.phase, "RIGHT", 8, 0)
    bar.sort = ns.Segments(bar, { { "count", "Count" }, { "gain", "EP" } }, Get("sort"), Set("sort")); bar.sort:SetPoint("LEFT", bar.scope, "RIGHT", 8, 0)
    for i, k in ipairs(ns.KINDS) do
        local b = CreateFrame("Button", nil, bar)
        b:SetSize(24, 24); b:SetPoint("RIGHT", -8 - (#ns.KINDS - i) * 26, 0)
        b.tex = b:CreateTexture(nil, "ARTWORK"); b.tex:SetTexture(ns.MEDIA .. "k_" .. k[1]); b.tex:SetSize(14, 14); b.tex:SetPoint("CENTER")
        b:SetScript("OnClick", function() local src = ns.P().src; src[k[1]] = not src[k[1]]; ns.Changed() end)
        ns.Says(b, function() return k[2] .. (ns.P().src[k[1]] and "" or " (hidden)") end)
        kinds[k[1]] = b
    end
    bar.guest = ns.Text(bar, 12, C.muted); bar.guest:SetPoint("LEFT", bar.phase, "RIGHT", 12, 0)
    bar.back = ns.Button(bar, "Back to my class", 116, 24, false, function() ns.LookAt(nil) end); bar.back:SetPoint("RIGHT", -8, 0)
    local empty = ns.Text(frame, 14, C.dim, "CENTER"); empty:SetPoint("CENTER"); empty:SetWordWrap(true); empty:SetWidth(W - 80)
    frame.empty = empty
end

local function DrawSpecs(view)
    local list = ns.guest and ns.BuildsOf(view.class) or ns.Builds()
    for i, b in ipairs(list) do
        local s = specs[i]
        if not s then
            s = CreateFrame("Button", nil, frame.specs)
            s:SetSize(22, 22)
            s.tex = s:CreateTexture(nil, "ARTWORK"); s.tex:SetPoint("TOPLEFT", 1, -1); s.tex:SetPoint("BOTTOMRIGHT", -1, 1)
            ns.Border(s, C.line)
            s:SetScript("OnClick", function(self) if ns.guest then ns.guest = ns.BUILD[self.key]; ns.DrawWindow() else ns.view = self.key; ns.Changed() end end)
            ns.Says(s, function() return s.name .. (not ns.guest and s.key == (ns.Active() or {}).key and " (playing)" or "") end)
            specs[i] = s
        end
        s.key, s.name = b.key, b.name
        s:ClearAllPoints(); s:SetPoint("RIGHT", -(#list - i) * 26, 0); s:Show()
        ns.SetIcon(s.tex, ns.Icon(b.icon))
        local on = b.key == view.key
        s.tex:SetAlpha(on and 1 or 0.4)
        local c = on and C.accent or C.line
        ns.kit:BorderColor(s, c[1], c[2], c[3], 1)
    end
    for i = #list + 1, #specs do specs[i]:Hide() end
    frame.class:Set(view.class)
    frame.class:ClearAllPoints(); frame.class:SetPoint("RIGHT", frame.specs, "RIGHT", -#list * 26 - 5, 0)
end

function ns.DrawWindow()
    if not frame or not frame:IsShown() then return end
    frame:SetScale(ns.P().scale or 1)
    if ns.guest or ns.goalOpen then current = "gear" end
    local b, page = ns.guest or ns.View(), pages[current]
    for key, t in pairs(tabs) do local on = key == current and not ns.guest; t:On(on); t.mark:SetShown(on) end
    for key, p in pairs(pages) do if p.frame then p.frame:SetShown(b ~= nil and key == current) end end
    bar:SetShown(b ~= nil and page.bar == true)
    frame.empty:SetShown(b == nil)
    if not b then
        frame.empty:SetText("No stat weights for your class.")
        return
    end
    DrawSpecs(b)
    bar.phase:Refresh(); bar.scope:Refresh(); bar.sort:Refresh()
    local own = not ns.guest and ns.Shown() == "list"    -- the player's own list: whole, whatever the filters
    bar.scope:SetShown(current == "dungeons" and not own); bar.sort:SetShown(current == "dungeons")
    bar.guest:SetShown(ns.guest ~= nil); bar.back:SetShown(ns.guest ~= nil)
    if ns.guest then bar.guest:SetText(ns.ClassName(b.class) .. ", " .. b.name .. (b.trust == "low" and ", rough weights" or "")) end
    for k, i in pairs(kinds) do i:SetShown(ns.guest == nil and not own); i.tex:SetVertexColor(unpack(ns.P().src[k] and C.ink or C.low)) end
    if not page.frame then
        page.frame = CreateFrame("Frame", nil, frame)
        page.frame:SetPoint("TOPLEFT", 1, -HEAD - 1 - (page.bar and BAR or 0)); page.frame:SetPoint("BOTTOMRIGHT", -1, 1)
        page.ok = ns.Safe("build " .. current, page.build, page.frame)
    end
    if page.ok then ns.Safe("draw " .. current, page.draw, b) end
end

function ns.Open(key)
    if not frame then Build() end
    if key then ns.guest, ns.goalOpen = nil, nil end                       -- a tab, or a button of the addon, leads back to the player's own class
    current = key or current
    frame.menu:Hide()
    frame:Show()
    ns.DrawWindow()
end
-- looks at the first build of another class, or back at the player's own
function ns.LookAt(class, key)
    ns.guest = class and class ~= ns.Class() and (key and ns.BUILD[key] or ns.BuildsOf(class)[1]) or nil
    ns.DrawWindow()
end
function ns.WindowShown() return frame ~= nil and frame:IsShown() end
function ns.Toggle(key)
    if ns.WindowShown() and (not key or key == current) then frame:Hide() else ns.Open(key) end
end
function ns.ResetPlace() ns.P().pos = {}; if frame then frame:ClearAllPoints(); frame:SetPoint("CENTER") end end
ns.OnChange(function() ns.DrawWindow() end)

-- the names and pictures of items arrive a little after they are asked for: draw again once for a batch
local queued = false
function ns.Repaint()
    if queued then return end
    queued = true
    C_Timer.After(0.3, function() queued = false; ns.Safe("window", ns.DrawWindow) end)
end
