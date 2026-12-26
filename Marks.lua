-- FreeBiS - marks on items: in the bags (the game's or Free Bags) the rank or a green arrow, on the character sheet an
-- arrow where a better item waits in the bags. They sit in the bottom right corner, Free Bags writes the item level above.

local ADDON, ns = ...
local marks = {}                                         -- item button -> texture

local function Mark(btn, file, alpha)
    local t = marks[btn]
    if not file then if t then t:Hide() end return end
    if not t then
        t = btn:CreateTexture(nil, "OVERLAY", nil, 7)
        t:SetSize(13, 13); t:SetPoint("BOTTOMRIGHT", -1, 1)
        marks[btn] = t
    end
    t:SetTexture(ns.MEDIA .. file); t:SetAlpha(alpha or 1); t:Show()
end

-- what to show for an item in the bags: "rank1".."rank3" for the spec played ("goal": in the set aimed for), "up" for a gain (faded: for another spec only)
local cache = {}
function ns.MarkOf(link)
    local id = ns.ItemID(link)
    if not id then return nil end
    local c = cache[link]
    if c then return c[1], c[2] end
    local file, alpha
    local it, active = ns.ItemOf(link), ns.Active()
    if it and active and not ns.IsWorn(active, id) and ns.Wearable(it) then
        local best = ns.BestRead(active, it)
        if best and best.rank > 0 and (best.gain > ns.EPS or ns.Unscored(active, best.it) or ns.Goal(active)) then file = ns.Goal(active) and "goal" or "rank" .. best.rank
        elseif best and best.gain > ns.EPS then file = "up"
        else
            for _, b in ipairs(ns.Builds()) do
                local o = b ~= active and ns.EverWorn(b) and ns.Read(b, it)
                if o and (o.gain > ns.EPS or o.next and o.next.gain > ns.EPS) then file, alpha = "up", 0.5; break end
            end
        end
    end
    cache[link] = { file, alpha }
    return file, alpha
end

-- the bag and place of an item button, or nil when it is no bag button
local function Place(btn)
    if btn.fbBag then return btn.fbBag, btn.fbSlot end
    if btn.GetBagID and btn.GetID then
        local parent = btn.GetParent and btn:GetParent()
        local name = parent and parent.GetName and parent:GetName()
        if type(name) == "string" and name:find("^ContainerFrame") then return ns.Call(btn.GetBagID, btn), ns.Call(btn.GetID, btn) end
    end
end
local buttons = {}
local function Refresh(btn)
    local bag, slot = Place(btn)
    if not bag or not slot then return end
    buttons[btn] = true
    if not ns.ready or not ns.P().bagMarks then return Mark(btn) end
    local link = ns.Call(C_Container.GetContainerItemLink, bag, slot)
    if type(link) ~= "string" then return Mark(btn) end
    Mark(btn, ns.MarkOf(link))
end

-- the character sheet: a slot with something better in the bags for the spec played
local SHEET = { [1] = "Head", [2] = "Neck", [3] = "Shoulder", [5] = "Chest", [6] = "Waist", [7] = "Legs", [8] = "Feet", [9] = "Wrist", [10] = "Hands", [11] = "Finger0", [12] = "Finger1",
    [13] = "Trinket0", [14] = "Trinket1", [15] = "Back", [16] = "MainHand", [17] = "SecondaryHand", [18] = "Ranged" }
local function Better()
    local out, b = {}, ns.Active()
    if not b then return out end
    for bag = 0, NUM_BAG_SLOTS or 4 do
        for slot = 1, ns.Call(C_Container and C_Container.GetContainerNumSlots, bag) or 0 do
            local link = ns.Call(C_Container.GetContainerItemLink, bag, slot)
            local it = type(link) == "string" and ns.ItemOf(link)
            if it and not ns.IsWorn(b, it.id) then for _, s in ipairs(ns.SlotsOf(b, it)) do if ns.Gain(b, s, it) > ns.EPS then out[s] = true end end end
        end
    end
    return out
end
local function Sheet()
    if not (PaperDollFrame and PaperDollFrame:IsVisible()) then return end
    local on, b = ns.P().sheetMarks, ns.Active()
    local better = on and Better() or {}
    for inv, name in pairs(SHEET) do
        local btn = _G["Character" .. name .. "Slot"]
        if btn then
            local slot = ns.SLOT_OF_INV[inv]
            local id = b and ns.ItemID(ns.Gear(b)[inv])
            local rank = 0
            if on and id then for i, p in ipairs(ns.Picks(b, slot)) do if p == id then rank = i end end end
            -- of two rings or trinkets, the weaker one is the one to change
            local weak = b and ns.Worn(b, slot)[1]
            Mark(btn, on and better[slot] and (not weak or weak.id == id or #ns.SLOT[slot].inv == 1) and "up" or rank > 0 and (ns.Goal(b) and "goal" or "rank" .. rank) or nil)
        end
    end
end

local function All()
    cache = {}
    for btn in pairs(buttons) do if btn:IsVisible() then Refresh(btn) end end
    Sheet()
end
ns.OnChange(function() ns.Safe("marks", All) end)
-- both the game's bags and Free Bags give each button its quality border with this function, after they set its item
if type(SetItemButtonQuality) == "function" then hooksecurefunc("SetItemButtonQuality", function(btn) if type(btn) == "table" then ns.Safe("bag mark", Refresh, btn) end end) end
ns.On("PLAYER_LOGIN", function() if PaperDollFrame then PaperDollFrame:HookScript("OnShow", function() ns.Safe("sheet", Sheet) end) end end)
