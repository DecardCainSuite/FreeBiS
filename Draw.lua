-- FreeBiS - drawing: the few colours of the addon and the small parts its windows share.

local ADDON, ns = ...
local UI = LibStub("LibFreeUI-1.0")
local MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\Media\\"
local WHITE = "Interface\\Buttons\\WHITE8x8"
ns.MEDIA = MEDIA

-- greys of the Free addons; one orange, kept for what is chosen
local C = {
    bg = { 0.071, 0.075, 0.086 }, panel = { 0.098, 0.106, 0.118 }, control = { 0.145, 0.153, 0.169 }, line = { 0.169, 0.180, 0.204 },
    low = { 0.337, 0.357, 0.400 }, muted = { 0.530, 0.549, 0.596 }, dim = { 0.663, 0.678, 0.718 }, ink = { 0.902, 0.910, 0.925 },
    accent = { 0.850, 0.550, 0.353 }, up = { 0.447, 0.737, 0.447 }, note = { 0.788, 0.663, 0.416 },
}
ns.C = C
local QUALITY = { [0] = { 0.60, 0.60, 0.60 }, { 0.90, 0.90, 0.90 }, { 0.36, 0.76, 0.36 }, { 0.42, 0.62, 0.86 }, { 0.72, 0.49, 0.89 }, { 0.92, 0.56, 0.22 } }
function ns.QualityColor(q) return QUALITY[q] or QUALITY[1] end
ns.kit = UI:New({ name = "FreeBiSWindow", title = "FreeBiS", addon = ADDON, circle = MEDIA .. "circle", w = 580, h = 472 })

function ns.Hex(c) return ("|cff%02x%02x%02x"):format(c[1] * 255 + 0.5, c[2] * 255 + 0.5, c[3] * 255 + 0.5) end
function ns.Fill(parent, color, alpha, layer, sub)
    local t = parent:CreateTexture(nil, layer or "BACKGROUND", nil, sub or 0)
    t:SetTexture(WHITE)
    t:SetVertexColor(color[1], color[2], color[3], alpha or 1)
    return t
end
function ns.Text(parent, size, color, justify)
    local fs = ns.kit:Text(parent, size, { color[1], color[2], color[3], 1 })
    fs:SetJustifyH(justify or "LEFT")
    fs:SetWordWrap(false)
    return fs
end
function ns.Paint(fs, color) fs:SetTextColor(color[1], color[2], color[3], 1) end
-- an icon of the game without its grey rim
function ns.SetIcon(t, path)
    t:SetTexture(path)
    t:SetTexCoord(0.07, 0.93, 0.07, 0.93)
end
function ns.Icon(name) return "Interface\\Icons\\" .. name end
function ns.Border(f, color, alpha)
    ns.kit:Border(f, 1)
    ns.kit:BorderColor(f, color[1], color[2], color[3], alpha or 1)
end
function ns.Rule(parent, where)                          -- a line along a side of a frame
    local t = ns.Fill(parent, C.line, 1, "BORDER")
    if where == "RIGHT" or where == "LEFT" then t:SetPoint("TOP" .. where); t:SetPoint("BOTTOM" .. where); t:SetWidth(1)
    else t:SetPoint(where .. "LEFT"); t:SetPoint(where .. "RIGHT"); t:SetHeight(1) end
    return t
end

-- a flat button: grey text, lighter under the mouse; b:On(true) keeps it lit
function ns.Flat(parent, text, size, onClick)
    local b = CreateFrame("Button", nil, parent)
    b.label = ns.Text(b, size or 13, C.dim); b.label:SetPoint("CENTER"); b.label:SetText(text or "")
    b:SetScript("OnEnter", function(self) ns.Paint(self.label, C.ink) end)
    b:SetScript("OnLeave", function(self) ns.Paint(self.label, self.on and C.ink or C.dim) end)
    b:SetScript("OnClick", onClick)
    function b:On(v) self.on = v; ns.Paint(self.label, v and C.ink or C.dim) end
    return b
end
-- a button with a background
function ns.Button(parent, text, w, h, primary, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(w, h)
    b.back = ns.Fill(b, primary and C.accent or C.control); b.back:SetAllPoints()
    b.label = ns.Text(b, 13, primary and C.bg or C.ink, "CENTER"); b.label:SetPoint("CENTER"); b.label:SetText(text)
    b:SetScript("OnEnter", function(self) self.back:SetAlpha(0.85) end)
    b:SetScript("OnLeave", function(self) self.back:SetAlpha(1) end)
    b:SetScript("OnClick", onClick)
    return b
end
-- one choice among a few, side by side: { { value, label }, ... }
function ns.Segments(parent, items, get, set)
    local f = CreateFrame("Frame", nil, parent)
    f:SetHeight(24)
    ns.Fill(f, C.bg):SetAllPoints(); ns.Border(f, C.line)
    local x, list = 1, {}
    for i, it in ipairs(items) do
        local b = ns.Flat(f, it[2], 12, function() set(it[1]) end)
        b:SetSize(b.label:GetStringWidth() + 18, 22); b:SetPoint("LEFT", x, 0)
        b.back = ns.Fill(b, C.control); b.back:SetAllPoints()
        x = x + b:GetWidth()
        list[i] = b
    end
    f:SetWidth(x + 1)
    function f:Refresh() local v = get(); for i, it in ipairs(items) do list[i]:On(it[1] == v); list[i].back:SetShown(it[1] == v) end end
    return f
end
-- a small tooltip with one line of text
function ns.Says(f, text)
    f:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(type(text) == "function" and text() or text, 1, 1, 1)
        GameTooltip:Show()
    end)
    f:HookScript("OnLeave", function() GameTooltip:Hide() end)
end

-- ------------------------------------------------------------ items
-- the game's tooltip of an item, outside of our window, with what is worn beside it
function ns.ShowItem(owner, id, link)
    local box = owner.window or ns.window or owner
    GameTooltip:SetOwner(owner, "ANCHOR_NONE")
    GameTooltip:ClearAllPoints()
    local left = (box:GetLeft() or 0) * box:GetEffectiveScale() > (UIParent:GetWidth() or 0) * UIParent:GetEffectiveScale() / 2
    if left then GameTooltip:SetPoint("TOPRIGHT", box, "TOPLEFT", -4, 0) else GameTooltip:SetPoint("TOPLEFT", box, "TOPRIGHT", 4, 0) end
    if not pcall(GameTooltip.SetHyperlink, GameTooltip, link or "item:" .. id) then GameTooltip:Hide(); return end
    if ns.P().compareWorn and GameTooltip_ShowCompareItem then pcall(GameTooltip_ShowCompareItem, GameTooltip) end
    GameTooltip:Show()
end
function ns.HideItem()
    GameTooltip:Hide()
    if GameTooltip_HideShoppingTooltips then pcall(GameTooltip_HideShoppingTooltips, GameTooltip) end
end
-- an item's picture with a border in its quality: i:Set(item, link); i:Set(nil) leaves an empty square
function ns.ItemIcon(parent, size)
    local i = CreateFrame("Button", nil, parent)
    i:SetSize(size, size)
    ns.Fill(i, C.control, 0.6):SetAllPoints()
    i.tex = i:CreateTexture(nil, "ARTWORK"); i.tex:SetPoint("TOPLEFT", 1, -1); i.tex:SetPoint("BOTTOMRIGHT", -1, 1)
    ns.Border(i, C.line)
    i.check = i:CreateTexture(nil, "OVERLAY"); i.check:SetTexture(MEDIA .. "check"); i.check:SetSize(size * 0.55, size * 0.55)
    i.check:SetPoint("BOTTOMRIGHT", 1, -1); i.check:SetVertexColor(unpack(C.up)); i.check:Hide()
    function i:Set(it, link, owned, faded)
        self.it, self.link = it, link or it and it.link
        self.tex:SetShown(it ~= nil)
        self.check:SetShown(it ~= nil and owned == true)
        if it then
            local _, icon = ns.Look(it)
            ns.SetIcon(self.tex, icon)
            local c = ns.QualityColor(it.quality)
            ns.kit:BorderColor(self, c[1], c[2], c[3], faded and 0.35 or 1)
            self.tex:SetAlpha(faded and 0.35 or 1)
        else ns.kit:BorderColor(self, C.line[1], C.line[2], C.line[3], 1) end
    end
    i:SetScript("OnEnter", function(self) if self.it then ns.ShowItem(self, self.it.id, self.link) end end)
    i:SetScript("OnLeave", ns.HideItem)
    i:SetScript("OnClick", function(self)
        if not self.it then return end
        local _, _, _, link = ns.Look(self.it)
        if (self.link or link) and IsModifiedClick and IsModifiedClick() and HandleModifiedItemClick then HandleModifiedItemClick(self.link or link)
        elseif self.click then self.click(self) end
    end)
    return i
end
-- the small square before a gain: the rank in the top 3, or a target when a set is aimed for
function ns.Badge(b, rank) return MEDIA .. (ns.Goal(b) and "goal" or "rank" .. rank) end
-- what EP leaves out of an item for a build, in few words: { "proc", "set" }. What the simulator measured is counted
local MEASURED = { proc = true, use = true, effect = true }
function ns.LeftOut(b, it)
    if not it.fx or ns.Unscored(b, it) then return it.miss end
    local out = {}
    for _, m in ipairs(it.miss) do if not MEASURED[m] then out[#out + 1] = m end end
    return out
end
function ns.Missing(b, it) local m = ns.LeftOut(b, it); return #m > 0 and ns.Hex(C.note) .. table.concat(m, ", ") .. "|r " or "" end

-- one item: picture, rank, name with a line under it, gain. r:Set(entry, sub, build)
function ns.ItemRow(parent, h)
    local r = CreateFrame("Frame", nil, parent)
    r:SetHeight(h)
    r.icon = ns.ItemIcon(r, 26); r.icon:SetPoint("LEFT", 10, 0)
    r.rank = ns.Text(r, 13, C.dim, "CENTER"); r.rank:SetPoint("CENTER", r, "LEFT", 47, 0)
    r.aim = r:CreateTexture(nil, "ARTWORK"); r.aim:SetTexture(MEDIA .. "goal"); r.aim:SetSize(13, 13); r.aim:SetPoint("CENTER", r, "LEFT", 47, 0); r.aim:Hide()
    r.gain = ns.Text(r, 13, C.up, "RIGHT"); r.gain:SetPoint("RIGHT", -10, 0); r.gain:SetWidth(50)
    r.name = ns.Text(r, 13, C.ink); r.name:SetPoint("TOPLEFT", 60, -(h / 2 - 15))
    r.sub = ns.Text(r, 11, C.muted); r.sub:SetPoint("TOPLEFT", r.name, "BOTTOMLEFT", 0, -1)
    function r:Set(e, sub)
        self.icon:Set(e.it)
        local w = math.max(40, self:GetWidth() - 124)
        self.name:SetWidth(w); self.sub:SetWidth(w)
        local name = ns.Look(e.it)
        self.name:SetText(name); ns.Paint(self.name, ns.QualityColor(e.it.quality))
        self.sub:SetText(ns.Missing(e.b, e.it) .. (sub or ""))
        self.aim:SetShown(e.goal == true)
        self.rank:SetText(not e.goal and e.rank and e.rank > 0 and e.rank or ""); ns.Paint(self.rank, e.rank == 1 and C.accent or C.dim)
        self.gain:SetText(ns.GainText(e.b, e.it, e.gain)); ns.Paint(self.gain, e.gain > ns.EPS and C.up or C.muted)
    end
    return r
end

-- ------------------------------------------------------------ a list that scrolls with the wheel; its rows are made once and used again
function ns.List(parent)
    local s = CreateFrame("ScrollFrame", nil, parent)
    local body = CreateFrame("Frame", nil, s)
    body:SetPoint("TOPLEFT"); body:SetSize(1, 1)
    s:SetScrollChild(body)
    local bar = ns.Fill(s, C.low, 1, "OVERLAY"); bar:SetWidth(2); bar:Hide()
    local pools, used, y, at = {}, {}, 0, 0
    local function place()
        local h = s:GetHeight() or 0
        local most = math.max(0, y - h)
        at = math.max(0, math.min(at, most))
        s:SetVerticalScroll(at)
        bar:SetShown(most > 0)
        if most > 0 then
            local size = math.max(18, h * h / y)
            bar:SetHeight(size); bar:ClearAllPoints(); bar:SetPoint("TOPRIGHT", s, "TOPRIGHT", -1, -(h - size) * at / most)
        end
    end
    s:EnableMouseWheel(true)
    s:SetScript("OnMouseWheel", function(_, d) at = at - d * 42; place() end)
    function s:Begin(key) if key ~= self.key then at = 0; self.key = key end y = 0; for k in pairs(pools) do used[k] = 0 end end
    function s:To(r) at = r.top or 0; place() end         -- brings a row to the top
    function s:Row(kind, h, make)
        pools[kind] = pools[kind] or {}
        local n = (used[kind] or 0) + 1
        used[kind] = n
        local r = pools[kind][n]
        if not r then r = make(body); pools[kind][n] = r end
        r:ClearAllPoints(); r:SetPoint("TOPLEFT", 0, -y); r:SetSize(self:GetWidth(), h); r:Show()
        r.top = y
        y = y + h
        return r
    end
    function s:Finish()
        for k, list in pairs(pools) do for i = (used[k] or 0) + 1, #list do list[i]:Hide() end end
        body:SetSize(math.max(1, self:GetWidth()), math.max(1, y))
        place()
    end
    return s
end
