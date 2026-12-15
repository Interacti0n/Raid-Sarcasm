local _, ns = ...
local p, view
local PAGE = 5
local muted = "|cffb2bdcc"
local check = "|TInterface\\Buttons\\UI-CheckBox-Check:15:15|t "

function ns.Star()
    return "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_1:16:16|t"
end

local function StopDelete()
    p.deleteUntil = nil
    p.remove:SetText(ns.Text("remove"))
    ns.Style(p.remove)
end

local function Tick(self, elapsed)
    self.elapsed = self.elapsed + elapsed
    if self.elapsed >= 0.1 then
        self.elapsed = self.elapsed % 0.1
        ns.UpdateCooldown()
    end
end

function ns.UpdateCooldown()
    if not p or not p:IsShown() then return end
    if p.deleteUntil and GetTime() >= p.deleteUntil then StopDelete() end
    local left = ns.Remaining()
    p.send:SetText(left > 0 and string.format("%.1f s", left) or ns.Text("send"))
    local ready = not p.editing and p.preview and p.preview.guid and #p.preview.text <= 255
    local ok = ready and left == 0 and p.current ~= "hidden"
    ns.Active(p.test, ready)
    ns.Active(p.send, ok)
    ns.Style(p.send, ok and "primary" or "muted")
    local ticking = not p.editing and (left > 0 or p.deleteUntil ~= nil)
    if p.ticking ~= ticking then
        p.ticking = ticking
        p:SetScript("OnUpdate", ticking and Tick or nil)
    end
end

local function Deselect()
    p.chosen, p.preview = nil, nil
    StopDelete()
end

local function CategoryTitle(id)
    return ns.byID[id] and ns.GetCategoryLabel(id) or ns.Text(id)
end

local function PageCount()
    return math.max(1, math.ceil(#p.lines / PAGE))
end

local function RenderTarget()
    local name = UnitName("target")
    p.target:SetText(name and ns.Text("target") .. "   " .. ns.theme.link .. name .. "|r" or ns.theme.title .. ns.Text("noTarget") .. "|r")
    return name
end

local function RenderPreview(hint)
    local line, preview = p.chosen, p.preview
    local text = hint or ns.Text("hint")
    if preview then
        text = ns.theme.title .. (UnitName("player") or "") .. " " .. preview.text .. "|r"
        if #preview.text > 255 then text = "|cffff8b78" .. ns.Text("tooLong") .. "|r" end
    elseif line then
        text = ns.Text("noTarget")
    elseif not hint and #p.lines == 0 then
        local empty = p.current == "hidden" and "emptyHidden"
            or p.current == "favorites" and "emptyFavorites"
            or p.current == "search" and "noResults"
            or (p.current == "recent" or p.current == "top") and "emptyHistory"
            or (ns.byID[p.current] and ns.byID[p.current].user) and "emptyCustom" or "empty"
        text = ns.Text(empty)
    end
    p.sentence:SetText(text)
    local custom = line and line.custom
    local hidden, sorting = p.current == "hidden", p.current == "favorites"
    ns.Visible(p.add, ns.byID[p.current] and not ns.db.soft)
    ns.Visible(p.edit, custom and not hidden)
    ns.Visible(p.remove, custom and not hidden)
    ns.Visible(p.hideLine, line)
    ns.Visible(p.send, not hidden)
    ns.Visible(p.up, sorting and line)
    ns.Visible(p.down, sorting and line)
    if sorting and line then
        ns.Active(p.up, line ~= p.lines[1])
        ns.Active(p.down, line ~= p.lines[#p.lines])
    end
    p.hideLine:SetText(ns.Text(hidden and "restore" or "hide"))
    p.test:SetText(ns.Text("testLine"))
    for _, row in ipairs(p.rows) do
        if row.item then
            local selected = row.item == line
            ns.Style(row, selected and "accent" or "plain")
            row.marker:SetText(selected and check or "")
            local fav = ns.IsFavorite(row.item)
            row.star:SetText(ns.Star())
            row.star:SetAlpha(fav and 1 or 0.45)
            ns.Style(row.star, selected and "accent" or "plain")
        end
    end
    ns.UpdateCooldown()
end

local function Render(hint)
    local target = RenderTarget()
    if p.editing then ns.LayoutEditor() return end
    if p.preview and (p.preview.guid ~= UnitGUID("target") or
        p.preview.text ~= ns.FormatMessage(p.chosen.text, target)) then
        Deselect()
        hint = ns.Text("changed")
    end
    local compact = ns.db.compact
    local w = p.w
    local searching = p.current == "search"
    p.header:SetText(ns.theme.title .. "RaidSarcasm|r     " .. CategoryTitle(p.current))
    p.language:SetText(ns.shortCodes[ns.messageLocale] .. (ns.db.emotes == "auto" and " *" or ""))
    p.tone:SetText(ns.Text(ns.db.soft and "soft" or "full"))
    for i, b in ipairs(p.tabs) do
        local id = i == 1 and p.lastCategory or b.id
        local current = id == p.current
        b:SetText((current and ns.theme.link or muted) .. CategoryTitle(id) .. "|r")
        ns.Style(b, current and "accent" or "bar")
    end
    ns.Visible(p.query, searching)
    ns.Visible(p.clear, searching)
    p.clear:SetText(ns.Text("clear"))
    local pages = PageCount()
    p.page = math.max(1, math.min(p.page, pages))
    p.counter:SetText(p.page .. " / " .. pages)
    ns.Active(p.prev, p.page > 1)
    ns.Active(p.next, p.page < pages)
    local y = searching and 68 or 35
    local pageStart = (p.page - 1) * PAGE
    for i, row in ipairs(p.rows) do
        local item = p.lines[pageStart + i]
        row.item = item
        ns.Visible(row, item)
        ns.Visible(row.star, item)
        if item then
            local text = ns.FormatMessage(item.text, target)
            if p.current == "top" then text = ns.theme.title .. ns.Uses(item) .. "x|r  " .. text end
            row.label:SetText(text)
            row.label:SetWidth(w - 83)
            local measured = row.label:GetStringHeight()
            local height = math.max(compact and 29 or 37, math.ceil(measured) + (compact and 7 or 11))
            ns.Place(row, view, 8, y, w - 51, height)
            ns.Place(row.label, row, 24, math.floor((height - measured) / 2))
            ns.Place(row.marker, row, 5, math.floor((height - 15) / 2))
            ns.Place(row.star, view, w - 42, y, 34, height)
            y = y + height + 2
        end
    end
    if #p.lines == 0 then y = y + 6 end
    ns.Place(p.meta, view, 12, y + 6, w - 24)
    local meta = ns.Text("preview") .. "     " .. ns.Text(p.current == "hidden" and "onlyMe" or "localChat")
    if p.current == "top" then
        local total = 0
        for _, line in ipairs(p.lines) do total = total + ns.Uses(line) end
        meta = meta .. "     " .. ns.Text("count") .. " " .. total
    end
    p.meta:SetText(muted .. meta .. "|r")
    p.sentence:SetWidth(w - 24)
    RenderPreview(hint)
    ns.Place(p.sentence, view, 12, y + 25)
    y = y + 30 + math.max(31, math.ceil(p.sentence:GetStringHeight()))
    ns.Place(p.prev, view, 8, y)
    ns.Place(p.counter, view, 40, y + 7)
    ns.Place(p.next, view, 96, y)
    ns.Place(p.add, view, 133, y)
    ns.Place(p.test, view, w - 204, y)
    ns.Place(p.send, view, w - 110, y)
    if p.current == "hidden" then
        ns.Place(p.hideLine, view, w - 110, y)
    elseif p.chosen then
        -- Keep the main actions still. Secondary controls sit on a separate row.
        y = y + 34
        ns.Place(p.up, view, 8, y)
        ns.Place(p.down, view, 44, y)
        ns.Place(p.edit, view, 90, y)
        ns.Place(p.remove, view, 166, y)
        ns.Place(p.hideLine, view, w - 110, y)
    end
    p.add:SetText(ns.Text("add"))
    p.edit:SetText(ns.Text("edit"))
    view:SetSize(w, y + 37)
    p.h = 64 + y + 37
    ns.Layout()
end

local function Select(row)
    if not row.item then return end
    Deselect()
    p.chosen = row.item
    local target = UnitName("target")
    if target then
        p.preview = { guid = UnitGUID("target"), text = ns.FormatMessage(row.item.text, target), key = row.item.key }
    end
    Render()
end

local function Favorite(row)
    local item = row.item
    if not item then return end
    ns.ToggleFavorite(item)
    if p.current == "favorites" then ns.ReloadPicker() else RenderPreview() end
end

function ns.ReloadPicker(hint, locate)
    Deselect()
    local last = ns.byID[p.lastCategory]
    if not ns.Enabled(last) or (last.user and ns.db.soft) then p.lastCategory = "fire" end
    local entry = ns.byID[p.current]
    if entry and (not ns.Enabled(entry) or (entry.user and ns.db.soft)) then
        p.current, p.page = p.lastCategory, 1
    end
    p.w = ns.db.compact and 424 or 472
    local w = p.w
    ns.Place(p.header, p, 1, 1, w - 34)
    ns.Place(p.close, p, w - 32, 2)
    ns.Place(p.tone, p, w - 180, 34)
    ns.Place(p.language, p, w - 60, 34)
    p.target:SetWidth(w - 196)
    p.target:SetHeight(19)
    local x = 8
    for i, tab in ipairs(p.tabs) do
        local size = i == 1 and w - 263 or (i == 4 and 71 or 85)
        ns.Place(tab, view, x, 3, size)
        x = x + size + 2
    end
    ns.Place(p.query, view, 18, 36, w - 111)
    ns.Place(p.clear, view, w - 79, 36)
    p.lines = ns.GetLines(p.current, p.query:GetText())
    if locate then
        for i, item in ipairs(p.lines) do
            if item.key == locate then p.page = math.ceil(i / PAGE) break end
        end
    end
    Render(hint)
end

local function ChangePage(delta)
    if p.editing or p.page + delta < 1 or p.page + delta > PageCount() then return end
    Deselect()
    p.page = p.page + delta
    Render()
end

function ns.OpenCategory(id, query)
    local cat = ns.byID[id]
    if cat and not ns.Enabled(cat) then ns.Print(ns.Text("packOff")) return end
    if cat and cat.user and ns.db.soft then ns.Print(ns.Text("tone")) return end
    if not cat and id ~= "favorites" and id ~= "recent" and id ~= "top" and id ~= "search" and id ~= "hidden" then return end
    if p.editing then ns.LeaveEditor(false) end
    p.query:ClearFocus()
    p.current, p.page = id, 1
    if ns.byID[id] then p.lastCategory = id end
    if id == "search" then
        p.settingQuery = true
        p.query:SetText(query or "")
        p.settingQuery = false
    end
    p:Show()
    ns.ReloadPicker()
    if id == "search" then p.query:SetFocus() end
end

local function Remove()
    if not p.chosen or not p.chosen.custom then return end
    if not p.deleteUntil or GetTime() >= p.deleteUntil then
        p.deleteUntil = GetTime() + 4
        p.remove:SetText(ns.Text("confirm"))
        ns.Style(p.remove, "danger")
        ns.UpdateCooldown()
        return
    end
    ns.ForgetDraft(p.chosen.custom, p.chosen.key)
    ns.DeleteCustom(p.chosen)
    ns.ReloadPicker()
end

local function Move(delta)
    if not p.chosen or not ns.MoveFavorite(p.chosen, delta) then return end
    local item = p.chosen
    p.lines = ns.GetLines("favorites")
    for i, current in ipairs(p.lines) do
        if current == item then
            p.page = math.ceil(i / PAGE)
            break
        end
    end
    StopDelete()
    Render()
end

local function HideLine()
    if p.chosen then
        ns.SetLineHidden(p.chosen, p.current ~= "hidden")
        ns.RefreshUI()
    end
end

local function Test()
    if p.editing or not p.chosen then return end
    local ok, reason = ns.TestEmote(p.chosen, p.preview)
    if not ok then
        Deselect()
        Render(ns.Text(reason))
    end
end

local function Send()
    if p.editing or not p.chosen or p.current == "hidden" then return end
    local sent, reason = ns.SendEmote(p.chosen, p.preview)
    if sent then p:Hide() return end
    if reason == "wait" then ns.UpdateCooldown() return end
    Deselect()
    Render(ns.Text(reason))
end

function ns.CreatePicker()
    p = ns.Frame("RaidSarcasmPicker", UIParent, 472, 390)
    ns.picker = p
    p:Hide()
    p:SetFrameStrata("DIALOG")
    p.elapsed, p.w, p.h, p.lastCategory = 0, 472, 390, "fire"
    p.header = ns.Button(p, 435, 29, 1, 1, function() end, "adjust")
    p.header:GetFontString():SetJustifyH("LEFT")
    ns.Style(p.header, "bar")
    ns.Drag(p, p.header, "pickerPosition")
    p.close = ns.Button(p, 30, 27, 440, 2, ns.ClosePicker, "close")
    p.close:SetText("X")
    p.target = ns.Label(p, 260, 12, 37)
    p.tone = ns.Button(p, 116, 25, 300, 34, ns.ToggleTone, "tone")
    p.language = ns.Button(p, 52, 25, 412, 34, function() ns.CycleLanguage("emotes") end,
        function() return ns.Text("emotes") .. " · " .. ns.localeNames[ns.messageLocale]
            .. (ns.db.emotes == "auto" and " (" .. ns.Text("follow") .. ")" or "") end)
    view = ns.Frame(nil, p, 472, 326)
    p.view = view
    ns.Place(view, p, 0, 64)
    p.tabs, p.rows = {}, {}
    for i, key in ipairs({ "category", "favorites", "recent", "search" }) do
        local id = key
        local function name() return id == "category" and p.lastCategory or id end
        local b = ns.Button(view, 100, 27, 0, 0, function() ns.OpenCategory(name()) end,
            function() return id == "search" and ns.Text("find") or CategoryTitle(name()) end)
        b.id = id
        b:GetFontString():SetWordWrap(false)
        p.tabs[i] = b
    end
    p.query = ns.EditBox(view, 18, 36, 355, 80)
    p.query:SetScript("OnTextChanged", function()
        if not p.editing and not p.settingQuery and p.current == "search" and p:IsShown() then
            p.page = 1
            ns.ReloadPicker()
        end
    end)
    p.query:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    p.query:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    p.clear = ns.Button(view, 71, 25, 0, 0, function() p.query:SetText("") p.query:SetFocus() end)
    for i = 1, PAGE do
        local row = ns.Button(view, 420, 37, 0, 0, Select)
        row.marker = ns.Label(row, 20, 5, 6)
        row.label = ns.Label(row, 382, 24, 5)
        row.label:SetWordWrap(true)
        row.label:SetNonSpaceWrap(true)
        row.star = ns.Button(view, 34, 37, 0, 0, function() Favorite(row) end, function()
            if row.item then return ns.Text(ns.IsFavorite(row.item) and "unstar" or "star") end
        end)
        ns.Tip(row, function()
            if not row.item then return end
            return CategoryTitle(row.item.category) .. "   " .. ns.Text("uses") .. " " ..
                ns.Uses(row.item) .. (row.item.custom and "   " .. ns.Text("customAlias") or "")
        end)
        p.rows[i] = row
    end
    p.meta = ns.Label(view, 440, 0, 0)
    p.sentence = ns.Label(view, 440, 0, 0)
    p.sentence:SetWordWrap(true)
    p.sentence:SetNonSpaceWrap(true)
    p.prev = ns.Button(view, 28, 28, 0, 0, function() ChangePage(-1) end, "previous")
    p.prev:SetText("<")
    p.counter = ns.Label(view, 52, 0, 0)
    p.counter:SetJustifyH("CENTER")
    p.next = ns.Button(view, 28, 28, 0, 0, function() ChangePage(1) end, "nextPage")
    p.next:SetText(">")
    p.add = ns.Button(view, 80, 28, 0, 0, function() ns.OpenEditor(p.current) end, "prompt")
    p.edit = ns.Button(view, 72, 28, 0, 0, function() ns.OpenEditor(p.chosen.custom, p.chosen) end)
    p.remove = ns.Button(view, 88, 28, 0, 0, Remove)
    p.test = ns.Button(view, 90, 28, 0, 0, Test, "testHint")
    p.hideLine = ns.Button(view, 102, 27, 0, 0, HideLine, "hiddenHelp")
    p.up = ns.Button(view, 32, 27, 0, 0, function() Move(-1) end, "earlier")
    p.down = ns.Button(view, 32, 27, 0, 0, function() Move(1) end, "later")
    p.up:SetText("^")
    p.down:SetText("v")
    p.send = ns.Button(view, 102, 28, 0, 0, Send, "localChat")
    p:EnableMouseWheel(true)
    p:SetScript("OnMouseWheel", function(_, delta) ChangePage(delta > 0 and -1 or 1) end)
    p:SetScript("OnShow", function(self) self:RegisterEvent("PLAYER_TARGET_CHANGED") end)
    p:SetScript("OnEvent", function()
        local hadSelection = p.chosen
        Deselect()
        Render(hadSelection and ns.Text("changed") or nil)
    end)
    p:SetScript("OnHide", function(self)
        self.stopDrag()
        self:UnregisterEvent("PLAYER_TARGET_CHANGED")
        self:SetScript("OnUpdate", nil)
        self.ticking = false
        self.query:ClearFocus()
        if self.editing then ns.LeaveEditor(false) end
        Deselect()
        ns.Layout()
    end)
    if UISpecialFrames then table.insert(UISpecialFrames, "RaidSarcasmPicker") end
    ns.CreateEditor()
end
