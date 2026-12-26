-- FreeBiS: the game's API for this addon with a made-up character, then the scenes. NAMES comes from tests/names.lua.
-- icons of recent items that the item list leaves out (the game gives them), for the pictures only
for id, icon in pairs({ [250599] = "inv_helmet_22", [250617] = "inv_axe_04", [250619] = "inv_spear_05", [252483] = "inv_chest_leather_08", [252485] = "inv_helmet_31", [273904] = "inv_pant_cloth_raidmagehyjalc60_d_01", [273905] = "inv_glove_cloth_raidmagehyjalc60_d_01", [273906] = "inv_shoulder_cloth_raidmagehyjalc60_d_01", [273907] = "inv_boot_cloth_raidmagehyjalc60_d_01", [273909] = "inv_glove_plate_raidpaladinhyjalc60_d_01", [273910] = "inv_shoulder_plate_raidpaladinhyjalc60_d_01", [273928] = "inv_pant_leather_raidroguehyjalc60_d_01", [273929] = "inv_glove_leather_raidroguehyjalc60_d_01", [273930] = "inv_shoulder_leather_raidroguehyjalc60_d_01", [273931] = "inv_boot_leather_raidroguehyjalc60_d_01", [274420] = "inv_staff_51", [278308] = "inv_belt_leather_raidroguehyjalc60_d_01", [278319] = "inv_pants_10", [278427] = "inv_mace_2h_raidhyjalc60_d_01", [278477] = "inv_staff_2h_raidhyjalc60_d_01", [278488] = "inv_helm_armor_wildkingc60_d_01", [278499] = "inv_bracer_mail_raidshamanhyjalc60_d_01", [278539] = "inv_cape_cloth_raidmagehyjalc60_d_01", [278607] = "inv_shoulder_05", [278664] = "inv_staff_2h_raidbarrowc60_d_01", [278669] = "inv_axe_2h_raidbarrowc60_d_01", [278935] = "inv_chest_fur", [278962] = "inv_cape_mail_raidhunterhyjalc60_d_01", [278977] = "inv_bracer_leather_raiddruidhyjalc60_d_01", [278988] = "inv_glove_leather_skybornec60_b_01", [280012] = "inv_sword_35", [280020] = "inv_weapon_rifle_04", [280022] = "inv_sword_33", [280029] = "inv_axe_09", [280056] = "inv_weapon_halberd_10", [280057] = "inv_chest_cloth_25", [280059] = "inv_spear_08", [280061] = "inv_bracer_08", [280068] = "inv_misc_monsterclaw_01", [280072] = "inv_helmet_52", [280076] = "inv_helmet_55", [280082] = "inv_staff_29", [280085] = "inv_sword_13", [280206] = "inv_mace_2h_raidbarrowc60_d_01", [284086] = "inv_helmet_41", [287019] = "inv_misc_bandana_03", [287025] = "inv_staff_03", [287033] = "inv_boots_chain_08", [287034] = "inv_weapon_shortblade_25", [287045] = "inv_axe_1h_raidbarrowc60_d_01" }) do if NAMES[id] then NAMES[id][2] = icon end end
function UnitClass() local c = CLASS or "ROGUE"; return c:sub(1, 1) .. c:sub(2):lower(), c end
function UnitLevel() return 60 end
function UnitFactionGroup() return "Horde" end
function IsInInstance() return INSTANCE ~= nil, INSTANCE and "party" or "none" end
function GetInstanceInfo() if INSTANCE then return INSTANCE[1], "party", 1, "", 5, 0, false, INSTANCE[2] end return "Kalimdor", "none", 0, "", 0, 0, false, 1 end
function hasIcon(n) return n and n ~= "" and "Interface\\Icons\\" .. n or nil end
local function id(x) return tonumber(x) or tonumber(tostring(x):match("item:(%d+)")) end
C_Item = {
    GetItemInfo = function(x) local n = NAMES[id(x) or 0]; if not n then return nil end return n[1], "|cff0070dd|Hitem:" .. id(x) .. "::::::::60|h[" .. n[1] .. "]|h|r", n[3] end,
    GetItemIconByID = function(x) local n = NAMES[id(x) or 0]; return n and hasIcon(n[2]) end,
    RequestLoadItemDataByID = function() end, GetItemCount = function() return 0 end,
}
WORN = { 17715, 13177, 11685, 276737, 14637, 16714, 18377, 18505, 18682, 14641, 18302, 13373, 19024, 17774, 22384, 279259, 18738 }
local INV = { 1, 2, 3, 15, 5, 9, 10, 6, 7, 8, 11, 12, 13, 14, 16, 17, 18 }
function GetInventoryItemLink(_, slot) for i, s in ipairs(INV) do if s == slot and WORN[i] and WORN[i] ~= 0 then return "|cff0070dd|Hitem:" .. WORN[i] .. ":0:::::::60|h[x]|h|r" end end end
BAGS = { 16707, 13210, 6948 }
C_Container = { GetContainerNumSlots = function(b) return b == 0 and 16 or 0 end, GetContainerItemID = function(b, s) return b == 0 and BAGS[s] or nil end,
    GetContainerItemLink = function(b, s) return b == 0 and BAGS[s] and "|cff0070dd|Hitem:" .. BAGS[s] .. "::::::::60|h[x]|h|r" or nil end }
Enum = { TooltipDataType = { Item = 0 } }
-- combat talents, as the game gives them: one node per talent
TALENTS = "00530320201-3200132202012321551"
C_ClassTalents = { GetActiveConfigID = function() return 7 end }
local function digits() local t, tree, i = {}, 1, 0; for c in TALENTS:gmatch(".") do if c == "-" then tree, i = tree + 1, 0 else i = i + 1; t[#t + 1] = { ns.TALENTS[CLASS or "ROGUE"][tree][i], tonumber(c) } end end return t end
C_Traits = { GetConfigInfo = function() return { treeIDs = { 1 } } end, GetTreeNodes = function() local o = {}; for i in ipairs(digits()) do o[i] = i end return o end,
    GetNodeInfo = function(_, i) return { currentRank = digits()[i][2], activeEntry = { entryID = i } } end, GetEntryInfo = function(_, i) return { definitionID = digits()[i][1] } end }
-- a tooltip that keeps its lines, drawn as a plain box
POST = {}
TooltipDataProcessor = { AddTooltipPostCall = function(_, fn) POST[#POST + 1] = fn end }
GameTooltip = CreateFrame("Frame", "GameTooltip", UIParent)
GameTooltip.lines = {}
function GameTooltip:SetOwner() self.lines = {} end
function GameTooltip:AddLine(t, r, g, b) self.lines[#self.lines + 1] = { t, nil, r, g, b } end
function GameTooltip:AddDoubleLine(l, r, a, b, c, d, e, f) self.lines[#self.lines + 1] = { l, r, a, b, c, d, e, f } end
function GameTooltip:SetText(t) self.lines = { { t } } end
function GameTooltip:GetItem() return "x", self.link end
function GameTooltip:SetHyperlink(l) self.link = l; self.lines = { { (C_Item.GetItemInfo(l)), nil, 0.25, 0.5, 0.9 } }; for _, fn in ipairs(POST) do fn(self) end end
ItemRefTooltip = {}
local function Tip(item)
    GameTooltip:SetOwner(); GameTooltip:SetHyperlink("item:" .. item)
    local f = CreateFrame("Frame", nil, UIParent); f:SetPoint("CENTER")
    local bg = f:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(0.05, 0.05, 0.09, 0.95)
    local y, w = -8, 0
    for i, l in ipairs(GameTooltip.lines) do
        local a = f:CreateFontString(nil, "OVERLAY"); a:SetFont("Fonts\\FRIZQT__.TTF", i == 1 and 14 or 12, ""); a:SetPoint("TOPLEFT", 10, y); a:SetText(l[1]); a:SetTextColor(l[3] or 1, l[4] or 1, l[5] or 1)
        local ww = a:GetStringWidth()
        if l[2] then local b = f:CreateFontString(nil, "OVERLAY"); b:SetFont("Fonts\\FRIZQT__.TTF", 12, ""); b:SetPoint("TOPRIGHT", -10, y); b:SetText(l[2]); b:SetTextColor(l[6] or 1, l[7] or 1, l[8] or 1); ww = ww + 30 + b:GetStringWidth() end
        w = math.max(w, ww); y = y - 16
    end
    f:SetSize(w + 20, -y + 6)
    return f
end
CLASS_ICON_TCOORDS = { WARRIOR = { 0, .25, 0, .25 }, MAGE = { .25, .5, 0, .25 }, ROGUE = { .5, .75, 0, .25 }, DRUID = { .75, 1, 0, .25 }, HUNTER = { 0, .25, .25, .5 }, SHAMAN = { .25, .5, .25, .5 }, PRIEST = { .5, .75, .25, .5 }, WARLOCK = { .75, 1, .25, .5 }, PALADIN = { 0, .25, .5, .75 } }
-- Free Chat's roll windows, from its own file, with rolls as the game's history gives them
local rolls
function LoadRolls(src)
    local on, set = {}, {}
    BackdropTemplateMixin = {}
    local profile = { itemRolls = true, itemRollsFolded = true }
    Enum.EncounterLootDropRollState = { NeedMainSpec = 0, NeedOffSpec = 1, Transmog = 2, Greed = 3, NoRoll = 4, Pass = 5 }
    rolls = { P = function() return profile end, On = function(e, fn) on[e] = fn end, OnSetting = function(fn) set[#set + 1] = fn end, IsSecret = function() return false end,
        Module = function(_, fn) fn() end, Changed = function() for _, fn in ipairs(set) do fn() end end, on = on, profile = profile }
    assert(loadstring(src, "@FreeChat/ItemRolls.lua"))("FreeChat", rolls)
end
local ROLL = { 16707, 13177 }
function GetLootRollItemInfo(i) local n = NAMES[ROLL[i]]; return hasIcon(n[2]), n[1], 1, n[3], true, true, true end
function GetLootRollItemLink(i) return "|cff0070dd|Hitem:" .. ROLL[i] .. "::::::::60|h[x]|h|r" end
function RollOnLoot() end
local function P(name, class, state, roll, me, win) return { playerName = name, playerClass = class, state = state, roll = roll, isSelf = me or false, isWinner = win or false } end
ROLLS = { { P("Player one", "WARRIOR", 0, 97, false, true), P("Player two", "HUNTER", 0, 62), P("You", "ROGUE", 0, 41, true), P("Player three", "MAGE", 3, 88), P("Player four", "PRIEST", 3, 12) },
    { P("Player two", "HUNTER", 0, 62), P("Player three", "MAGE", 3, 88) } }
C_LootHistory = { GetSortedInfoForDrop = function(_, i) return { itemHyperlink = GetLootRollItemLink(i), rollInfos = ROLLS[i], playerRollState = i == 2 and 5 or 0 } end }
local function Rolls(folded)
    if not rolls then return UIParent end
    if FreeBiSLootDemo then FreeBiSLootDemo:Hide() end
    if not _G.FreeChatItemRoll1 then for i = 1, 2 do rolls.on.START_LOOT_ROLL(nil, i, 60000) end end
    for i = 1, 2 do rolls.on.LOOT_HISTORY_UPDATE_DROP(nil, 1, i) end
    rolls.profile.itemRollsFolded = folded; rolls.Changed()
    return FreeChatItemRoll1, FreeChatItemRoll2
end
ns.IsMinimapShown = function() return true end
local function Go(key) ns.Open(key); Advance(0.5); Settle(); ns.DrawWindow(); return ns.window end
SCENES = {
    { "welcome", function() return FreeBiSWelcome end },
    { "gear", function() FreeBiSWelcome:Hide(); return Go("gear") end },
    { "gear_trinket", function() ns.ShowSlot("trinket"); return Go("gear") end },
    { "gear_mh_daggers", function() ns.view = "ROGUE_daggers"; ns.ShowSlot("mh"); ns.SetPick(ns.View(), "mh", ns.Pool(ns.View(), "mh")[5].id, 2); return Go("gear") end },
    { "dungeons", function() ns.view = nil; return Go("dungeons") end },
    { "dungeons_quest", function() ns.ShowDungeon("q"); return Go("dungeons") end },
    { "dungeons_all", function() ns.P().scope = "all"; ns.P().phase = "raid"; ns.Changed(); ns.ShowDungeon("scholo"); return Go("dungeons") end },
    { "weights", function() ns.P().scope = "top"; ns.P().phase = "pre"; ns.Changed(); return Go("weights") end },
    { "weights_done", function() FindAll(ns.window, function(f) return f._kind == "EditBox" and f:GetWidth() > 280 and not f:GetScript("OnChar") end)[1]:SetText(PAWN_SWORDS); return Go("weights") end },
    { "entrance", function() ns.ResetWeights(ns.View()); ns.window:Hide(); INSTANCE = { "Scholomance", 289 }; Fire("PLAYER_ENTERING_WORLD"); Advance(4); return FreeBiSEntrance end },
    { "loot", function() ns.LootDemo(); return FreeBiSLootDemo end },
    { "chat_folded", function() return Rolls(true) end },
    { "chat_unfolded", function() return Rolls(false) end },
    { "tip_shadowcraft", function() return Tip(16707) end },
    { "tip_best", function() return Tip(ns.Pool(ns.Active(), "neck")[1].id) end },
    { "tip_worn", function() return Tip(17715) end },
    { "options", function() INSTANCE = nil; ns.BuildOptions(); ns.hub.frame:Show(); ns.hub:Refresh(); return ns.hub.frame end },
    { "options_ingame", function() ns.hub:Select("ingame"); return ns.hub.frame end },
    { "options_profiles", function() ns.hub:Select("profiles"); return ns.hub.frame end },
    { "other_paladin", function() ns.hub.frame:Hide(); ns.Open("gear"); ns.LookAt("PALADIN"); ns.window:Show(); Advance(0.5); Settle(); return ns.window end },
    { "other_shaman", function() ns.ShowSlot("mh"); ns.P().phase = "raid"; ns.Changed(); ns.LookAt("SHAMAN", "SHAMAN_enh"); ns.window:Show(); Advance(0.5); Settle(); return ns.window end },
    { "other_menu", function() ns.P().phase = "pre"; ns.Changed(); ns.window.class:Click(); return ns.window end },
    { "other_alt", function() ns.LookAt(nil); ns.window:Hide(); ns.ShowRanks("item:12640", GameTooltip); return FreeBiSRanks end },
    { "other_alt2", function() ns.ShowRanks("item:13965", GameTooltip); return FreeBiSRanks end },
    { "other_alt3", function() ns.ShowRanks("item:16707", GameTooltip); return FreeBiSRanks end },
    { "list_paste", function() FreeBiSRanks:Hide(); ns.P().phase = "pre"; ns.Open("gear"); ns.Show("list"); Advance(0.5); Settle(); return ns.window end },
    { "list_error", function() local box = FindAll(ns.window, function(f) return f._kind == "EditBox" and f:GetScript("OnChar") end)[1]; local t = "https://www.wowsims.com/forever/rogue/dps/#eJyrYOUSkGBUYExgzGAs"; for i = 1, #t do box:GetScript("OnChar")(box, t:sub(i, i)) end Advance(0.5); Settle(); return ns.window end },
    { "list_gear", function() local box = FindAll(ns.window, function(f) return f._kind == "EditBox" and f:GetScript("OnChar") end)[1]
        for i = 1, #LIST_JSON do box:GetScript("OnChar")(box, LIST_JSON:sub(i, i)) end Advance(0.5); Settle(); return ns.window end },
    { "list_dungeons", function() return Go("dungeons") end },
    { "list_other", function() ns.ShowDungeon("u"); return Go("dungeons") end },
    { "list_loot", function() ns.window:Hide(); ns.LootDemo(); return FreeBiSLootDemo end },
    { "list_tip", function() FreeBiSLootDemo:Hide(); return Tip(16707) end },
    { "set_pre", function() FreeBiSLootDemo:Hide(); ns.view = "ROGUE_swords"; ns.goalOpen = nil; ns.ShowSlot("head"); ns.Show("pre"); return Go("gear") end },
    { "set_bis", function() ns.Show("bis"); return Go("gear") end },
    { "set_bis_end", function() ns.ShowSlot("ranged"); return Go("gear") end },
    { "set_dungeons", function() return Go("dungeons") end },
    { "set_tip", function() return Tip(18204) end },
    { "set_top", function() ns.Show("top"); ns.P().phase = "raid"; ns.ShowSlot("mh"); return Go("gear") end },
    { "set_top_trinket", function() ns.ShowSlot("trinket"); return Go("gear") end },
    { "set_guest", function() ns.Show("bis"); ns.LookAt("PALADIN", "PALADIN_ret"); return ns.window end },
    { "set_none", function() ns.LookAt("SHAMAN", "SHAMAN_resto"); return ns.window end },
    { "set_guest_top", function() ns.Show("top"); ns.LookAt("WARRIOR", "WARRIOR_fury"); ns.ShowSlot("mh"); ns.LookAt("WARRIOR", "WARRIOR_fury"); return ns.window end },
    { "mage_gear", function() ns.LookAt(nil); ns.Char().goals, ns.Char().aim = {}, "top"; ns.P().phase = "pre"; CLASS = "MAGE"; WORN = { 16686, 0, 16689, 0, 16688, 16683, 0, 0, 16687, 16682, 0, 0, 0, 0, 873, 0, 0 }; TALENTS = ns.BUILD.MAGE_frost.talents
        Fire("PLAYER_EQUIPMENT_CHANGED", 16); Advance(2); ns.Changed(); Advance(0.1); ns.ShowSlot("mh"); return Go("gear") end },
    { "mage_dungeons", function() ns.ShowDungeon("scholo"); return Go("dungeons") end },
    { "mage_weights", function() return Go("weights") end },
    { "mage_tip", function() return Tip(16687) end },
    { "mage_loot", function() ns.window:Hide(); ns.LootDemo(); return FreeBiSLootDemo end },
    { "druid_tip", function() CLASS = "DRUID"; WORN = {}; TALENTS = ns.BUILD.DRUID_cat.talents; ns.Changed(); Fire("PLAYER_EQUIPMENT_CHANGED", 16); Advance(2); ns.Changed(); return Tip(16720) end },
    { "druid_weights", function() ns.view = "DRUID_resto"; ns.Changed(); return Go("weights") end },
}
PAWN_SWORDS = '( Pawn: v1: "Rogue WoWSims Weights": Class=Rogue,Strength=1.100,Agility=1.882,SpellPenetration=0.166,Ap=1.000,HitRating=21.248,CritRating=21.129,HasteRating=10.519,ArmorPenetration=0.331,ExpertiseRating=18.411,MeleeDps=9.417,OffHandDps=-5.704 )'

LIST_JSON = '{"player":{"class":"ClassRogue","equipment":{"items":[{"id":16707},{"id":15411},{"id":16708},{"id":13340},{"id":16721},{"id":16710},{"id":16712},{"id":16713},{"id":16709},{"id":16711},{"id":18500},{"id":17713},{"id":13965},{"id":11815},{"id":22384},{"id":279259},{"id":18738}]},"rogue":{}}}'
