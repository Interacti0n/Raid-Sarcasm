local _, ns = ...
local lastSent

function ns.Print(text)
    print("|cFF1784D1RaidSarcasm:|r " .. text)
end

local function bounded(value, low, high)
    return type(value) == "number" and value >= low and value <= high
end

local anchors = {
    TOPLEFT = true, TOP = true, TOPRIGHT = true, LEFT = true, CENTER = true,
    RIGHT = true, BOTTOMLEFT = true, BOTTOM = true, BOTTOMRIGHT = true,
}

local function InitializeSettings()
    if type(RaidSarcasmDB) ~= "table" then RaidSarcasmDB = {} end
    local db = RaidSarcasmDB
    ns.db = db
    db.visible = db.visible ~= false
    db.expanded = db.expanded == true
    db.locked = db.locked == true
    if not bounded(db.cooldown, 0, 60) then db.cooldown = 3 end
    if not bounded(db.scale, 0.75, 1.25) then db.scale = 1 end
    db.language = ns.NormalizeLocale(db.language) or "auto"
    db.emotes = ns.NormalizeLocale(db.emotes) or "auto"
    for _, k in ipairs({ "hidden", "favorites", "custom" }) do
        if type(db[k]) ~= "table" then db[k] = {} end
    end
    for _, entry in ipairs(ns.categories) do
        local lines = db.custom[entry.id]
        local clean = {}
        if type(lines) == "table" then
            for _, line in ipairs(lines) do
                if ns.ValidMessage(line) then table.insert(clean, line) end
            end
        end
        db.custom[entry.id] = clean
    end
    local p = db.position
    if type(p) ~= "table" or not anchors[p.point] or not anchors[p.relativePoint]
        or not bounded(p.x, -100000, 100000) or not bounded(p.y, -100000, 100000) then
        db.position = nil
    end
    ns.ApplyLanguage()
end

function ns.Refresh()
    ns.RefreshUI()
    if ns.RefreshOptions then ns.RefreshOptions() end
end

local function LanguageHelp()
    ns.Print("/rsmenu language (auto, enUS, skSK, csCZ)")
    ns.Print("/rsmenu emotes (auto, enUS, skSK, csCZ)")
end

function ns.SetLanguage(code, key)
    code = ns.NormalizeLocale(code)
    if not code then LanguageHelp() return end
    key = key or "language"
    ns.db[key] = code
    ns.ApplyLanguage()
    ns.Refresh()
    ns.Print(ns.Text(key) .. " - " .. ns.localeNames[key == "language" and ns.activeLocale or ns.messageLocale])
end

function ns.Remaining()
    if not lastSent then return 0 end
    return math.max(0, math.ceil((ns.db.cooldown - (GetTime() - lastSent)) * 10) / 10)
end

function ns.FormatMessage(text, target)
    return (text:gsub("%%t", function() return target or "%t" end))
end

function ns.SendEmote(text, previewGUID)
    if not ns.ValidMessage(text) then ns.Print(ns.Text("invalid")) return false end
    local target = UnitName("target")
    if not target then ns.Print(ns.Text("noTarget")) return false end
    if not previewGUID or UnitGUID("target") ~= previewGUID then
        ns.Print(ns.Text("changed"))
        return false
    end
    local remaining = ns.Remaining()
    if remaining > 0 then ns.Print(ns.Text("wait", remaining)) return false end
    local formatted = ns.FormatMessage(text, target)
    if #formatted > 255 then ns.Print(ns.Text("tooLong")) return false end
    SendChatMessage(formatted, "EMOTE")
    lastSent = GetTime()
    return true
end

function ns.GetLines(id)
    local result = {}
    local function add(line)
        if id ~= "favorites" or ns.db.favorites[line.key] then table.insert(result, line) end
    end
    for _, entry in ipairs(ns.categories) do
        if entry.id == id or id == "favorites" then
            for _, line in ipairs(entry.lines) do add(line) end
            for _, text in ipairs(ns.db.custom[entry.id]) do
                add({ text = text, key = entry.id .. "/" .. text, custom = entry.id })
            end
        end
    end
    return result
end

local function RegisterCommands()
    for _, entry in ipairs(ns.categories) do
        local id = entry.id
        local key = "RAIDSARCASM_" .. id:upper()
        _G["SLASH_" .. key .. "1"] = entry.command
        SlashCmdList[key] = function() ns.OpenCategory(id) end
    end
    SLASH_RAIDSARCASM1 = "/rsmenu"
    SlashCmdList.RAIDSARCASM = function(input)
        local command, arg = string.match(input or "", "^%s*(%S*)%s*(.-)%s*$")
        command = command:lower()
        if command == "" then ns.SetVisible(not ns.db.visible)
        elseif command == "show" then ns.SetVisible(true)
        elseif command == "hide" then ns.SetVisible(false)
        elseif command == "reset" then ns.ResetPosition()
        elseif command == "settings" then ns.OpenOptions()
        elseif command == "favorites" then ns.OpenCategory("favorites")
        elseif command == "language" or command == "lang" then ns.SetLanguage(arg)
        elseif command == "emotes" then ns.SetLanguage(arg, "emotes")
        elseif command == "cooldown" then
            local seconds = tonumber(arg)
            if bounded(seconds, 0, 60) then
                ns.db.cooldown = seconds
                ns.UpdateCooldown()
                ns.Print(ns.Text("cooldown") .. " " .. seconds .. " s")
                if ns.RefreshOptions then ns.RefreshOptions() end
            else ns.Print("/rsmenu cooldown 0-60") end
        else
            ns.Print("/rsmenu show, hide, reset, settings, favorites, cooldown 0-60, help")
            LanguageHelp()
            for _, category in ipairs(ns.categories) do
                ns.Print(category.command .. " - " .. ns.GetCategoryLabel(category.id))
            end
        end
    end
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_LOGIN")
    InitializeSettings()
    RegisterCommands()
    ns.CreateUI()
    if not pcall(ns.CreateOptions) then ns.Print(ns.Text("optionsError")) end
    ns.Print(ns.Text("loaded"))
end)
