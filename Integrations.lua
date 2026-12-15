local _, ns = ...
local mini
BINDING_HEADER_RAIDSARCASM = "RaidSarcasm"

local function Click(_, button)
    if button == "RightButton" then ns.OpenCategory("favorites")
    else ns.SetVisible(not ns.db.visible) end
end

local function Position()
    local x, y = math.cos(ns.db.angle), math.sin(ns.db.angle)
    if GetMinimapShape and GetMinimapShape() == "SQUARE" then
        local edge = math.max(math.abs(x), math.abs(y))
        x, y = x / edge, y / edge
    end
    mini:ClearAllPoints()
    mini:SetPoint("CENTER", Minimap, "CENTER", x * (Minimap:GetWidth() / 2 + 3), y * (Minimap:GetHeight() / 2 + 3))
end

local function Drag()
    local cx, cy = GetCursorPosition()
    local mx, my = Minimap:GetCenter()
    if not mx or not my then return end
    local scale = Minimap:GetEffectiveScale()
    ns.db.angle = math.atan2(cy / scale - my, cx / scale - mx)
    Position()
end

local function Stop(self) self:SetScript("OnUpdate", nil) end

local function CreateMini()
    mini = CreateFrame("Button", "RaidSarcasmMinimapButton", Minimap)
    mini:SetSize(28, 28)
    mini:SetFrameStrata("MEDIUM")
    mini:SetFrameLevel(Minimap:GetFrameLevel() + 8)
    mini:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    mini:RegisterForDrag("LeftButton")
    mini:SetNormalTexture("Interface\\Icons\\Ability_Rogue_Distract")
    mini:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")
    mini:SetScript("OnClick", Click)
    mini:SetScript("OnDragStart", function(self)
        if not ns.db.locked then self:SetScript("OnUpdate", Drag) end
    end)
    mini:SetScript("OnDragStop", Stop)
    mini:SetScript("OnHide", Stop)
    ns.Tip(mini, "minihint")
end

local function RegisterDataText()
    local E = type(ElvUI) == "table" and ElvUI[1]
    local dt = E and E.DataTexts
    if not dt or type(dt.RegisterDatatext) ~= "function" then return end
    local function Update(self) self.text:SetText("|cfff7c472Raid|rSarcasm") end
    local function Enter(self)
        dt:SetupTooltip(self)
        dt.tooltip:AddLine("RaidSarcasm")
        dt.tooltip:AddLine(ns.Text("tip"), 1, 1, 1, true)
        dt.tooltip:Show()
    end
    dt:RegisterDatatext("RaidSarcasm", { "PLAYER_ENTERING_WORLD" }, Update, nil, Click, Enter, nil, "RaidSarcasm")
end

function ns.RefreshIntegrations()
    BINDING_NAME_RAIDSARCASM_MENU = ns.Text("openMenu")
    BINDING_NAME_RAIDSARCASM_FAVORITES = ns.Text("favorites")
    BINDING_NAME_RAIDSARCASM_RECENT = ns.Text("recent")
    if Minimap and ns.db.mini and not mini then CreateMini() end
    if mini then
        ns.Visible(mini, ns.db.mini)
        if ns.db.mini then Position() end
    end
end

function ns.CreateIntegrations()
    ns.RefreshIntegrations()
    local ok, err = pcall(RegisterDataText)
    if not ok then ns.dataTextError = err end
end
