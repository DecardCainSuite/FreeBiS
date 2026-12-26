-- FreeBiS - the Dungeons page: where the upgrades left are, the fullest dungeon first, then quests, crafts, vendors...

local ADDON, ns = ...
local C = ns.C
local LEFT, ROW, OTHER = 268, 32, 28
local list, detail, head, chosen, picks = nil, nil, {}, nil, {}

function ns.DungeonArt(t, key)
    local art = ns.DUNGEONS[key].art
    if art:sub(1, 1) == "@" then t:SetTexture(ns.Icon(art:sub(2))); t:SetTexCoord(0.07, 0.93, 0.25, 0.75)
    else t:SetTexture("Interface\\EncounterJournal\\UI-EJ-DUNGEONBUTTON-" .. art); t:SetTexCoord(0.02, 0.66, 0.05, 0.70) end
end

local function Dungeon(parent)
    local r = CreateFrame("Button", nil, parent)
    ns.Rule(r, "BOTTOM")
    r.back = ns.Fill(r, C.control, 0.7); r.back:SetAllPoints()
    r.art = r:CreateTexture(nil, "BORDER", nil, 1); r.art:SetPoint("TOPLEFT"); r.art:SetSize(46, ROW - 1)
    r.shade = ns.Fill(r, { 0, 0, 0 }, 0.45, "BORDER", 2); r.shade:SetAllPoints(r.art)
    r.count = ns.Text(r, 15, C.ink, "CENTER"); r.count:SetPoint("CENTER", r.art)
    r.gain = ns.Text(r, 13, C.up, "RIGHT"); r.gain:SetPoint("RIGHT", -10, 0); r.gain:SetWidth(50)
    r.name = ns.Text(r, 13, C.ink); r.name:SetPoint("LEFT", 56, 0); r.name:SetPoint("RIGHT", r.gain, "LEFT", -4, 0)
    r:SetScript("OnClick", function(self) chosen = self.key; ns.DrawWindow() end)
    return r
end
local function Other(parent)
    local r = CreateFrame("Button", nil, parent)
    ns.Rule(r, "BOTTOM")
    r.back = ns.Fill(r, C.control, 0.7); r.back:SetAllPoints()
    r.count = ns.Text(r, 13, C.dim, "CENTER"); r.count:SetPoint("CENTER", r, "LEFT", 23, 0)
    r.kind = r:CreateTexture(nil, "ARTWORK"); r.kind:SetSize(12, 12); r.kind:SetPoint("LEFT", 56, 0); r.kind:SetVertexColor(unpack(C.muted))
    r.name = ns.Text(r, 13, C.dim); r.name:SetPoint("LEFT", 75, 0)
    r:SetScript("OnClick", function(self) chosen = self.key; ns.DrawWindow() end)
    return r
end
local function Boss(parent)
    local r = CreateFrame("Frame", nil, parent)
    r.line = ns.Rule(r, "TOP")
    r.name = ns.Text(r, 12, C.muted); r.name:SetPoint("BOTTOMLEFT", 10, 3)
    return r
end
local function Item(parent) return ns.ItemRow(parent, 36) end

local function Build(f)
    -- what is listed and in which order
    local top = CreateFrame("Frame", nil, f); top:SetPoint("TOPLEFT"); top:SetSize(LEFT, 26); ns.Rule(top, "BOTTOM")
    local function Pick(text, key, value, at)
        local b = ns.Flat(top, text, 12, function() ns.P()[key] = value; ns.Changed() end)
        b:SetSize(b.label:GetStringWidth() + 12, 24); b:SetPoint("LEFT", at, 0)
        b.key, b.value = key, value
        table.insert(picks, b)
        return at + b:GetWidth()
    end
    Pick("Everything", "scope", "all", Pick("Top 3 only", "scope", "top", 4))
    Pick("By EP", "sort", "gain", Pick("By count", "sort", "count", LEFT - 110))
    list = ns.List(f); list:SetPoint("TOPLEFT", 0, -26); list:SetSize(LEFT, 472 - 2 - 32 - 36 - 26)
    local p = CreateFrame("Frame", nil, f); p:SetPoint("TOPLEFT", LEFT, 0); p:SetPoint("BOTTOMRIGHT"); ns.Rule(p, "LEFT")
    local h = CreateFrame("Frame", nil, p); h:SetPoint("TOPLEFT"); h:SetPoint("TOPRIGHT"); h:SetHeight(26); ns.Rule(h, "BOTTOM")
    head.gain = ns.Text(h, 13, C.up, "RIGHT"); head.gain:SetPoint("RIGHT", -10, 0)
    head.name = ns.Text(h, 13, C.ink); head.name:SetPoint("LEFT", 10, 0)
    head.levels = ns.Text(h, 12, C.muted); head.levels:SetPoint("LEFT", head.name, "RIGHT", 8, 0)
    detail = ns.List(p); detail:SetPoint("TOPLEFT", 1, -26); detail:SetSize(580 - 2 - LEFT - 1, 472 - 2 - 32 - 36 - 26)
    head.none = ns.Text(f, 13, C.muted, "CENTER"); head.none:SetPoint("CENTER", list); head.none:SetText("Nothing left to get with these filters")
end

-- the piece handed in for an item, when there is one
local FROM = {}
function ns.HandedIn(id)
    if not next(FROM) then for old, up in pairs(ns.HANDIN) do for i = 2, #up do FROM[up[i]] = old end end end
    return FROM[id]
end
function ns.DropText(slot, x)
    local id, t = ns.HandedIn(x.e.it.id), {}
    if id then t[1] = "from " .. (ns.Look(ns.Item(id))) else t[1] = ns.SLOT[slot].name end
    if x.kills then t[2] = x.n .. "/" .. x.kills .. " kills" end
    return table.concat(t, ", ")
end

local KINDS = { { "u", "Source unknown" } }              -- the last one is for a list of the player's own
for i, k in ipairs(ns.KINDS) do table.insert(KINDS, i, k) end
local function Draw(b)
    local aim, goal = ns.Shown(), ns.Goal(b)
    local D = (aim == "top" or goal) and ns.Dungeons(b) or { list = {}, other = {} }
    for _, p in ipairs(picks) do p:On(ns.P()[p.key] == p.value); p:SetShown(p.key == "sort" or aim == "top") end
    local pick, first
    list:Begin(b.key .. ns.Shown())
    for _, d in ipairs(D.list) do first = first or d.key; if d.key == chosen then pick = d end end
    for _, k in ipairs(KINDS) do if D.other[k[1]] then first = first or k[1]; if k[1] == chosen then pick = D.other[k[1]] end end end
    if not pick and first then chosen = first; pick = D.other[first] or D.list[1] end
    for _, d in ipairs(D.list) do
        local r = list:Row("dungeon", ROW, Dungeon)
        r.key = d.key
        ns.DungeonArt(r.art, d.key)
        r.count:SetText(#d.items); r.name:SetText(ns.DUNGEONS[d.key].name); r.gain:SetText(ns.Percent(d.gain))
        r.back:SetShown(d.key == chosen)
    end
    for _, k in ipairs(KINDS) do
        local o = D.other[k[1]]
        if o then
            local r = list:Row("other", OTHER, Other)
            r.key = k[1]
            r.count:SetText(#o.items); r.kind:SetTexture(ns.MEDIA .. "k_" .. k[1]); r.name:SetText(k[2]); r.back:SetShown(k[1] == chosen)
        end
    end
    list:Finish()
    head.none:SetShown(not pick); head.none:SetText(goal and "You have everything of " .. ns.AimName() or aim ~= "top" and "No " .. (ns.AimName():gsub("^your ", "")) .. " for this spec" or "Nothing left to get with these filters")
    head.name:SetText(""); head.levels:SetText(""); head.gain:SetText("")
    detail:Begin(b.key .. tostring(chosen))
    if pick and pick.bosses then
        head.name:SetText(ns.DUNGEONS[pick.key].name); head.levels:SetText(ns.DUNGEONS[pick.key].levels); head.gain:SetText(ns.Percent(pick.gain))
        for i, bo in ipairs(pick.bosses) do
            local r = detail:Row("boss", 24, Boss)
            r.name:SetText(bo.name); r.line:SetShown(i > 1)
            for _, x in ipairs(bo.items) do detail:Row("item", 36, Item):Set(x.e, ns.DropText(x.e.slot, x)) end
        end
    elseif pick then
        head.name:SetText(ns.KIND[pick.key])
        for _, e in ipairs(pick.items) do detail:Row("item", 36, Item):Set(e, ns.SourceText(ns.MainSource(e.it), e.it)) end
    end
    detail:Finish()
end
function ns.ShowDungeon(key) chosen = key; ns.Open("dungeons") end

ns.AddPage("dungeons", "Dungeons", { build = Build, draw = Draw, bar = true })
