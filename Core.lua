-- FreeBiS - core: saved variables, profiles (settings), characters, safe calls, slash command.

local ADDON, ns = ...
local LFP = LibStub and LibStub("LibFreeProfiles-1.0", true)
local PREFIX = "|cffff8a3dFreeBiS|r: "

function ns.Print(msg) print(PREFIX .. msg) end

-- In a battleground some answers of the game are "secret": they can be shown but not compared. Those count as no answer.
function ns.Plain(v)
    if issecretvalue and issecretvalue(v) then return nil end
    return v
end
function ns.Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c, d, e, f, g, h = pcall(fn, ...)
    if not ok then return nil end
    local P = ns.Plain
    return P(a), P(b), P(c), P(d), P(e), P(f), P(g), P(h)
end
function ns.Field(t, key)
    if type(t) ~= "table" then return nil end
    return ns.Plain(t[key])
end
function ns.Now() return ns.Call(GetServerTime) or time() end

-- An error in one part is kept and passed to the game's error handler; the other parts go on.
function ns.Safe(where, fn, ...)
    local ok, err = pcall(fn, ...)
    if ok then return true end
    local db = ns.Store()
    db.errors = db.errors or {}
    table.insert(db.errors, { time = time(), where = where, msg = tostring(err) })
    while #db.errors > 30 do table.remove(db.errors, 1) end
    local handler = geterrorhandler and geterrorhandler()
    if handler then pcall(handler, "FreeBiS " .. where .. ": " .. tostring(err)) end
    return false
end

-- one frame for every event
local events, handlers = CreateFrame("Frame"), {}
function ns.On(event, fn)
    if not handlers[event] then
        if not pcall(events.RegisterEvent, events, event) then return end
        handlers[event] = {}
    end
    table.insert(handlers[event], fn)
end
events:SetScript("OnEvent", function(_, event, ...)
    for _, fn in ipairs(handlers[event] or {}) do ns.Safe(event, fn, ...) end
end)

-- ------------------------------------------------------------ saved variables

local DEFAULTS = {
    spec = "AUTO", phase = "pre", scope = "top", sort = "count",
    tooltip = true, tooltipMode = "ALL", tooltipSource = true, compareWorn = true, altRanks = true,
    bagMarks = true, sheetMarks = true, entrance = true, entranceTime = 20, loot = true, welcome = true,
    locked = false, scale = 1,
}
local function PrepareProfile(p)
    for k, v in pairs(DEFAULTS) do if p[k] == nil then p[k] = v end end
    p.minimap = p.minimap or { hide = false }
    p.pos = p.pos or {}
    p.src = p.src or { d = true, q = true, c = true, v = true, p = true, w = true }
    return p
end

function ns.Store()
    FreeBiSDB = type(FreeBiSDB) == "table" and FreeBiSDB or {}
    local db = FreeBiSDB
    db.chars, db.profiles = db.chars or {}, db.profiles or {}
    return db
end
-- What belongs to this character: the gear last worn in each spec, the picks, the lists made on WoWSims, its own weights,
-- the items marked as owned, and what it aims for ("top", "pre", "bis" or "list").
function ns.Char()
    local db = ns.Store()
    local key = ns.Call(UnitGUID, "player") or "?"
    local c = db.chars[key]
    if not c then c = {}; db.chars[key] = c end
    for _, k in ipairs({ "gear", "picks", "goals", "weights", "owned" }) do c[k] = c[k] or {} end
    if not c.aim then                                    -- up to 0.4.0 each list said whether it was in use
        c.aim = "top"
        for _, g in pairs(c.goals) do if g.on then c.aim = "list" end end
    end
    return c
end
function ns.P()
    if ns.profiles then return ns.profiles:Data() end
    ns.fallback = ns.fallback or PrepareProfile({})
    return ns.fallback
end

-- ------------------------------------------------------------ redraw
local listeners, queued = {}, false
function ns.OnChange(fn) table.insert(listeners, fn) end
-- Several changes in one frame draw once.
function ns.Changed()
    ns.Forget()
    if queued then return end
    queued = true
    C_Timer.After(0, function()
        queued = false
        for i, fn in ipairs(listeners) do ns.Safe("draw " .. i, fn) end
    end)
end

-- ------------------------------------------------------------ loading
ns.On("ADDON_LOADED", function(name)
    if name ~= ADDON then return end
    local db = ns.Store()
    if LFP then
        ns.profiles = LFP:New("FreeBiS", db, function() ns.Changed() end, PrepareProfile, nil, { perCharacter = true })
    end
end)
ns.On("PLAYER_LOGIN", function()
    if ns.profiles then ns.profiles:EnsureCharacter(); ns.profiles:Activate() end
    ns.Char()
    ns.ready = true
end)

SLASH_FREEBIS1 = "/fbis"
SLASH_FREEBIS2 = "/freebis"
SlashCmdList["FREEBIS"] = function(msg)
    msg = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    if msg == "" then ns.Toggle()
    elseif msg == "options" then ns.ToggleOptions()
    elseif msg == "test" then ns.EntranceDemo(); ns.LootDemo()
    elseif msg == "diag" then ns.Diagnose(print)
    else ns.Print("/fbis (window), /fbis options, /fbis test (dungeon box and loot strip with an example), /fbis diag") end
end
