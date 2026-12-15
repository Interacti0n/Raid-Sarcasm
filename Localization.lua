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
    if ns.byID[id] and ns.byID[id].user then return ns.byID[id].label end
    return valid(field(category(ns.activeLocale, id), "label"))
        or valid(field(category("enUS", id), "label")) or id
end

-- Lua 5.1 has no utf8 library. Reject partial characters in pasted transfers.
function ns.ValidUTF8(s)
    local i = s:find("[\128-\255]")
    while i and i <= #s do
        local c = s:byte(i)
        if c < 128 then
            i = i + 1
        else
            if c < 194 or c > 244 then return false end
            local last = i + (c < 224 and 1 or c < 240 and 2 or 3)
            if last > #s then return false end
            local nextByte = s:byte(i + 1)
            if (c == 224 and nextByte < 160) or (c == 237 and nextByte > 159)
                or (c == 240 and nextByte < 144) or (c == 244 and nextByte > 143) then return false end
            for j = i + 1, last do
                local b = s:byte(j)
                if b < 128 or b > 191 then return false end
            end
            i = last + 1
        end
    end
    return true
end

function ns.ValidMessage(text)
    if not valid(text) or #text > 255 or text:find("[%c|]") then return false end
    local _, count = text:gsub("%%t", "")
    return count == 1 and ns.ValidUTF8(text)
end

function ns.Builtin(code, entry, id)
    local line = field(field(category(code, entry.id), "messages"), id)
    if ns.ValidMessage(line) then return line end
end

function ns.ApplyLanguage()
    local db = ns.db
    ns.activeLocale = db.language == "auto" and ns.GetDetectedLocale() or db.language
    ns.messageLocale = db.emotes == "auto" and ns.activeLocale or db.emotes
    for _, entry in ipairs(ns.builtins) do
        entry.lines = {}
        for _, id in ipairs(entry.order) do
            local line = ns.Builtin(ns.messageLocale, entry, id) or ns.Builtin("enUS", entry, id)
            if line then
                table.insert(entry.lines, { text = line, key = entry.id .. ":" .. id, category = entry.id })
            end
        end
    end
    ns.Reindex()
end

ns.shortCodes = { enUS = "EN", csCZ = "CZ", skSK = "SK" }

function ns.CycleLanguage(key)
    local active = ns.db[key]
    for i, code in ipairs(ns.localeOrder) do
        if code == active then
            ns.SetLanguage(ns.localeOrder[i % #ns.localeOrder + 1], key)
            return
        end
    end
end
