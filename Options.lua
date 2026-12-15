local _, ns = ...
local panel
local updating
local sections = { "general", "categories", "manage", "appearance", "transfer" }

local function LanguageButtons(parent, key, top)
    local group = { label = ns.Label(parent, 535, 16, top, "GameFontNormal") }
    for i, value in ipairs(ns.localeOrder) do
        local code = value
        group[code] = ns.Button(parent, 124, 24, 16 + (i - 1) * 128, top + 18, function()
            ns.SetLanguage(code, key)
        end)
    end
    return group
end

local function Slider(parent, name, x, low, high, step, change, y)
    y = y or 170
    local slider = CreateFrame("Slider", name, parent, "OptionsSliderTemplate")
    slider:SetSize(228, 16)
    slider:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
    slider:SetMinMaxValues(low, high)
    slider:SetValueStep(step)
    local left = slider.Low or _G[name .. "Low"]
    local right = slider.High or _G[name .. "High"]
    if left then left:SetText(tostring(low)) end
    if right then right:SetText(tostring(high)) end
    slider.caption = slider.Text or _G[name .. "Text"] or ns.Label(parent, 235, x, y - 22, "GameFontNormal")
    slider:SetScript("OnValueChanged", function(_, value)
        if not updating then change(math.floor(value / step + 0.5) * step) end
    end)
    return slider
end

local pageSize = 8

local function Toggle(b, on, text)
    ns.Style(b, on and "accent" or "plain")
    b:SetText((on and "|TInterface\\Buttons\\UI-CheckBox-Check:15:15|t " or "") .. text)
end

local function RenderCategories()
    local p, db = panel, ns.db
    local items = ns.OrderedCategories(true)
    local pages = math.ceil(#items / pageSize)
    p.page = math.max(1, math.min(p.page, pages))
    p.hint:SetText(ns.Text("pinHelp"))
    p.counter:SetText(p.page .. " / " .. pages)
    ns.Active(p.prev, p.page > 1)
    ns.Active(p.next, p.page < pages)
    for i, row in ipairs(p.rows) do
        local index = (p.page - 1) * pageSize + i
        local cat = items[index]
        ns.Visible(row, cat)
        if cat then
            local id = cat.id
            row.id = id
            local label = ns.GetCategoryLabel(id)
            row.nameLabel:SetText(ns.Icon(ns.byID[id].icon, 16) .. "  " .. label)
            if row.nameLabel:GetFontString():GetStringWidth() > 171 then row.nameLabel:SetText(label) end
            row.group:SetText(ns.Text(cat.group))
            row.toggle:SetText(ns.Text(db.hidden[id] and "show" or "hide"))
            row.nameLabel:SetAlpha(db.hidden[id] and 0.55 or 1)
            row.pin:SetText(ns.Text(db.pinned[id] and "unpin" or "pin"))
            ns.Style(row.pin, db.pinned[id] and "accent" or "plain")
            ns.Active(row.up, items[index - 1] and items[index - 1].group == cat.group)
            ns.Active(row.down, items[index + 1] and items[index + 1].group == cat.group)
        end
    end
end

local function RefreshPanel()
    local p, db = panel, ns.db
    for _, key in ipairs(sections) do
        p.tabs[key]:SetText(ns.Text(key))
        ns.Style(p.tabs[key], key == p.section and "accent" or "plain")
        ns.Visible(p.pages[key], key == p.section)
    end
    for _, key in ipairs({ "language", "emotes" }) do
        local group = p[key]
        local active = key == "language" and ns.activeLocale or ns.messageLocale
        group.label:SetText(ns.Text(key) .. "  ·  " .. ns.localeNames[active])
        for _, code in ipairs(ns.localeOrder) do
            local name = ns.localeNames[code] or ns.Text(key == "language" and "auto" or "follow")
            Toggle(group[code], db[key] == code, name)
        end
    end
    p.cooldown:SetValue(db.cooldown)
    p.cooldown.caption:SetText(ns.Text("cooldown") .. " " .. db.cooldown .. " s")
    p.scale:SetValue(db.scale * 100)
    p.scale.caption:SetText(ns.Text("scale") .. " " .. math.floor(db.scale * 100 + 0.5) .. "%")
    Toggle(p.lock, db.locked, ns.Text("lock"))
    Toggle(p.compact, db.compact, ns.Text("compact"))
    Toggle(p.mini, db.mini, ns.Text("mini"))
    Toggle(p.shared, ns.IsShared(), ns.Text("shared"))
    p.reset:SetText(ns.Text("resetButton"))
    p.tone:SetText(ns.Text(db.soft and "soft" or "full"))
    p.note:SetText(ns.Text("profileNote"))
    p.modeHint:SetText(ns.Text("tone"))
    ns.RenderExtraOptions(p, Toggle)
    if p.section == "categories" then RenderCategories() end
end

function ns.RefreshOptions()
    if not panel or updating then return end
    updating = true
    local ok, err = pcall(RefreshPanel)
    updating = false
    if not ok then
        ns.Print(ns.Text("optionsError"))
        ns.optionsError = err
    end
end

function ns.OpenOptions()
    if not panel then ns.Print(ns.Text("optionsError")) return end
    if InCombatLockdown() then ns.Print(ns.Text("combat")) return end
    ns.ClosePicker()
    InterfaceOptionsFrame_OpenToCategory(panel)
    InterfaceOptionsFrame_OpenToCategory(panel)
end

local function General(p, f)
    p.language = LanguageButtons(f, "language", 8)
    p.emotes = LanguageButtons(f, "emotes", 59)
    p.cooldown = Slider(f, "RaidSarcasmCooldown", 24, 0, 60, 1, function(value)
        ns.db.cooldown = value
        ns.UpdateCooldown()
        ns.RefreshOptions()
    end)
    p.scale = Slider(f, "RaidSarcasmScale", 286, 75, 125, 5, function(value)
        ns.db.scale = value / 100
        ns.Refresh()
    end)
    local function flag(key)
        return function()
            ns.db[key] = not ns.db[key]
            ns.Refresh()
        end
    end
    p.lock = ns.Button(f, 245, 24, 16, 200, flag("locked"))
    p.reset = ns.Button(f, 245, 24, 278, 200, ns.ResetPosition)
    p.compact = ns.Button(f, 245, 24, 16, 228, flag("compact"))
    p.mini = ns.Button(f, 245, 24, 278, 228, flag("mini"))
    p.tone = ns.Button(f, 245, 24, 16, 256, ns.ToggleTone)
    p.shared = ns.Button(f, 245, 24, 278, 256, ns.ToggleProfile)
    p.modeHint = ns.Label(f, 505, 16, 290)
    p.note = ns.Label(f, 505, 16, 326)
end

local function Categories(p, f)
    p.hint = ns.Label(f, 505, 16, 10)
    p.rows = {}
    for i = 1, pageSize do
        local row = ns.Frame(nil, f, 510, 31)
        ns.Place(row, f, 15, 44 + (i - 1) * 34)
        row.nameLabel = ns.Button(row, 179, 27, 0, 2, function() ns.ExportCategory(p, row.id) end,
            function() return ns.Text("export") .. " · " .. ns.GetCategoryLabel(row.id) end)
        row.nameLabel:GetFontString():SetWordWrap(false)
        row.nameLabel:GetFontString():SetJustifyH("LEFT")
        row.group = ns.Label(row, 90, 182, 9, "GameFontNormalSmall")
        row.toggle = ns.Button(row, 83, 27, 269, 2, function()
            ns.db.hidden[row.id] = not ns.db.hidden[row.id] or nil
            ns.Refresh()
        end)
        row.pin = ns.Button(row, 85, 27, 355, 2, function()
            ns.db.pinned[row.id] = not ns.db.pinned[row.id] or nil
            ns.Refresh()
        end)
        local function Move(delta)
            ns.MoveCategory(row.id, delta)
            for index, cat in ipairs(ns.OrderedCategories(true)) do
                if cat.id == row.id then p.page = math.ceil(index / pageSize) break end
            end
            ns.Refresh()
        end
        row.up = ns.Button(row, 30, 27, 443, 2, function() Move(-1) end, "earlier")
        row.down = ns.Button(row, 30, 27, 477, 2, function() Move(1) end, "later")
        row.up:SetText("^")
        row.down:SetText("v")
        p.rows[i] = row
    end
    p.prev = ns.Button(f, 36, 27, 178, 325, function() p.page = p.page - 1 RenderCategories() end, "previous")
    p.prev:SetText("<")
    p.counter = ns.Label(f, 90, 220, 331)
    p.counter:SetJustifyH("CENTER")
    p.next = ns.Button(f, 36, 27, 316, 325, function() p.page = p.page + 1 RenderCategories() end, "nextPage")
    p.next:SetText(">")
end

function ns.CreateOptions()
    if panel then return end
    local p = CreateFrame("Frame", "RaidSarcasmOptionsPanel", InterfaceOptionsFramePanelContainer)
    p.name, p.page, p.section = "RaidSarcasm", 1, "general"
    p:Hide()
    ns.Label(p, 500, 16, 10, "GameFontNormalLarge"):SetText("RaidSarcasm")
    p.tabs, p.pages = {}, {}
    local widths, x = { 94, 99, 122, 102, 78 }, 16
    for i, section in ipairs(sections) do
        local key = section
        p.tabs[key] = ns.Button(p, widths[i], 25, x, 33, function()
            p.section = key
            ns.RefreshOptions()
        end)
        x = x + widths[i] + 3
        p.pages[key] = ns.Frame(nil, p, 536, 365)
        ns.Place(p.pages[key], p, 0, 61)
    end
    General(p, p.pages.general)
    Categories(p, p.pages.categories)
    ns.CreateExtraOptions(p, Slider)
    p:SetScript("OnShow", function()
        ns.ClosePicker()
        ns.RefreshOptions()
    end)
    InterfaceOptions_AddCategory(p)
    panel = p
    ns.RefreshOptions()
end
