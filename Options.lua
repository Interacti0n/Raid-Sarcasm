local _, ns = ...
local panel
local updating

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

local function Slider(parent, name, x, low, high, step, change)
    local slider = CreateFrame("Slider", name, parent, "OptionsSliderTemplate")
    slider:SetSize(228, 16)
    slider:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -170)
    slider:SetMinMaxValues(low, high)
    slider:SetValueStep(step)
    local left = slider.Low or _G[name .. "Low"]
    local right = slider.High or _G[name .. "High"]
    if left then left:SetText(tostring(low)) end
    if right then right:SetText(tostring(high)) end
    slider.caption = slider.Text or _G[name .. "Text"] or ns.Label(parent, 235, x, 148, "GameFontNormal")
    slider:SetScript("OnValueChanged", function(_, value)
        if not updating then change(math.floor(value / step + 0.5) * step) end
    end)
    return slider
end

function ns.RefreshOptions()
    if not panel or updating then return end
    updating = true
    local db = ns.db
    for _, key in ipairs({ "language", "emotes" }) do
        local group = panel[key]
        local active = key == "language" and ns.activeLocale or ns.messageLocale
        group.label:SetText(ns.Text(key) .. " - " .. ns.localeNames[active])
        for _, code in ipairs(ns.localeOrder) do
            local name = ns.localeNames[code] or ns.Text(key == "language" and "auto" or "follow")
            group[code]:SetText((db[key] == code and "> " or "") .. name)
        end
    end
    panel.cooldown:SetValue(db.cooldown)
    panel.cooldown.caption:SetText(ns.Text("cooldown") .. " " .. db.cooldown .. " s")
    panel.scale:SetValue(db.scale * 100)
    panel.scale.caption:SetText(ns.Text("scale") .. " " .. math.floor(db.scale * 100 + 0.5) .. "%")
    panel.lock:SetText((db.locked and "[x] " or "[ ] ") .. ns.Text("lock"))
    panel.reset:SetText(ns.Text("resetButton"))
    panel.hint:SetText(ns.Text("categories"))
    for id, b in pairs(panel.buttons) do
        b:SetText((db.hidden[id] and "[ ] " or "[x] ") .. ns.GetCategoryLabel(id))
    end
    updating = false
end

function ns.OpenOptions()
    if not panel then ns.Print(ns.Text("optionsError")) return end
    if InCombatLockdown() then ns.Print(ns.Text("combat")) return end
    RaidSarcasmPicker:Hide()
    InterfaceOptionsFrame_OpenToCategory(panel)
    InterfaceOptionsFrame_OpenToCategory(panel)
end

function ns.CreateOptions()
    if panel then return end
    local p = CreateFrame("Frame", "RaidSarcasmOptionsPanel", InterfaceOptionsFramePanelContainer)
    p.name = "RaidSarcasm"
    ns.Label(p, 500, 16, 12, "GameFontNormalLarge"):SetText("RaidSarcasm")
    p.language = LanguageButtons(p, "language", 38)
    p.emotes = LanguageButtons(p, "emotes", 89)
    p.cooldown = Slider(p, "RaidSarcasmCooldown", 24, 0, 60, 1, function(value)
        ns.db.cooldown = value
        ns.UpdateCooldown()
        ns.RefreshOptions()
    end)
    p.scale = Slider(p, "RaidSarcasmScale", 286, 75, 125, 5, function(value)
        ns.db.scale = value / 100
        ns.Refresh()
    end)
    p.lock = ns.Button(p, 245, 24, 16, 214, function()
        ns.db.locked = not ns.db.locked
        ns.RefreshOptions()
    end)
    p.reset = ns.Button(p, 245, 24, 278, 214, ns.ResetPosition)
    p.hint = ns.Label(p, 515, 16, 250, "GameFontNormal")
    p.buttons = {}
    for i, entry in ipairs(ns.categories) do
        local id = entry.id
        p.buttons[id] = ns.Button(p, 168, 24, 16 + ((i - 1) % 3) * 171,
            272 + math.floor((i - 1) / 3) * 25, function()
                ns.db.hidden[id] = not ns.db.hidden[id] or nil
                ns.Refresh()
            end)
    end
    InterfaceOptions_AddCategory(p)
    panel = p
    ns.RefreshOptions()
end
