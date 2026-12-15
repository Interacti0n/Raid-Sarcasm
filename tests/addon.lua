-- Run from the addon directory with Lua 5.1+ or Fengari: lua tests/addon.lua
local checks = 0
local function check(value, message)
    checks = checks + 1
    assert(value, message)
end

local function Boot(saved, skinMode, clientLocale, optionsFail, account)
    local state = { frames = {}, sent = {}, logs = {}, now = 0, target = "TestTarget", skinned = 0 }
    local env = setmetatable({}, { __index = _G })
    env._G = env
    env.SlashCmdList = {}
    env.RaidSarcasmDB = saved
    env.RaidSarcasmAccount = account
    env.UISpecialFrames = {}
    env.print = function(message) state.logs[#state.logs + 1] = message end
    env.GetTime = function() return state.now end
    env.GetLocale = function() return clientLocale or "enUS" end
    env.UnitGUID = function() return state.target and (state.guid or state.target) end
    env.InCombatLockdown = function() return state.combat end
    env.UnitName = function(unit)
        if unit == "player" then return "Mira" end
        assert(unit == "target")
        return state.target
    end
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
    function methods:GetText() return self.text or "" end
    function methods:SetMinMaxValues(a,b) self.min,self.max = a,b end
    function methods:SetValueStep(v) self.step = v end
    function methods:SetValue(v)
        self.value = v
        if self.scripts.OnValueChanged then self.scripts.OnValueChanged(self,v) end
    end
    function methods:GetLeft() return self.left or 100 end
    function methods:GetTop() return self.top or 200 end
    function methods:SetNormalFontObject(font) self.normalFont = font end
    function methods:SetDisabledFontObject(font) self.disabledFont = font end
    function methods:SetHighlightFontObject(font) self.highlightFont = font end
    function methods:SetText(text)
        assert(not tostring(text):gsub("|c%x%x%x%x%x%x%x%x",""):find("|c",1,true), "Invalid color escape")
        assert(text ~= nil and (self.kind == "Font" or self.kind == "EditBox" or self.fontString), "Bad text")
        self.text = text
        if self.fontString then self.fontString.text = text end
        if self.scripts.OnTextChanged then self.scripts.OnTextChanged(self, false) end
    end
    function methods:SetFontString(f) self.fontString = f end
    function methods:SetMaxBytes(n) self.maxBytes = n end
    function methods:SetNormalTexture(t) self.normal = t end
    function methods:RegisterForClicks(...) self.clicks = {...} end
    function methods:GetCenter() return 100, 100 end
    function methods:SetTexture(...) self.rgba = {...} end
    function methods:SetAllPoints(f) self.all = f end
    function methods:SetNonSpaceWrap(v) self.nonspace = v end
    function methods:GetStringWidth() return #((self.text or ""):gsub("|T.-|t","**")) * 6 end
    function methods:SetWordWrap(v) self.wrap = v end
    function methods:HighlightText() self.highlighted = true end
    function methods:GetStringHeight()
        return 14 * math.max(1, math.ceil(self:GetStringWidth() / (self.width or self.parent.width)))
    end
    function methods:IsVisible()
        return self.shown and (not self.parent or self.parent:IsVisible())
    end
    function methods:GetFontString() return self.fontString end
    function methods:SetBackdrop(backdrop) self.backdrop = backdrop end
    function methods:SetBackdropColor(...) self.color = { ... } end
    function methods:SetWidth(width) self.width = width end
    function methods:SetJustifyH(value) self.justifyH = value end
    function methods:CreateFontString()
        return setmetatable({kind="Font", parent=self, scripts={}, shown=true}, {__index=methods})
    end
    function methods:CreateTexture()
        return setmetatable({kind="Texture", parent=self, scripts={}, shown=true}, {__index=methods})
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
        env.ElvUI = {{ DataTexts = {
            RegisterDatatext = function(_, name, events, update, _, click, enter)
                if skinMode == "broken" then error("Simulated unavailable DataText") end
                state.dt = {name=name, update=update, click=click, enter=enter}
            end,
        } }}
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
    env.UIParent:SetSize(1366, 768)
    env.Minimap = env.CreateFrame("Frame", nil, env.UIParent)
    env.Minimap:SetSize(150, 150)
    env.GetCursorPosition = function() return 50, 80 end
    env.GetMinimapShape = function() return "SQUARE" end
    env.InterfaceOptionsFramePanelContainer = env.CreateFrame("Frame")
    env.InterfaceOptions_AddCategory = function(p)
        if optionsFail then error("Options unavailable") end
        state.panel = p
    end
    env.InterfaceOptionsFrame_OpenToCategory = function(p) state.opened = p p:Show() end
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
    if not optionsFail then assert(state.panel and not ns.optionsError, ns.optionsError or "Cannot build options") end
    return state
end

local function Click(b, button)
    assert(b and b:IsVisible(), "Button hidden")
    assert(not b.disabled, "Button disabled: " .. tostring(b.text))
    b.scripts.OnClick(b, button or "LeftButton")
end

local function Row(s, index)
    local row = s.picker.rows[index]
    assert(row:IsVisible() and row.item, "No such row")
    return row
end

local s = Boot()
local p, ns = s.picker, s.ns
local frames = #s.frames
check(s.menu.clamped and s.menu.shown and not p.shown, "Initial visibility")
check(s.panel and ns.db.cooldown == 3 and not ns.db.expanded, "Settings available")
check(ns.activeLocale == "enUS" and ns.messageLocale == "enUS", "Automatic language")
check(s.env.UISpecialFrames[1] == "RaidSarcasmPicker", "Escape registration")
ns.CreateUI()
ns.CreateOptions()
check(#s.frames == frames and not p.scripts.OnUpdate, "No duplicate frames or idle timer")
check(not pcall(Click, s.menu.categories.fire), "Hidden parent blocks clicks")
Click(s.menu.header)
check(s.menu.height > 300 and ns.db.expanded, "Expand")
s.menu.header.scripts.OnDragStart()
s.menu.header.scripts.OnDragStop()
check(ns.db.position.x == 100 and ns.db.position.y == 200, "Save position")
s.command("settings")
Click(s.panel.lock)
s.menu.header.scripts.OnDragStart()
check(not s.menu.moving, "Lock works")
s.panel.scale:SetValue(120)
s.panel:Hide()
s.command("hide")
local restored = Boot(ns.db, "working")
check(not restored.menu.shown and restored.ns.db.expanded and restored.ns.db.locked, "Persist flags")
check(restored.dt and restored.dt.name == "RaidSarcasm", "ElvUI integration")
restored.dt.click(nil, "RightButton")
check(restored.picker.current == "favorites" and not restored.menu.shown, "DataText right click")
check(restored.picker.scale == 1.2 and restored.menu.scale == 1.2, "Both windows scale")
restored.command("reset")
check(restored.menu.shown and restored.ns.db.position == nil and not restored.ns.db.expanded and restored.menu.scale == 1, "Reset")
s.command(" SHOW ")
s.command("cooldown 0")
local ids, commands = {}, {}
check(#ns.categories == 26, "Expected 26 categories")
for _, entry in ipairs(ns.categories) do
    check(not ids[entry.id] and not commands[entry.command], "Unique IDs and commands")
    ids[entry.id], commands[entry.command] = true, true
    local key = "RAIDSARCASM_" .. entry.id:upper()
    check(s.env["SLASH_" .. key .. "1"] == entry.command, "Slash binding")
    s.env.SlashCmdList[key]()
    check(p.shown and p.send.disabled and p.current == entry.id, "Slash opens picker")
    Click(s.menu.categories[entry.id])
    check(p.shown and Row(s, 1).item.text == entry.lines[1].text, "Category opens correct lines")
end
check(#s.sent == 0, "No automatic emotes")
for _, locale in ipairs({"enUS", "skSK", "csCZ"}) do
    local data = ns.locales[locale]
    local seen, keys = {}, {}
    s.command("lang " .. locale:lower())
    check(ns.activeLocale == locale and ns.messageLocale == locale, "Follow menu language")
    for key in pairs(ns.locales.enUS.ui) do
        check(type(data.ui[key]) == "string" and data.ui[key] ~= "", "Missing UI " .. key)
    end
    for _, entry in ipairs(ns.categories) do
        local cat = data.categories[entry.id]
        check(cat.label and #entry.lines == 10 and #entry.order == 10, "Locale parity")
        for index, id in ipairs(entry.order) do
            local text = assert(cat.messages[id], entry.id .. ":" .. id)
            local key = entry.id .. ":" .. id
            check(not seen[text] and not keys[key] and ns.ValidMessage(text) and #text + 34 <= 255, "Invalid line " .. text)
            seen[text], keys[key] = true, true
            local count = #s.sent
            Click(s.menu.categories[entry.id])
            if index > 5 then Click(p.next) end
            local row = Row(s, (index - 1) % 5 + 1)
            Click(row)
            local expected = text:gsub("%%t", s.target)
            check(p.preview.text == expected and row.label.text == expected and p.preview.key == key, "Preview")
            check(p.sentence.text:find("Mira " .. expected, 1, true), "Sender in preview")
            check(#s.sent == count and not p.send.disabled, "Preview never sends")
            Click(p.send)
            check(#s.sent == count + 1 and s.sent[count + 1].text == expected
                and s.sent[count + 1].channel == "EMOTE" and not p.shown, "Explicit send")
        end
    end
    check(#ns.GetLines("search") == 260, "Complete language")
end
check(#s.frames == frames, "Reused picker")
check(#ns.db.history == 10 and #ns.GetLines("recent") == 10, "Recent limit")
check(#ns.GetLines("top") == 260 and ns.db.uses["fire:chair"] == 3, "Counts shared across languages")

s = Boot({language="deDE"}, "broken", "deDE")
p, ns = s.picker, s.ns
check(ns.dataTextError and ns.activeLocale == "enUS" and ns.db.language == "auto", "Migrate discontinued languages")
s.command("lang CZcz")
s.command("emotes sKsK")
local r = Boot(ns.db)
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
s.target = "NewName"
Click(p.send)
check(#s.sent == 0 and p.send.disabled, "Name changed for same GUID")
s.target = "Percent%1%t"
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
check(p.send.text == "0.1 s" and not ns.SendEmote(p.chosen,p.preview), "Round up")
s.now = 3
p.scripts.OnUpdate(p,0.2)
check(not p.send.disabled and not p.scripts.OnUpdate, "Timer stops")
Click(p.send)
check(#s.sent == 2 and ns.GetLines("recent")[1].key == "lowdps:fishing", "Ready after cooldown")
for _, value in ipairs({"-1","61","abc","1e999","0.25","0xA","1e1"}) do s.command("cooldown " .. value) end
check(ns.db.cooldown == 3, "Whole seconds only")
s.panel.cooldown:SetValue(0)
s.target = string.rep("a",256)
local line = { key = "test", text = "%t" }
check(not ns.SendEmote(line,{guid=s.guid,key=line.key,text=s.target}), "Oversize")
s.target = string.rep("a",255)
check(ns.SendEmote(line,{guid=s.guid,key=line.key,text=s.target}), "At limit")
s.target = "TestTarget"
s.env.SlashCmdList.RAIDSARCASM_FIRE()
Click(Row(s,1).star)
Click(p.add)
check(not pcall(Click, p.send) and not pcall(Click, p.rows[1]), "Editor isolates underlying actions")
for _, text in ipairs({"","missing token","%t %t","%t|H","%t\nhi",string.rep("x",254).."%t",string.rep("š",123).."%t"}) do
    p.input:SetText(text)
    check(p.editor.save.disabled and #ns.db.custom.fire == 0, "Invalid custom text")
    p.input.scripts.OnEnterPressed(p.input)
    check(#ns.db.custom.fire == 0 and p.editor.shown, "Enter also validates")
end
p.input:SetText("waves at %t.")
s.ns.OpenCategory("loot")
s.ns.OpenCategory("fire")
Click(p.add)
check(p.input.text == "waves at %t.", "Draft after category switch")
p:Hide()
ns.OpenCategory("fire")
Click(p.add)
check(p.input.text == "waves at %t.", "Draft after close")
Click(p.editor.save)
check(not p.editor.shown and Row(s,1).item.custom == "fire" and p.page == 3, "Custom line on last page")
Click(Row(s,1).star)
Click(Row(s,1))
local stable = p.chosen.key
Click(p.edit)
p.input:SetText("hands %t a snack.")
Click(p.editor.save)
check(ns.db.favorites[stable] and Row(s,1).item.text == "hands %t a snack.", "Editing retains favorite ID")
s.command("settings")
Click(s.panel.tabs.categories)
for i = 1, 4 do
    for _, row in ipairs(s.panel.rows) do
        if row:IsVisible() and row.id == "fire" then Click(row.toggle) end
    end
    if i < 4 then Click(s.panel.next) end
end
s = Boot(ns.db)
p, ns = s.picker, s.ns
check(ns.db.hidden.fire and #ns.db.custom.fire == 1, "Custom and hidden persist")
s.command("favorites")
check(Row(s,1).item.key == "fire:chair" and Row(s,2).item.custom == "fire", "Persist favorites")
Click(Row(s,2))
Click(p.remove)
check(#ns.db.custom.fire == 1 and p.scripts.OnUpdate, "Confirm delete")
s.now = 5
p.scripts.OnUpdate(p,5)
check(not p.deleteUntil and not p.scripts.OnUpdate, "Delete expires")
Click(p.remove)
check(#ns.db.custom.fire == 1, "Expired confirmation cannot delete")
Click(p.remove)
check(#ns.db.custom.fire == 0 and #ns.GetLines("favorites") == 1, "Remove custom favorite")
Click(Row(s,1).star)
check(#ns.GetLines("favorites") == 0 and #s.sent == 0, "Favorite controls never send")
s.command("hide")
check(not p.shown and not p.events.PLAYER_TARGET_CHANGED, "Close cleans up")
s.combat = true
s.command("settings")
check(not s.opened, "Skip opening settings in combat")
s.combat = false
s.command("settings")
check(s.opened == s.panel, "Open settings")
local broken = Boot({cooldown=0/0,position={},custom={fire=true}}, nil, "skSK", true)
check(broken.command and broken.ns.db.cooldown == 3 and not broken.ns.db.position, "Corrupt settings and failed options")
broken.ns.locales.skSK.categories.fire.messages = nil
broken.command("lang skSK")
broken.env.SlashCmdList.RAIDSARCASM_FIRE()
check(Row(broken,1).item.text == broken.ns.locales.enUS.categories.fire.messages.chair, "English fallback")
broken.ns.locales.enUS = nil
broken.command("lang auto")
broken.command("help")
check(#broken.ns.GetLines("fire") == 0 and broken.picker.send.disabled, "Missing locale data")
check(type(Boot("invalid").ns.db) == "table", "Invalid saved table")

-- 0.4.0 migration, including damaged arrays and legacy custom favorite keys.
s = Boot({
    hidden={fire="false"}, pinned={gear=true,garbage=true}, order={"gear","oops","gear"},
    custom={fire={[1]="winks at %t.",[3]="waves at %t.",[4]=false}},
    favorites={["fire:1"]=true, ["fire:10"]=true, ["fire/waves at %t."]=true, ["bad"]=true},
})
p, ns = s.picker, s.ns
check(#ns.db.custom.fire == 2 and not ns.db.hidden.fire and ns.invalidSave, "Sparse saved data recovered")
check(#ns.db.order == 28 and ns.db.order[1] == "gear" and not ns.db.pinned.garbage, "Category cleanup")
check(ns.GetLines("favorites")[3].text == "waves at %t.", "Custom favorites migrate")
check(ns.db.favorites["fire:chair"] and ns.db.favorites["fire:rent"], "Built-in favorites migrate")
local legacyCount = 0
for old, key in pairs(ns.legacyKeys) do
    check(old:find(":%d+$") and key:find(":%a+$"), "Permanent IDs")
    legacyCount = legacyCount + 1
end
check(legacyCount == 140, "All legacy slots mapped")
local order = ns.byID.fire.order
order[1], order[2] = order[2], order[1]
s.command("lang skSK")
check(ns.GetLines("favorites")[1].key == "fire:chair" and not ns.db.favorites["fire:loyalty"], "Favorites survive reordering")
local skText = ns.locales.skSK.categories.fire.messages.chair
s.command("emotes enUS")
check(not ns.SaveCustom("fire", skText, "all"), "Prevent duplicates across languages")
local customKey = ns.SaveCustom("fire", "testuje %t: šťastie.", "skSK")
check(customKey and #ns.GetLines("fire") == 12, "Language-specific custom hidden")
s.command("emotes auto")
check(#ns.GetLines("fire") == 13 and ns.GetLines("fire")[13].key == customKey, "Language-specific custom visible")
s.command("search TESTUJE %t: STASTIE")
check(#p.lines == 1 and Row(s,1).item.key == customKey, "Search handles accents")
p.query:SetText("%t")
check(#p.lines == 263, "Search text is literal")
p.query:SetText("[")
check(#p.lines == 0, "Invalid pattern harmless")
p.query:SetText("/rsrez")
check(#p.lines == 10, "Search by command")
Click(p.clear)
check(#p.lines == 263, "Search clear")
Click(p.tone)
local gentle = 0
for _, cat in ipairs(ns.categories) do
    check(#ns.GetLines(cat.id) == #cat.gentle and #cat.gentle > 0, "PUG subset")
    gentle = gentle + #cat.gentle
end
check(#p.lines == gentle and ns.db.soft, "PUG filters search")
Click(p.tabs[2])
for _, item in ipairs(p.lines) do check(ns.gentle[item.key], "Favorites obey PUG") end
Click(p.tabs[1])
check(not p.add:IsVisible(), "PUG suppresses editor")
Click(p.tone)
Click(p.language)
check(ns.db.emotes == "enUS" and p.current == "fire" and p.send.disabled, "Quick language switch")
Click(p.language)
check(ns.messageLocale == "skSK", "Quick language SK")
Click(p.language)
check(ns.messageLocale == "csCZ", "Quick language CZ")
Click(p.language)
check(ns.db.emotes == "auto" and ns.messageLocale == "skSK", "Quick language auto")

-- Sharing a profile is opt-in. The personal profile is isolated even after reloading.
s.command("settings")
local panel = s.panel
Click(panel.shared)
check(ns.IsShared() and ns.db ~= s.env.RaidSarcasmDB and ns.db == s.env.RaidSarcasmAccount.profile, "Profile selection")
check(ns.db.custom.fire ~= s.env.RaidSarcasmDB.custom.fire, "Profile custom data detached")
Click(panel.compact)
Click(panel.mini)
check(ns.db.compact and s.env.RaidSarcasmMinimapButton:IsVisible(), "Compact and minimap switches")
local mini = s.env.RaidSarcasmMinimapButton
mini.scripts.OnDragStart(mini)
mini.scripts.OnUpdate(mini)
mini.scripts.OnDragStop(mini)
check(not mini.scripts.OnUpdate and ns.db.angle < 0, "Minimap drag and idle")
Click(mini, "RightButton")
check(p.current == "favorites" and p:IsVisible(), "Minimap right click")
ns.ClosePicker()
Click(panel.emotes.csCZ)
Click(panel.tabs.categories)
local row = panel.rows[2]
local id = row.id
Click(row.pin)
check(ns.db.pinned[id], "Pin")
Click(panel.rows[2].up)
check(ns.OrderedCategories(true)[1].id == id, "Reorder pins")
Click(panel.rows[1].down)
check(ns.OrderedCategories(true)[1].id == "gear", "Move down")
Click(panel.tabs.general)
Click(panel.shared)
check(not ns.db.compact and not mini.shown and ns.db.emotes == "auto", "Personal settings restored")
local another = Boot({}, nil, nil, nil, s.env.RaidSarcasmAccount)
check(not another.ns.IsShared() and #another.ns.db.custom.fire == 0, "Another character starts personal")
another.command("settings")
Click(another.panel.shared)
check(another.ns.db.compact and another.ns.messageLocale == "csCZ" and #another.ns.db.custom.fire == 3, "Shared profile reused")
local reboot = Boot(another.env.RaidSarcasmDB,nil,nil,nil,another.env.RaidSarcasmAccount)
check(reboot.ns.IsShared() and reboot.ns.db.compact and reboot.ns.db.mini, "Profile survives reload")

-- Import never evaluates strings, never partially applies a bad record and preserves UTF-8.
local data = ns.ExportCustom()
local fresh = Boot()
local f = fresh.ns
local count, skipped = f.ImportCustom(data)
check(count == 3 and skipped == 0 and f.ExportCustom() == data, "Round trip")
count, skipped = f.ImportCustom(data)
check(count == 0 and skipped == 3, "Reimport idempotent")
for _, invalid in ipairs({ "", "RS1:1:", data .. "!", data:sub(1, -2), "RS1:1:fire:xx:2:%t",
    "RS1:1:fake:all:2:%t", "RS1:1:fire:all:3:|%t", "RS1:1:fire:all:3:abc", "RS1:101:", string.rep("a",32769) }) do
    check(not f.ImportCustom(invalid) and f.ExportCustom() == data, "Reject malformed import")
end
local blank = Boot()
blank.command("settings")
Click(blank.panel.tabs.transfer)
blank.panel.input:SetText(data)
Click(blank.panel.import)
Click(blank.panel.export)
check(blank.panel.output.text == data and blank.panel.output.highlighted, "Import and export UI")
check(#blank.sent == 0, "Import and export never send")
for i = 4,100 do assert(f.SaveCustom("gear", "sample %t " .. i, "enUS")) end
check(f.SaveCustom("fire","extra %t","all"), "Can add more than 100 lines")
local full = f.ExportCustom()
local dest = Boot()
check(dest.ns.ImportCustom(full) == 101 and dest.ns.ExportCustom() == full, "Full export")
check(f.ImportCustom("RS1:1:afk:all:4:hi%t") == 1 and #f.db.custom.afk == 1, "Import beyond 100")

-- Geometry in UIParent units with and without room for a second window.
local function Rect(f)
    local x, y = f.point[4] * f.scale, -f.point[5] * f.scale
    return x, y, x + f.width * f.scale, y + f.height * f.scale
end
s = Boot({expanded=true}, "working")
p, ns = s.picker, s.ns
local sizes = { {1920,1080}, {1366,768}, {1024,768}, {800,600}, {640,480} }
local parent = s.env.UIParent
for _,size in ipairs(sizes) do
    local w,h = size[1],size[2]
    parent:SetSize(w,h)
    for _,compact in ipairs({true,false}) do
        for _,scale in ipairs({0.75,1,1.25}) do
            for _,xy in ipairs({{0,0},{w,0},{0,h},{w,h},{w/2,h/2},{3,269}}) do
                ns.db.compact, ns.db.scale = compact, scale
                ns.db.position = {point="TOPLEFT",relativePoint="BOTTOMLEFT",x=xy[1],y=xy[2]}
                ns.Refresh()
                ns.OpenCategory("fire")
                local a,b,c,d = Rect(s.menu)
                local x,y,r,t = Rect(p)
                check(a>=-0.01 and b>=-0.01 and c<=w+0.01 and d<=h+0.01, "Menu clamped")
                check(x>=-0.01 and y>=-0.01 and r<=w+0.01 and t<=h+0.01, "Picker clamped")
                if c-a+r-x+8*scale <= w then
                    check(r<=a+0.01 or c<=x+0.01 or d<=y+0.01 or t<=b+0.01, "Keep windows separate")
                end
                check(ns.db.position.x == xy[1] and ns.db.position.y == xy[2], "Auto placement preserves saved anchor")
            end
        end
    end
end
parent:SetSize(1366,768)
s.command("reset")
Click(s.menu.header)
ns.OpenCategory("fire")
p.header.scripts.OnDragStart()
p.header.scripts.OnDragStop()
local moved = Boot(ns.db)
moved.ns.OpenCategory("fire")
local x,y = Rect(moved.picker)
check(x == 100 and moved.ns.db.pickerPosition.y == 200 and y >= 0, "Picker anchor persists")
moved.command("reset")
check(not moved.ns.db.pickerPosition and not moved.ns.db.position, "Reset clears both anchors")
local get, calls, frameCount = ns.GetLines, 0, #s.frames
ns.GetLines = function(...) calls = calls + 1 return get(...) end
for i=1,1000 do
    s.target = "Target" .. i
    p.scripts.OnEvent(p,"PLAYER_TARGET_CHANGED")
end
check(calls == 0 and frameCount == #s.frames and #s.sent == 0, "Target updates reuse library and frames")
check(not p.scripts.OnUpdate, "No idle timer after refresh")
local help = #s.logs
s.command("help")
check(#s.logs - help == 4, "Short help")
local long = string.rep("x",247) .. "%t"
s.target = "Lumi"
Click(p.add)
p.input:SetText(long)
check(not p.editor.save.disabled and p.editor.bytes.text:find("251"), "Live counter")
s.target = "LongerName"
p.scripts.OnEvent(p, "PLAYER_TARGET_CHANGED")
check(p.editor.save.disabled and p.editor.bytes.text:find("257"), "Dynamic counter")
s.target = "Lumi"
p.scripts.OnEvent(p, "PLAYER_TARGET_CHANGED")
Click(p.editor.save)
s.target = "LongerName"
p.scripts.OnEvent(p, "PLAYER_TARGET_CHANGED")
Click(Row(s,1))
check(p.send.disabled and p.sentence.text:find(ns.Text("tooLong"), 1, true), "Cannot send overlong line")
check(Row(s,1).height > 42 and p.edit:IsVisible(), "Rows grow to fit")
Click(p.edit)
p.input:SetText("looks at %t")
Click(p.editor.cancel)
Click(Row(s,1))
Click(p.edit)
check(p.input.text == long, "Cancel forgets draft")
p.input:SetText("short %t")
p.input.scripts.OnEnterPressed(p.input)
Click(Row(s,1))
Click(p.send)
s.command("recent")
check(#p.lines == 1 and p.lines[1].text == "short %t", "History custom")
Click(Row(s,1))
Click(p.remove)
Click(p.remove)
check(#p.lines == 0 and #ns.GetLines("top") == 0, "Delete clears history")

for _, lang in ipairs({"auto","skSK","csCZ","enUS","deDE","enGB","czCZ"}) do
    for _, msg in ipairs({"auto","skSK","csCZ","enUS","deDE","enGB","czCZ"}) do
        local k=Boot({language=lang,emotes=msg,cooldown=0},"working","csCZ")
        local expected={czCZ="csCZ",csCZ="csCZ",enGB="enUS",enUS="enUS",skSK="skSK"}
        local ui=expected[lang] or "csCZ"
        local tx=expected[msg] or ui
        check(k.ns.activeLocale == ui and k.ns.messageLocale == tx, "Language resolution")
        for _,e in ipairs(k.ns.categories) do
            k.ns.OpenCategory(e.id)
            Click(Row(k,1))
            Click(k.picker.send)
            local template = k.ns.locales[tx].categories[e.id].messages[e.order[1]]
            check(k.sent[#k.sent].text == template:gsub("%%t",k.target), "Mixed-language round trip")
        end
    end
end

s=Boot({expanded=true})
ns, p=s.ns, s.picker
ns.OpenCategory("fire")
Click(p.add)
p.input:SetText("checks %t again.")
Click(s.menu.body.tone)
check(ns.db.soft and not p.editing and not p.add:IsVisible(), "PUG closes active editor")
Click(p.tone)
Click(p.add)
check(p.input.text == "checks %t again.", "PUG retains draft")
Click(p.editor.scopeButton)
Click(p.editor.save)
check(ns.db.custom.fire[1].scope == "skSK" and #p.lines == 10, "Scope control")
s.command("emotes skSK")
check(#p.lines == 11, "Show saved SK custom")
for _, entry in ipairs(ns.categories) do
    for _,line in ipairs(entry.lines) do ns.ToggleFavorite(line) end
end
s.command("favorites")
for i=1,52 do
    check(p.page == i and p.counter.text == i .. " / 52", "All favorites pages")
    if i < 52 then p.scripts.OnMouseWheel(p,-1) end
end
p.scripts.OnMouseWheel(p,1)
check(p.page == 51 and p.send.disabled, "Wheel goes back")
s.command("categories")
check(#s.sent == 0, "Category help is local")
-- Legacy profiles can exceed both the old item limit and one edit box.
local function LargeProfiles()
    local lines, records = {}, {}
    for i = 1, 360 do
        local text = "číslo " .. i .. ": %t " .. string.rep("ž", 108)
        lines[i] = text
        records[i] = "gear:all:" .. #text .. ":" .. text
    end
    local source = Boot({custom={gear=lines}, favorites={["gear/" .. lines[360]]=true}})
    local lib = source.ns
    check(#lib.db.custom.gear == 360 and lib.GetLines("favorites")[1].text == lines[360], "Large migration")
    local full = lib.ExportCustom()
    local parts = lib.ExportParts()
    check(#full > 65536 and #parts == 3, "Large exports split by byte length")
    local dest = Boot()
    check(dest.ns.ImportCustom(full) == 360 and dest.ns.ExportCustom() == full, "Unsplit API round trip")
    local old = Boot()
    check(old.ns.ImportCustom("RS1:360:" .. table.concat(records)) == 360, "Large legacy import")
    check(old.ns.ExportCustom() == full, "RS1 conversion preserves all lines")
    local fresh = Boot()
    source.command("settings")
    fresh.command("settings")
    local a, b = source.panel, fresh.panel
    Click(a.tabs.transfer)
    Click(b.tabs.transfer)
    local total = 0
    for i, part in ipairs(parts) do
        check(#part <= a.output.maxBytes and #part <= lib.transferBytes, "UI export byte budget")
        check(a.part == i and a.output.text == part, "Part contents")
        local before = fresh.ns.ExportCustom()
        b.input:SetText(part:sub(1, -2))
        Click(b.import)
        check(fresh.ns.ExportCustom() == before and b.input.text ~= "", "Incomplete part is atomic")
        Click(a.export)
        check(a.output.highlighted and a.output.focus, "Select exported part")
        b.input:SetText(part)
        Click(b.import)
        total = total + tonumber(part:match("^RS2:(%d+):"))
        check(#fresh.ns.db.custom.gear == total and b.input.text == "", "Part imported")
        check(fresh.ns.ImportCustom(part) == 0, "Part can be imported twice")
        if i < #parts then Click(a.partNext) end
    end
    check(a.partNext.disabled and fresh.ns.ExportCustom() == full, "No truncation in transfer page")
    Click(a.partPrev)
    check(a.output.text == parts[2], "Previous part")
    Click(a.transferNext)
    check(a.part == 1 and a.transferIndex == 1, "Selection resets part")
    Click(a.transferPrev)
    check(a.output.text == parts[1] and a.partPrev.disabled, "Return to full custom selection")
    local restored = Boot(fresh.ns.db)
    check(#restored.ns.db.custom.gear == 360 and restored.ns.ExportCustom() == full, "Large profile reload")
    local spaced = Boot({custom={gear={"  praje %t šťastie. "}},favorites={["gear/  praje %t šťastie. "]=true}})
    check(#spaced.ns.GetLines("favorites") == 1 and fresh.ns.ImportCustom(spaced.ns.ExportCustom()) == 1,
        "Whitespace in older lines cannot break export")
    check(#source.sent + #dest.sent + #fresh.sent == 0, "Transfers stay local")
end
LargeProfiles()

-- The same text can be a custom line in English and match a built-in translation in Slovak.
local function Aliases()
    local sk = Boot().ns.locales.skSK.categories.fire.messages.chair
    local a = Boot({language="skSK", custom={fire={sk}}, favorites={["fire/" .. sk]=true},
        history={"fire:chair","custom:1"}, uses={["fire:chair"]=2,["custom:1"]=3}})
    local n = a.ns
    local row = n.GetLines("fire")[1]
    check(#n.GetLines("fire") == 10 and row.key == "custom:1" and row.custom == "fire", "Merge translations")
    check(n.IsFavorite(row) and n.GetLines("favorites")[1] == row, "Favorite resolves by alias")
    check(n.Uses(row) == 5 and #n.GetLines("recent") == 1 and #n.GetLines("top") == 1, "Merged history and uses")
    a.command("emotes enUS")
    check(#n.GetLines("fire") == 11 and n.GetLines("favorites")[1].text == sk, "Favorite follows original text")
    check(#n.GetLines("recent") == 2 and n.Uses(n.GetLines("top")[1]) == 3, "Counts split correctly")
    n.ToggleFavorite(n.GetLines("fire")[1])
    n.ToggleFavorite(n.GetLines("fire")[2])
    a.command("emotes skSK")
    check(#n.GetLines("favorites") == 2, "Two stars resolving to one displayed row")
    a.command("favorites")
    Click(Row(a,1))
    Click(a.picker.down)
    check(Row(a,2).item.text == sk and n.IsFavorite(Row(a,2).item), "Move aliased favorite")
    local again = Boot(n.db)
    again.command("favorites")
    check(#again.picker.lines == 2 and Row(again,2).item.text == sk, "Alias order survives reload")
    Click(Row(again,2).star)
    again.command("emotes enUS")
    check(#again.picker.lines == 1 and not again.ns.db.favorites["custom:1"]
        and not again.ns.db.favorites["fire:chair"], "Unstar visible alias once")
    local imported = Boot()
    check(imported.ns.ImportCustom(n.ExportCustom("fire")) == 1, "Keep all-language copy matching one translation")
    check(#imported.ns.GetLines("fire") == 11, "Translation match preserved in English")
    imported.command("lang skSK")
    check(#imported.ns.GetLines("fire") == 10, "No duplicate after import")
    check(imported.ns.ImportCustom(n.ExportCustom()) == 0, "Repeated legacy alias import")
end
Aliases()

local function SelectionActions()
    local a = Boot({expanded=true})
    local n, pick = a.ns, a.picker
    n.OpenCategory("fire")
    check(pick.test.disabled and not pick.hideLine:IsVisible(), "No test or hide without selection")
    Click(Row(a,1))
    local preview, logs = pick.preview.text, #a.logs
    Click(pick.test)
    check(#a.logs == logs+1 and a.logs[#a.logs]:find("Mira " .. preview,1,true)
        and a.logs[#a.logs]:find(n.Text("onlyMe"),1,true), "Preview printed to self")
    check(#a.sent == 0 and n.Remaining() == 0 and #n.db.history == 0 and not next(n.db.uses)
        and pick.preview and not pick.send.disabled, "Test preserves state")
    a.guid = "new target"
    Click(pick.test)
    check(#a.logs == logs+1 and not pick.preview and pick.test.disabled, "Reject test on stale GUID")
    Click(Row(a,1))
    Click(pick.send)
    n.OpenCategory("fire")
    Click(Row(a,2))
    check(not pick.test.disabled and pick.send.disabled, "Test available in cooldown")
    Click(pick.test)
    check(#a.sent == 1 and #n.db.history == 1 and n.Remaining() == 3 and n.Uses(pick.chosen) == 0, "Test is local even during cooldown")
    a.target = nil
    pick.scripts.OnEvent(pick, "PLAYER_TARGET_CHANGED")
    Click(Row(a,1))
    check(pick.test.disabled and not pick.hideLine.disabled, "No target needed to manage lines")
    Click(Row(a,1).star)
    Click(pick.hideLine)
    check(#pick.lines == 9 and #n.GetLines("hidden") == 1 and #n.GetLines("favorites") == 0, "Hide in all lists")
    check(#n.GetLines("top") == 0 and #n.GetLines("recent") == 0 and #n.GetLines("search") == 259, "Hidden filters")
    local b = Boot(n.db)
    b.command("lang csCZ")
    Click(b.menu.body.hidden)
    local p, db = b.picker, b.ns.db
    Click(Row(b,1))
    check(p.chosen.key == "fire:chair" and not p.send:IsVisible() and p.send.disabled, "Hidden follows built-in translation")
    p.send.scripts.OnClick()
    Click(p.test)
    check(#b.sent == 0 and #db.history == 1, "Hidden cannot send")
    Click(p.hideLine)
    check(#p.lines == 0 and not b.menu.body.hidden:IsVisible() and #b.ns.GetLines("favorites") == 1, "Restore hidden")
    check(#b.ns.GetLines("top") == 1 and #b.ns.GetLines("recent") == 1, "Restore keeps usage")
    b.command("hidden")
    check(p.current == "hidden" and not p.hideLine:IsVisible(), "Hidden command on empty list")
    local key = assert(b.ns.SaveCustom("gear","waves at %t.","csCZ"))
    b.command("search waves at")
    Click(Row(b,1))
    Click(p.hideLine)
    check(db.hiddenLines[key] and not p.chosen, "Hide custom line")
    b.command("emotes enUS")
    check(#b.ns.GetLines("hidden") == 0, "Hidden respects language")
    b.command("emotes auto")
    b.command("hidden")
    Click(Row(b,1))
    check(not p.remove:IsVisible() and not p.edit:IsVisible(), "Hidden lines are read-only")
    Click(p.hideLine)
    check(#b.ns.GetLines("gear") == 11 and not db.hiddenLines[key], "Custom line restored")
end
SelectionActions()

local function FavoriteOrder()
    local a = Boot()
    local lib, pick = a.ns, a.picker
    lib.OpenCategory("fire")
    for i=1,5 do Click(Row(a,i).star) end
    Click(pick.next)
    Click(Row(a,1).star)
    a.command("favorites")
    Click(Row(a,5))
    local key = pick.chosen.key
    Click(pick.down)
    check(pick.page == 2 and Row(a,1).item.key == key and pick.down.disabled, "Favorite crosses page boundary")
    check(pick.preview.key == key and pick.chosen == Row(a,1).item, "Selection follows reordered item")
    Click(pick.up)
    Click(pick.up)
    check(pick.page == 1 and Row(a,4).item.key == key, "Favorite moves up")
    Click(pick.hideLine)
    Click(Row(a,5))
    Click(pick.up)
    check(lib.db.favoriteOrder[4] == key and lib.db.favoriteOrder[5] == "fire:stack", "Reorder around hidden item")
    local b = Boot(lib.db)
    b.command("favorites")
    check(#b.picker.lines == 5 and Row(b,4).item.key == "fire:stack", "Manual order persists")
    b.command("hidden")
    Click(Row(b,1))
    Click(b.picker.hideLine)
    b.command("favorites")
    check(Row(b,4).item.key == key and Row(b,5).item.key == "fire:stack", "Restored slot")
    Click(b.picker.tone)
    check(#b.picker.lines == 4, "PUG filters manual order")
    Click(Row(b,1))
    check(b.picker.up.disabled, "Cannot move beyond first slot")
    Click(b.picker.down)
    Click(b.picker.tone)
    check(Row(b,1).item.key == "fire:loyalty" and Row(b,4).item.key == key, "Filtered reorder preserves other slots")
    check(#a.sent == 0 and #b.sent == 0, "Reordering never sends")
end
FavoriteOrder()

local function AppearanceAndPacks()
    local a = Boot({expanded=true,theme="unknown",opacity=3,packs={soo=1,tot="yes"}})
    local n, opt, pick = a.ns, a.panel, a.picker
    local frames = #a.frames
    check(n.db.theme == "midnight" and a.menu.alpha == 1 and pick.alpha == 1, "Default appearance")
    check(#n.catalog == 28 and #n.OrderedCategories() == 26 and #n.GetLines("search") == 260, "Packs opt in")
    a.env.SlashCmdList.RAIDSARCASM_SOO()
    check(not pick.shown and a.logs[#a.logs]:find(n.Text("packOff"),1,true), "Disabled pack hint")
    a.command("settings")
    Click(opt.tabs.appearance)
    for _, theme in ipairs({"ember","midnight","forest"}) do
        Click(opt.themes[theme])
        check(n.theme == n.themes[theme] and n.db.theme == theme, "Apply theme")
        check(a.menu.color[1] == n.theme.pane[1] and pick.color[3] == n.theme.pane[3], "Repaint existing frames")
    end
    opt.opacity:SetValue(65)
    check(a.menu.alpha == 0.65 and pick.alpha == 0.65 and not opt.alpha, "Opacity scoped to addon windows")
    Click(opt.packButtons.soo)
    check(#n.GetLines("search") == 274 and #n.GetLines("tot") == 0, "SoO alone")
    Click(opt.packButtons.tot)
    check(#n.GetLines("search") == 287 and #n.OrderedCategories() == 28, "All pack lines")
    opt:Hide()
    a.command("cooldown 0")
    for _, code in ipairs({"enUS","csCZ","skSK"}) do
        a.command("lang " .. code)
        local found = {}
        for _, line in ipairs(n.GetLines("search")) do
            check(not found[line.text], "Distinct lines in " .. code)
            found[line.text] = true
        end
        for _, entry in ipairs(n.packs) do
            local slash = "RAIDSARCASM_" .. entry.id:upper()
            check(a.env["SLASH_" .. slash .. "1"] == entry.command, "Raid command")
            local data = n.locales[code].categories[entry.id]
            check(data.label and #entry.lines == #entry.order, "Complete raid translation")
            Click(a.menu.categories[entry.id])
            for i, id in ipairs(entry.order) do
                local text = assert(data.messages[id])
                check(n.ValidMessage(text) and #text + 34 <= 255, "Valid raid line")
                a.env.SlashCmdList[slash]()
                for j=1, math.floor((i-1)/5) do Click(pick.next) end
                local row = Row(a, (i-1)%5+1)
                Click(row)
                local expected, before = text:gsub("%%t", a.target), #a.sent
                check(row.item.key == entry.id .. ":" .. id and pick.preview.text == expected, "Exact pack preview")
                Click(pick.test)
                check(#a.sent == before and not pick.send.disabled, "Pack local test")
                Click(pick.send)
                check(#a.sent == before+1 and a.sent[#a.sent].text == expected
                    and a.sent[#a.sent].channel == "EMOTE", "Pack send")
            end
        end
        n.ToggleTone()
        check(#n.GetLines("search") == 124, "Gentle set with both packs")
        n.ToggleTone()
    end
    n.OpenCategory("tot")
    Click(Row(a,1).star)
    n.SetPack("tot",false)
    check(not pick.shown and not a.menu.categories.tot and #n.GetLines("favorites") == 0, "Disable active pack")
    check(n.db.favorites["tot:water"] and n.db.uses["tot:water"] == 3, "Disabled data preserved")
    local b = Boot(n.db)
    check(b.ns.db.theme == "forest" and b.menu.alpha == 0.65 and b.picker.alpha == 0.65, "Theme and opacity persist")
    check(b.ns.db.packs.soo and not b.ns.db.packs.tot, "Pack choice persists")
    b.ns.SetPack("tot",true)
    check(b.ns.GetLines("favorites")[1].key == "tot:water" and #b.ns.GetLines("recent") == 10, "Reenable pack")
    check(#a.frames == frames and not n.optionsError and #a.sent == 81, "No new frames during raid tests")
end
AppearanceAndPacks()

local function ManageCategories()
    local a = Boot({expanded=true, packs={soo=true,tot=true}})
    local n, opt, pick = a.ns, a.panel, a.picker
    local frames = #a.frames
    a.command("settings")
    Click(opt.tabs.manage)
    local function add(name)
        opt.nameInput:SetText(name)
        Click(opt.saveName)
    end
    for _, name in ipairs({"", "  ", "a|b", "a\nb", string.rep("a",23), "Lost Tank", n.locales.csCZ.categories.fire.label}) do
        add(name)
        check(#n.db.userCategories == 0, "Invalid or reserved category name")
    end
    add("   Čaj o piatej  ")
    local id = n.UserCategory("caj o piatej")
    check(id == "user1" and n.GetCategoryLabel(id) == "Čaj o piatej", "User category name")
    add("Caj o piatej")
    check(#n.db.userCategories == 1, "Duplicate category name")
    Click(opt.cancelName)
    opt:Hide()
    check(a.menu.body.forward:IsVisible(), "Menu pagination")
    Click(a.menu.body.forward)
    check(a.menu.page == 2 and a.menu.categories[id] and not a.menu.categories.fire, "Second menu page")
    Click(a.menu.categories[id])
    check(#pick.lines == 0 and pick.sentence.text == n.Text("emptyCustom"), "Guide for an empty user category")
    Click(pick.add)
    pick.input:SetText("dáva %t čaj.")
    Click(pick.editor.save)
    Click(Row(a,1).star)
    local key = Row(a,1).item.key
    Click(Row(a,1))
    Click(pick.send)
    check(n.db.uses[key] == 1 and n.db.history[1] == key, "User category usage")
    a.command("settings")
    Click(opt.userRows[1].delete)
    check(opt.categoryInfo.text == n.Text("categoryNotEmpty") and n.byID[id], "Protect nonempty category")
    Click(opt.userRows[1].rename)
    check(opt.nameInput.highlighted and opt.nameInput.focus, "Rename from row")
    opt.nameInput:SetText("Čaj: guild")
    opt.nameInput.scripts.OnEnterPressed()
    check(n.UserCategory("caj: guild") == id and n.db.favorites[key] and n.db.uses[key] == 1, "Rename preserves keys")
    check(#n.GetLines("search","caj: guild") == 1, "Search after rename")
    for i=2,6 do add("Extra " .. i) end
    check(opt.userPage == 2 and opt.userRows[1].id == "user6", "Paginated category manager")
    Click(opt.userRows[1].delete)
    a.now = 4
    opt.pages.manage.scripts.OnUpdate(opt.pages.manage, 4)
    check(not opt.confirmID and not opt.pages.manage.scripts.OnUpdate
        and opt.userRows[1].delete.text == n.Text("remove"), "Delete prompt expires and timer stops")
    Click(opt.userRows[1].delete)
    check(n.byID.user6, "Expired confirmation requires a fresh click")
    Click(opt.userRows[1].delete)
    check(not n.byID.user6 and opt.userPage == 1 and #n.db.userCategories == 5, "Delete empty and return to page")
    Click(opt.tabs.categories)
    while not opt.next.disabled do Click(opt.next) end
    check(opt.rows[1].id == "user5", "Options show new categories")
    Click(opt.prev)
    Click(opt.rows[5].down)
    check(opt.rows[6].id == "user1", "Move within own categories")
    Click(opt.rows[6].pin)
    check(n.OrderedCategories()[1].id == id, "Pin personal category")
    Click(opt.tabs.appearance)
    Click(opt.themes.ember)
    opt.opacity:SetValue(55)
    Click(opt.tabs.general)
    Click(opt.shared)
    check(n.db.custom[id][1].key == key and n.db.theme == "ember", "Copy user category to shared profile")
    Click(opt.tabs.manage)
    Click(opt.userRows[1].rename)
    add("Shared one")
    Click(opt.tabs.appearance)
    Click(opt.themes.midnight)
    opt.opacity:SetValue(95)
    Click(opt.packButtons.soo)
    Click(opt.tabs.transfer)
    opt.input:SetText("private data")
    Click(opt.tabs.general)
    Click(opt.shared)
    check(opt.input.text == "" and n.GetCategoryLabel(id) == "Čaj: guild", "Personal category isolated")
    check(n.db.packs.soo and n.db.theme == "ember" and pick.alpha == 0.55 and n.db.pinned[id], "Personal settings isolated")
    opt:Hide()
    Click(a.menu.categories[id])
    Click(pick.tone)
    check(pick.current == "fire" and not a.menu.categories[id] and #n.GetLines("favorites") == 0, "PUG handles personal picker")
    Click(pick.tone)
    check(a.menu.categories[id] and #n.GetLines("favorites") == 1, "Return to personal list")
    local b = Boot(a.env.RaidSarcasmDB,nil,nil,nil,a.env.RaidSarcasmAccount)
    check(b.ns.GetCategoryLabel(id) == "Čaj: guild" and b.ns.GetLines("recent")[1].key == key, "Reload personal category")
    b.ns.ToggleProfile()
    check(b.ns.GetCategoryLabel(id) == "Shared one" and b.picker.alpha == 0.95 and not b.ns.db.packs.soo, "Reload shared category")
    check(#a.frames == frames and not n.optionsError and #a.sent == 1, "Category changes reuse frames")
end
ManageCategories()

local function CategoryTransfer()
    local a, b = Boot(), Boot()
    local lib, other = a.ns, b.ns
    local name = "Čaj: 50% @7"
    local id = assert(lib.SaveCategory(name))
    local id2 = assert(lib.SaveCategory("Prázdna"))
    assert(lib.SaveCustom(id,"dáva %t kávu.","skSK"))
    assert(lib.SaveCustom(id,"dává %t kávu.","csCZ"))
    assert(lib.SaveCustom(id,"gives %t a coffee.","enUS"))
    assert(lib.SaveCustom(id,"50% %t : @","all"))
    assert(lib.SaveCustom("losttank","asks %t for a map.","all"))
    assert(other.SaveCategory("My other category"))
    local single, empty = lib.ExportCustom(id), lib.ExportCustom(id2)
    check(single:match("^RS2:4:") and empty:match("^RS2:1:"), "Export one named or empty category")
    local count, skipped, created = other.ImportCustom(single)
    local dest = other.UserCategory(name)
    check(count == 4 and skipped == 0 and created == 1 and dest ~= id, "Map portable names to receiving IDs")
    check(other.ExportCustom(dest) == single and #other.db.custom.losttank == 0, "Only requested category transferred")
    check(other.ImportCustom(single) == 0 and #other.db.userCategories == 2, "Merge by name")
    count, skipped, created = other.ImportCustom(empty)
    check(count == 0 and skipped == 0 and created == 1 and other.UserCategory("Prazdna"), "Preserve empty categories")
    for _, locale in ipairs({"enUS","csCZ","skSK"}) do
        b.command("lang " .. locale)
        check(#other.GetLines(dest) == 2 and other.GetLines(dest)[1].scope == locale, "Scope survives transfer")
    end
    a.command("settings")
    local opt = a.panel
    Click(opt.tabs.categories)
    Click(opt.rows[1].nameLabel)
    check(opt.section == "transfer" and opt.source.text == lib.GetCategoryLabel("losttank"), "Category export shortcut")
    local builtin = opt.output.text
    check(builtin == lib.ExportCustom("losttank") and builtin:match("^RS2:31:"), "All translations and custom additions")
    count, skipped, created = other.ImportCustom(builtin)
    check(count == 1 and skipped == 30 and created == 0, "Skip shipped translations on import")
    check(other.ImportCustom(lib.ExportCustom()) == 0, "No duplicates after full export")
    Click(opt.source)
    check(opt.transferIndex == 2 and opt.output.text == lib.ExportCustom("lowdps"), "Cycle transfer source")
    local before = lib.ExportCustom()
    for _, bad in ipairs({"RS2:2:@4:Testall:2:%t", "RS2:1:@9:Lost Tankempty:0:", "RS2:1:@2:|aempty:0:",
        "RS2:1:@2:a\195empty:0:", "RS2:1:fire:all:3:%t\195", "RS2:1:gear:empty:0:",
        "RS2:1:user1:all:2:%t","RS1:1:@1:aall:2:%t","RS2:1:@1:aempty:1:x", empty .. "!",
        "RS2:1:@1:aauto:2:%t","RS2:1:fire:all:5:%t\237\160\128"}) do
        check(not lib.ImportCustom(bad) and lib.ExportCustom() == before and not lib.UserCategory("Test"), "Atomic validation")
    end
    local c = Boot()
    count, skipped, created = c.ns.ImportCustom(before)
    check(count == 5 and created == 2 and skipped == 0 and c.ns.ExportCustom() == before, "Round trip user categories")
    local extra = assert(lib.SaveCategory("Spare"))
    lib.ExportCategory(opt, extra)
    check(opt.transferID == extra and opt.transferIndex == 31, "Remember exported category by ID")
    Click(opt.tabs.manage)
    assert(lib.DeleteCategory(id2))
    Click(opt.tabs.transfer)
    check(opt.transferIndex == 30 and opt.output.text == lib.ExportCustom(extra), "Deleting a preceding category keeps export selection")
    Click(opt.tabs.manage)
    assert(lib.DeleteCategory(extra))
    Click(opt.tabs.transfer)
    check(not opt.transferID and opt.output.text == lib.ExportCustom(), "Deleted export source resets cleanly")
    check(#a.sent + #b.sent + #c.sent == 0, "Transfer actions never send")
end
CategoryTransfer()

print("PASS: " .. checks .. " checks (simulated WoW API)")
