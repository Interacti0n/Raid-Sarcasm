local _, ns = ...
local USER_ROWS = 5

local function ResetName(p)
    p.pages.manage:SetScript("OnUpdate", nil)
    p.editID, p.confirmID = nil, nil
    p.nameInput:SetText("")
    p.nameInput:ClearFocus()
    p.categoryInfo:SetText("")
end

local function RenderUsers(p)
    local users = ns.db.userCategories
    local pages = math.max(1, math.ceil(#users / USER_ROWS))
    p.userPage = math.min(pages, math.max(1, p.userPage))
    p.nameHint:SetText(ns.Text("nameHint"))
    p.saveName:SetText(ns.Text(p.editID and "save" or "newCat"))
    p.cancelName:SetText(ns.Text("cancel"))
    p.userCount:SetText(p.userPage .. " / " .. pages)
    ns.Active(p.userBack, p.userPage > 1)
    ns.Active(p.userForward, p.userPage < pages)
    for i, row in ipairs(p.userRows) do
        local item = users[(p.userPage - 1) * USER_ROWS + i]
        ns.Visible(row, item)
        if item then
            row.id = item.id
            row.caption:SetText(item.name .. "  (" .. #ns.db.custom[item.id] .. ")")
            row.rename:SetText(ns.Text("rename"))
            row.delete:SetText(ns.Text(p.confirmID == item.id and "confirm" or "remove"))
            ns.Style(row.delete, p.confirmID == item.id and "danger" or "plain")
        end
    end
end

local function SaveName(p)
    local id, reason = ns.SaveCategory(p.nameInput:GetText(), p.editID)
    if not id then p.categoryInfo:SetText(ns.Text(reason)) return end
    if not p.editID then p.userPage = math.ceil(#ns.db.userCategories / USER_ROWS) end
    ResetName(p)
    p.categoryInfo:SetText(ns.Text("categorySaved"))
    RenderUsers(p)
end

local function DeleteUser(p, id)
    if #ns.db.custom[id] > 0 then
        p.confirmID = nil
        p.pages.manage:SetScript("OnUpdate", nil)
        RenderUsers(p)
        p.categoryInfo:SetText(ns.Text("categoryNotEmpty"))
        return
    end
    if p.confirmID ~= id or GetTime() >= p.confirmUntil then
        p.confirmID, p.confirmUntil = id, GetTime() + 4
        p.pages.manage:SetScript("OnUpdate", function(self)
            if GetTime() < p.confirmUntil then return end
            self:SetScript("OnUpdate", nil)
            p.confirmID = nil
            p.categoryInfo:SetText("")
            RenderUsers(p)
        end)
        p.categoryInfo:SetText(ns.Text("categoryDelete"))
        RenderUsers(p)
        return
    end
    local removed, reason = ns.DeleteCategory(id)
    ResetName(p)
    p.categoryInfo:SetText(ns.Text(removed and "categoryRemoved" or reason))
    RenderUsers(p)
end

local function Users(p, f)
    p.nameHint = ns.Label(f, 505, 16, 11)
    p.nameInput = ns.EditBox(f, 25, 45, 237, 96)
    p.saveName = ns.Button(f, 145, 26, 277, 45, function() SaveName(p) end)
    p.cancelName = ns.Button(f, 98, 26, 425, 45, function() ResetName(p) RenderUsers(p) end)
    p.categoryInfo = ns.Label(f, 505, 16, 80, "GameFontNormal")
    p.nameInput:SetScript("OnEnterPressed", function() SaveName(p) end)
    p.nameInput:SetScript("OnEscapePressed", function() ResetName(p) RenderUsers(p) end)
    p.userRows, p.userPage = {}, 1
    for i = 1, USER_ROWS do
        local row = ns.Frame(nil, f, 507, 33)
        ns.Place(row, f, 16, 119 + (i - 1) * 38)
        row.caption = ns.Label(row, 265, 5, 9)
        row.rename = ns.Button(row, 118, 27, 278, 3, function()
            ResetName(p)
            p.editID = row.id
            p.nameInput:SetText(ns.GetCategoryLabel(row.id))
            p.nameInput:SetFocus()
            p.nameInput:HighlightText()
            RenderUsers(p)
        end)
        row.delete = ns.Button(row, 105, 27, 399, 3, function() DeleteUser(p, row.id) end)
        p.userRows[i] = row
    end
    local function step(delta)
        ResetName(p)
        p.userPage = p.userPage + delta
        RenderUsers(p)
    end
    p.userBack = ns.Button(f, 36, 27, 178, 325, function() step(-1) end, "previous")
    p.userBack:SetText("<")
    p.userCount = ns.Label(f, 90, 220, 331)
    p.userCount:SetJustifyH("CENTER")
    p.userForward = ns.Button(f, 36, 27, 316, 325, function() step(1) end, "nextPage")
    p.userForward:SetText(">")
    f:SetScript("OnHide", function() ResetName(p) end)
end

local function Appearance(p, f, slider)
    p.themeLabel = ns.Label(f, 480, 16, 12, "GameFontNormal")
    p.themes, p.packButtons = {}, {}
    for i, name in ipairs(ns.themeOrder) do
        local id = name
        p.themes[id] = ns.Button(f, 165, 28, 16 + (i - 1) * 171, 36, function()
            ns.db.theme = id
            ns.Refresh()
        end)
    end
    p.opacity = slider(f, "RaidSarcasmOpacity", 26, 50, 100, 5, function(value)
        ns.db.opacity = value / 100
        ns.ApplyAppearance()
        ns.RefreshOptions()
    end, 108)
    p.packLabel = ns.Label(f, 488, 16, 165, "GameFontNormal")
    for i, entry in ipairs(ns.packs) do
        local id = entry.id
        p.packButtons[id] = ns.Button(f, 249, 30, 16 + (i - 1) * 257, 192, function()
            ns.SetPack(id, not ns.db.packs[id])
        end, function() return ns.byID[id].command end)
    end
    p.raidHint = ns.Label(f, 505, 16, 237)
    p.hiddenHint = ns.Label(f, 505, 16, 301)
end

local function RenderPart(p)
    p.part = math.min(#p.parts, math.max(1, p.part))
    p.output:SetText(p.parts[p.part])
    p.partLabel:SetText(ns.Text("part", p.part, #p.parts))
    ns.Active(p.partPrev, p.part > 1)
    ns.Active(p.partNext, p.part < #p.parts)
end

local function RenderTransfer(p)
    -- Array positions change when a different personal category is deleted.
    local entry = ns.byID[p.transferID]
    if not entry then p.transferID = nil end
    p.transferIndex = 0
    if entry then
        for i, current in ipairs(ns.catalog) do
            if current == entry then p.transferIndex = i break end
        end
    end
    p.source:SetText(entry and ns.GetCategoryLabel(entry.id) or ns.Text("allCustom"))
    p.parts = ns.ExportParts(p.transferID)
    RenderPart(p)
    p.export:SetText(ns.Text("export"))
    p.import:SetText(ns.Text("import"))
    p.copy:SetText(ns.Text("copy"))
    p.paste:SetText(ns.Text("paste"))
end

function ns.ExportCategory(p, id)
    if not ns.byID[id] then return end
    p.transferID, p.part, p.section = id, 1, "transfer"
    ns.RefreshOptions()
end

local function Transfer(p, f)
    local function step(delta)
        local entry = ns.catalog[(p.transferIndex + delta) % (#ns.catalog + 1)]
        p.transferID, p.part = entry and entry.id, 1
        RenderTransfer(p)
    end
    local function part(delta)
        p.part = p.part + delta
        RenderPart(p)
        p.output:SetFocus()
        p.output:HighlightText()
    end
    p.transferIndex, p.part = 0, 1
    p.copy = ns.Label(f, 502, 16, 10, "GameFontNormal")
    p.transferPrev = ns.Button(f, 32, 27, 16, 55, function() step(-1) end, "previous")
    p.transferPrev:SetText("<")
    p.source = ns.Button(f, 296, 27, 52, 55, function() step(1) end)
    p.transferNext = ns.Button(f, 32, 27, 352, 55, function() step(1) end, "nextPage")
    p.transferNext:SetText(">")
    p.output = ns.EditBox(f, 25, 94, 481, ns.transferBytes)
    p.export = ns.Button(f, 132, 27, 390, 55, function() part(0) end)
    p.partPrev = ns.Button(f, 32, 26, 151, 129, function() part(-1) end, "previous")
    p.partPrev:SetText("<")
    p.partLabel = ns.Label(f, 150, 189, 135)
    p.partLabel:SetJustifyH("CENTER")
    p.partNext = ns.Button(f, 32, 26, 345, 129, function() part(1) end, "nextPage")
    p.partNext:SetText(">")
    p.paste = ns.Label(f, 502, 16, 178, "GameFontNormal")
    p.input = ns.EditBox(f, 25, 218, 481, 32769)
    p.import = ns.Button(f, 160, 26, 16, 256, function()
        local count, skipped, created = ns.ImportCustom(p.input:GetText())
        if not count then p.feedback:SetText("|cffff9482" .. ns.Text(skipped) .. "|r") return end
        p.feedback:SetText(ns.Text("imported", count, skipped, created))
        p.input:SetText("")
        p.input:ClearFocus()
        ns.Refresh()
    end)
    p.feedback = ns.Label(f, 500, 16, 297)
    for _, box in ipairs({ p.input, p.output }) do
        box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    end
    f:SetScript("OnHide", function()
        p.input:ClearFocus()
        p.output:ClearFocus()
        p.parts = nil
    end)
end

function ns.CreateExtraOptions(p, slider)
    Appearance(p, p.pages.appearance, slider)
    Users(p, p.pages.manage)
    Transfer(p, p.pages.transfer)
end

function ns.RenderExtraOptions(p, toggle)
    local db = ns.db
    if p.profile ~= db then
        p.profile, p.transferID, p.part, p.userPage, p.page = db, nil, 1, 1, 1
        ResetName(p)
        p.input:SetText("")
        p.output:SetText("")
        p.feedback:SetText("")
    end
    if p.section == "appearance" then
        p.themeLabel:SetText(ns.Text("theme"))
        for key, button in pairs(p.themes) do toggle(button, key == db.theme, ns.Text(key)) end
        local opacity = math.floor(db.opacity * 100 + 0.5)
        p.opacity:SetValue(opacity)
        p.opacity.caption:SetText(ns.Text("opacity") .. " " .. opacity .. "%")
        p.packLabel:SetText(ns.Text("packs"))
        for id, button in pairs(p.packButtons) do
            toggle(button, db.packs[id], ns.GetCategoryLabel(id))
        end
        p.raidHint:SetText(ns.Text("raidHint"))
        p.hiddenHint:SetText(ns.Text("hiddenHelp"))
    elseif p.section == "manage" then RenderUsers(p)
    elseif p.section == "transfer" and p:IsVisible() then RenderTransfer(p) end
end
