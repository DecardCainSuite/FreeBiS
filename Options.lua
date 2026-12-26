-- FreeBiS - options and profiles, in Free Hub when it is installed, in their own window otherwise. And /fbis diag.

local ADDON, ns = ...
local UI = LibStub("LibFreeUI-1.0")
local M = ns.MEDIA

local hub = UI:New({ name = "FreeBiSOptions", title = "FreeBiS", sub = "Settings and profiles. The window opens with /fbis",
                     addon = ADDON, icon = M .. "icon", circle = M .. "circle", shadow = M .. "shadow", w = 860, h = 700 })
hub.o.tabs = { { "general", "General" }, { "ingame", "In the game" }, { "profiles", "Profiles" } }

-- a window opened from Free Hub goes in front of it (Free Hub 1.12)
local function Front(f) if FreeHub and FreeHub.BringToFront then FreeHub:BringToFront(f) end end

local function Build()
    if hub.frame then return end
    local pages = hub:Build()
    local function get(key) return function() return ns.P()[key] end end
    local function set(key) return function(v) ns.P()[key] = v; ns.Changed(); hub:Refresh() end end
    local c = hub:Column(pages.general)
    c:Section("Window")
    c:Buttons({ { "Open the window", function() ns.Open("gear"); Front(ns.window) end, true, 130 }, { "EP weights", function() ns.Open("weights"); Front(ns.window) end, false, 110 } }, true)
    c:Switch("Minimap button", function() return ns.IsMinimapShown() end, function(v) ns.SetMinimapShown(v); hub:Refresh() end)
    c:Switch("Lock the windows in place", get("locked"), set("locked"))
    c:Slider("Size (%)", function() return math.floor((ns.P().scale or 1) * 100 + 0.5) end, function(v) ns.P().scale = v / 100; ns.Changed() end, { lo = 70, hi = 150, step = 5, min = 50, max = 200 })
    c:Buttons({ { "Back to the default places", function() ns.ResetPlace() end, false, 180 } }, true)
    c:Section("Ranking")
    if #ns.Builds() > 0 then
        local specs = { { key = "AUTO", label = "Automatic" } }
        for _, b in ipairs(ns.Builds()) do specs[#specs + 1] = { key = b.key, label = b.name } end
        c:Dropdown("Your spec", function() return specs end, get("spec"), set("spec"))
    end
    c:Choice("Items from", { { "pre", "Pre-raid" }, { "raid", "With raids" }, { "list", "My list" } }, ns.Shown, function(v) ns.Show(v); if v == "list" and ns.WindowShown() then Front(ns.window) end hub:Refresh() end)
    for _, k in ipairs(ns.KINDS) do
        c:Switch("Count: " .. k[2], function() return ns.P().src[k[1]] end, function(v) ns.P().src[k[1]] = v; ns.Changed(); hub:Refresh() end)
    end
    c:Hint("Automatic follows your talents and the weapons in your hands. Each spec is compared with the last gear you wore in it.", true)

    c = hub:Column(pages.ingame)
    c:Section("Item tooltips")
    c:Switch("Gain for each spec in item tooltips", get("tooltip"), set("tooltip"))
    c:Choice("Show", { { "ALL", "All specs" }, { "UP", "Upgrades" }, { "ONE", "My spec" } }, get("tooltipMode"), set("tooltipMode"))
    c:Switch("Where the item comes from", get("tooltipSource"), set("tooltipSource"))
    c:Switch("Worn item beside, in the FreeBiS window", get("compareWorn"), set("compareWorn"))
    c:Switch("Hold Alt on an item: its rank for every class", get("altRanks"), set("altRanks"))
    c:Section("Marks")
    c:Switch("Rank or arrow on items in the bags", get("bagMarks"), set("bagMarks"))
    c:Switch("Marks on the character sheet", get("sheetMarks"), set("sheetMarks"))
    c:Section("Dungeons")
    c:Buttons({ { "Show an example", function() ns.EntranceDemo(); ns.LootDemo(); Front(FreeBiSEntrance); Front(FreeBiSLootDemo) end, true, 130 } }, true)
    c:Switch("What is left to get, at the entrance", get("entrance"), set("entrance"))
    c:Slider("Stays for (s)", get("entranceTime"), function(v) ns.P().entranceTime = math.floor(v + 0.5) end, { lo = 5, hi = 60, step = 5, min = 3, max = 600 })
    c:Switch("Gain under an item to roll on", get("loot"), set("loot"))
    c:Hint("With Free Chat, the gain sits between the item and the rolls of its window.", true)

    hub:ProfilesPage(pages.profiles, { mgr = function() return ns.profiles end, title = "FreeBiS", switched = function() ns.Changed() end })
    hub:Refresh()
end
function ns.ToggleOptions() hub:Toggle("FreeBiS", Build) end
ns.BuildOptions = Build
ns.hub = hub

ns.On("PLAYER_LOGIN", function() hub:RegisterHub("FreeBiS", Build, function(show) ns.ApplyMinimapVisibility(show) end) end)

-- what the game answers, to understand a problem from a screenshot
function ns.Diagnose(say)
    say("FreeBiS " .. (ns.Call(C_AddOns and C_AddOns.GetAddOnMetadata, ADDON, "Version") or "?"))
    local b = ns.Active()
    say("class " .. tostring(ns.Class()) .. ", builds " .. #ns.Builds() .. ", spec " .. (b and b.name or "none"))
    local talents, points = ns.Talents()
    say("talents: " .. (talents and talents .. " (" .. table.concat(points, "/") .. ")" or "no answer"))
    if b then
        local n, known, gear = 0, 0, ns.Gear(b)
        for i = 1, 18 do if gear[i] then n = n + 1; if ns.Item(ns.ItemID(gear[i])) then known = known + 1 else say("unknown item in slot " .. i .. ": " .. tostring(ns.ItemID(gear[i]))) end end end
        say(("worn: %d items, %d known, %.0f EP, weights: %s"):format(n, known, ns.Total(b), ns.Weights(b) == b and "base" or tostring(ns.Weights(b).from)))
        say(("head: %d items listed, %d dungeons with upgrades"):format(#ns.Pool(b, "head"), #ns.Dungeons(b).list))
    end
    local name, kind, _, _, _, _, _, map = ns.Call(GetInstanceInfo)
    say("place: " .. tostring(name) .. ", " .. tostring(kind) .. ", " .. tostring(map))
    say("tooltips " .. (TooltipDataProcessor and "new" or "old") .. ", bag hook " .. (type(SetItemButtonQuality) == "function" and "yes" or "no")
        .. ", Free Chat rolls " .. (_G.FreeChatItemRolls and "yes" or "no") .. ", Free Hub " .. (_G.FreeHub and "yes" or "no"))
    local errors = ns.Store().errors or {}
    say("errors: " .. #errors)
    if #errors > 0 then say(errors[#errors].where .. ": " .. errors[#errors].msg) end
end
