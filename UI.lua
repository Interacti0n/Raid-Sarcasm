local _, ns = ...
local menu, body, buttons, headings
local PER_PAGE = 28
local groupColors = {
    roles = "|cff8ed8ee", mechanics = "|cffffb982", raid = "|cff9bcf9b", social = "|cffc8b4ef", pinned = "|cfff7c472",
    packs = "|cfff3a1c9", personal = "|cffaee3a2",
}

function ns.ClosePicker()
    if ns.picker then ns.picker:Hide() end
end

function ns.SetVisible(visible)
    ns.db.visible = visible
    if not visible then ns.ClosePicker() end
    ns.Visible(menu, visible)
    ns.Layout()
end

function ns.Layout()
    if not menu or menu.dragging then return end
    local db, p = ns.db, ns.picker
    local w, h = UIParent:GetWidth(), UIParent:GetHeight()
    if not w or not h or w <= 0 or h <= 0 then return end
    local r = ns.WindowRect(menu, db.position, menu.w, menu.h)
    if not p or not p:IsShown() or p.dragging then return end
    if db.pickerPosition or not menu:IsShown() then
        ns.WindowRect(p, db.pickerPosition, p.w, p.h)
        return
    end
    local scale = math.min(db.scale, w / p.w, h / p.h)
    local pw, ph = p.w * scale, p.h * scale
    local gap = 8 * scale
    local right, below = w - r.x - r.w, h - r.y - r.h
    local x, y = r.x, r.y
    if math.max(r.x, right) >= pw + gap then
        x = right >= r.x and r.x + r.w + gap or r.x - pw - gap
        if y + ph > h then y = r.y + r.h - ph end
    elseif math.max(r.y, below) >= ph + gap then
        y = below >= r.y and r.y + r.h + gap or r.y - ph - gap
    elseif r.w + pw + gap <= w then
        -- Both fit if the menu slides temporarily. Its saved anchor is unchanged.
        local base = math.max(0, math.min(r.x - (right >= r.x and 0 or pw + gap), w - r.w - pw - gap))
        ns.WindowRect(menu, nil, menu.w, menu.h, right >= r.x and base or base + pw + gap, r.y)
        x = right >= r.x and base + r.w + gap or base
    else
        -- Narrow UI: use the same area, with the picker above the menu.
        x, y = (w - pw) / 2, (h - ph) / 2
    end
    ns.WindowRect(p, nil, p.w, p.h, x, y)
end

local function GroupLayout()
    local compact = ns.db.compact
    local row = compact and 22 or 26
    local col = (menu.w - 16) / 2
    local y, n, last = 35, 0
    for _, b in ipairs(buttons) do b:Hide() end
    for id in pairs(menu.categories) do menu.categories[id] = nil end
    for _, f in pairs(headings) do f:Hide() end
    local items = ns.OrderedCategories(false)
    local pages = math.max(1, math.ceil(#items / PER_PAGE))
    menu.page = math.max(1, math.min(menu.page, pages))
    local start = (menu.page - 1) * PER_PAGE
    for i = 1, math.min(PER_PAGE, #items - start) do
        local cat = items[start + i]
        if last ~= cat.group then
            if n % 2 == 1 then y = y + row end
            last, n = cat.group, 0
            local title = headings[last]
            ns.Place(title, body, 10, y + 3, menu.w - 20)
            title:SetText(groupColors[last] .. ns.Text(last) .. "|r")
            title:Show()
            y = y + (compact and 19 or 22)
        end
        local b = buttons[i]
        b.category = cat.id
        menu.categories[cat.id] = b
        local icon = ns.Icon(ns.byID[cat.id].icon, compact and 14 or 17)
        local label = ns.GetCategoryLabel(cat.id)
        ns.Place(b, body, 9 + (n % 2) * col, y, col - 2, row - 2)
        b:SetText(icon .. "  " .. label)
        local font = b:GetFontString()
        if font:GetStringWidth() > col - 12 or font:GetStringHeight() > row - 2 then b:SetText(label) end
        b:Show()
        n = n + 1
        if n % 2 == 0 then y = y + row end
    end
    if n % 2 == 1 then y = y + row end
    local paged = pages > 1
    local hidden = #ns.GetLines("hidden")
    ns.Visible(body.back, paged)
    ns.Visible(body.forward, paged)
    ns.Visible(body.page, paged)
    ns.Visible(body.hidden, hidden > 0)
    if paged or hidden > 0 then
        ns.Place(body.hidden, body, 8, y + 3, 144)
        body.hidden:SetText(ns.Text("hidden") .. " (" .. hidden .. ")")
        ns.Place(body.back, body, menu.w - 151, y + 3)
        ns.Place(body.page, body, menu.w - 111, y + 9)
        ns.Place(body.forward, body, menu.w - 40, y + 3)
        body.page:SetText(menu.page .. " / " .. pages)
        ns.Active(body.back, menu.page > 1)
        ns.Active(body.forward, menu.page < pages)
        y = y + 29
    end
    return y + 5
end

function ns.RefreshUI()
    ns.ApplyAppearance()
    if menu.currentProfile ~= ns.db then
        menu.currentProfile, menu.page = ns.db, 1
    end
    local gold, cyan = ns.theme.title, ns.theme.link
    local expanded, compact = ns.db.expanded, ns.db.compact
    menu.w = expanded and (compact and 366 or 396) or 222
    menu.h = 30
    menu.header:SetWidth(menu.w - 38)
    menu.header:SetText(gold .. "RaidSarcasm|r    " .. (expanded and "[-]" or "[+]"))
    ns.Place(menu.quick, menu, menu.w - 36, 2)
    ns.Visible(body, expanded)
    if expanded then
        local w = (menu.w - 20) / 3
        for i, key in ipairs({ "favorites", "recent", "search" }) do
            local b = body[key]
            ns.Place(b, body, 8 + (i - 1) * (w + 2), 5, w)
            b:SetText(cyan .. ns.Text(key) .. "|r")
        end
        local y = GroupLayout()
        for i, key in ipairs({ "top", "tone", "settings" }) do
            local b = body[key]
            ns.Place(b, body, 8 + (i - 1) * (w + 2), y, w)
            b:SetText(ns.Text(key == "tone" and (ns.db.soft and "soft" or "full") or key))
        end
        body:SetSize(menu.w, y + 34)
        menu.h = 30 + y + 34
    end
    if ns.picker:IsShown() then ns.ReloadPicker() else ns.Layout() end
end

function ns.ResetPosition()
    ns.db.position, ns.db.pickerPosition = nil, nil
    ns.db.expanded, ns.db.scale = false, 1
    ns.ClosePicker()
    ns.Refresh()
    ns.SetVisible(true)
    ns.Print(ns.Text("reset"))
end

function ns.CreateUI()
    if menu then return end
    menu = ns.Frame("RaidSarcasmMenu", UIParent, 222, 30)
    ns.menu = menu
    menu.header = ns.Button(menu, 184, 28, 1, 1, function()
        ns.db.expanded = not ns.db.expanded
        if not ns.db.expanded then ns.ClosePicker() end
        ns.RefreshUI()
    end, "adjust")
    ns.Style(menu.header, "bar")
    ns.Drag(menu, menu.header, "position")
    menu.quick = ns.Button(menu, 34, 26, 186, 2, function() ns.OpenCategory("favorites") end, "favorites")
    menu.quick:SetText(ns.Star())
    body = ns.Frame(nil, menu, 396, 100)
    ns.Place(body, menu, 0, 30)
    for _, key in ipairs({ "favorites", "recent", "search", "top" }) do
        local id = key
        body[id] = ns.Button(body, 120, 26, 0, 0, function() ns.OpenCategory(id) end, id)
    end
    body.settings = ns.Button(body, 120, 26, 0, 0, ns.OpenOptions, "settings")
    body.tone = ns.Button(body, 120, 26, 0, 0, ns.ToggleTone, "tone")
    buttons, headings = {}, {}
    menu.categories, menu.body, menu.page = {}, body, 1
    body.hidden = ns.Button(body, 144, 24, 0, 0, function() ns.OpenCategory("hidden") end, "hiddenHelp")
    body.back = ns.Button(body, 32, 24, 0, 0, function()
        menu.page = menu.page - 1
        ns.RefreshUI()
    end, "previous")
    body.forward = ns.Button(body, 32, 24, 0, 0, function()
        menu.page = menu.page + 1
        ns.RefreshUI()
    end, "nextPage")
    body.back:SetText("<")
    body.forward:SetText(">")
    body.page = ns.Label(body, 61, 0, 0)
    body.page:SetJustifyH("CENTER")
    for key in pairs(groupColors) do headings[key] = ns.Label(body, 335, 0, 0) end
    for i = 1, PER_PAGE do
        local b = ns.Button(body, 180, 24, 0, 0, function(self) ns.OpenCategory(self.category) end,
            function(self)
                local entry = ns.byID[self.category]
                if entry then return ns.GetCategoryLabel(entry.id) .. "  " .. (entry.command or "") end
            end)
        b:GetFontString():SetJustifyH("LEFT")
        b:GetFontString():SetWordWrap(false)
        buttons[i] = b
    end
    ns.CreatePicker()
    ns.RefreshUI()
    ns.SetVisible(ns.db.visible)
    menu:RegisterEvent("DISPLAY_SIZE_CHANGED")
    menu:RegisterEvent("UI_SCALE_CHANGED")
    menu:SetScript("OnEvent", ns.Layout)
    menu:SetScript("OnHide", menu.stopDrag)
end
