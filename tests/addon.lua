-- Run from the addon directory with Lua 5.1+ or Fengari: lua tests/addon.lua
local checks = 0
local function check(value, message)
    checks = checks + 1
    assert(value, message)
end

local function Boot(saved, skinMode, clientLocale, optionsFail)
    local state = { frames = {}, sent = {}, logs = {}, now = 0, target = "TestTarget", skinned = 0 }
    local env = setmetatable({}, { __index = _G })
    env._G = env
    env.SlashCmdList = {}
    env.RaidSarcasmDB = saved
    env.print = function(message) state.logs[#state.logs + 1] = message end
    env.GetTime = function() return state.now end
    env.GetLocale = function() return clientLocale or "enUS" end
    env.UnitGUID = function() return state.target and (state.guid or state.target) end
    env.InCombatLockdown = function() return state.combat end
    env.UnitName = function(unit) assert(unit == "target"); return state.target end
    env.IsAddOnLoaded = function(name) return name == "ElvUI" and skinMode ~= nil end
    env.SendChatMessage = function(text, channel)
        state.sent[#state.sent + 1] = { text = text, channel = channel }
    end
    local methods = {}
    function methods:SetSize(w, h) self.width, self.height = w, h end
    function methods:SetHeight(h) self.height = h end
    function methods:GetHeight() return self.height end
    function methods:SetPoint(...) self.point = { ... } end
    function methods:ClearAllPoints() self.point = nil end
    function methods:SetAlpha(a) self.alpha = a end
    function methods:SetClampedToScreen(v) self.clamped = v end
    function methods:SetMovable(v) self.movable = v end
    function methods:EnableMouse(v) self.mouse = v end
    function methods:RegisterForDrag(button) self.dragButton = button end
    function methods:SetScript(event, handler) self.scripts[event] = handler end
    function methods:RegisterEvent(event) self.events[event] = true end
    function methods:UnregisterEvent(event) self.events[event] = nil end
    function methods:StartMoving() self.moving = true end
    function methods:StopMovingOrSizing() self.moving = false end
    function methods:GetEffectiveScale() return self.scale or 1 end
    function methods:SetScale(v) self.scale = v end
    function methods:GetWidth() return self.width or 1200 end
    function methods:GetRight() return self.right or 500 end
    function methods:Enable() self.disabled = false end
    function methods:Disable() self.disabled = true end
    function methods:SetFrameStrata(v) self.strata = v end
    function methods:SetFrameLevel(v) self.level = v end
    function methods:GetFrameLevel() return self.level or 1 end
    function methods:EnableMouseWheel(v) self.wheel = v end
    function methods:SetHighlightTexture(v) self.texture = v end
    function methods:SetAutoFocus(v) self.focus = v end
    function methods:SetFocus() self.focus = true end
    function methods:ClearFocus() self.focus = false end
    function methods:GetText() return self.text end
    function methods:SetMinMaxValues(a,b) self.min,self.max = a,b end
    function methods:SetValueStep(v) self.step = v end
    function methods:SetValue(v)
        self.value = v
        if self.scripts.OnValueChanged then self.scripts.OnValueChanged(self,v) end
    end
    function methods:GetLeft() return self.left or 100 end
    function methods:GetTop() return self.top or 200 end
    function methods:SetNormalFontObject(font) self.normalFont = font end
    function methods:SetHighlightFontObject(font) self.highlightFont = font end
    function methods:SetText(text) assert(self.kind == "EditBox" or self.fontString, "Button needs text object"); self.text = text end
    function methods:GetFontString() return self.fontString end
    function methods:SetBackdrop(backdrop) self.backdrop = backdrop end
    function methods:SetBackdropColor(...) self.color = { ... } end
    function methods:SetWidth(width) self.width = width end
    function methods:SetJustifyH(value) self.justifyH = value end
    function methods:CreateFontString()
        local font = { SetHeight = methods.SetHeight, SetPoint = methods.SetPoint, SetWidth = methods.SetWidth,
            SetJustifyH = methods.SetJustifyH, SetText = function(self, text) self.text = text end }
        return font
    end
    function methods:Show()
        if self.shown then return end
        self.shown = true
        if self.scripts.OnShow then self.scripts.OnShow(self) end
    end
    function methods:Hide()
        if not self.shown then return end
        self.shown = false
        if self.scripts.OnHide then self.scripts.OnHide(self) end
    end
    function methods:IsShown() return self.shown end
    if skinMode then
        function methods:SetTemplate(template) self.template = template end
        env.ElvUI = {{
            media = { normFont = "TestFont" },
            Skins = { HandleButton = function(_, button)
                if skinMode == "broken" then error("Simulated skin failure") end
                assert(button:GetFontString(), "Skin must receive a complete button")
                state.skinned = state.skinned + 1
            end },
        }}
    end
    env.CreateFrame = function(kind, name, parent, template)
        if name then assert(rawget(env, name) == nil, "Duplicate named frame: " .. name) end
        local f = setmetatable({ kind = kind, name = name, parent = parent,
            scripts = {}, events = {}, shown = true }, { __index = methods })
        assert(template ~= "UIDropDownMenuTemplate")
        if template == "OptionsSliderTemplate" then
            for _, suffix in ipairs({"Low", "High", "Text"}) do
                env[name .. suffix] = f:CreateFontString()
            end
        end
        if template == "UIPanelButtonTemplate" then
            f.fontString = { SetFont = function(self, font) self.font = font end }
        end
        if name then env[name] = f end
        state.frames[#state.frames + 1] = f
        return f
    end
    env.UIParent = env.CreateFrame("Frame")
    env.InterfaceOptionsFramePanelContainer = env.CreateFrame("Frame")
    env.InterfaceOptions_AddCategory = function(p)
        if optionsFail then error("Options unavailable") end
        state.panel = p
    end
    env.InterfaceOptionsFrame_OpenToCategory = function(p) state.opened = p end
    local ns = {}
    local tocText = os.getenv("RAIDSARCASM_TEST_TOC")
    if not tocText then
        local toc = assert(io.open("RaidSarcasm.toc", "r"))
        tocText = toc:read("*a")
        toc:close()
    end
    check(not tocText:find("\\\\", 1, true), "TOC paths must use single backslash separators")
    for line in tocText:gmatch("[^\r\n]+") do
        local file = line:match("^([%w_\\/]+%.lua)%s*$")
        if file then
            if package.config:sub(1,1) == "/" then file = file:gsub("\\","/") end
            local chunk
            if setfenv then chunk = setfenv(assert(loadfile(file)), env)
            else chunk = assert(loadfile(file, "t", env)) end
            chunk("RaidSarcasm", ns)
        end
    end
    check(rawget(env, "RaidSarcasmMenu") == nil, "UI must wait for login")
    for _, f in ipairs(state.frames) do
        if f.events.PLAYER_LOGIN then f.scripts.OnEvent(f, "PLAYER_LOGIN") end
    end
    state.env, state.ns, state.menu = env, ns, env.RaidSarcasmMenu
    state.command = env.SlashCmdList.RAIDSARCASM
    state.picker = env.RaidSarcasmPicker
    return state
end

local function Click(button)
    assert(button and button.shown and not button.disabled, "Button unavailable")
    button.scripts.OnClick(button, "LeftButton")
end

local function Button(s, text)
    for _, f in ipairs(s.frames) do
        if f.kind == "Button" and f.text == text and f.shown then return f end
    end
    error("No button " .. text)
end

local function Row(s, i)
    local n = 0
    for _, f in ipairs(s.frames) do
        if f.parent == s.picker and f.label and f.shown then
            n = n + 1
            if n == i then return f end
        end
    end
    error("No such row")
end

local s = Boot()
local p = s.picker
check(s.menu.clamped and s.menu.shown and not p.shown, "Initial visibility")
check(s.panel and s.ns.db.cooldown == 3 and not s.ns.db.expanded, "Settings available")
check(s.ns.activeLocale == "enUS" and s.ns.db.language == "auto", "Automatic language")
local frames = #s.frames
s.ns.CreateUI()
s.ns.CreateOptions()
check(#s.frames == frames, "No duplicate frames")
local header = Button(s, "Raid Sarcasm [+]")
Click(header)
check(s.ns.db.expanded and s.menu.height > 26, "Expand")
header.scripts.OnDragStart()
header.scripts.OnDragStop()
check(s.ns.db.position.x == 100 and s.ns.db.position.y == 200, "Save position")
Click(s.panel.lock)
header.scripts.OnDragStart()
check(not s.menu.moving, "Lock works")
s.panel.scale:SetValue(120)
check(s.menu.scale == 1.2 and p.scale == 1.2, "Both windows scale")
s.command("hide")
local restored = Boot(s.ns.db, "working")
check(not restored.menu.shown and restored.ns.db.expanded and restored.ns.db.locked, "Persist flags")
check(math.abs(restored.menu.point[4] * restored.menu.scale - 100) < 0.01
    and math.abs(restored.menu.point[5] * restored.menu.scale - 200) < 0.01, "Restore position")
check(restored.skinned > 0, "ElvUI integration")
restored.command("reset")
check(restored.menu.shown and restored.ns.db.position == nil and not restored.ns.db.expanded and restored.menu.scale == 1, "Reset")
s.command(" SHOW ")
s.command("cooldown 0")
local ids, commands = {}, {}
for _, entry in ipairs(s.ns.categories) do
    check(not ids[entry.id] and not commands[entry.command], "Unique IDs and commands")
    ids[entry.id], commands[entry.command] = true, true
    local key = "RAIDSARCASM_" .. entry.id:upper()
    check(s.env["SLASH_" .. key .. "1"] == entry.command, "Slash binding")
    s.env.SlashCmdList[key]()
    check(p.shown and p.send.disabled and p.title.text == s.ns.GetCategoryLabel(entry.id), "Slash opens picker")
    Click(Button(s, s.ns.GetCategoryLabel(entry.id)))
    check(p.shown and Row(s, 1).item.text == entry.lines[1].text, "Category opens correct lines")
end
check(#s.sent == 0, "No automatic emotes")
for _, locale in ipairs(s.ns.localeOrder) do
    if locale ~= "auto" then
        local data = s.ns.locales[locale]
        local seen = {}
        s.command("lang " .. locale:lower())
        check(s.ns.activeLocale == locale and s.ns.messageLocale == locale, "Follow menu language")
        for key in pairs(s.ns.locales.enUS.ui) do
            check(type(data.ui[key]) == "string" and data.ui[key] ~= "", "Missing UI " .. key)
        end
        for _, entry in ipairs(s.ns.categories) do
            local cat = data.categories[entry.id]
            check(cat.label and #cat.messages == #s.ns.locales.enUS.categories[entry.id].messages, "Locale parity")
            for index, text in ipairs(cat.messages) do
                check(not seen[text] and s.ns.ValidMessage(text) and #text + 34 <= 255, "Invalid line " .. text)
                seen[text] = true
                local count = #s.sent
                Click(Button(s, cat.label))
                for page = 1, math.floor((index - 1) / 6) do Click(p.next) end
                local row = Row(s, (index - 1) % 6 + 1)
                Click(row)
                local expected = text:gsub("%%t", s.target)
                check(p.preview.text == expected and row.label.text == expected, "Preview")
                check(#s.sent == count and not p.send.disabled, "Preview never sends")
                Click(p.send)
                check(#s.sent == count + 1 and s.sent[count + 1].text == expected
                    and s.sent[count + 1].channel == "EMOTE" and not p.shown, "Explicit send")
            end
        end
    end
end
check(#s.frames == frames, "Reused picker")
s = Boot({language="deDE"}, "broken", "deDE")
p = s.picker
check(s.ns.activeLocale == "enUS" and s.ns.db.language == "auto", "Migrate discontinued languages")
s.command("lang CZcz")
s.command("emotes sKsK")
local r = Boot(s.ns.db)
check(r.ns.activeLocale == "csCZ" and r.ns.messageLocale == "skSK", "Persist separate languages")
s.command("lang enGB")
s.command("emotes auto")
s.target = nil
s.env.SlashCmdList.RAIDSARCASM_FIRE()
Click(Row(s, 1))
check(p.send.disabled and #s.sent == 0, "Missing target")
s.target = "Percent%1%t"
p.scripts.OnEvent(p,"PLAYER_TARGET_CHANGED")
Click(Row(s, 1))
s.guid = "new-guid"
Click(p.send)
check(#s.sent == 0 and p.send.disabled, "GUID changed before event")
Click(Row(s, 1))
p.scripts.OnEvent(p,"PLAYER_TARGET_CHANGED")
check(p.send.disabled, "Clear stale selection")
Click(Row(s, 1))
Click(p.send)
check(#s.sent == 1 and s.sent[1].text:find(s.target,1,true), "Literal target")
s.env.SlashCmdList.RAIDSARCASM_LOWDPS()
Click(Row(s, 1))
check(p.send.disabled and p.scripts.OnUpdate, "Shared countdown")
s.now = 2.99
p.scripts.OnUpdate(p,0.2)
check(p.send.text == "0.1 s" and not s.ns.SendEmote("waves %t",s.guid), "Round up")
s.now = 3
p.scripts.OnUpdate(p,0.2)
check(not p.send.disabled and not p.scripts.OnUpdate, "Timer stops")
Click(p.send)
check(#s.sent == 2, "Ready after cooldown")
for _, value in ipairs({"-1","61","abc","1e999"}) do s.command("cooldown " .. value) end
check(s.ns.db.cooldown == 3, "Cooldown bounds")
s.panel.cooldown:SetValue(0)
s.target = string.rep("a",256)
check(not s.ns.SendEmote("%t",s.guid), "Oversize")
s.target = string.rep("a",255)
check(s.ns.SendEmote("%t",s.guid), "At limit")
s.target = "Test"
s.env.SlashCmdList.RAIDSARCASM_FIRE()
Click(Row(s,1).star)
Click(p.add)
for _, text in ipairs({"","missing token","%t %t","%t|H","%t\nhi",string.rep("x",254).."%t"}) do
    p.input:SetText(text)
    Click(p.editor.save)
    check(#s.ns.db.custom.fire == 0 and p.editor.shown, "Invalid custom text")
end
p.input:SetText("waves at %t.")
Click(p.editor.save)
check(not p.editor.shown and Row(s,5).item.custom == "fire", "Custom line on last page")
Click(Row(s,5).star)
Click(s.panel.buttons.fire)
s = Boot(s.ns.db)
p = s.picker
check(s.ns.db.hidden.fire and #s.ns.db.custom.fire == 1, "Custom and hidden persist")
s.command("favorites")
check(Row(s,1).item.key == "fire:1" and Row(s,2).item.custom == "fire", "Persist favorites")
Click(Row(s,2))
Click(p.remove)
check(#s.ns.db.custom.fire == 1, "Confirm delete")
Click(p.remove)
check(#s.ns.db.custom.fire == 0 and #s.ns.GetLines("favorites") == 1, "Remove custom favorite")
Click(Row(s,1).star)
check(#s.ns.GetLines("favorites") == 0 and #s.sent == 0, "Favorite controls never send")
s.command("hide")
check(not p.shown and not p.events.PLAYER_TARGET_CHANGED, "Close cleans up")
s.combat = true
s.command("settings")
check(not s.opened, "Skip opening settings in combat")
s.combat = false
s.command("settings")
check(s.opened == s.panel, "Open settings")
local broken = Boot({cooldown=0/0,position={},custom={fire=true}}, nil, "skSK", true)
check(broken.command and broken.ns.db.cooldown == 3 and broken.ns.db.position == nil, "Corrupt settings and failed options")
broken.ns.locales.skSK.categories.fire.messages = nil
broken.command("lang skSK")
broken.env.SlashCmdList.RAIDSARCASM_FIRE()
check(Row(broken,1).item.text == broken.ns.locales.enUS.categories.fire.messages[1], "English fallback")
broken.ns.locales.enUS = nil
broken.command("lang auto")
broken.command("help")
check(#broken.ns.GetLines("fire") == 0 and broken.picker.send.disabled, "Missing locale data")
check(type(Boot("invalid").ns.db) == "table", "Invalid saved table")
print("PASS: " .. checks .. " checks (simulated WoW API)")
