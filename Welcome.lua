-- FreeBiS - the first login of a character: the base weights are ready, and WoWSims can tune them to the gear worn.

local ADDON, ns = ...
local C = ns.C
local box

function ns.Welcome()
    if not box then
        box = CreateFrame("Frame", "FreeBiSWelcome", UIParent)
        box:SetSize(330, 170); box:SetPoint("CENTER", 0, 120); box:SetFrameStrata("DIALOG"); box:EnableMouse(true)
        ns.Fill(box, C.bg):SetAllPoints(); ns.Border(box, C.line)
        local logo = box:CreateTexture(nil, "ARTWORK"); logo:SetTexture(ns.MEDIA .. "icon"); logo:SetSize(18, 18); logo:SetPoint("TOPLEFT", 14, -12)
        local name = ns.Text(box, 14, C.ink); name:SetPoint("LEFT", logo, "RIGHT", 7, 0); name:SetText("FreeBiS")
        local t = ns.Text(box, 15, C.ink); t:SetPoint("TOPLEFT", 14, -46); t:SetText("Base weights are ready")
        box.sub = ns.Text(box, 12, C.muted); box.sub:SetPoint("TOPLEFT", 14, -67)
        ns.Button(box, "Update with WoWSims", 302, 28, true, function() box:Hide(); ns.Open("weights") end):SetPoint("TOPLEFT", 14, -92)
        ns.Button(box, "Later", 149, 26, false, function() box:Hide() end):SetPoint("TOPLEFT", 14, -128)
        ns.Button(box, "Open FreeBiS", 149, 26, false, function() box:Hide(); ns.Open("gear") end):SetPoint("TOPRIGHT", -14, -128)
    end
    box.sub:SetText((ns.Active() or {}).name .. ". Tune them to the gear you wear now?")
    box:Show()
end
local function First()
    local c = ns.Char()
    if c.welcomed or not ns.P().welcome or not ns.Active() or (ns.Call(UnitLevel, "player") or 0) < 45 then return end
    if ns.Call(InCombatLockdown) or ns.Call(IsInInstance) then C_Timer.After(60, First) return end
    c.welcomed = true
    ns.Safe("welcome", ns.Welcome)
end
ns.On("PLAYER_LOGIN", function() C_Timer.After(5, First) end)
