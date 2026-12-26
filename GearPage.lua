-- FreeBiS - the Gear page: every slot with what is worn and the top 3, and beside it the items of one slot, best first.
-- With a set of WoWSims, or the list the player made there: its items, their enchants and their rank by EP.

local ADDON, ns = ...
local C = ns.C
local LEFT, ROW, LINE = 196, 25, 42
local SHOWN = 40                                         -- items listed for a slot
local rows, list, head, slot = {}, nil, {}, "head"
local jump = false                                       -- a slot was clicked: its items come to the top of the list
local paste, said, good = nil, nil, nil                 -- the panel to paste an export in, and what the last one answered

local function Left(f)
    local p = CreateFrame("Frame", nil, f)
    p:SetPoint("TOPLEFT"); p:SetPoint("BOTTOMLEFT"); p:SetWidth(LEFT); ns.Rule(p, "RIGHT")
    for i, t in ipairs({ "Worn", "1", "2", "3" }) do
        local h = ns.Text(p, 11, C.muted, "CENTER"); h:SetPoint("CENTER", p, "TOPLEFT", 58 + i * 30, -12); h:SetText(t)
        head[i] = h
        if i == 1 then head.worn = h end
    end
    for i, s in ipairs(ns.SLOTS) do
        local r = CreateFrame("Button", nil, p)
        r:SetPoint("TOPLEFT", 0, -22 - (i - 1) * ROW); r:SetSize(LEFT - 1, ROW)
        r.back = ns.Fill(r, C.control, 0.7); r.back:SetAllPoints()
        r.mark = ns.Fill(r, C.accent, 1, "ARTWORK"); r.mark:SetPoint("TOPLEFT"); r.mark:SetPoint("BOTTOMLEFT"); r.mark:SetWidth(2)
        r.name = ns.Text(r, 12, C.dim); r.name:SetPoint("LEFT", 10, 0); r.name:SetText(s.name)
        r.icons = {}
        for k = 1, 4 do
            local icon = ns.ItemIcon(r, 21); icon:SetPoint("CENTER", r, "LEFT", 58 + k * 30, 0)
            icon.click = function() slot, jump = s.key, true; ns.DrawWindow() end
            r.icons[k] = icon
        end
        r:SetScript("OnClick", function() slot, jump = s.key, true; ns.DrawWindow() end)
        rows[s.key] = r
    end
end

local function Row(parent)
    local r = CreateFrame("Frame", nil, parent)
    ns.Rule(r, "BOTTOM")
    r.icon = ns.ItemIcon(r, 28); r.icon:SetPoint("LEFT", 10, 0)
    r.own = CreateFrame("Button", nil, r); r.own:SetSize(24, 24); r.own:SetPoint("RIGHT", -8, 0)
    r.own.tex = r.own:CreateTexture(nil, "ARTWORK"); r.own.tex:SetTexture(ns.MEDIA .. "check"); r.own.tex:SetSize(12, 12); r.own.tex:SetPoint("CENTER")
    r.own:SetScript("OnClick", function() local o = ns.Char().owned; o[r.id] = not o[r.id] or nil; ns.Changed() end)
    ns.Says(r.own, function() return r.has and "You have it" or "Mark as owned" end)
    r.ranks = {}
    for k = 1, 3 do
        local b = CreateFrame("Button", nil, r)
        b:SetSize(23, 23); b:SetPoint("RIGHT", r.own, "LEFT", -4 - (3 - k) * 22, 0)
        b.back = ns.Fill(b, C.accent); b.back:SetAllPoints(); ns.Border(b, C.line)
        b.label = ns.Text(b, 12, C.dim, "CENTER"); b.label:SetPoint("CENTER"); b.label:SetText(k)
        b:SetScript("OnClick", function() ns.SetPick(ns.View(), slot, r.id, k) end)
        r.ranks[k] = b
    end
    r.gain = ns.Text(r, 13, C.up, "RIGHT"); r.gain:SetPoint("RIGHT", r.ranks[1], "LEFT", -7, 0); r.gain:SetWidth(46)
    r.place = ns.Text(r, 14, C.ink, "RIGHT"); r.place:SetPoint("RIGHT", -14, 0); r.place:SetWidth(44)
    r.name = ns.Text(r, 13, C.ink); r.name:SetPoint("TOPLEFT", 46, -6); r.name:SetWidth(174)
    r.kind = r:CreateTexture(nil, "ARTWORK"); r.kind:SetSize(11, 11); r.kind:SetPoint("TOPLEFT", r.name, "BOTTOMLEFT", 0, -3); r.kind:SetVertexColor(unpack(C.muted))
    r.sub = ns.Text(r, 11, C.muted); r.sub:SetPoint("LEFT", r.kind, "RIGHT", 4, 0); r.sub:SetWidth(161)
    return r
end
-- an item of a set or of the player's own list: its rank by EP is only told, and its enchant takes a third line
local function GoalRow(parent)
    local r = Row(parent)
    for _, b in ipairs(r.ranks) do b:Hide() end
    r.place:ClearAllPoints(); r.place:SetPoint("RIGHT", r.own, "LEFT", -2, 0); r.place:SetWidth(34)
    r.back = ns.Fill(r, C.control, 0.7); r.back:SetAllPoints()
    r.gain:ClearAllPoints(); r.gain:SetPoint("RIGHT", r.place, "LEFT", -4, 0)
    r.name:SetWidth(200); r.sub:SetWidth(187)
    r.enchant = ns.Text(r, 11, C.up); r.enchant:SetPoint("TOPLEFT", r.kind, "BOTTOMLEFT", 0, -4); r.enchant:SetWidth(200)
    return r
end
local function Section(parent)
    local r = CreateFrame("Frame", nil, parent)
    ns.Fill(r, C.panel):SetAllPoints()
    r.text = ns.Text(r, 11, C.muted); r.text:SetPoint("LEFT", 10, 0); r.text:SetWidth(360); r.text:SetWordWrap(true)
    return r
end

-- takes a long paste without showing it: the box keeps nothing, the letters are gathered as they come
local function PasteBox(parent, w, done)
    local e = ns.Box(parent, w)
    e:SetMultiLine(true)
    local letters, n, last = {}, 0, 0
    e:SetMaxBytes(1)
    e:SetScript("OnChar", function(self, c)
        n = n + 1; letters[n] = c; last = GetTime()
        self:SetScript("OnUpdate", function()
            if GetTime() - last < 0.1 then return end
            self:SetScript("OnUpdate", nil)
            local text = table.concat(letters)
            letters, n = {}, 0
            if #text > 9 then self:ClearFocus(); ns.Safe("import", done, text) end
        end)
    end)
    return e
end
local function Paste(p)
    paste = CreateFrame("Frame", nil, p); paste:SetAllPoints(); paste:EnableMouse(true)
    local t = ns.Text(paste, 14, C.ink); t:SetPoint("TOPLEFT", 14, -14); t:SetText("Aim for a set made on WoWSims")
    paste.sub = ns.Text(paste, 12, C.muted); paste.sub:SetPoint("TOPLEFT", 14, -34)
    ns.Step(paste, 1, -64)
    ns.SiteButtons(paste, 42, -63, { { "Export" }, { "Link" }, { icon = "copy" } })
    local or_ = ns.Text(paste, 11, C.muted); or_:SetPoint("TOPLEFT", 42, -91); or_:SetText("On wowsims.com/forever. Export > JSON works too.")
    ns.Step(paste, 2, -120)
    local e = PasteBox(paste, 316, function(text)
        local b, what = ns.ImportGear(text)
        said, good, jump = what, b and b.key, false
        ns.DrawWindow()
    end)
    e:SetPoint("TOPLEFT", 42, -117); paste.box = e
    local ghost = ns.Text(e, 12, C.low); ghost:SetPoint("LEFT", 8, 0); ghost:SetText("Click here, then Ctrl+V")
    paste.say = ns.Text(paste, 12, C.note); paste.say:SetPoint("TOPLEFT", 42, -152); paste.say:SetWordWrap(true); paste.say:SetWidth(316)
    paste.back = ns.Button(paste, "Back to the list", 116, 24, false, function() ns.goalOpen, said = nil, nil; ns.Changed() end); paste.back:SetPoint("TOPLEFT", 42, -196)
    paste.undo = ns.Button(paste, "Undo", 70, 24, false, function() said = nil; ns.UndoGoal(ns.View()) end); paste.undo:SetPoint("TOPLEFT", 42, -196)
    local note = ns.Text(paste, 11, C.muted); note:SetPoint("BOTTOMLEFT", 14, 12); note:SetWordWrap(true); note:SetWidth(350)
    note:SetText("One list for each spec. Your own top 3 and your EP weights stay as they are: the other three buttons bring them back.")
end

local function Build(f)
    Left(f)
    local p = CreateFrame("Frame", nil, f)
    p:SetPoint("TOPLEFT", LEFT, 0); p:SetPoint("BOTTOMRIGHT")
    local h = CreateFrame("Frame", nil, p); h:SetPoint("TOPLEFT"); h:SetPoint("TOPRIGHT"); h:SetHeight(26); ns.Rule(h, "BOTTOM")
    head.slot = ns.Text(h, 13, C.ink); head.slot:SetPoint("LEFT", 10, 0)
    head.reset = ns.Flat(h, "Reset", 12, function() ns.ResetPicks(ns.View(), slot) end); head.reset:SetSize(46, 24); head.reset:SetPoint("RIGHT", -4, 0)
    head.vs = ns.Text(h, 12, C.muted); head.vs:SetPoint("LEFT", head.slot, "RIGHT", 8, 0); head.vs:SetPoint("RIGHT", head.reset, "LEFT", -4, 0)
    list = ns.List(p)
    list:SetPoint("TOPLEFT", 0, -26); list:SetSize(580 - 2 - LEFT, 472 - 2 - 32 - 36 - 26)
    head.drop = ns.Flat(h, "Remove", 12, function() said = nil; ns.DropGoal(ns.View()) end); head.drop:SetSize(54, 24); head.drop:SetPoint("RIGHT", -4, 0)
    head.import = ns.Flat(h, "Import", 12, function() said = nil; ns.goalOpen = true; ns.Changed() end); head.import:SetSize(48, 24); head.import:SetPoint("RIGHT", head.drop, "LEFT", 0, 0)
    head.undo = ns.Flat(h, "Undo", 12, function() said = nil; ns.UndoGoal(ns.View()) end); head.undo:SetSize(42, 24); head.undo:SetPoint("RIGHT", head.import, "LEFT", 0, 0)
    head.key = ns.Text(h, 11, C.muted, "RIGHT"); head.key:SetPoint("RIGHT", -10, 0); head.key:SetText("# rank by EP")
    head.panel = h
    Paste(p)
end

local function Line(h, text, color) local r = list:Row("section", h, Section); r.text:SetText(text); ns.Paint(r.text, color) end
-- a target on the picture of an item that the site puts in its set for this build
local function Tag(r, b, it)
    if not r.tag then
        r.tag = r.icon:CreateTexture(nil, "OVERLAY", nil, 6); r.tag:SetTexture(ns.MEDIA .. "goal"); r.tag:SetSize(12, 12); r.tag:SetPoint("TOPLEFT", -3, 3)
    end
    local set, aimed = ns.Preset(b, ns.P().phase == "raid" and "bis" or "pre"), false
    for _, x in ipairs(set and ns.GoalItems(b, slot, set) or {}) do aimed = aimed or x.id == it.id end
    r.tag:SetShown(aimed)
end
-- another class: the ranks by the base weights, and what each item loses to the first
local function DrawGuest(b)
    local board = ns.Board(b, ns.P().phase == "raid")
    for _, s in ipairs(ns.SLOTS) do
        local r, on = rows[s.key], s.key == slot
        r.back:SetShown(on); r.mark:SetShown(on); ns.Paint(r.name, on and C.ink or C.dim)
        r.icons[1]:Hide()
        for k = 1, 3 do local e = board[s.key][k]; r.icons[k + 1]:Set(e and e.it) end
    end
    head.worn:Hide(); head.reset:Hide()
    head.slot:SetText(ns.SLOT[slot].name); head.vs:SetText(b.name .. (b.trust == "low" and ", rough weights" or "") .. ", gap to the first in EP")
    list:Begin("guest" .. b.key .. slot .. ns.P().phase)
    for i, e in ipairs(board[slot]) do
        if i > SHOWN then break end
        local r, it, s = list:Row("item", LINE, Row), e.it, ns.Sources(e.it)
        r.icon:Set(it); Tag(r, b, it)
        r.name:SetText((ns.Look(it))); ns.Paint(r.name, ns.QualityColor(it.quality))
        local from = s[1]; for _, x in ipairs(s) do if x.kind == "d" then from = x break end end
        r.kind:SetTexture(ns.MEDIA .. "k_" .. (from and from.kind or "w"))
        r.sub:SetText(ns.Missing(b, it) .. ns.SourceText(from, it))
        r.gain:SetText(e.gap > -ns.EPS and "" or ns.Percent(e.gap)); ns.Paint(r.gain, C.muted)
        r.place:SetText("#" .. e.rank); ns.Paint(r.place, e.rank <= 3 and C.accent or C.dim); r.place:Show()
        r.own:Hide(); for _, btn in ipairs(r.ranks) do btn:Hide() end
    end
    list:Finish()
end

local function DrawRow(b, e)
    local r, it = list:Row("item", LINE, Row), e.it
    local gain, s = ns.Gain(b, slot, it), ns.MainSource(it)
    r.id, r.has = it.id, ns.Has(b, it.id)
    r.place:Hide(); r.own:Show(); for _, btn in ipairs(r.ranks) do btn:Show() end
    r.icon:Set(it); Tag(r, b, it)
    r.name:SetText((ns.Look(it))); ns.Paint(r.name, ns.QualityColor(it.quality))
    r.kind:SetTexture(ns.MEDIA .. "k_" .. (s and s.kind or "w"))
    r.sub:SetText(ns.Missing(b, it) .. (it.speed and ("%.2f, "):format(it.speed) or "") .. ns.SourceText(s, it))
    r.gain:SetText(ns.GainText(b, it, gain, r.has)); ns.Paint(r.gain, gain > ns.EPS and C.up or C.muted)
    r.own.tex:SetVertexColor(unpack(r.has and C.up or C.low))
    local rank = 0
    for i, id in ipairs(ns.Picks(b, slot)) do if id == it.id then rank = i end end
    for k, btn in ipairs(r.ranks) do
        btn.back:SetShown(k == rank)
        btn.back:SetVertexColor(unpack(k == 1 and C.accent or C.control))
        ns.Paint(btn.label, k == rank and (k == 1 and C.bg or C.ink) or C.muted)
    end
end

local WHY = "The site builds each set as a whole. The number is the rank by EP, which scores one item at a time: a set bonus is not in it."
-- a set of the site or the player's own list: what is left to get first, then what they have. Of another class: its items in order
local function DrawGoal(b, set)
    local guest = ns.guest ~= nil
    local left, have, n, top = {}, {}, 0, nil
    local board = ns.Board(b, set.preset ~= "pre")
    for i, S in ipairs(ns.SLOTS) do
        local r, aims, worn, on = rows[S.key], ns.GoalItems(b, S.key, set), ns.Worn(b, S.key), S.key == slot
        r.back:SetShown(on); r.mark:SetShown(on); ns.Paint(r.name, on and C.ink or C.dim)
        r.icons[1]:Set(worn[1] and ns.Item(worn[1].id), worn[1] and worn[1].link); r.icons[1]:SetShown(not guest)
        r.icons[4]:Hide()
        r.icons[3]:SetShown(#S.inv > 1)
        for k = 1, 2 do r.icons[k + 1]:Set(aims[k], nil, not guest and aims[k] and ns.GoalHas(b, aims[k])) end
        for k, it in ipairs(aims) do
            n = n + 1
            local has = not guest and ns.GoalHas(b, it)
            local e = { it = it, slot = S, at = i * 10 + k, has = has, gain = not guest and ns.GoalGain(b, S.key, it) or 0 }
            for _, x in ipairs(board[S.key]) do if x.id == it.id then e.rank = x.rank; if guest then e.gain = x.gap end break end end
            table.insert(has and have or left, e)
        end
    end
    head.worn:SetShown(not guest)
    head.slot:SetText(set.preset and ns.AimName(set.preset) or "My list")
    head.vs:SetText(guest and b.name or ("%d of %d"):format(#have, n))
    if not guest then
        table.sort(left, function(x, y) local p, q = ns.Counted(b, x.it, x.gain), ns.Counted(b, y.it, y.gain)
            if p ~= q then return p > q end return x.at < y.at end)
    end
    list:Begin("goal" .. (set.preset or "") .. b.key)
    if said and good == b.key then Line(24, said, C.up) end
    if set.rough then Line(24, "The site calls this set a placeholder", C.note) end
    for part, group in ipairs({ left, have }) do
        if part == 2 and #group > 0 then Line(24, "You have", C.muted) end
        for _, e in ipairs(group) do
            local it, s = e.it, ns.MainSource(e.it)
            local r = list:Row("goal", LINE + (it.enchant and 14 or 0), GoalRow)
            if e.slot.key == slot and not top then top = r end
            r.id, r.has = it.id, e.has
            r.back:SetShown(e.slot.key == slot)
            r.icon:Set(it)
            r.name:SetText((ns.Look(it))); ns.Paint(r.name, ns.QualityColor(it.quality))
            r.kind:SetTexture(ns.MEDIA .. "k_" .. (s and s.kind or "u"))
            local needs = ns.NEEDS[it.id]
            r.sub:SetText(e.slot.name .. ", " .. ns.Missing(b, it) .. (needs and ns.Hex(C.note) .. "needs " .. needs .. "|r" or ns.SourceText(s, it)))
            r.enchant:SetText(it.enchant and "+ " .. it.enchant or "")
            if guest then r.gain:SetText(e.gain > -ns.EPS and "" or ns.Percent(e.gain)); ns.Paint(r.gain, C.muted)
            else r.gain:SetText(e.has and "" or ns.GainText(b, it, e.gain)); ns.Paint(r.gain, e.gain > ns.EPS and C.up or C.muted) end
            r.place:SetText(e.rank and "#" .. e.rank or "-"); ns.Paint(r.place, e.rank and e.rank <= 3 and C.accent or C.dim)
            r.own:SetShown(not guest); r.own.tex:SetVertexColor(unpack(e.has and C.up or C.low))
        end
    end
    if set.preset then Line(40, WHY, C.muted) end
    list:Finish()
    if jump and top then list:To(top) end
    jump = false
end
-- the site has no such set for this spec
local function DrawNone(b, aim)
    for _, S in ipairs(ns.SLOTS) do
        local r, worn, on = rows[S.key], ns.Worn(b, S.key)[1], S.key == slot
        r.back:SetShown(on); r.mark:SetShown(on); ns.Paint(r.name, on and C.ink or C.dim)
        r.icons[1]:Set(worn and ns.Item(worn.id), worn and worn.link); r.icons[1]:SetShown(not ns.guest)
        for k = 2, 4 do r.icons[k]:Hide() end
    end
    head.worn:SetShown(not ns.guest)
    head[2]:SetText(""); head.slot:SetText(ns.AimName(aim)); head.vs:SetText(b.name)
    list:Begin("none")
    Line(60, ("WoWSims has no %s set for this spec yet.%s"):format(ns.AimName(aim), ns.guest and "" or " Tooltips and loot follow the top 3 meanwhile. My list takes a set made on the site."), C.muted)
    list:Finish()
end

local function Draw(b)
    local aim = ns.Shown()
    local own, listed = aim == "list", aim ~= "top"
    local set
    if ns.guest then set = listed and ns.Preset(b, aim) or nil else set = ns.Goal(b) end
    local open = own and (not set or ns.goalOpen == true)
    paste:SetShown(open); list:SetShown(not open); head.panel:SetShown(not open)
    head.import:SetShown(own); head.drop:SetShown(own); head.undo:SetShown(own and ns.CanUndoGoal(b))
    head[2]:SetText(listed and "Goal" or "1"); head[3]:SetShown(not listed); head[4]:SetShown(not listed)
    for _, r in pairs(rows) do for k = 1, 4 do r.icons[k]:Show() end end
    head.key:SetShown(listed and not own and set ~= nil)
    if not own then said = nil end
    if open then
        local has = ns.HasGoal(b)
        paste.sub:SetText("For " .. b.name .. ", or the spec of the export")
        paste.say:SetText(said or ""); ns.Paint(paste.say, good and C.up or C.note)
        paste.back:SetShown(has); paste.undo:SetShown(not has and ns.CanUndoGoal(b))
        if not has then                                  -- no list yet: only what is worn, beside the place to paste
            for _, s in ipairs(ns.SLOTS) do
                local r, worn = rows[s.key], ns.Worn(b, s.key)[1]
                r.back:Hide(); r.mark:Hide(); ns.Paint(r.name, C.dim)
                r.icons[1]:Set(worn and ns.Item(worn.id), worn and worn.link)
                for k = 2, 4 do r.icons[k]:Hide() end
            end
            head.worn:Show(); head[2]:SetText("")
            return
        end
        set = ns.Char().goals[b.key]
    end
    if listed then
        head.reset:Hide()
        if set then return DrawGoal(b, set) end
        return DrawNone(b, aim)
    end
    if ns.guest then return DrawGuest(b) end
    head.worn:Show()
    for _, s in ipairs(ns.SLOTS) do
        local r, worn, picks, on = rows[s.key], ns.Worn(b, s.key), ns.Picks(b, s.key), s.key == slot
        r.back:SetShown(on); r.mark:SetShown(on); ns.Paint(r.name, on and C.ink or C.dim)
        r.icons[1]:Set(worn[1] and ns.Item(worn[1].id), worn[1] and worn[1].link)
        for k = 1, 3 do
            local it = picks[k] and ns.Item(picks[k])
            local has = it and ns.Has(b, it.id)
            r.icons[k + 1]:Set(it, nil, has, it and not has and not ns.IsUpgrade(b, s.key, it))
        end
    end
    local worn = ns.Worn(b, slot)[1]
    head.slot:SetText(ns.SLOT[slot].name)
    local wornItem = worn and ns.Item(worn.id)
    head.vs:SetText(wornItem and "EP vs " .. (ns.Look(wornItem)) .. " " .. ns.Missing(b, wornItem) or worn and "The worn item is unknown, it counts as 0" or "Nothing worn")
    head.reset:SetShown(ns.OwnPicks(b, slot) ~= nil)

    -- the picks, the best by EP and what is worn, in one list; the effects EP cannot score come after, to rank by hand
    local seen, all, blind = {}, {}, {}
    local function add(it)
        if not it or seen[it.id] then return end
        seen[it.id] = true
        local e = { it = it, ep = ns.Score(b, slot, it) }
        if ns.Unscored(b, it) and ns.Gain(b, slot, it) < ns.EPS and not ns.Has(b, it.id) then blind[#blind + 1] = e else all[#all + 1] = e end
    end
    for _, id in ipairs(ns.Picks(b, slot)) do add(ns.Item(id)) end
    for _, w in ipairs(ns.Worn(b, slot)) do add(ns.ItemOf(w.link)) end
    for _, e in ipairs(ns.Pool(b, slot)) do if #all < SHOWN or ns.Unscored(b, e.it) and #blind < SHOWN then add(e.it) end end
    local function byEP(x, y) if x.ep ~= y.ep then return x.ep > y.ep end return x.it.id < y.it.id end
    table.sort(all, byEP); table.sort(blind, byEP)
    list:Begin(b.key .. slot)
    for _, e in ipairs(all) do DrawRow(b, e) end
    if #blind > 0 then
        Line(24, "Effects that nothing could score, rank them yourself", C.muted)
        for _, e in ipairs(blind) do DrawRow(b, e) end
    end
    list:Finish()
end
function ns.ShowSlot(key) slot, jump = key, true; ns.Open("gear") end

ns.AddPage("gear", "Gear", { build = Build, draw = Draw, bar = true })
