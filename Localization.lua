local _, ns = ...
ns.locales = {}
ns.localeOrder = { "auto", "enUS", "skSK", "csCZ" }
ns.localeNames = { enUS = "English", skSK = "Slovenčina", csCZ = "Čeština" }
local codes = { auto = "auto", engb = "enUS", czcz = "csCZ" }

function ns.RegisterLocale(code, data)
    ns.locales[code] = data
    codes[code:lower()] = code
end

function ns.NormalizeLocale(code)
    if type(code) ~= "string" then return end
    return codes[code:lower()]
end

function ns.GetDetectedLocale()
    local code = ns.NormalizeLocale(GetLocale())
    return ns.locales[code] and code or "enUS"
end

local function field(t, k)
    if type(t) == "table" then return t[k] end
end

local function valid(s)
    return type(s) == "string" and s:find("%S") and s
end

function ns.Text(key, ...)
    for _, code in ipairs({ ns.activeLocale or "enUS", "enUS" }) do
        local text = valid(field(field(ns.locales[code], "ui"), key))
        if text then
            if select("#", ...) == 0 then return text end
            local ok, result = pcall(string.format, text, ...)
            if ok then return result end
        end
    end
    return key
end

local function category(locale, id)
    return field(field(ns.locales[locale], "categories"), id)
end

function ns.GetCategoryLabel(id)
    return valid(field(category(ns.activeLocale, id), "label"))
        or valid(field(category("enUS", id), "label")) or id
end

function ns.ValidMessage(text)
    if not valid(text) or #text > 255 or text:find("[%c|]") then return false end
    local _, count = text:gsub("%%t", "")
    return count == 1
end

function ns.ApplyLanguage()
    local db = ns.db
    ns.activeLocale = db.language == "auto" and ns.GetDetectedLocale() or db.language
    ns.messageLocale = db.emotes == "auto" and ns.activeLocale or db.emotes
    -- Stable slots keep favourites aligned across translations.
    for _, entry in ipairs(ns.categories) do
        local localLines = field(category(ns.messageLocale, entry.id), "messages")
        local english = field(category("enUS", entry.id), "messages")
        entry.lines = {}
        local count = 0
        for _, lines in pairs({ localLines, english }) do
            if type(lines) == "table" then
                for index in pairs(lines) do
                    if type(index) == "number" and index > count then count = index end
                end
            end
        end
        for i = 1, count do
            local line = field(localLines, i)
            if not ns.ValidMessage(line) then line = field(english, i) end
            if ns.ValidMessage(line) then
                table.insert(entry.lines, { text = line, key = entry.id .. ":" .. i })
            end
        end
    end
end
