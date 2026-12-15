local _, ns = ...
local indexed, categories, all, hidden, hiddenKeys

function ns.Trim(s)
    local first = s:find("%S")
    if not first then return "" end
    return s:sub(first, #s - s:reverse():find("%S") + 1)
end

local accents = {
    ["á"]="a", ["ä"]="a", ["č"]="c", ["ď"]="d", ["é"]="e", ["ě"]="e", ["í"]="i",
    ["ĺ"]="l", ["ľ"]="l", ["ň"]="n", ["ó"]="o", ["ô"]="o", ["ŕ"]="r", ["ř"]="r",
    ["š"]="s", ["ť"]="t", ["ú"]="u", ["ů"]="u", ["ý"]="y", ["ž"]="z",
    ["Á"]="a", ["Ä"]="a", ["Č"]="c", ["Ď"]="d", ["É"]="e", ["Ě"]="e", ["Í"]="i",
    ["Ĺ"]="l", ["Ľ"]="l", ["Ň"]="n", ["Ó"]="o", ["Ô"]="o", ["Ŕ"]="r", ["Ř"]="r",
    ["Š"]="s", ["Ť"]="t", ["Ú"]="u", ["Ů"]="u", ["Ý"]="y", ["Ž"]="z",
}
function ns.Fold(text)
    return (text:lower():gsub("[\195-\197][\128-\191]", accents))
end

function ns.ValidCategoryName(name)
    return type(name) == "string" and name ~= "" and #name <= 48 and
        name == ns.Trim(name) and ns.ValidUTF8(name) and not name:find("[%c|]") and
        select(2, name:gsub("[^\128-\191]", "")) <= 22
end

-- Keep every stable key even when a legacy custom line matches this translation.
-- Display one row and resolve its stars, counts and recent history through aliases.
local function IndexEntry(entry)
    local id = entry.id
    local db, list, seen = ns.db, {}, {}
    categories[id] = list
    if not ns.Enabled(entry) then return end
    local prefix = ns.Fold(ns.GetCategoryLabel(id) .. " " .. (entry.command or "") .. " ")
    local function add(line)
        if db.soft and not ns.gentle[line.key] then return end
        local first = seen[line.text]
        if first then
            first.aliases = first.aliases or {first.key}
            first.aliases[#first.aliases + 1] = line.key
            if line.custom and not first.custom then
                first.custom, first.scope, first.key = id, line.scope, line.key
            end
        else
            local item = { text = line.text, key = line.key, category = id, custom = line.custom,
                scope = line.scope, search = prefix .. ns.Fold(line.text) }
            seen[line.text] = item
            list[#list + 1] = item
        end
    end
    for _, line in ipairs(entry.lines) do add(line) end
    for _, line in ipairs(db.custom[id]) do
        if line.scope == "all" or line.scope == ns.messageLocale then
            add({key = line.key, text = line.text, custom = id, scope = line.scope})
        end
    end
    local visible = {}
    for _, item in ipairs(list) do
        local hide = db.hiddenLines[item.key]
        if item.aliases then
            for _, key in ipairs(item.aliases) do
                if db.hiddenLines[key] then hide = true end
            end
        end
        local lookup = hide and hiddenKeys or indexed
        lookup[item.key] = item
        if item.aliases then
            for _, key in ipairs(item.aliases) do lookup[key] = item end
        end
        if hide then
            hidden[#hidden + 1] = item
        else
            visible[#visible + 1] = item
            all[#all + 1] = item
        end
    end
    categories[id] = visible
end

function ns.Reindex()
    indexed, categories, all, hidden, hiddenKeys = {}, {}, {}, {}, {}
    for _, entry in ipairs(ns.catalog) do IndexEntry(entry) end
end

function ns.Uses(item)
    local uses = ns.db.uses
    if not item.aliases then return uses[item.key] or 0 end
    local count = 0
    for _, key in ipairs(item.aliases) do count = count + (uses[key] or 0) end
    return count
end

function ns.IsFavorite(item)
    if ns.db.favorites[item.key] then return true end
    for _, key in ipairs(item.aliases or {}) do
        if ns.db.favorites[key] then return true end
    end
    return false
end

local function DropFavorite(key)
    local db = ns.db
    db.favorites[key] = nil
    for i, stored in ipairs(db.favoriteOrder) do
        if key == stored then table.remove(db.favoriteOrder, i) break end
    end
end

function ns.ToggleFavorite(item)
    if ns.IsFavorite(item) then
        for _, key in ipairs(item.aliases or {item.key}) do DropFavorite(key) end
    else
        local db = ns.db
        db.favorites[item.key] = true
        db.favoriteOrder[#db.favoriteOrder + 1] = item.key
    end
end

function ns.SetLineHidden(item, value)
    if not item or (value and not indexed[item.key]) or (not value and not hiddenKeys[item.key]) then return end
    if value then
        ns.db.hiddenLines[item.key] = true
    else
        for _, key in ipairs(item.aliases or {item.key}) do ns.db.hiddenLines[key] = nil end
    end
    ns.Reindex()
end

local function Resolve(keys)
    local result, seen = {}, {}
    for _, key in ipairs(keys) do
        local item = indexed[key]
        if item and not seen[item] then
            result[#result + 1] = item
            seen[item] = true
        end
    end
    return result
end

function ns.MoveFavorite(item, delta)
    if delta ~= 1 and delta ~= -1 then return false end
    local order, positions, seen, at = ns.db.favoriteOrder, {}, {}
    for i, key in ipairs(order) do
        local row = indexed[key]
        if row and not seen[row] then
            seen[row] = true
            positions[#positions + 1] = i
            if row == item then at = #positions end
        end
    end
    if not at or not positions[at + delta] then return false end
    local a, b = positions[at], positions[at + delta]
    order[a], order[b] = order[b], order[a]
    return true
end

function ns.GetLines(id, query)
    if categories[id] then return categories[id] end
    if id == "hidden" then return hidden end
    if id == "recent" then return Resolve(ns.db.history) end
    if id == "favorites" then return Resolve(ns.db.favoriteOrder) end
    local result = {}
    local phrase = id == "search" and ns.Fold(ns.Trim(query or ""))
    for _, line in ipairs(all) do
        if (id == "top" and ns.Uses(line) > 0) or (phrase and line.search:find(phrase, 1, true)) then
            result[#result + 1] = line
        end
    end
    if id == "top" then
        table.sort(result, function(a, b)
            local x, y = ns.Uses(a), ns.Uses(b)
            if x == y then return a.key < b.key end
            return x > y
        end)
    end
    return result
end

function ns.RecordUse(key)
    local history = ns.db.history
    for i, old in ipairs(history) do
        if old == key then table.remove(history, i) break end
    end
    table.insert(history, 1, key)
    if #history > 10 then table.remove(history) end
    ns.db.uses[key] = (ns.db.uses[key] or 0) + 1
end

local function Overlap(a, b)
    return a == "all" or b == "all" or a == b
end

local function Duplicate(id, text, scope, except)
    local entry = ns.byID[id]
    for code in pairs(ns.locales) do
        if Overlap(scope, code) then
            for _, key in ipairs(entry.order) do
                if ns.Builtin(code, entry, key) == text then return true end
            end
        end
    end
    for _, item in ipairs(ns.db.custom[id]) do
        if item.key ~= except and item.text == text and Overlap(item.scope, scope) then return true end
    end
end

function ns.AppendCustom(id, text, scope)
    local key = "custom:" .. ns.db.nextID
    ns.db.nextID = ns.db.nextID + 1
    table.insert(ns.db.custom[id], { key = key, text = text, scope = scope })
    return key
end

function ns.SaveCustom(id, text, scope, key)
    if not ns.byID[id] or not ns.ValidMessage(text) or not ns.Scope(scope) then return nil, "invalid" end
    text, scope = ns.Trim(text), ns.Scope(scope)
    if Duplicate(id, text, scope, key) then return nil, "duplicate" end
    if key then
        local found
        for _, item in ipairs(ns.db.custom[id]) do
            if item.key == key then
                item.text, item.scope = text, scope
                found = true
                break
            end
        end
        if not found then return nil, "invalid" end
    else
        key = ns.AppendCustom(id, text, scope)
    end
    ns.Reindex()
    return key
end

function ns.DeleteCustom(line)
    if not line or not line.custom then return end
    local db, key = ns.db, line.key
    for i, v in ipairs(db.custom[line.custom]) do
        if v.key == key then
            table.remove(db.custom[line.custom], i)
            DropFavorite(key)
            db.hiddenLines[key], db.uses[key] = nil, nil
            for j, k in ipairs(db.history) do
                if k == key then table.remove(db.history, j) break end
            end
            ns.Reindex()
            return true
        end
    end
end
