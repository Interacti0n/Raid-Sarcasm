local _, ns = ...
local lastSent

function ns.Print(text)
    print("|cFF1784D1RaidSarcasm:|r " .. text)
end

function ns.Refresh()
    ns.RefreshUI()
    if ns.RefreshIntegrations then ns.RefreshIntegrations() end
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

local function ValidatePreview(line, preview)
    if not line or not ns.ValidMessage(line.text) then return false, "invalid" end
    local target = UnitName("target")
    if not target then return false, "noTarget" end
    local formatted = ns.FormatMessage(line.text, target)
    if not preview or not preview.guid or UnitGUID("target") ~= preview.guid
        or preview.text ~= formatted or preview.key ~= line.key then return false, "changed" end
    if #formatted > 255 then return false, "tooLong" end
    return formatted
end

-- This path is local even with a valid target. No history or cooldown side effects.
function ns.TestEmote(line, preview)
    local text, reason = ValidatePreview(line, preview)
    if not text then return false, reason end
    ns.Print("|cff80d9ee[" .. ns.Text("onlyMe") .. "]|r " .. (UnitName("player") or "") .. " " .. text)
    return true
end

function ns.SendEmote(line, preview)
    local formatted, reason = ValidatePreview(line, preview)
    if not formatted then return false, reason end
    if ns.Remaining() > 0 then return false, "wait" end
    SendChatMessage(formatted, "EMOTE")
    lastSent = GetTime()
    ns.RecordUse(line.key)
    return true
end

function ns.ToggleTone()
    if ns.picker.editing then ns.LeaveEditor(false) end
    ns.db.soft = not ns.db.soft
    ns.Reindex()
    ns.Refresh()
end

local function ShowCategories()
    for _, group in ipairs(ns.groups) do
        local commands = {}
        for _, entry in ipairs(ns.builtins) do
            if entry.group == group and ns.Enabled(entry) then commands[#commands + 1] = entry.command end
        end
        if #commands > 0 then ns.Print(ns.Text(group) .. "  " .. table.concat(commands, "  ")) end
    end
end

local function RegisterCommands()
    for _, entry in ipairs(ns.builtins) do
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
        elseif command == "favorites" or command == "recent" or command == "top" or command == "search" or command == "hidden" then
            ns.OpenCategory(command, arg)
        elseif command == "categories" then ShowCategories()
        elseif command == "language" or command == "lang" then ns.SetLanguage(arg)
        elseif command == "emotes" then ns.SetLanguage(arg, "emotes")
        elseif command == "cooldown" then
            local seconds = tonumber(arg)
            if arg:match("^%d+$") and ns.Bounded(seconds, 0, 60) then
                ns.db.cooldown = seconds
                ns.UpdateCooldown()
                ns.Print(ns.Text("cooldown") .. " " .. seconds .. " s")
                if ns.RefreshOptions then ns.RefreshOptions() end
            else ns.Print(ns.Text("whole")) end
        else
            ns.Print("/rsmenu " .. ns.Text("shortHelp"))
            ns.Print("/rsmenu cooldown 0-60, help")
            LanguageHelp()
        end
    end
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_LOGIN")
    ns.InitializeProfiles()
    if ns.invalidSave then ns.Print(ns.Text("loadError")) end
    RegisterCommands()
    ns.ApplyAppearance()
    ns.CreateUI()
    local ok, err = pcall(ns.CreateOptions)
    if not ok then
        ns.optionsError = err
        ns.Print(ns.Text("optionsError"))
    end
    ns.CreateIntegrations()
    ns.Print(ns.Text("loaded"))
end)
