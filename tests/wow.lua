-- A small simulated WoW client: enough of the API to load the addon and click around.
-- Anchors are kept, so that a test can work out where everything is.
objects, timers, popups = {}, {}, {}
local methods = {}
local function newObject(kind, parent, name)
    local o = { kind = kind, parent = parent, shown = true, scripts = {}, points = {}, enabled = true, alpha = 1, scale = 1, level = (parent and parent.level or 0) + (kind == "Texture" and 0 or 1) }
    objects[#objects + 1] = o
    o.id = #objects
    return setmetatable(o, { __index = function(_, k)
        if methods[k] then return methods[k] end
        -- Unknown methods do nothing, but a misspelt field is still nil.
        if type(k) == "string" and (k:match("^Set%u") or k:match("^Register%u") or k:match("^Unregister%u") or k:match("^Enable%u")) then
            return function() end
        end
    end })
end
function methods:SetScript(n, f) self.scripts[n] = f end
function methods:GetScript(n) return self.scripts[n] end
function methods:HookScript(n, f)
    local old = self.scripts[n]
    self.scripts[n] = function(...) if old then old(...) end f(...) end
end
function methods:Fire(n, ...) if self.scripts[n] then return self.scripts[n](self, ...) end end
function methods:Click(b) if self.enabled then self:Fire("OnClick", b or "LeftButton") end end
-- The "What's new" window keeps a list in its own field "shown", so for it the
-- visibility is under another name.
local function key(o) return rawget(o, "visKey") or "shown" end
function methods:IsVisible() local f = self; while f do if not f[key(f)] then return false end f = f.parent end return true end
function methods:Show() local k = key(self); local was = self[k]; self[k] = true; if not was and self:IsVisible() then self:Fire("OnShow") end end
function methods:Hide() local k = key(self); local was = self[k]; self[k] = false; if was then self:Fire("OnHide") end end
function methods:SetShown(s) assert(type(s) == "boolean", "SetShown needs true or false"); if s then self:Show() else self:Hide() end end
function methods:IsShown() return self[key(self)] end
function methods:IsMouseOver() return self.mouse or false end
function methods:Raise() end
function methods:StartMoving() end
function methods:StopMovingOrSizing() end
function methods:LockHighlight() self.locked = true end
function methods:UnlockHighlight() self.locked = false end
function methods:SetNormalFontObject(f) self.normalFont = f end
function methods:SetText(t) self.text = t; if self.fontString then self.fontString.text = t end end
function methods:GetText() return self.text end
function methods:SetTextScale(s) self.scale = s end
function methods:SetTextColor(r, g, b) assert(r and g and b); self.color = { r, g, b } end
function methods:SetVertexColor(r, g, b, a) self.tint = { r, g, b, a or 1 } end
function methods:SetColorTexture(r, g, b, a) self.fill = { r, g, b, a or 1 }; self.texture = nil end
function methods:SetTexture(t) self.texture = t end
function methods:SetAlpha(a) self.alpha = a end
function methods:SetJustifyH(j) self.justify = j end
function methods:SetWordWrap(w) self.wrap = w end
function methods:SetGradient(_, from, to) self.gradient = { from, to } end
function methods:SetSize(w, h) self.w, self.h = w, h end
function methods:SetWidth(w) self.w = w end
function methods:SetHeight(h) self.h = h end
function methods:GetWidth() return assert(self.w, "width is only known from anchors") end
function methods:GetHeight() return assert(self.h, "height is only known from anchors") end
function methods:GetUnboundedStringWidth()
    local plain = (self.text or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("[\128-\191]", "")
    return #plain * (self.font == "GameFontHighlight" and 6.7 or 5.6)
end
function methods:GetFontString() return self.fontString end
function methods:SetPoint(point, relative, relativePoint, x, y)
    if type(relative) == "number" then x, y, relative, relativePoint = relative, relativePoint, nil, nil end
    self.points[point] = { relative = relative or self.parent, relativePoint = relativePoint or point, x = x or 0, y = y or 0 }
end
function methods:SetAllPoints(other)
    self.points = {}
    self:SetPoint("TOPLEFT", other or self.parent, "TOPLEFT", 0, 0)
    self:SetPoint("BOTTOMRIGHT", other or self.parent, "BOTTOMRIGHT", 0, 0)
end
function methods:ClearAllPoints() self.points = {} end
function methods:GetFrameLevel() return self.level end
function methods:SetFrameLevel(l) self.level = l end
function methods:GetParent() return self.parent end
function methods:GetCenter() return 0, 0 end
function methods:GetEffectiveScale() return 1 end
function methods:SetEnabled(v) assert(type(v) == "boolean", "SetEnabled needs true or false"); self.enabled = v end
function methods:SetScrollChild(c) c.points = {}; c:SetPoint("TOPLEFT", self, "TOPLEFT", 0, 0) end
function methods:CreateTexture(_, layer, _, sub)
    local t = newObject("Texture", self); t.layer, t.sub = layer or "ARTWORK", sub or 0; return t
end
function methods:CreateFontString(_, _, font) local t = newObject("FontString", self); t.font = font; return t end
function methods:RegisterEvent(e) self.events = self.events or {}; self.events[e] = true end
function methods:UnregisterEvent(e) if self.events then self.events[e] = nil end end
function methods:SetTitle(t) self.TitleContainer.TitleText.text = t end
function methods:AddLine(t) assert(t); self.lines[#self.lines + 1] = t end
function methods:SetOwner(o) self.lines = {}; self.owner = o end
function methods:GetStringHeight() return 14 end
function Mixin(o, m) for k, v in pairs(m) do rawset(o, k, v) end return o end
NineSliceUtil = { ApplyLayoutByName = function() end }
PixelUtil = { SetWidth = function(o, w) o.w = w end, SetHeight = function(o, h) o.h = h end }
HIGHLIGHT_FONT_COLOR = { GetRGB = function() return 1, 1, 1 end }
function CreateFrame(kind, name, parent, template)
    local f = newObject(kind, parent)
    f.template = template
    if name then _G[name] = f end
    if template == "UIPanelButtonTemplate" then
        f.fontString = newObject("FontString", f); f.fontString.font = "GameFontNormal"
        f.fontString.justify = "CENTER"; f.fontString:SetPoint("CENTER")
    elseif template == "ButtonFrameTemplate" then
        f.Inset = newObject("Frame", f)
        f.CloseButton = newObject("Button", f)
        f.TitleContainer = newObject("Frame", f); f.TitleContainer:SetPoint("TOPLEFT"); f.TitleContainer:SetPoint("TOPRIGHT"); f.TitleContainer:SetHeight(25)
        f.TitleContainer.TitleText = newObject("FontString", f.TitleContainer); f.TitleContainer.TitleText:SetPoint("CENTER")
    elseif template == "DefaultPanelFlatTemplate" then
        f.visKey, f.visible = "visible", true
        f.TitleContainer = newObject("Frame", f)
        f.TitleContainer.TitleText = newObject("FontString", f.TitleContainer)
        f.NineSlice, f.Bg = newObject("Frame", f), newObject("Texture", f)
    elseif template == "ScrollFrameTemplate" then
        f.ScrollBar = newObject("EventFrame", f)
    end
    return f
end
function ButtonFrameTemplate_HidePortrait() end
function ButtonFrameTemplate_HideButtonBar() end
UIParent = newObject("Frame"); UIParent.w, UIParent.h = 1365, 768
Minimap = newObject("Frame"); Minimap.w, Minimap.h = 200, 200
GameTooltip = newObject("GameTooltip"); GameTooltip.lines = {}
function GameTooltip:SetText(t) self.lines = { t } end
GameTooltip_Hide = function() end
UISpecialFrames, SlashCmdList, StaticPopupDialogs = {}, {}, {}
function StaticPopup_Show(n) popups[n] = true end
function StaticPopup_Hide(n) popups[n] = nil end
function PlaySound() end
SOUNDKIT = {}
function CreateColor(r, g, b, a) return { r, g, b, a } end
C_Timer = { After = function(_, f) timers[#timers + 1] = f end }
function runTimers() local t = timers; timers = {}; for _, f in ipairs(t) do f() end end
function fire(event, ...)
    for i = 1, #objects do local f = objects[i]; if f.events and f.events[event] then f:Fire("OnEvent", event, ...) end end
end
combat = false
function InCombatLockdown() return combat end
date = os.date
strmatch = string.match
function securecallfunction(f, ...) return f(...) end
local CLASS = {
    MONK = { 0, 1, 0.6 }, PALADIN = { 0.96, 0.55, 0.73 }, MAGE = { 0.25, 0.78, 0.92 }, ROGUE = { 1, 0.96, 0.41 }, SHAMAN = { 0, 0.44, 0.87 },
    DRUID = { 1, 0.49, 0.04 },
}
-- As in the game, this fails when it gets more than the class name
C_ClassColor = { GetClassColor = function(...)
    assert(select("#", ...) == 1, "GetClassColor takes only the class name")
    local color = CLASS[...]
    return color and { GetRGB = function() return unpack(color) end }
end }

-- One character that is logged in, and its bars
ME = "Player-Test"
function UnitGUID() return ME end
function UnitName() return "Tester" end
function GetRealmName() return "Silvermoon" end
function UnitClass() return "Monk", "MONK", 10 end
function IsInInstance() return false end
function IsResting() return true end
function GetActionBarPage() return 1 end
function GetBindingText(c) return c end
function GetNumBindings() return #BINDINGS end
function GetBinding(i) return unpack(BINDINGS[i], 1, 4) end
Constants = { MacroConsts = { MAX_ACCOUNT_MACROS = 120 } }
MACROS = { [1] = { "Acc", 1, "/acc" }, [121] = { "Kick", 777, "#showtooltip\n/cast Kick" } }
function GetNumMacros() return 1, 1 + (MACROS[122] and 1 or 0) end
function GetMacroInfo(i) if MACROS[i] then return unpack(MACROS[i]) end end
created = 0
function CreateMacro(n, i, b) created = created + 1; MACROS[122] = { n, i, b }; return 122 end
SLOTS, cursor = {}, nil
KNOWN = { [10] = true, [11] = true, [12] = true, [900] = true }
function GetActionInfo(s)
    local a = SLOTS[s]
    if a and a.type == "macro" then return "macro", 116705, "spell" end -- The spell, as the real client does
    if a then return a.type, a.id end
end
function GetActionText(s) local a = SLOTS[s]; return a and a.type == "macro" and MACROS[a.id][1] or nil end
function GetActionTexture(s) return SLOTS[s] and not SLOTS[s].notLoaded and 777 or nil end
function GetCursorInfo() return cursor and cursor.type end
function ClearCursor() cursor = nil end
function PickupAction(s) cursor, SLOTS[s] = SLOTS[s], nil end
function PlaceAction(s) cursor, SLOTS[s] = SLOTS[s], cursor end
function PickupMacro(i) cursor = { type = "macro", id = i } end
C_Spell = {
    GetSpellName = function(id) return "Spell" .. id end,
    GetSpellTexture = function() return 555 end,
    PickupSpell = function(id) if KNOWN[id] then cursor = { type = "spell", id = id } end end,
}
C_Item = {
    GetItemNameByID = function(id) return "Item" .. id end,
    GetItemIconByID = function() return 556 end,
    PickupItem = function(id) cursor = { type = "item", id = id } end,
}
Enum = { SpellBookSpellBank = { Player = 0 }, SpellBookItemType = { Flyout = 4 } }
C_SpellBook = {
    GetNumSpellBookSkillLines = function() return 1 end,
    GetSpellBookSkillLineInfo = function() return { itemIndexOffset = 0, numSpellBookItems = 3 } end,
    GetSpellBookItemType = function(i) if i == 2 then return 4, 5 end return 1, i end,
    PickupSpellBookItem = function() cursor = { type = "flyout", id = 5 } end,
}
