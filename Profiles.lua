local _, ns = ...
local personal, shared
local anchors = {
    TOPLEFT = true, TOP = true, TOPRIGHT = true, LEFT = true, CENTER = true,
    RIGHT = true, BOTTOMLEFT = true, BOTTOM = true, BOTTOMRIGHT = true,
}

function ns.Bounded(value, low, high)
    return type(value) == "number" and value >= low and value <= high
end

local function Position(p)
    if type(p) == "table" and anchors[p.point] and anchors[p.relativePoint]
        and ns.Bounded(p.x, -100000, 100000) and ns.Bounded(p.y, -100000, 100000) then
        return { point = p.point, relativePoint = p.relativePoint, x = p.x, y = p.y }
    end
end

-- Recover sparse arrays without indexing past the first missing slot.
local function Array(t)
    local keys, values = {}, {}
    if type(t) == "table" then
        for k in pairs(t) do
            if type(k) == "number" and k > 0 and k % 1 == 0 then keys[#keys + 1] = k end
        end
        table.sort(keys)
        for _, k in ipairs(keys) do values[#values + 1] = t[k] end
    end
    return values
end

local function Map(t)
    return type(t) == "table" and t or {}
end

function ns.Scope(code)
    if code == "all" then return code end
    local lang = ns.NormalizeLocale(code)
    if lang and lang ~= "auto" then return lang end
end

-- A personal category owns its lines by ID. Renaming never rewrites those keys.
local function UserEntry(id, name)
    return { id = id, label = name, group = "personal", icon = "INV_Misc_Note_01",
        order = {}, lines = {}, user = true }
end

function ns.Enabled(entry)
    return entry and (not entry.pack or ns.db.packs[entry.id])
end

function ns.ResetCatalog()
    ns.byID, ns.catalog = {}, {}
    local function add(entry)
        ns.byID[entry.id] = entry
        ns.catalog[#ns.catalog + 1] = entry
    end
    for _, entry in ipairs(ns.builtins) do add(entry) end
    for _, user in ipairs(ns.db.userCategories) do add(UserEntry(user.id, user.name)) end
end

-- Build a fresh tree. No table is referenced by both account and character saves.
local function Clean(old)
    local db = {
        visible = old.visible ~= false, expanded = old.expanded == true,
        locked = old.locked == true, compact = old.compact == true,
        mini = old.mini == true, soft = old.soft == true,
        angle = ns.Bounded(old.angle, -10, 10) and old.angle or 3.8,
        language = ns.NormalizeLocale(old.language) or "auto",
        emotes = ns.NormalizeLocale(old.emotes) or "auto",
        cooldown = ns.Bounded(old.cooldown, 0, 60) and math.floor(old.cooldown + 0.5) or 3,
        scale = ns.Bounded(old.scale, 0.75, 1.25) and math.floor(old.scale * 20 + 0.5) / 20 or 1,
        position = Position(old.position), pickerPosition = Position(old.pickerPosition),
        hidden = {}, pinned = {}, order = {}, custom = {}, favorites = {}, history = {}, uses = {},
        userCategories = {}, nextCategory = ns.Bounded(old.nextCategory, 1, 1000000000) and math.floor(old.nextCategory) or 1,
        favoriteOrder = {}, hiddenLines = {}, packs = {},
        theme = ns.themes[old.theme] and old.theme or "midnight",
        opacity = ns.Bounded(old.opacity, 0.5, 1) and old.opacity or 1,
        nextID = ns.Bounded(old.nextID, 1, 1000000000) and math.floor(old.nextID) or 1,
    }
    local used, known, migrate = {}, {}, {}
    local hidden, pinned, custom = Map(old.hidden), Map(old.pinned), Map(old.custom)
    local entries, available = {}, {}
    for _, entry in ipairs(ns.builtins) do
        entries[#entries + 1] = entry
        available[entry.id] = true
        if entry.pack and Map(old.packs)[entry.id] == true then db.packs[entry.id] = true end
    end
    for _, item in ipairs(Array(old.userCategories)) do
        local id = type(item) == "table" and item.id
        local n = type(id) == "string" and tonumber(id:match("^user(%d+)$"))
        if ns.Bounded(n, 1, 1000000000) and not available[id] and ns.ValidCategoryName(item.name) then
            db.userCategories[#db.userCategories + 1] = { id = id, name = item.name }
            db.nextCategory = math.max(db.nextCategory, n + 1)
            entries[#entries + 1] = UserEntry(id, item.name)
            available[id] = true
        else
            ns.invalidSave = true
        end
    end
    for _, id in ipairs(Array(old.order)) do
        if available[id] and not used[id] then
            db.order[#db.order + 1] = id
            used[id] = true
        end
    end
    for _, entry in ipairs(entries) do
        local id = entry.id
        if not used[id] then db.order[#db.order + 1] = id end
        if hidden[id] == true then db.hidden[id] = true end
        if pinned[id] == true then db.pinned[id] = true end
        for _, line in ipairs(entry.order) do known[id .. ":" .. line] = true end
        local list = {}
        db.custom[id] = list
        for _, line in ipairs(Array(custom[id])) do
            local text, scope, key
            if type(line) == "string" then
                text, scope = line, "all"
            elseif type(line) == "table" then
                text, scope, key = line.text, ns.Scope(line.scope), line.key
            end
            if scope and ns.ValidMessage(text) then
                local number = type(key) == "string" and tonumber(key:match("^custom:(%d+)$"))
                if not ns.Bounded(number, 1, 1000000000) or known[key] then
                    key = "custom:" .. db.nextID
                    db.nextID = db.nextID + 1
                else
                    db.nextID = math.max(db.nextID, number + 1)
                end
                known[key] = true
                migrate[id .. "/" .. text] = key
                text = ns.Trim(text)
                list[#list + 1] = { key = key, text = text, scope = scope }
            else
                ns.invalidSave = true
            end
        end
    end
    for key, on in pairs(Map(old.favorites)) do
        local k = ns.legacyKeys[key] or migrate[key] or key
        if known[k] and on == true then db.favorites[k] = true end
    end
    local ranked = {}
    local function rank(key)
        if db.favorites[key] and not ranked[key] then
            db.favoriteOrder[#db.favoriteOrder + 1] = key
            ranked[key] = true
        end
    end
    for _, key in ipairs(Array(old.favoriteOrder)) do rank(key) end
    for _, entry in ipairs(entries) do
        for _, name in ipairs(entry.order) do rank(entry.id .. ":" .. name) end
        for _, line in ipairs(db.custom[entry.id]) do rank(line.key) end
    end
    for k, on in pairs(Map(old.hiddenLines)) do
        if on == true and known[k] then db.hiddenLines[k] = true end
    end
    for key, n in pairs(Map(old.uses)) do
        if known[key] and ns.Bounded(n, 1, 1000000000) then db.uses[key] = math.floor(n) end
    end
    local seen = {}
    for _, key in ipairs(Array(old.history)) do
        if known[key] and not seen[key] and #db.history < 10 then
            db.history[#db.history + 1] = key
            seen[key] = true
        end
    end
    return db
end

function ns.IsShared()
    return personal.shared
end

function ns.InitializeProfiles()
    local old = Map(RaidSarcasmDB)
    personal = Clean(old)
    personal.shared = old.shared == true
    RaidSarcasmDB = personal
    RaidSarcasmAccount = Map(RaidSarcasmAccount)
    if type(RaidSarcasmAccount.profile) == "table" then
        shared = Clean(RaidSarcasmAccount.profile)
    elseif personal.shared then
        shared = Clean(personal)
    end
    RaidSarcasmAccount.profile = shared
    ns.db = personal.shared and shared or personal
    ns.ResetCatalog()
    ns.ApplyLanguage()
end

function ns.ToggleProfile()
    ns.ClosePicker()
    if not shared then
        shared = Clean(personal)
        RaidSarcasmAccount.profile = shared
    end
    personal.shared = not personal.shared
    ns.db = personal.shared and shared or personal
    ns.ResetCatalog()
    ns.ApplyLanguage()
    ns.Refresh()
    ns.SetVisible(ns.db.visible)
end

function ns.OrderedCategories(includeHidden)
    local result = {}
    local function append(group)
        for _, id in ipairs(ns.db.order) do
            local assigned = ns.db.pinned[id] and "pinned" or ns.byID[id].group
            local entry = ns.byID[id]
            if assigned == group and ns.Enabled(entry) and
                (includeHidden or (not ns.db.hidden[id] and not (entry.user and ns.db.soft))) then
                result[#result + 1] = { id = id, group = group }
            end
        end
    end
    append("pinned")
    for _, group in ipairs(ns.groups) do append(group) end
    return result
end

function ns.MoveCategory(id, delta)
    local order = ns.db.order
    local group = ns.db.pinned[id] and "pinned" or ns.byID[id].group
    local pos
    for i, key in ipairs(order) do if key == id then pos = i end end
    if not pos or (delta ~= 1 and delta ~= -1) then return end
    local i = pos + delta
    while order[i] do
        local other = ns.db.pinned[order[i]] and "pinned" or ns.byID[order[i]].group
        if group == other and ns.Enabled(ns.byID[order[i]]) then
            order[pos], order[i] = order[i], order[pos]
            return
        end
        i = i + delta
    end
end

function ns.SetPack(id, active)
    local entry = ns.byID[id]
    if not entry or not entry.pack then return end
    if not active and ns.picker.current == id then ns.ClosePicker() end
    ns.db.packs[id] = active or nil
    ns.Reindex()
    ns.Refresh()
end

function ns.UserCategory(name)
    local folded = ns.Fold(name)
    for _, item in ipairs(ns.db.userCategories) do
        if ns.Fold(item.name) == folded then return item.id end
    end
end

function ns.CategoryNameTaken(name, except)
    local folded = ns.Fold(name)
    for _, entry in ipairs(ns.builtins) do
        for _, locale in pairs(ns.locales) do
            local cat = locale.categories and locale.categories[entry.id]
            if cat and cat.label and ns.Fold(cat.label) == folded then return true end
        end
    end
    local current = ns.UserCategory(name)
    return current and current ~= except
end

-- The transfer module batches these mutations, then rebuilds the catalog once.
function ns.AppendCategory(name)
    local db = ns.db
    local id = "user" .. db.nextCategory
    db.nextCategory = db.nextCategory + 1
    db.userCategories[#db.userCategories + 1] = { id = id, name = name }
    db.custom[id] = {}
    db.order[#db.order + 1] = id
    return id
end

function ns.SaveCategory(name, id)
    if type(name) ~= "string" then return nil, "invalidName" end
    name = ns.Trim(name)
    if not ns.ValidCategoryName(name) then return nil, "invalidName" end
    if ns.CategoryNameTaken(name, id) then return nil, "nameTaken" end
    if id then
        if not ns.byID[id] or not ns.byID[id].user then return nil, "invalidName" end
        for _, item in ipairs(ns.db.userCategories) do
            if item.id == id then item.name = name break end
        end
    else
        id = ns.AppendCategory(name)
    end
    ns.ResetCatalog()
    ns.Reindex()
    ns.Refresh()
    return id
end

function ns.DeleteCategory(id)
    local entry, db = ns.byID[id], ns.db
    if not entry or not entry.user then return false end
    -- Require line removal separately. A mistaken click cannot erase a collection.
    if #db.custom[id] > 0 then return false, "categoryNotEmpty" end
    if ns.picker.current == id then ns.ClosePicker() end
    ns.ForgetDraft(id)
    for i, item in ipairs(db.userCategories) do
        if item.id == id then table.remove(db.userCategories, i) break end
    end
    for i, value in ipairs(db.order) do
        if value == id then table.remove(db.order, i) break end
    end
    db.custom[id], db.pinned[id], db.hidden[id] = nil, nil, nil
    ns.ResetCatalog()
    ns.Reindex()
    ns.Refresh()
    return true
end
