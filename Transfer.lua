local _, ns = ...
ns.transferBytes = 30000

-- RS2 uses byte lengths. User category names, unlike their internal IDs, are portable.
-- Every part has its own record count and can be verified and imported independently.
local function Export(category, limit)
    local batches, records, bytes = {}, {}, 0
    local function flush()
        batches[#batches + 1] = "RS2:" .. #records .. ":" .. table.concat(records)
        records, bytes = {}, 0
    end
    local function append(prefix, scope, text)
        local record = prefix .. scope .. ":" .. #text .. ":" .. text
        if limit and bytes + #record + 16 > limit then flush() end
        records[#records + 1] = record
        bytes = bytes + #record
    end
    for _, entry in ipairs(ns.catalog) do
        if not category or entry.id == category then
            local prefix = entry.user and ("@" .. #entry.label .. ":" .. entry.label) or (entry.id .. ":")
            local custom = ns.db.custom[entry.id]
            if category and not entry.user then
                -- Single-category copies include the shipped text in each language.
                for _, id in ipairs(entry.order) do
                    for _, locale in ipairs(ns.localeOrder) do
                        if locale ~= "auto" then
                            local text = ns.Builtin(locale, entry, id)
                            if text then append(prefix, locale, text) end
                        end
                    end
                end
            elseif entry.user and #custom == 0 then
                append(prefix, "empty", "")
            end
            for _, line in ipairs(custom) do append(prefix, line.scope, line.text) end
        end
    end
    flush()
    return batches
end

function ns.ExportCustom(category)
    return Export(category)[1]
end

function ns.ExportParts(category)
    return Export(category, ns.transferBytes)
end

-- Build a per-category lookup lazily. Duplicate checks stay linear in the batch size.
local function Known(id)
    local seen = {}
    local function mark(text, scope)
        if not text then return end
        local langs = seen[text] or {}
        langs[scope] = true
        seen[text] = langs
    end
    local entry = ns.byID[id]
    if entry then
        for _, name in ipairs(entry.order) do
            for code in pairs(ns.locales) do mark(ns.Builtin(code, entry, name), code) end
        end
        for _, v in ipairs(ns.db.custom[id]) do mark(v.text, v.scope) end
    end
    return function(text, scope)
        local langs = seen[text]
        if langs and (langs.all or langs[scope] or
            (scope == "all" and langs.enUS and langs.skSK and langs.csCZ)) then return true end
        -- A legacy all-language line may match one translation only. Keep it in the others.
        mark(text, scope)
        return false
    end
end

local function Parse(data)
    local version, count, pos = data:match("^RS([12]):(%d+):()")
    count = tonumber(count)
    if not count or count > #data then return end
    local pending, newNames, names, lookup, skipped = {}, {}, {}, {}, 0
    for i = 1, count do
        local id, size, first
        if version == "2" and data:sub(pos, pos) == "@" then
            size, first = data:match("^@(%d%d?):()", pos)
            size = tonumber(size)
            if not size or size > 48 then return end
            local name = data:sub(first, first + size - 1)
            if not ns.ValidCategoryName(name) then return end
            pos = first + size
            local folded = ns.Fold(name)
            id = names[folded] or ns.UserCategory(name)
            if not id then
                if ns.CategoryNameTaken(name) then return end
                newNames[#newNames + 1] = name
                id = #newNames
            end
            names[folded] = id
        else
            id, pos = data:match("^([a-z]+):()", pos)
            if not id or not ns.byID[id] or ns.byID[id].user then return end
        end
        local lang
        lang, size, first = data:match("^(%a+):(%d%d?%d?):()", pos)
        size = tonumber(size)
        if not size or size > 255 then return end
        local text = data:sub(first, first + size - 1)
        pos = first + size
        if lang == "empty" then
            if size ~= 0 or (type(id) ~= "number" and not ns.byID[id].user) then return end
        else
            local scope = ns.Scope(lang)
            if not scope or #text ~= size or not ns.ValidMessage(text) or ns.Trim(text) ~= text then return end
            lookup[id] = lookup[id] or Known(id)
            if lookup[id](text, scope) then
                skipped = skipped + 1
            else
                pending[#pending + 1] = {id = id, text = text, scope = scope}
            end
        end
    end
    if pos ~= #data + 1 then return end
    return pending, newNames, skipped
end

function ns.ImportCustom(raw)
    if type(raw) ~= "string" then return nil, "badImport" end
    local pending, names, skipped = Parse(ns.Trim(raw))
    if not pending then return nil, "badImport" end
    local created = {}
    for i, name in ipairs(names) do created[i] = ns.AppendCategory(name) end
    for _, v in ipairs(pending) do
        ns.AppendCustom(created[v.id] or v.id, v.text, v.scope)
    end
    if #names > 0 then ns.ResetCatalog() end
    if #names + #pending > 0 then ns.Reindex() end
    return #pending, skipped, #names
end
