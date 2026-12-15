local _, ns = ...
local p, e
-- Drafts live only for this login. Keep personal and shared drafts separate.
local drafts = {}
local scopes = { "all", "enUS", "skSK", "csCZ" }

local function Drafts()
    drafts[ns.db] = drafts[ns.db] or {}
    return drafts[ns.db]
end

function ns.ForgetDraft(id, key)
    Drafts()[key or id] = nil
end

function ns.LeaveEditor(discard)
    if not p.editing then return end
    local text = p.input:GetText()
    local key = e.key or e.id
    if discard or text == "" then
        ns.ForgetDraft(e.id, e.key)
    else
        Drafts()[key] = { text = text, scope = e.scope }
    end
    p.editing = false
    p.input:ClearFocus()
    e:Hide()
    p.view:Show()
    p.tone:Show()
    p.language:Show()
end

local function Validate()
    local raw = p.input:GetText()
    local text = ns.Trim(raw)
    local target = UnitName("target")
    local formatted = ns.FormatMessage(text, target)
    local count = #formatted
    local problem
    if not ns.ValidMessage(text) or raw:find("[%c|]") then problem = "invalid"
    elseif count > 255 then problem = "tooLong" end
    return problem, text, count, target, formatted
end

local function RefreshInput()
    if not p.editing then return end
    local problem, text, count, target, formatted = Validate()
    local color = problem and "|cffff9482" or ns.theme.link
    e.bytes:SetText(color .. ns.Text("bytes", count) .. "|r")
    e.status:SetText(text == "" and ns.Text("draftNote") or
        problem and "|cffff9482" .. ns.Text(problem) .. "|r" or
        not target and ns.Text("needsTarget") or ns.Text("draftNote"))
    local message = not problem and ((UnitName("player") or "") .. " " .. formatted) or ""
    e.preview:SetText(ns.theme.title .. message .. "|r")
    local h = math.max(78, math.ceil(e.preview:GetStringHeight()) + 6)
    ns.Place(e.cancel, e, 12, 208 + h)
    ns.Place(e.save, e, p.w - 132, 208 + h)
    e:SetSize(p.w, 248 + h)
    p.h = 64 + 248 + h
    ns.Active(e.save, not problem)
    ns.Style(e.save, problem and "muted" or "primary")
    ns.Layout()
end

function ns.LayoutEditor()
    p.header:SetText(ns.theme.title .. "RaidSarcasm|r    " .. ns.GetCategoryLabel(e.id))
    p.tone:Hide()
    p.language:Hide()
    p.target:SetWidth(p.w - 24)
    p.view:Hide()
    p.input:SetWidth(p.w - 40)
    e.prompt:SetWidth(p.w - 24)
    e.prompt:SetText(ns.Text("prompt"))
    e.label:SetText(ns.Text("scope"))
    e.scopeButton:SetText(ns.localeNames[e.scope] or ns.Text("all"))
    e.status:SetWidth(p.w - 24)
    e.preview:SetWidth(p.w - 24)
    e.cancel:SetText(ns.Text("cancel"))
    e.save:SetText(ns.Text("save"))
    ns.Place(e.bytes, e, p.w - 157, 89)
    RefreshInput()
end

local function Save()
    local problem, text = Validate()
    if problem then RefreshInput() return end
    local key, err = ns.SaveCustom(e.id, text, e.scope, e.key)
    if not key then e.status:SetText("|cffff9482" .. ns.Text(err) .. "|r") return end
    local hidden = e.scope ~= "all" and e.scope ~= ns.messageLocale
    ns.LeaveEditor(true)
    if not hidden then
        p.current, p.lastCategory, p.page = e.id, e.id, 1
    end
    ns.ReloadPicker(hidden and ns.Text("savedOther") or nil, key)
end

function ns.OpenEditor(id, line)
    if not ns.byID[id] or ns.db.soft or p.editing then return end
    e.id, e.key = id, line and line.key
    local draft = Drafts()[e.key or id]
    e.scope = draft and draft.scope or line and line.scope or ns.messageLocale
    p.input:SetText(draft and draft.text or line and line.text or "")
    p.editing = true
    p.query:ClearFocus()
    e:Show()
    ns.ReloadPicker()
    ns.UpdateCooldown()
    p.input:SetFocus()
end

function ns.CreateEditor()
    p = ns.picker
    e = ns.Frame(nil, p, 472, 326)
    p.editor = e
    ns.Place(e, p, 0, 64)
    e:Hide()
    e.prompt = ns.Label(e, 445, 12, 9)
    p.input = ns.EditBox(e, 20, 50, 432, 512)
    e.bytes = ns.Label(e, 145, 315, 89)
    e.bytes:SetJustifyH("RIGHT")
    e.label = ns.Label(e, 202, 12, 89)
    e.scopeButton = ns.Button(e, 162, 26, 12, 107, function()
        for i, scope in ipairs(scopes) do
            if scope == e.scope then
                e.scope = scopes[i % #scopes + 1]
                ns.LayoutEditor()
                break
            end
        end
    end, "scope")
    e.status = ns.Label(e, 440, 12, 145)
    e.preview = ns.Label(e, 440, 12, 192, "GameFontNormal")
    e.preview:SetWordWrap(true)
    e.preview:SetNonSpaceWrap(true)
    e.save = ns.Button(e, 120, 28, 334, 280, Save)
    e.cancel = ns.Button(e, 120, 28, 10, 280, function()
        ns.LeaveEditor(true)
        ns.ReloadPicker()
    end)
    p.input:SetScript("OnEscapePressed", function()
        ns.LeaveEditor(false)
        ns.ReloadPicker()
    end)
    p.input:SetScript("OnEnterPressed", Save)
    p.input:SetScript("OnTextChanged", RefreshInput)
end
