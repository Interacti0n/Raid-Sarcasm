local _, ns = ...
local menu, header, body, picker
local categoryButtons, rows = {}, {}
local current, lines, selected, previewGUID, page
local PAGE_SIZE = 6
local COMPACT, EXPANDED = 210, 374

local function Frame(name, parent, width, height)
    local f = CreateFrame("Frame", name, parent)
    f:SetSize(width, height)
    f:EnableMouse(true)
    f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8" })
    f:SetBackdropColor(0.035, 0.045, 0.065, 0.96)
    return f
end

function ns.Label(parent, width, x, y, font)
    local f = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
    f:SetWidth(width)
    f:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
    f:SetJustifyH("LEFT")
    return f
end

function ns.Button(parent, width, height, x, y, action)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(width, height)
    b:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
    b:SetNormalFontObject("GameFontNormal")
    b:SetHighlightFontObject("GameFontHighlight")
    b:SetText("")
    b:SetScript("OnClick", action)
    local E = IsAddOnLoaded("ElvUI") and type(ElvUI) == "table" and ElvUI[1]
    if E and E.Skins and type(E.Skins.HandleButton) == "function" then
        pcall(E.Skins.HandleButton, E.Skins, b)
    end
    return b
end

local function RestorePosition()
    menu:ClearAllPoints()
    local p = ns.db.position
    if p then
        local scale = menu:GetEffectiveScale() / UIParent:GetEffectiveScale()
        menu:SetPoint(p.point, UIParent, p.relativePoint, p.x / scale, p.y / scale)
    else
        menu:SetPoint("TOPLEFT", UIParent, "CENTER", -menu:GetWidth() / 2, 13)
    end
end

local function Drag(frame, handle, save)
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    handle:RegisterForDrag("LeftButton")
    handle:SetScript("OnDragStart", function()
        if not ns.db.locked then frame:StartMoving() end
    end)
    handle:SetScript("OnDragStop", function()
        frame:StopMovingOrSizing()
        if save and not ns.db.locked then
            local scale = menu:GetEffectiveScale() / UIParent:GetEffectiveScale()
            ns.db.position = {
                point = "TOPLEFT", relativePoint = "BOTTOMLEFT",
                x = menu:GetLeft() * scale, y = menu:GetTop() * scale,
            }
            RestorePosition()
        end
    end)
end

function ns.SetVisible(visible)
    ns.db.visible = visible
    if visible then menu:Show() else menu:Hide() picker:Hide() end
end

local function Tick(self, elapsed)
    self.elapsed = self.elapsed + elapsed
    if self.elapsed >= 0.1 then
        self.elapsed = 0
        ns.UpdateCooldown()
    end
end

function ns.UpdateCooldown()
    if not picker or not picker:IsShown() then return end
    local left = ns.Remaining()
    picker.send:SetText(left > 0 and string.format("%.1f s", left) or ns.Text("send"))
    if left == 0 and selected and previewGUID then picker.send:Enable() else picker.send:Disable() end
    picker:SetScript("OnUpdate", left > 0 and Tick or nil)
end

local function Render()
    local target = UnitName("target")
    local guid = target and UnitGUID("target")
    if selected and previewGUID ~= guid then selected = nil end
    previewGUID = guid
    local pages = math.max(1, math.ceil(#lines / PAGE_SIZE))
    page = math.max(1, math.min(page, pages))
    local first = (page - 1) * PAGE_SIZE
    picker.title:SetText(current == "favorites" and ns.Text("favorites") or ns.GetCategoryLabel(current))
    picker.counter:SetText(page .. " / " .. pages)
    if page > 1 then picker.prev:Enable() else picker.prev:Disable() end
    if page < pages then picker.next:Enable() else picker.next:Disable() end
    picker.target:SetText(target and ns.Text("target") .. "  |cFF74DBF7" .. target .. "|r" or ns.Text("noTarget"))
    for i, row in ipairs(rows) do
        local item = lines[first + i]
        row.item = item
        if item then
            row:Show()
            row.star:Show()
            row.star:SetText(ns.db.favorites[item.key] and "|cffffce40*|r" or "|cff889099+|r")
            row:SetBackdropColor(0.08, selected == item and 0.32 or 0.10, selected == item and 0.44 or 0.15, 1)
            row.label:SetText(ns.FormatMessage(item.text, target))
        else
            row:Hide()
            row.star:Hide()
        end
    end
    picker.pendingDelete = nil
    picker.remove:SetText(ns.Text("remove"))
    if selected and selected.custom then picker.remove:Show() else picker.remove:Hide() end
    picker.preview:SetText(selected and ns.FormatMessage(selected.text, target)
        or ns.Text(#lines == 0 and "empty" or "hint"))
    picker.add:SetText(ns.Text("add"))
    if current == "favorites" then picker.add:Hide() else picker.add:Show() end
    ns.UpdateCooldown()
end

local function Reload()
    selected = nil
    lines = ns.GetLines(current)
    Render()
end

local function ChangePage(delta)
    if page + delta < 1 or page + delta > math.ceil(#lines / PAGE_SIZE) then return end
    selected = nil
    page = page + delta
    Render()
end

function ns.OpenCategory(id)
    current, page = id, 1
    picker.editor:Hide()
    picker:ClearAllPoints()
    local right = menu:GetRight()
    if menu:IsShown() and right then
        local available = UIParent:GetWidth() * UIParent:GetEffectiveScale() / menu:GetEffectiveScale()
        local toRight = available - right >= menu:GetLeft()
        picker:SetPoint(toRight and "TOPLEFT" or "TOPRIGHT", menu,
            toRight and "TOPRIGHT" or "TOPLEFT", toRight and 8 or -8, 0)
    else
        picker:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end
    picker:Show()
    Reload()
end

local function AddCustom()
    local text = picker.input:GetText():match("^%s*(.-)%s*$")
    if not ns.ValidMessage(text) then ns.Print(ns.Text("invalid")) return end
    for _, item in ipairs(lines) do
        if item.text == text then ns.Print(ns.Text("duplicate")) return end
    end
    table.insert(ns.db.custom[current], text)
    picker.editor:Hide()
    page = math.ceil((#lines + 1) / PAGE_SIZE)
    Reload()
end

local function RemoveCustom()
    if not selected or not selected.custom then return end
    if picker.pendingDelete ~= selected then
        picker.pendingDelete = selected
        picker.remove:SetText(ns.Text("confirm"))
        return
    end
    local custom = ns.db.custom[selected.custom]
    for i, text in ipairs(custom) do
        if text == selected.text then table.remove(custom, i) break end
    end
    ns.db.favorites[selected.key] = nil
    Reload()
end

local function CreatePicker()
    picker = Frame("RaidSarcasmPicker", UIParent, 474, 472)
    picker:Hide()
    picker:SetFrameStrata("DIALOG")
    picker.elapsed = 0
    Drag(picker, picker)
    picker.title = ns.Label(picker, 280, 12, 10, "GameFontNormalLarge")
    picker.target = ns.Label(picker, 434, 12, 34)
    ns.Button(picker, 26, 24, 440, 5, function() picker:Hide() end):SetText("X")
    picker.prev = ns.Button(picker, 30, 24, 302, 5, function() ChangePage(-1) end)
    picker.prev:SetText("<")
    picker.counter = ns.Label(picker, 60, 342, 11)
    picker.next = ns.Button(picker, 30, 24, 400, 5, function() ChangePage(1) end)
    picker.next:SetText(">")
    picker:EnableMouseWheel(true)
    picker:SetScript("OnMouseWheel", function(_, delta)
        if not picker.editor:IsShown() then ChangePage(delta > 0 and -1 or 1) end
    end)
    for i = 1, PAGE_SIZE do
        local top = 56 + (i - 1) * 47
        local row = CreateFrame("Button", nil, picker)
        rows[i] = row
        row:SetSize(418, 44)
        row:SetPoint("TOPLEFT", picker, "TOPLEFT", 10, -top)
        row:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8" })
        row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
        row.label = ns.Label(row, 400, 8, 1)
        row.label:SetHeight(42)
        row:SetScript("OnClick", function()
            selected = row.item
            Render()
        end)
        row.star = ns.Button(picker, 30, 34, 434, top + 5, function()
            local key = row.item.key
            ns.db.favorites[key] = not ns.db.favorites[key] or nil
            if current == "favorites" then Reload() else Render() end
        end)
    end
    picker.preview = ns.Label(picker, 450, 12, 341, "GameFontNormal")
    picker.preview:SetHeight(88)
    picker.add = ns.Button(picker, 144, 28, 10, 434, function()
        selected = nil
        Render()
        picker.editor:Show()
        picker.input:SetText("")
        picker.input:SetFocus()
    end)
    picker.remove = ns.Button(picker, 130, 28, 161, 434, RemoveCustom)
    picker.send = ns.Button(picker, 158, 28, 306, 434, function()
        if picker.editor:IsShown() then return end
        if selected and ns.SendEmote(selected.text, previewGUID) then
            picker:Hide()
        else
            Reload()
        end
    end)
    local editor = Frame(nil, picker, 474, 134)
    picker.editor = editor
    editor:SetFrameLevel(picker:GetFrameLevel() + 5)
    editor:SetPoint("BOTTOM", picker, "BOTTOM", 0, 0)
    editor:Hide()
    editor.prompt = ns.Label(editor, 450, 12, 10)
    local input = CreateFrame("EditBox", nil, editor, "InputBoxTemplate")
    picker.input = input
    input:SetAutoFocus(false)
    input:SetSize(432, 26)
    input:SetPoint("TOPLEFT", editor, "TOPLEFT", 21, -48)
    input:SetScript("OnEscapePressed", function() editor:Hide() end)
    input:SetScript("OnEnterPressed", AddCustom)
    editor:SetScript("OnHide", function() input:ClearFocus() end)
    editor.save = ns.Button(editor, 130, 28, 334, 96, AddCustom)
    editor.cancel = ns.Button(editor, 130, 28, 10, 96, function() editor:Hide() end)
    picker:SetScript("OnShow", function(self) self:RegisterEvent("PLAYER_TARGET_CHANGED") end)
    picker:SetScript("OnHide", function(self)
        self:UnregisterEvent("PLAYER_TARGET_CHANGED")
        self:SetScript("OnUpdate", nil)
        editor:Hide()
        selected = nil
    end)
    picker:SetScript("OnEvent", Reload)
end

function ns.RefreshUI()
    local db = ns.db
    menu:SetScale(db.scale)
    picker:SetScale(db.scale)
    local width = db.expanded and EXPANDED or COMPACT
    menu:SetWidth(width)
    header:SetWidth(width)
    header:SetText("Raid Sarcasm " .. (db.expanded and "[-]" or "[+]"))
    local n = 0
    for _, entry in ipairs(ns.categories) do
        local b = categoryButtons[entry.id]
        b:SetText(ns.GetCategoryLabel(entry.id))
        if db.hidden[entry.id] then
            b:Hide()
        else
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", body, "TOPLEFT", 5 + (n % 2) * 184, -5 - math.floor(n / 2) * 26)
            b:Show()
            n = n + 1
        end
    end
    body.favorites:SetText(ns.Text("favorites"))
    body.settings:SetText(ns.Text("settings"))
    body:SetHeight(math.ceil(n / 2) * 26 + 38)
    menu:SetHeight(db.expanded and 28 + body:GetHeight() or 26)
    if db.expanded then body:Show() else body:Hide() end
    RestorePosition()
    picker.editor.prompt:SetText(ns.Text("prompt"))
    picker.editor.save:SetText(ns.Text("save"))
    picker.editor.cancel:SetText(ns.Text("cancel"))
    if picker:IsShown() then Reload() end
end

function ns.ResetPosition()
    ns.db.position, ns.db.expanded, ns.db.scale = nil, false, 1
    picker:Hide()
    ns.Refresh()
    ns.SetVisible(true)
    ns.Print(ns.Text("reset"))
end

function ns.CreateUI()
    if menu then return end
    menu = Frame("RaidSarcasmMenu", UIParent, COMPACT, 26)
    header = ns.Button(menu, COMPACT, 26, 0, 0, function()
        ns.db.expanded = not ns.db.expanded
        if not ns.db.expanded then picker:Hide() end
        ns.RefreshUI()
    end)
    Drag(menu, header, true)
    body = Frame(nil, menu, EXPANDED, 100)
    body:SetPoint("TOPLEFT", menu, "TOPLEFT", 0, -28)
    for _, entry in ipairs(ns.categories) do
        local id = entry.id
        categoryButtons[id] = ns.Button(body, 180, 24, 0, 0, function() ns.OpenCategory(id) end)
    end
    body.favorites = ns.Button(body, 180, 24, 0, 0, function() ns.OpenCategory("favorites") end)
    body.settings = ns.Button(body, 180, 24, 0, 0, function() ns.OpenOptions() end)
    body.favorites:ClearAllPoints()
    body.favorites:SetPoint("BOTTOMLEFT", body, "BOTTOMLEFT", 5, 5)
    body.settings:ClearAllPoints()
    body.settings:SetPoint("BOTTOMRIGHT", body, "BOTTOMRIGHT", -5, 5)
    CreatePicker()
    ns.RefreshUI()
    ns.SetVisible(ns.db.visible)
end
