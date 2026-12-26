-- FreeBiS - the EP weights page: the weights in use on the left, the three steps to renew them with WoWSims on the right.

local ADDON, ns = ...
local C = ns.C
local LEFT, ROW = 226, 26
local rows, weights, ui = nil, nil, {}
local message, good

function ns.Box(parent, w, size)
    local e = CreateFrame("EditBox", nil, parent)
    e:SetSize(w, 26)
    e:SetAutoFocus(false)
    LibStub("LibFreeUI-1.0").SetFont(e, size or 12)
    e:SetTextColor(C.ink[1], C.ink[2], C.ink[3], 1)
    e:SetTextInsets(8, 8, 0, 0)
    ns.Fill(e, C.control, 0.5):SetAllPoints()
    ns.Border(e, C.line)
    e:SetScript("OnEscapePressed", e.ClearFocus)
    return e
end
local Box = ns.Box
local function Row(parent)
    local r = CreateFrame("Frame", nil, parent)
    ns.Rule(r, "BOTTOM")
    r.name = ns.Text(r, 12, C.dim); r.name:SetPoint("LEFT", 10, 0)
    r.box = Box(r, 62); r.box:SetHeight(20); r.box:SetPoint("RIGHT", -10, 0); r.box:SetJustifyH("RIGHT")
    local function keep(self)
        local v = tonumber((self:GetText() or ""):gsub(",", "."), 10)
        if v and v ~= r.value and v >= 0 and v < 1000 then ns.SetWeight(ns.View(), r.stat, v) else self:SetText(r.shown or "") end
    end
    r.box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    r.box:SetScript("OnEditFocusLost", keep)
    return r
end

function ns.Step(parent, n, y)
    local b = CreateFrame("Frame", nil, parent)
    b:SetSize(20, 20); b:SetPoint("TOPLEFT", 14, y)
    ns.Fill(b, C.control):SetAllPoints()
    local t = ns.Text(b, 12, C.ink, "CENTER"); t:SetPoint("CENTER"); t:SetText(n)
    return b
end
local Step = ns.Step
-- the buttons of the site, in the order to click them, in the site's yellow so they are recognised there
local YELLOW = { 1, 0.945, 0.341 }
function ns.SiteButtons(parent, x, y, list)
    for i, s in ipairs(list) do
        local f = CreateFrame("Frame", nil, parent)
        f:SetPoint("TOPLEFT", x, y); f:SetHeight(22)
        if s.full then ns.Fill(f, YELLOW):SetAllPoints() else ns.Border(f, YELLOW) end
        if s.icon then
            local t = f:CreateTexture(nil, "ARTWORK"); t:SetTexture(ns.MEDIA .. s.icon); t:SetSize(14, 14); t:SetPoint("CENTER"); t:SetVertexColor(unpack(YELLOW)); f:SetWidth(26)
        else
            local t = ns.Text(f, 12, s.full and C.bg or YELLOW, "CENTER"); t:SetPoint("CENTER"); t:SetText(s[1]); f:SetWidth(t:GetStringWidth() + 14)
        end
        x = x + f:GetWidth()
        if i < #list then local a = ns.Text(parent, 12, C.muted, "CENTER"); a:SetPoint("CENTER", parent, "TOPLEFT", x + 8, y - 11); a:SetText(">"); x = x + 16 end
    end
end

local function Import(text)
    local b = ns.View()
    local n, why = ns.ImportPawn(b, text)
    good = n ~= nil
    message = n and ("%s updated. Top 3 changed on %d of %d slots."):format(b.name, n, #ns.SLOTS) or why
    ns.DrawWindow()
end

local function Build(f)
    local p = CreateFrame("Frame", nil, f); p:SetPoint("TOPLEFT"); p:SetPoint("BOTTOMLEFT"); p:SetWidth(LEFT); ns.Rule(p, "RIGHT")
    local h = CreateFrame("Frame", nil, p); h:SetPoint("TOPLEFT"); h:SetPoint("TOPRIGHT"); h:SetHeight(34); ns.Rule(h, "BOTTOM")
    ui.title = ns.Text(h, 13, C.ink); ui.title:SetPoint("LEFT", 10, 0)
    ui.reset = ns.Flat(h, "Reset", 12, function() message = nil; ns.ResetWeights(ns.View()) end); ui.reset:SetSize(46, 24); ui.reset:SetPoint("RIGHT", -4, 0)
    weights = ns.List(p); weights:SetPoint("TOPLEFT", 0, -34); weights:SetSize(LEFT - 1, 472 - 2 - 32 - 34)

    local r = CreateFrame("Frame", nil, f); r:SetPoint("TOPLEFT", LEFT, 0); r:SetPoint("BOTTOMRIGHT")
    local t = ns.Text(r, 14, C.ink); t:SetPoint("TOPLEFT", 14, -14); t:SetText("Update with WoWSims")
    ui.sub = ns.Text(r, 12, C.muted); ui.sub:SetPoint("TOPLEFT", 14, -34)
    Step(r, 1, -62)
    ui.link = Box(r, 228); ui.link:SetPoint("TOPLEFT", 42, -59)
    local function all(self) self:HighlightText() end
    ui.link:SetScript("OnEditFocusGained", function(self) self:HighlightText(); ui.keys:SetText("Ctrl+C, then paste it in your browser") end)
    ui.link:SetScript("OnEditFocusLost", function(self) self:HighlightText(0, 0); ui.keys:SetText("") end)
    ui.link:SetScript("OnMouseUp", all)
    ui.link:SetScript("OnTextChanged", function(self, user) if user then self:SetText(ui.url or ""); self:HighlightText() end end)
    ns.Button(r, "Select", 56, 26, true, function() ui.link:SetFocus(); ui.link:HighlightText() end):SetPoint("LEFT", ui.link, "RIGHT", 0, 0)
    ui.keys = ns.Text(r, 11, C.note); ui.keys:SetPoint("TOPLEFT", 42, -88)
    Step(r, 2, -106)
    ns.SiteButtons(r, 42, -105, { { "Import", full = true }, { icon = "scales" }, { "Calculate", full = true }, { icon = "copy" }, { "Pawn EP" } })
    ui.about = ns.Text(r, 11, C.muted); ui.about:SetPoint("TOPLEFT", 42, -132)
    Step(r, 3, -158)
    ui.paste = Box(r, 284); ui.paste:SetPoint("TOPLEFT", 42, -155)
    ui.ghost = ns.Text(ui.paste, 12, C.low); ui.ghost:SetPoint("LEFT", 8, 0); ui.ghost:SetText("Paste the Pawn EP text here (Ctrl+V)")
    ui.paste:SetScript("OnTextChanged", function(self)
        local s = self:GetText() or ""
        ui.ghost:SetShown(s == "")
        if s:find("%)%s*$") then self:SetText(""); self:ClearFocus(); Import(s) end
    end)
    ui.paste:SetScript("OnEnterPressed", function(self) local s = self:GetText() or ""; self:ClearFocus(); if s ~= "" then self:SetText(""); Import(s) end end)
    ui.say = ns.Text(r, 12, C.up); ui.say:SetPoint("TOPLEFT", 42, -188); ui.say:SetWordWrap(true); ui.say:SetWidth(290)

    local tip = ns.Text(r, 14, C.ink); tip:SetPoint("TOPLEFT", 14, -236); tip:SetText("Item tooltips")
    ui.mode = ns.Segments(r, { { "ALL", "All specs" }, { "UP", "Upgrades only" }, { "ONE", "This spec" } }, function() return ns.P().tooltipMode end,
        function(v) ns.P().tooltipMode = v; ns.Changed() end)
    ui.mode:SetPoint("TOPLEFT", 14, -258)
    local note = ns.Text(r, 11, C.muted); note:SetPoint("BOTTOMLEFT", 14, 12); note:SetWordWrap(true); note:SetWidth(320)
    ui.note = note
    ui.credit = "\nA gain is a share of the EP of your worn gear, not a share of damage."
end

local function Draw(b)
    local w = ns.Weights(b)
    ui.title:SetText(w == b and (b.trust == "low" and "Base weights, rough" or "Base weights") or w.from == "site" and "Your weights" or "Edited weights")
    ui.reset:SetShown(w ~= b)
    weights:Begin(b.key)
    local function line(stat, name, v)
        local r = weights:Row("w", ROW, Row)
        r.stat, r.value, r.shown = stat, v, ("%.3f"):format(v):gsub("0+$", ""):gsub("%.$", "")
        r.name:SetText(name)
        if not r.box:HasFocus() then r.box:SetText(r.shown) end
    end
    for _, s in ipairs(ns.STATS) do if (b.w[s[1]] or 0) ~= 0 or (w.w[s[1]] or 0) ~= 0 then line(s[1], s[2], w.w[s[1]] or 0) end end
    for _, s in ipairs(ns.HANDS) do if (b[s[1]] or 0) ~= 0 or (w[s[1]] or 0) ~= 0 then line(s[1], s[2], w[s[1]] or 0) end end
    weights:Finish()
    if ui.key ~= b.key then ui.key = b.key; if ui.drawn then message = nil end end
    ui.drawn = true
    ui.sub:SetText(b.name .. ", with the gear " .. (b == ns.Active() and "you wear now" or ns.EverWorn(b) and "last worn in this spec" or "you wear now"))
    ui.url = ns.SimLink(b) or b.sim == false and "WoWSims cannot simulate this spec" or "Switch to this spec to get its link"
    ui.about:SetText(b.pick and "Choose the " .. b.name .. " rotation on the site first: it opens on Arcane." or "Keep Rotation ticked. Calculate takes about 90 seconds.")
    if not ui.link:HasFocus() then ui.link:SetText(ui.url); if ui.link.SetCursorPosition then ui.link:SetCursorPosition(0) end end
    ui.say:SetText(message or ""); ns.Paint(ui.say, good and C.up or C.note)
    ui.note:SetText((b.source == "sixtysim" and "Base weights: SixtySim (sixtysim.com). Items: WoWSims Forever." or "Base weights, items and simulator: WoWSims Forever, wowsims.com/forever.") .. ui.credit)
    ui.mode:Refresh()
end

ns.AddPage("weights", "EP weights", { build = Build, draw = Draw })
