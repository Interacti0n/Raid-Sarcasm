local _, ns = ...
local backdrop = { bgFile = "Interface\\Buttons\\WHITE8X8" }
local styled = {}
local shared = { danger = { 0.43, 0.12, 0.12 }, muted = { 0.14, 0.16, 0.19 } }
ns.themeOrder = { "midnight", "forest", "ember" }
ns.themes = {
    midnight = {
        pane = { 0.068, 0.089, 0.12 }, plain = { 0.095, 0.119, 0.16 },
        bar = { 0.125, 0.155, 0.20 }, accent = { 0.075, 0.24, 0.31 },
        primary = { 0.048, 0.41, 0.54 }, title = "|cfff7c472", link = "|cff80d9ee",
    },
    forest = {
        pane = { 0.042, 0.099, 0.094 }, plain = { 0.07, 0.15, 0.139 },
        bar = { 0.1, 0.195, 0.175 }, accent = { 0.08, 0.30, 0.21 },
        primary = { 0.04, 0.40, 0.25 }, title = "|cffffda99", link = "|cff8aefbb",
    },
    ember = {
        pane = { 0.115, 0.064, 0.064 }, plain = { 0.17, 0.104, 0.101 },
        bar = { 0.21, 0.135, 0.129 }, accent = { 0.37, 0.18, 0.10 },
        primary = { 0.61, 0.26, 0.065 }, title = "|cffffc26f", link = "|cffffb596",
    },
}

local function Paint(f)
    local c = ns.theme[f.rsStyle] or shared[f.rsStyle]
    f:SetBackdropColor(c[1], c[2], c[3], f.rsStyle == "pane" and 0.985 or 1)
end

function ns.ApplyAppearance()
    local theme = ns.themes[ns.db.theme]
    if ns.theme ~= theme then
        ns.theme = theme
        for _, f in ipairs(styled) do Paint(f) end
    end
    if ns.menu then ns.menu:SetAlpha(ns.db.opacity) end
    if ns.picker then ns.picker:SetAlpha(ns.db.opacity) end
end

function ns.Style(b, name)
    if not b.rsStyle then styled[#styled + 1] = b end
    b.rsStyle = name or "plain"
    Paint(b)
end

function ns.Active(b, state)
    if state then b:Enable() else b:Disable() end
    b:SetAlpha(state and 1 or 0.48)
end

function ns.Visible(frame, value)
    if value then frame:Show() else frame:Hide() end
end

function ns.Place(f, parent, x, y, w, h)
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
    if w then f:SetWidth(w) end
    if h then f:SetHeight(h) end
end

function ns.Frame(name, parent, width, height)
    local f = CreateFrame("Frame", name, parent)
    f:SetSize(width, height)
    f:EnableMouse(true)
    f:SetBackdrop(backdrop)
    ns.Style(f, "pane")
    return f
end

function ns.Label(parent, width, x, y, font)
    local f = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
    ns.Place(f, parent, x, y, width)
    f:SetJustifyH("LEFT")
    return f
end

function ns.Tip(b, getText)
    b:SetScript("OnEnter", function(self)
        local text = type(getText) == "string" and ns.Text(getText) or getText(self)
        if GameTooltip and text and text ~= "" then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(text, 1, 1, 1, 1, true)
            GameTooltip:Show()
        end
    end)
    b:SetScript("OnLeave", function()
        if GameTooltip then GameTooltip:Hide() end
    end)
end

function ns.Button(parent, width, height, x, y, action, tip)
    local b = CreateFrame("Button", nil, parent)
    ns.Place(b, parent, x, y, width, height)
    b:SetBackdrop(backdrop)
    ns.Style(b)
    local label = b:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    label:SetPoint("LEFT", b, "LEFT", 4, 0)
    label:SetPoint("RIGHT", b, "RIGHT", -4, 0)
    label:SetJustifyH("CENTER")
    b:SetFontString(label)
    b:SetNormalFontObject("GameFontHighlight")
    b:SetHighlightFontObject("GameFontNormal")
    b:SetDisabledFontObject("GameFontDisable")
    b:SetText("")
    local glow = b:CreateTexture(nil, "HIGHLIGHT")
    glow:SetAllPoints(b)
    glow:SetTexture(0.40, 0.82, 0.97, 0.12)
    b:SetScript("OnClick", action)
    if tip then ns.Tip(b, tip) end
    return b
end

function ns.EditBox(parent, x, y, width, maxBytes)
    local input = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
    input:SetAutoFocus(false)
    input:SetMaxBytes(maxBytes)
    ns.Place(input, parent, x, y, width, 26)
    return input
end

function ns.Icon(name, size)
    return "|TInterface\\Icons\\" .. name .. ":" .. size .. ":" .. size .. ":0:0:64:64:5:59:5:59|t"
end

function ns.Drag(frame, handle, key)
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    handle:RegisterForDrag("LeftButton")
    handle:SetScript("OnDragStart", function()
        if not ns.db.locked then
            frame:StartMoving()
            frame.dragging = true
        end
    end)
    local function stop()
        if not frame.dragging then return end
        frame.dragging = false
        frame:StopMovingOrSizing()
        local ratio = frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
        if not ns.db.locked and frame:GetLeft() and frame:GetTop() then
            ns.db[key] = { point = "TOPLEFT", relativePoint = "BOTTOMLEFT",
                x = frame:GetLeft() * ratio, y = frame:GetTop() * ratio }
        end
        ns.Layout()
    end
    frame.stopDrag = stop
    handle:SetScript("OnDragStop", stop)
end

-- Coordinates for clamping and collision checks are always in UIParent units.
function ns.WindowRect(frame, saved, width, height, x, y)
    local w, h = UIParent:GetWidth(), UIParent:GetHeight()
    local scale = math.min(ns.db.scale, w / width, h / height)
    frame:SetScale(scale)
    frame:SetSize(width, height)
    local sw, sh = width * scale, height * scale
    if saved then
        local function offset(point, a, b)
            local dx = point:find("LEFT") and 0 or point:find("RIGHT") and a or a / 2
            local dy = point:find("TOP") and 0 or point:find("BOTTOM") and b or b / 2
            return dx, dy
        end
        local rx, ry = offset(saved.relativePoint, w, h)
        local fx, fy = offset(saved.point, sw, sh)
        x, y = rx - fx + saved.x, ry - fy - saved.y
    end
    x = math.min(math.max(0, x or (w - sw) / 2), w - sw)
    y = math.min(math.max(0, y or (h - sh) / 2), h - sh)
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", x / scale, -y / scale)
    return { x = x, y = y, w = sw, h = sh }
end
