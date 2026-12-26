local frame
local selectedLayer = ""
local selectedKeyToken = "Q"
local keyboardLayout = "QWERTZ"
local keyButtons = {}
local mouseButtons = {}
local keyboardSlots = {}
local characterRows = {}
local actionBarCharacterRows = {}
local actionBarSlotButtons = {}
local selectedActionBarCharacter
local selectedActionBarSlot
local actionBarHeadings = {}
local actionBarCopyButtons = {}
local actionBarPasteButtons = {}
local actionBarPasteModeButtons = {}
local actionBarCategoryButtons = {}
local actionBarMessage
local copiedActionBar
local lastActionBarPaste
local characterPendingRemoval
local actionBarPasteMode = "replace"
local selectedActionBarCategory = "multibars"
local activeView = "keybinds"
local getBindingDetails
local captureActionBar
local render

local NOT_ASSIGNED_ICON = "Interface/Icons/INV_Misc_QuestionMark"
local TOOLTIP_MIN_WIDTH = 180
local TOOLTIP_HORIZONTAL_PADDING = 32
local KEY_UNIT = 38

local MOUSE_BUTTONS = {
    { token = "BUTTON1", label = "LMB", name = "Left Mouse" },
    { token = "BUTTON2", label = "RMB", name = "Right Mouse" },
    { token = "BUTTON3", label = "MMB", name = "Middle Mouse" },
    { token = "BUTTON4", label = "M4", name = "Mouse 4" },
    { token = "BUTTON5", label = "M5", name = "Mouse 5" },
    { token = "MOUSEWHEELUP", label = "W.Up", name = "Mouse Wheel Up" },
    { token = "MOUSEWHEELDOWN", label = "W.Dn", name = "Mouse Wheel Down" },
}

local COLORS = {
    panel = { 0.055, 0.065, 0.07, 0.96 },
    panelBorder = { 0.16, 0.2, 0.19, 1 },
    key = { 0.075, 0.085, 0.09, 0.98 },
    keyBorder = { 0.2, 0.24, 0.23, 1 },
    accent = { 0.12, 0.82, 0.65, 1 },
    accentDark = { 0.04, 0.19, 0.16, 1 },
    bound = { 0.035, 0.12, 0.105, 1 },
    boundBorder = { 0.07, 0.48, 0.37, 1 },
    selected = { 0.055, 0.28, 0.22, 1 },
    hover = { 0.09, 0.17, 0.15, 1 },
    foreground = { 0.9, 0.94, 0.92, 1 },
    muted = { 0.53, 0.59, 0.57, 1 },
    danger = { 1, 0.42, 0.38, 1 },
    window = { 0.025, 0.032, 0.035, 0.99 },
}

local LAYERS = {
    { label = "Base", value = "" },
    { label = "Shift", value = "SHIFT" },
    { label = "Ctrl", value = "CTRL" },
    { label = "Alt", value = "ALT" },
    { label = "Ctrl+Shift", value = "CTRL-SHIFT" },
    { label = "Ctrl+Alt", value = "CTRL-ALT" },
    { label = "Alt+Shift", value = "ALT-SHIFT" },
    { label = "Ctrl+Alt+Shift", value = "CTRL-ALT-SHIFT" },
}

-- x and width are in key units. "qwertz" is the token WoW reports for the same
-- physical key on a German keyboard; keys marked "qwertzOnly" are hidden on QWERTY.
local KEY_ROWS = {
    {
        { token = "ESCAPE", label = "Esc", x = 0, width = 1.2 },
        { token = "F1", label = "F1", x = 1.8 }, { token = "F2", label = "F2", x = 2.8 },
        { token = "F3", label = "F3", x = 3.8 }, { token = "F4", label = "F4", x = 4.8 },
        { token = "F5", label = "F5", x = 6.1 }, { token = "F6", label = "F6", x = 7.1 },
        { token = "F7", label = "F7", x = 8.1 }, { token = "F8", label = "F8", x = 9.1 },
        { token = "F9", label = "F9", x = 10.4 }, { token = "F10", label = "F10", x = 11.4 },
        { token = "F11", label = "F11", x = 12.4 }, { token = "F12", label = "F12", x = 13.4 },
    },
    {
        { token = "`", label = "`", x = 0, qwertz = "^" }, { token = "1", label = "1", x = 1 },
        { token = "2", label = "2", x = 2 }, { token = "3", label = "3", x = 3 },
        { token = "4", label = "4", x = 4 }, { token = "5", label = "5", x = 5 },
        { token = "6", label = "6", x = 6 }, { token = "7", label = "7", x = 7 },
        { token = "8", label = "8", x = 8 }, { token = "9", label = "9", x = 9 },
        { token = "0", label = "0", x = 10 }, { token = "-", label = "-", x = 11, qwertz = "ß" },
        { token = "=", label = "=", x = 12, qwertz = "´" },
        { token = "BACKSPACE", label = "Back", x = 13, width = 1.7 },
        { token = "INSERT", label = "Ins", x = 15.7 }, { token = "HOME", label = "Home", x = 16.7 },
        { token = "PAGEUP", label = "PgU", x = 17.7 },
        { token = "NUMLOCK", label = "Num", x = 19.2 }, { token = "NUMPADDIVIDE", label = "N/", x = 20.2 },
        { token = "NUMPADMULTIPLY", label = "N*", x = 21.2 }, { token = "NUMPADMINUS", label = "N-", x = 22.2 },
    },
    {
        { token = "TAB", label = "Tab", x = 0, width = 1.5 }, { token = "Q", label = "Q", x = 1.6 },
        { token = "W", label = "W", x = 2.6 }, { token = "E", label = "E", x = 3.6 },
        { token = "R", label = "R", x = 4.6 }, { token = "T", label = "T", x = 5.6 },
        { token = "Y", label = "Y", x = 6.6, qwertz = "Z" }, { token = "U", label = "U", x = 7.6 },
        { token = "I", label = "I", x = 8.6 }, { token = "O", label = "O", x = 9.6 },
        { token = "P", label = "P", x = 10.6 }, { token = "[", label = "[", x = 11.6, qwertz = "Ü" },
        { token = "]", label = "]", x = 12.6, qwertz = "+" },
        { token = "\\", label = "\\", x = 13.6, width = 1.1, qwertz = "#" },
        { token = "DELETE", label = "Del", x = 15.7 }, { token = "END", label = "End", x = 16.7 },
        { token = "PAGEDOWN", label = "PgD", x = 17.7 },
        { token = "NUMPAD7", label = "N7", x = 19.2 }, { token = "NUMPAD8", label = "N8", x = 20.2 },
        { token = "NUMPAD9", label = "N9", x = 21.2 }, { token = "NUMPADPLUS", label = "N+", x = 22.2 },
    },
    {
        { token = "CAPSLOCK", label = "Caps", x = 0, width = 1.8 }, { token = "A", label = "A", x = 1.9 },
        { token = "S", label = "S", x = 2.9 }, { token = "D", label = "D", x = 3.9 },
        { token = "F", label = "F", x = 4.9 }, { token = "G", label = "G", x = 5.9 },
        { token = "H", label = "H", x = 6.9 }, { token = "J", label = "J", x = 7.9 },
        { token = "K", label = "K", x = 8.9 }, { token = "L", label = "L", x = 9.9 },
        { token = ";", label = ";", x = 10.9, qwertz = "Ö" }, { token = "'", label = "'", x = 11.9, qwertz = "Ä" },
        { token = "ENTER", label = "Enter", x = 12.9, width = 1.8 },
        { token = "NUMPAD4", label = "N4", x = 19.2 }, { token = "NUMPAD5", label = "N5", x = 20.2 },
        { token = "NUMPAD6", label = "N6", x = 21.2 },
    },
    {
        { token = "LSHIFT", label = "Shift", x = 0, width = 1.3 },
        { token = "<", label = "<", x = 1.4, qwertzOnly = true },
        { token = "Z", label = "Z", x = 2.4, qwertz = "Y" },
        { token = "X", label = "X", x = 3.4 }, { token = "C", label = "C", x = 4.4 },
        { token = "V", label = "V", x = 5.4 }, { token = "B", label = "B", x = 6.4 },
        { token = "N", label = "N", x = 7.4 }, { token = "M", label = "M", x = 8.4 },
        { token = ",", label = ",", x = 9.4 }, { token = ".", label = ".", x = 10.4 },
        { token = "/", label = "/", x = 11.4, qwertz = "-" },
        { token = "RSHIFT", label = "Shift", x = 12.4, width = 2.3 },
        { token = "UP", label = "Up", x = 16.7 },
        { token = "NUMPAD1", label = "N1", x = 19.2 }, { token = "NUMPAD2", label = "N2", x = 20.2 },
        { token = "NUMPAD3", label = "N3", x = 21.2 },
    },
    {
        { token = "LCTRL", label = "Ctrl", x = 0, width = 1.7 }, { token = "LALT", label = "Alt", x = 1.8, width = 1.5 },
        { token = "SPACE", label = "Space", x = 3.4, width = 6.2 },
        { token = "RALT", label = "Alt", x = 9.7, width = 1.5 }, { token = "RCTRL", label = "Ctrl", x = 11.3, width = 1.7 },
        { token = "LEFT", label = "Left", x = 15.7 }, { token = "DOWN", label = "Dn", x = 16.7 },
        { token = "RIGHT", label = "Rgt", x = 17.7 },
        { token = "NUMPAD0", label = "N0", x = 19.2, width = 2 }, { token = "NUMPADDECIMAL", label = "N.", x = 21.2 },
    },
}

local function getCharacterKey()
    local guid = UnitGUID("player")
    if guid then
        return guid
    end
    return UnitName("player") .. "-" .. GetRealmName()
end

local function updatesAllowed()
    if InCombatLockdown and InCombatLockdown() then
        return false
    end
    local inInstance = IsInInstance and IsInInstance()
    return not inInstance or (IsResting and IsResting())
end

local DATABASE_VERSION = 2

-- Version 1 stored the binding's category as its first key. Remove it, and drop
-- the entries that turn out to have no key at all.
local function migrateDatabase()
    if (KeybindOverviewDB.version or 1) < 2 then
        for _, character in pairs(KeybindOverviewDB.characters) do
            local bindings = {}
            for _, binding in ipairs(character.bindings or {}) do
                if binding.keys then
                    table.remove(binding.keys, 1)
                    if #binding.keys > 0 then
                        table.insert(bindings, binding)
                    end
                end
            end
            character.bindings = bindings
        end
    end
    KeybindOverviewDB.version = DATABASE_VERSION
end

-- GetBinding returns: command, category, key1, key2, ...
local function readBinding(command, _, ...)
    local keys = {}
    for index = 1, select("#", ...) do
        local key = select(index, ...)
        if key and key ~= "" then
            table.insert(keys, key)
        end
    end
    return command, keys
end

local function captureBindings(includeActionBar)
    KeybindOverviewDB = KeybindOverviewDB or { version = DATABASE_VERSION }
    KeybindOverviewDB.characters = KeybindOverviewDB.characters or {}
    migrateDatabase()

    local characterKey = getCharacterKey()
    local previousCharacter = KeybindOverviewDB.characters[characterKey]
    local bindings = {}
    for index = 1, GetNumBindings() do
        local command, keys = readBinding(GetBinding(index))
        if command and #keys > 0 then
            local actionName, icon = getBindingDetails(command)
            table.insert(bindings, {
                action = actionName,
                icon = icon,
                command = command,
                keys = keys,
            })
        end
    end

    local _, class = UnitClass("player")
    local actionBar = previousCharacter and previousCharacter.actionBar
    if includeActionBar ~= false then
        actionBar = captureActionBar()
    end
    KeybindOverviewDB.characters[characterKey] = {
        name = UnitName("player"),
        realm = GetRealmName(),
        class = class or "",
        updatedAt = date("%Y-%m-%d %H:%M"),
        bindings = bindings,
        actionBar = actionBar,
    }
end

local function captureCurrentActionBar()
    local character = KeybindOverviewDB
        and KeybindOverviewDB.characters
        and KeybindOverviewDB.characters[getCharacterKey()]
    if character then
        character.actionBar = captureActionBar()
        character.updatedAt = date("%Y-%m-%d %H:%M")
    end
end

local function sortedCharacterKeys()
    local keys = {}
    for key in pairs(KeybindOverviewDB and KeybindOverviewDB.characters or {}) do
        table.insert(keys, key)
    end
    table.sort(keys, function(leftKey, rightKey)
        local left = KeybindOverviewDB.characters[leftKey]
        local right = KeybindOverviewDB.characters[rightKey]
        local leftName = (left.name or "") .. "-" .. (left.realm or "")
        local rightName = (right.name or "") .. "-" .. (right.realm or "")
        return leftName:lower() < rightName:lower()
    end)
    return keys
end

local function characterLabel(character)
    local name = (character.name or "Unknown") .. " - " .. (character.realm or "Unknown realm")
    if character.class and character.class ~= "" then
        name = name .. " (" .. character.class .. ")"
    end
    return name
end

local BINDING_MODIFIERS = { CTRL = true, ALT = true, SHIFT = true }
local UPPERCASE_UMLAUTS = { ["ä"] = "Ä", ["ö"] = "Ö", ["ü"] = "Ü" }

-- Splits "ALT-SHIFT-Q" into its layer ("ALT-SHIFT") and key ("Q"). The key itself
-- can be a minus, as in "CTRL--".
local function splitBindingKey(key)
    local modifiers = {}
    local baseKey = key:upper()
    while true do
        local modifier, rest = baseKey:match("^(%a+)%-(.+)$")
        if not modifier or not BINDING_MODIFIERS[modifier] then
            break
        end
        modifiers[modifier] = true
        baseKey = rest
    end

    local layerParts = {}
    for _, modifier in ipairs({ "CTRL", "ALT", "SHIFT" }) do
        if modifiers[modifier] then
            table.insert(layerParts, modifier)
        end
    end
    return table.concat(layerParts, "-"), UPPERCASE_UMLAUTS[baseKey] or baseKey
end

local KEY_DISPLAY_NAMES = {
    BACKSPACE = "Backspace", CAPSLOCK = "Caps", ESCAPE = "Esc",
    ENTER = "Enter", SPACE = "Space", LSHIFT = "Left Shift", RSHIFT = "Right Shift",
    LCTRL = "Left Ctrl", RCTRL = "Right Ctrl", LALT = "Left Alt", RALT = "Right Alt",
    INSERT = "Insert", DELETE = "Delete", HOME = "Home", END = "End",
    PAGEUP = "Page Up", PAGEDOWN = "Page Down",
    UP = "Up Arrow", DOWN = "Down Arrow", LEFT = "Left Arrow", RIGHT = "Right Arrow",
    NUMLOCK = "Num Lock", NUMPADDIVIDE = "Numpad /", NUMPADMULTIPLY = "Numpad *",
    NUMPADMINUS = "Numpad -", NUMPADPLUS = "Numpad +", NUMPADDECIMAL = "Numpad .",
    BUTTON1 = "Left Mouse", BUTTON2 = "Right Mouse", BUTTON3 = "Middle Mouse",
    BUTTON4 = "Mouse 4", BUTTON5 = "Mouse 5",
    MOUSEWHEELUP = "Mouse Wheel Up", MOUSEWHEELDOWN = "Mouse Wheel Down",
}

local function bindingDisplayName(key)
    local numpadDigit = key:match("^NUMPAD(%d)$")
    if numpadDigit then
        return "Numpad " .. numpadDigit
    end
    return KEY_DISPLAY_NAMES[key] or key
end

local ACTIONBAR_OFFSETS = {
    MULTIACTIONBAR1 = 60,
    MULTIACTIONBAR2 = 48,
    MULTIACTIONBAR3 = 24,
    MULTIACTIONBAR4 = 36,
    MULTIACTIONBAR5 = 144,
    MULTIACTIONBAR6 = 156,
    MULTIACTIONBAR7 = 168,
}

local ACTION_BARS = {
    { name = "MainActionBar — Page 1", category = "multibars" },
    { name = "MainActionBar — Page 2", category = "multibars" },
    { name = "MultiBarRight", category = "multibars" },
    { name = "MultiBarLeft", category = "multibars" },
    { name = "MultiBarBottomRight", category = "multibars" },
    { name = "MultiBarBottomLeft", category = "multibars" },
    { name = "BonusActionBar — Variant 1", category = "bonus" },
    { name = "BonusActionBar — Variant 2", category = "bonus" },
    { name = "BonusActionBar — Variant 3", category = "bonus" },
    { name = "BonusActionBar — Variant 4", category = "bonus" },
    { name = "PossessActionBar", category = "other" },
    { name = "Unmapped Action Slots", category = "other" },
    { name = "MultiBar5", category = "multibars" },
    { name = "MultiBar6", category = "multibars" },
    { name = "MultiBar7", category = "multibars" },
}

local ACTION_BAR_CATEGORIES = {
    { label = "Multibars", value = "multibars" },
    { label = "Bonus Action Bars", value = "bonus" },
    { label = "Other", value = "other" },
}

local ACTION_BAR_ORDER = {
    multibars = { 1, 2, 6, 5, 3, 4, 13, 14, 15 },
    bonus = { 7, 8, 9, 10 },
    other = { 11, 12 },
}

local WINDOW_WIDTH = 1000
local KEYBINDS_WINDOW_HEIGHT = 820
local CHARACTER_PANEL_TOP = 498
local CHARACTER_PANEL_BOTTOM_MARGIN = 45
local CHARACTER_PANEL_MIN_HEIGHT = 277
local CHARACTER_PANEL_CONTENT_HEIGHT = 58
local CHARACTER_ROW_HEIGHT = 46
local ACTION_BAR_ROW_HEIGHT = 76
local ACTION_BAR_WINDOW_CHROME_HEIGHT = 294

local function actionBarForSlot(slot)
    local bar = math.floor((slot - 1) / 12) + 1
    return ACTION_BARS[bar], bar, (slot - 1) % 12 + 1
end

local function actionButtonSlot(command)
    local button = command:match("^ACTIONBUTTON(%d+)$")
    if button then
        local index = tonumber(button)
        local page = GetActionBarPage and GetActionBarPage() or 1
        return (page - 1) * 12 + index
    end

    local bar, buttonIndex = command:match("^(MULTIACTIONBAR%d+)BUTTON(%d+)$")
    if bar then
        local offset = ACTIONBAR_OFFSETS[bar]
        if offset then
            return offset + tonumber(buttonIndex)
        end
    end
end

local function friendlyCommandName(command)
    local knownNames = {
        MOVEFORWARD = "Move Forward",
        MOVEBACKWARD = "Move Backward",
        TURNLEFT = "Turn Left",
        TURNRIGHT = "Turn Right",
        STRAFELEFT = "Strafe Left",
        STRAFERIGHT = "Strafe Right",
        JUMP = "Jump",
        TOGGLEAUTORUN = "Toggle Auto Run",
        TOGGLEWORLDSTATESCORES = "World State Scores",
        TOGGLEWORLDMAP = "World Map",
        TOGGLESOCIAL = "Social",
        TOGGLECHARACTER0 = "Character",
        TOGGLECHARACTER1 = "Reputation",
        TOGGLECHARACTER2 = "Character Panel: Pet",
        TOGGLECHARACTER3 = "Character Panel: Currency",
        TOGGLECHARACTER4 = "Raid Info",
        TOGGLEBACKPACK = "Backpack",
        OPENALLBAGS = "Open All Bags",
        TOGGLESPELLBOOK = "Spellbook",
        TOGGLEQUESTLOG = "Quest Log",
        TOGGLEACHIEVEMENT = "Achievements",
        TOGGLEGAMEMENU = "Game Menu",
        TOGGLEKEYRING = "Key Ring",
        TOGGLEPETBOOK = "Mounts and Pets",
        TOGGLETALENTS = "Talents",
        TOGGLECOLLECTIONS = "Collections",
        TOGGLEFRIENDSTAB = "Friends",
        TOGGLEGUILDTAB = "Guild",
        TOGGLELFG = "Group Finder",
        TOGGLEDUNGEONSANDRAIDS = "Dungeons and Raids",
        TOGGLEMOUNTJOURNAL = "Mount Journal",
        TOGGLEPETJOURNAL = "Pet Journal",
        TOGGLETOYBOX = "Toy Box",
        TOGGLECHAT = "Toggle Chat",
        SCREENSHOT = "Take Screenshot",
        MINIMAPZOOMIN = "Zoom In",
        MINIMAPZOOMOUT = "Zoom Out",
    }
    if knownNames[command] then
        return knownNames[command]
    end

    local label = GetBindingText(command, "BINDING_NAME_")
    if label and label ~= "" and label ~= command then
        return label
    end

    local words = {
        "MULTIACTIONBAR", "ACTIONBUTTON", "TOGGLE", "NEAREST", "TARGET", "ENEMY",
        "FRIEND", "ATTACK", "ASSIST", "INTERACT", "NAMEPLATE", "CAMERA", "MINIMAP",
        "WORLD", "MAP", "SPELL", "BOOK", "CHARACTER", "WINDOW", "CHAT", "GUILD",
        "SOCIAL", "QUEST", "INVENTORY", "BAG", "RUN", "FORWARD", "BACKWARD",
        "STRAFE", "LEFT", "RIGHT", "TURN", "JUMP", "VEHICLE", "MOUNT", "PET",
        "FOCUS", "RAID", "PARTY", "PVP", "SCORE", "UNIT", "PREVIOUS", "NEXT",
        "OPEN", "CLOSE", "FRIENDS", "GAMES", "MENU", "ACTION", "BAR", "LOG",
    }
    for _, word in ipairs(words) do
        command = command:gsub(word, " " .. word)
    end
    label = command:gsub("BUTTON(%d+)", " BUTTON %1")
    label = label:gsub("_", " "):lower():gsub("^%s+", "")
    label = label:gsub("(%a)([%w']*)", function(first, rest)
        return first:upper() .. rest
    end)
    return label
end

local RANDOM_FAVORITE_MOUNT = 268435455

-- Character macros do not follow the account macros directly: they always start
-- after the last possible account slot.
local function forEachMacro(callback)
    local accountMacros, characterMacros = GetNumMacros()
    local accountLimit = Constants and Constants.MacroConsts
        and Constants.MacroConsts.MAX_ACCOUNT_MACROS or 120
    for index = 1, accountMacros or 0 do
        callback(index, GetMacroInfo(index))
    end
    for index = accountLimit + 1, accountLimit + (characterMacros or 0) do
        callback(index, GetMacroInfo(index))
    end
end

-- GetActionInfo returns the macro's current spell or item for many macros, not its
-- index, so look the macro up by the name on the button. The icon breaks ties.
local function findMacroInSlot(slot)
    local slotName = GetActionText and GetActionText(slot)
    if not slotName or slotName == "" or not GetNumMacros or not GetMacroInfo then
        return nil
    end
    local slotIcon = GetActionTexture and GetActionTexture(slot)
    local firstMatch, iconMatch
    forEachMacro(function(index, name, icon)
        if name == slotName then
            firstMatch = firstMatch or index
            if icon == slotIcon then
                iconMatch = iconMatch or index
            end
        end
    end)
    return iconMatch or firstMatch
end

local function spellName(id)
    if C_Spell and C_Spell.GetSpellName then
        return C_Spell.GetSpellName(id)
    elseif GetSpellInfo then
        return (GetSpellInfo(id))
    end
end

local function actionNameFromSlot(slot)
    if not slot or not GetActionInfo then
        return nil
    end

    local actionType, id = GetActionInfo(slot)
    if actionType == "spell" or actionType == "companion" then
        return spellName(id)
    elseif actionType == "macro" then
        local name = GetActionText and GetActionText(slot)
        return name ~= "" and name or nil
    elseif actionType == "item" then
        if C_Item and C_Item.GetItemNameByID then
            return C_Item.GetItemNameByID(id)
        elseif GetItemInfo then
            return (GetItemInfo(id))
        end
    elseif actionType == "summonmount" then
        if id == RANDOM_FAVORITE_MOUNT then
            return "Random Favorite Mount"
        elseif C_MountJournal and C_MountJournal.GetMountInfoByID then
            return (C_MountJournal.GetMountInfoByID(id))
        end
    elseif actionType == "flyout" and GetFlyoutInfo then
        return (GetFlyoutInfo(id))
    end
end

local function captureActionSlot(slot)
    local actionType, id = GetActionInfo(slot)
    if not actionType then
        return nil
    end
    local macroName, macroIcon, macroBody
    if actionType == "macro" then
        local macroIndex = findMacroInSlot(slot)
        if macroIndex then
            macroName, macroIcon, macroBody = GetMacroInfo(macroIndex)
        end
    end
    return {
        slot = slot,
        type = actionType,
        id = id,
        name = actionNameFromSlot(slot) or actionType,
        icon = GetActionTexture and GetActionTexture(slot),
        macroName = macroName,
        macroIcon = macroIcon,
        macroBody = macroBody,
    }
end

captureActionBar = function()
    local actions = {}
    if not GetActionInfo then
        return actions
    end
    for slot = 1, 180 do
        table.insert(actions, captureActionSlot(slot))
    end
    return actions
end

local function findSavedMacro(action)
    local wantedName = action.macroName or action.name
    local match
    forEachMacro(function(index, name, _, body)
        if not match and name == wantedName
            and (not action.macroBody or body == action.macroBody) then
            match = index
        end
    end)
    return match
end

local function pickupFlyout(id)
    local bank = Enum.SpellBookSpellBank.Player
    for line = 1, C_SpellBook.GetNumSpellBookSkillLines() do
        local info = C_SpellBook.GetSpellBookSkillLineInfo(line)
        for slot = info.itemIndexOffset + 1, info.itemIndexOffset + info.numSpellBookItems do
            local itemType, flyoutID = C_SpellBook.GetSpellBookItemType(slot, bank)
            if itemType == Enum.SpellBookItemType.Flyout and flyoutID == id then
                C_SpellBook.PickupSpellBookItem(slot, bank)
                return
            end
        end
    end
end

-- Each entry puts a saved action on the cursor. An action this character cannot
-- use simply leaves the cursor empty.
local ACTION_PICKUPS = {
    spell = function(action)
        C_Spell.PickupSpell(action.id)
    end,
    companion = function(action)
        C_Spell.PickupSpell(action.id)
    end,
    item = function(action)
        C_Item.PickupItem(action.id)
    end,
    summonmount = function(action)
        if action.id == RANDOM_FAVORITE_MOUNT then
            C_MountJournal.Pickup(0)
            return
        end
        local _, spellID = C_MountJournal.GetMountInfoByID(action.id)
        C_Spell.PickupSpell(spellID)
    end,
    summonpet = function(action)
        C_PetJournal.PickupPet(action.id)
    end,
    equipmentset = function(action)
        C_EquipmentSet.PickupEquipmentSet(
            tonumber(action.id) or C_EquipmentSet.GetEquipmentSetID(action.id))
    end,
    flyout = function(action)
        pickupFlyout(action.id)
    end,
    macro = function(action)
        local index = findSavedMacro(action)
        if not index and action.macroBody then
            -- Icon 134400 is the question mark, which lets #showtooltip pick the icon.
            local icon = action.macroBody:find("#show", 1, true) and 134400
                or action.macroIcon or action.icon or 134400
            index = CreateMacro(action.macroName or "Copied", icon, action.macroBody, true)
        end
        if index then
            PickupMacro(index)
        end
    end,
}

-- Returns false, leaving the slot as it was, when the action cannot be recreated.
local function placeSavedAction(action, targetSlot)
    local pickup = ACTION_PICKUPS[action.type]
    if not pickup or not action.id then
        return false
    end
    ClearCursor()
    local succeeded = pcall(pickup, action)
    if not succeeded or not GetCursorInfo() then
        ClearCursor()
        return false
    end
    PlaceAction(targetSlot)
    -- Placing onto an occupied slot leaves the replaced action on the cursor.
    ClearCursor()
    return GetActionInfo(targetSlot) ~= nil
end

local function actionBarEditError()
    if selectedActionBarCharacter ~= getCharacterKey() then
        return "Select your currently logged-in character before pasting."
    end
    if InCombatLockdown and InCombatLockdown() then
        return "Action bar editing is unavailable during combat."
    end
    if not PickupAction or not PlaceAction or not GetCursorInfo or not ClearCursor then
        return "This client does not support action-bar editing through the addon."
    end
    if GetCursorInfo() then
        return "Clear your cursor before pasting an action bar."
    end
end

local function applyActionsToBar(destinationBar, actions, mode)
    local result = { changed = 0, occupied = 0, unavailable = 0 }
    for offset = 1, 12 do
        local targetSlot = (destinationBar - 1) * 12 + offset
        local action = actions[offset]
        local isOccupied = GetActionInfo(targetSlot) ~= nil
        if mode == "fill" and isOccupied then
            if action then
                result.occupied = result.occupied + 1
            end
        elseif action then
            if placeSavedAction(action, targetSlot) then
                result.changed = result.changed + 1
            else
                result.unavailable = result.unavailable + 1
            end
        elseif isOccupied then
            PickupAction(targetSlot)
            ClearCursor()
            result.changed = result.changed + 1
        end
    end
    captureBindings()
    return result
end

local function describeResult(result)
    local message = "Updated " .. result.changed .. " slot" .. (result.changed == 1 and "." or "s.")
    if result.occupied > 0 then
        message = message .. " Skipped " .. result.occupied .. " occupied slot"
            .. (result.occupied == 1 and "." or "s.")
    end
    if result.unavailable > 0 then
        message = message .. " Left " .. result.unavailable .. " slot"
            .. (result.unavailable == 1 and "" or "s")
            .. " unchanged because this character can't use the copied action."
    end
    return message
end

local function pasteCopiedActionBar(destinationBar)
    if not copiedActionBar then
        return "Copy a source bar first."
    end
    local editError = actionBarEditError()
    if editError then
        return editError
    end

    local previousActions = {}
    for offset = 1, 12 do
        previousActions[offset] = captureActionSlot((destinationBar - 1) * 12 + offset)
    end
    local result = applyActionsToBar(destinationBar, copiedActionBar.actions, actionBarPasteMode)
    if result.changed > 0 then
        lastActionBarPaste = { bar = destinationBar, actions = previousActions }
    end
    return describeResult(result)
end

local function undoLastPaste()
    if not lastActionBarPaste then
        return "There is no paste to undo."
    end
    local editError = actionBarEditError()
    if editError then
        return editError
    end
    local result = applyActionsToBar(lastActionBarPaste.bar, lastActionBarPaste.actions, "replace")
    local message = "Restored " .. ACTION_BARS[lastActionBarPaste.bar].name .. "."
    if result.unavailable > 0 then
        message = message .. " " .. result.unavailable .. " button"
            .. (result.unavailable == 1 and "" or "s") .. " could not be restored."
    end
    lastActionBarPaste = nil
    return message
end

local COMMAND_ICONS = {
    MOV = "Interface/Icons/Ability_Rogue_Sprint",
    TURN = "Interface/Icons/Ability_Rogue_Sprint",
    STRAFE = "Interface/Icons/Ability_Rogue_Sprint",
    JUMP = "Interface/Icons/Ability_Warrior_Charge",
    TARGET = "Interface/Icons/Ability_Hunter_SniperShot",
    ASSIST = "Interface/Icons/Ability_Hunter_SniperShot",
    FOCUS = "Interface/Icons/Ability_Hunter_FocusedAim",
    PET = "Interface/Icons/Ability_Hunter_BeastCall",
    BAG = "Interface/Icons/INV_Misc_Bag_08",
    MAP = "Interface/Icons/INV_Misc_Map_01",
    WORLD = "Interface/Icons/INV_Misc_Map_01",
    CHAT = "Interface/Icons/INV_Letter_15",
    SOCIAL = "Interface/Icons/INV_Misc_GroupNeedMore",
    FRIEND = "Interface/Icons/INV_Misc_GroupNeedMore",
    GUILD = "Interface/Icons/INV_Shirt_GuildTabard_01",
    QUEST = "Interface/Icons/INV_Misc_Book_09",
    SPELL = "Interface/Icons/INV_Misc_Book_11",
    TALENT = "Interface/Icons/Ability_Marksmanship",
    ACHIEVEMENT = "Interface/Icons/Achievement_General",
    MENU = "Interface/Icons/INV_Misc_Gear_01",
    SCREENSHOT = "Interface/Icons/INV_Misc_Camera_01",
    ZOOM = "Interface/Icons/INV_Misc_Spyglass_03",
}

local BUILT_IN_COMMAND_ICONS = {
    TOGGLEACHIEVEMENT = "Interface/Icons/Achievement_General",
    TOGGLEBACKPACK = "Interface/Icons/INV_Misc_Bag_08",
    OPENALLBAGS = "Interface/Icons/INV_Misc_Bag_08",
    TOGGLECHARACTER0 = "Interface/Icons/INV_Chest_Cloth_17",
    TOGGLECHARACTER1 = "Interface/Icons/INV_Misc_Coin_01",
    TOGGLECHARACTER2 = "Interface/Icons/INV_Box_PetCarrier_01",
    TOGGLECHARACTER3 = "Interface/Icons/INV_Misc_Coin_01",
    TOGGLECHARACTER4 = "Interface/Icons/INV_Misc_GroupNeedMore",
    TOGGLECOLLECTIONS = "Interface/Icons/INV_Misc_Toy_10",
    TOGGLEFRIENDSTAB = "Interface/Icons/INV_Misc_GroupNeedMore",
    TOGGLELFG = "Interface/Icons/INV_Misc_GroupNeedMore",
    TOGGLEMOUNTJOURNAL = "Interface/Icons/Ability_Mount_RidingHorse",
    TOGGLEPETBOOK = "Interface/Icons/INV_Box_PetCarrier_01",
    TOGGLEPETJOURNAL = "Interface/Icons/INV_Box_PetCarrier_01",
    TOGGLEPROFESSIONBOOK = "Interface/Icons/INV_Misc_Book_09",
    TOGGLEQUESTLOG = "Interface/Icons/INV_Misc_Book_09",
    TOGGLESPELLBOOK = "Interface/Icons/INV_Misc_Book_11",
    TOGGLETALENTS = "Interface/Icons/Ability_Marksmanship",
    TOGGLETOYBOX = "Interface/Icons/INV_Misc_Toy_10",
    TOGGLEWORLDMAP = "Interface/Icons/INV_Misc_Map_01",
    TOGGLEGUILDTAB = "Interface/Icons/INV_Shirt_GuildTabard_01",
    TOGGLEGAMEMENU = "Interface/Icons/INV_Misc_Gear_01",
}

local function getBindingIcon(command, slot)
    slot = slot or actionButtonSlot(command)
    if slot and GetActionInfo and not GetActionInfo(slot) then
        return NOT_ASSIGNED_ICON
    end
    if slot and GetActionTexture then
        local icon = GetActionTexture(slot)
        if icon then
            return icon
        end
    end

    local builtInIcon = BUILT_IN_COMMAND_ICONS[command]
    if builtInIcon then
        return builtInIcon
    end

    local matchingToken
    for token in pairs(COMMAND_ICONS) do
        if command:find(token, 1, true)
            and (not matchingToken or #token > #matchingToken) then
            matchingToken = token
        end
    end
    if matchingToken then
        return COMMAND_ICONS[matchingToken]
    end

    return "Interface/Icons/INV_Misc_Gear_01"
end

getBindingDetails = function(command)
    local slot = actionButtonSlot(command)
    local name = slot and actionNameFromSlot(slot)
    local icon = getBindingIcon(command, slot)
    return name or friendlyCommandName(command), icon
end

local function setSurface(surface, backgroundColor, borderColor)
    surface.fill:SetColorTexture(unpack(backgroundColor))
    for _, edge in ipairs(surface.edges) do
        edge:SetColorTexture(unpack(borderColor))
    end
end

local function setText(fontString, text)
    fontString.rawText = tostring(text)
    if fontString.textColorCode then
        fontString:SetText(fontString.textColorCode .. fontString.rawText .. "|r")
    else
        fontString:SetText(fontString.rawText)
    end
end

local function setTextColor(fontString, color)
    fontString.textColorCode = ("|c%02X%02X%02X%02X"):format(
        math.floor((color[4] or 1) * 255 + 0.5),
        math.floor(color[1] * 255 + 0.5),
        math.floor(color[2] * 255 + 0.5),
        math.floor(color[3] * 255 + 0.5)
    )
    if fontString.rawText then
        fontString:SetText(fontString.textColorCode .. fontString.rawText .. "|r")
    end
end

local function sizeTooltipToContent()
    local width = TOOLTIP_MIN_WIDTH
    for index = 1, GameTooltip:NumLines() do
        local line = _G["GameTooltipTextLeft" .. index]
        if line then
            width = math.max(width, line:GetUnboundedStringWidth() + TOOLTIP_HORIZONTAL_PADDING)
        end
    end
    GameTooltip:SetMinimumWidth(math.min(width, UIParent:GetWidth() - TOOLTIP_HORIZONTAL_PADDING))
end

local function createSurface(parent, width, height, backgroundColor, borderColor)
    local surface = CreateFrame("Frame", nil, parent)
    surface:SetSize(width, height)
    surface:EnableMouse(false)
    surface.fill = surface:CreateTexture(nil, "BACKGROUND")
    surface.fill:SetAllPoints(surface)
    surface.edges = {}
    for index = 1, 4 do
        local edge = surface:CreateTexture(nil, "BORDER")
        if index == 1 then
            edge:SetPoint("TOPLEFT", surface, "TOPLEFT")
            edge:SetPoint("TOPRIGHT", surface, "TOPRIGHT")
            edge:SetHeight(1)
        elseif index == 2 then
            edge:SetPoint("BOTTOMLEFT", surface, "BOTTOMLEFT")
            edge:SetPoint("BOTTOMRIGHT", surface, "BOTTOMRIGHT")
            edge:SetHeight(1)
        elseif index == 3 then
            edge:SetPoint("TOPLEFT", surface, "TOPLEFT")
            edge:SetPoint("BOTTOMLEFT", surface, "BOTTOMLEFT")
            edge:SetWidth(1)
        else
            edge:SetPoint("TOPRIGHT", surface, "TOPRIGHT")
            edge:SetPoint("BOTTOMRIGHT", surface, "BOTTOMRIGHT")
            edge:SetWidth(1)
        end
        table.insert(surface.edges, edge)
    end
    setSurface(surface, backgroundColor, borderColor)
    return surface
end

local function createButtonSurface(button, backgroundColor, borderColor)
    local surface = { edges = {} }
    surface.fill = button:CreateTexture(nil, "BACKGROUND")
    surface.fill:SetPoint("TOPLEFT", button, "TOPLEFT", 1, -1)
    surface.fill:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -1, 1)
    for index = 1, 4 do
        local edge = button:CreateTexture(nil, "BORDER")
        if index == 1 then
            edge:SetPoint("TOPLEFT", button, "TOPLEFT")
            edge:SetPoint("TOPRIGHT", button, "TOPRIGHT")
            edge:SetHeight(1)
        elseif index == 2 then
            edge:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT")
            edge:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT")
            edge:SetHeight(1)
        elseif index == 3 then
            edge:SetPoint("TOPLEFT", button, "TOPLEFT")
            edge:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT")
            edge:SetWidth(1)
        else
            edge:SetPoint("TOPRIGHT", button, "TOPRIGHT")
            edge:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT")
            edge:SetWidth(1)
        end
        table.insert(surface.edges, edge)
    end
    setSurface(surface, backgroundColor, borderColor)
    return surface
end

local function updateKeyButton(button)
    local isSelected = button.layoutToken == selectedKeyToken
    local background, border = COLORS.key, COLORS.keyBorder
    if isSelected then
        background, border = COLORS.selected, COLORS.accent
    elseif button.isHovered then
        background, border = COLORS.hover, COLORS.accent
    elseif button.isBound then
        background, border = COLORS.bound, COLORS.boundBorder
    end
    setSurface(button.surface, background, border)
    setTextColor(button.keyLabel, (isSelected or button.isHovered) and COLORS.accent or COLORS.foreground)
end

local function updateControlButton(button, isSelected)
    local background, border = COLORS.key, COLORS.keyBorder
    if isSelected then
        background, border = COLORS.accentDark, COLORS.accent
    elseif button.isHovered then
        background, border = COLORS.hover, COLORS.accent
    end
    setSurface(button.surface, background, border)
    if button.label then
        setTextColor(button.label, (isSelected or button.isHovered) and COLORS.accent or COLORS.foreground)
    end
end

local function updateActionBarSlotButton(button)
    local background, border = COLORS.key, COLORS.keyBorder
    if button.isHovered then
        background, border = COLORS.hover, COLORS.accent
    elseif button.slot == selectedActionBarSlot then
        background, border = COLORS.selected, COLORS.accent
    elseif button.isDropTarget then
        background, border = COLORS.accentDark, COLORS.accent
    elseif button.action then
        background, border = COLORS.accentDark, COLORS.boundBorder
    end
    setSurface(button.surface, background, border)
    setTextColor(button.slotLabel,
        (button.isHovered or button.slot == selectedActionBarSlot or button.isDropTarget)
            and COLORS.accent or COLORS.muted)
end

local function makeKeyButton(parent, key, label, x, y, width, height)
    local button = CreateFrame("Button", nil, parent)
    button:SetFrameLevel(parent:GetFrameLevel() + 2)
    button:EnableMouse(true)
    button:RegisterForClicks("LeftButtonUp")
    button:SetSize(width, height)
    button:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
    button.surface = createButtonSurface(button, COLORS.key, COLORS.keyBorder)

    button.keyLabel = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    button.keyLabel:SetPoint("TOPLEFT", button, "TOPLEFT", 7, -5)
    button.keyLabel:SetPoint("RIGHT", button, "RIGHT", -5, 0)
    button.keyLabel:SetJustifyH("LEFT")
    setTextColor(button.keyLabel, COLORS.foreground)
    setText(button.keyLabel, label)

    button.actionLabel = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    button.actionLabel:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 4, 4)
    button.actionLabel:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -4, 4)
    button.actionLabel:SetHeight(12)
    button.actionLabel:SetJustifyH("CENTER")
    button.actionLabel:SetJustifyV("MIDDLE")
    button.actionLabel:SetWordWrap(true)

    button.icon = button:CreateTexture(nil, "ARTWORK")
    button.icon:SetSize(20, 20)
    button.icon:SetPoint("CENTER", button, "CENTER", 0, -2)
    button.icon:Hide()

    button:SetScript("OnEnter", function(self)
        self.isHovered = true
        updateKeyButton(self)
        if self.action then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:AddLine(self.keyName, 1, 0.82, 0)
            for _, action in ipairs(self.actions) do
                GameTooltip:AddLine(action, 1, 1, 1, true)
            end
            sizeTooltipToContent()
            GameTooltip:Show()
        end
    end)
    button:SetScript("OnLeave", function(self)
        self.isHovered = false
        GameTooltip_Hide()
        updateKeyButton(self)
    end)
    button:SetScript("OnClick", function(self)
        selectedKeyToken = self.layoutToken
        render()
    end)
    button.keyName = bindingDisplayName(key)
    return button
end

local function createPanel(parent, width, height)
    return createSurface(parent, width, height, COLORS.panel, COLORS.panelBorder)
end

local function createKeyboard()
    local keyMap = CreateFrame("Frame", nil, frame.keyboardPanel)
    keyMap:SetPoint("TOPLEFT", frame.keyboardPanel, "TOPLEFT", 12, -10)
    keyMap:SetSize(936, 330)

    local keyWidth, keyHeight, unit = 35, 43, KEY_UNIT
    for rowIndex, row in ipairs(KEY_ROWS) do
        local y = (rowIndex - 1) * (keyHeight + 8)
        for _, key in ipairs(row) do
            local width = key.width and (key.width * unit - 3) or keyWidth
            local button = makeKeyButton(keyMap, key.token, key.label, key.x * unit, y, width, keyHeight)
            table.insert(keyboardSlots, { key = key, button = button })
        end
    end
    return keyMap
end

local function applyKeyboardLayout()
    keyButtons = {}
    for _, slot in ipairs(keyboardSlots) do
        local key = slot.key
        local isQwertz = keyboardLayout == "QWERTZ"
        local token = isQwertz and key.qwertz or key.token
        local isVisible = isQwertz or not key.qwertzOnly
        setText(slot.button.keyLabel, isQwertz and key.qwertz or key.label)
        slot.button.keyName = bindingDisplayName(token)
        slot.button.layoutToken = token
        slot.button:SetShown(isVisible)
        if isVisible then
            keyButtons[token] = slot.button
        end
    end
    if frame.layoutButton then
        setText(frame.layoutButton.label, "Layout: " .. keyboardLayout)
    end
end

-- layer -> key -> { actions, icon }, built once per saved character. Capturing a
-- character's bindings replaces its table, which drops the old index with it.
local bindingIndexes = setmetatable({}, { __mode = "k" })

local function getBindingIndex(character)
    local index = bindingIndexes[character]
    if index then
        return index
    end

    index = {}
    for _, binding in ipairs(character.bindings or {}) do
        local command = binding.command or ""
        local action = binding.action or friendlyCommandName(command)
        local icon = binding.icon or getBindingIcon(command)
        for _, key in ipairs(binding.keys or {}) do
            local layer, baseKey = splitBindingKey(key)
            index[layer] = index[layer] or {}
            local entry = index[layer][baseKey]
            if not entry then
                entry = { actions = {}, seen = {}, icon = icon }
                index[layer][baseKey] = entry
            end
            if not entry.seen[action] then
                entry.seen[action] = true
                table.insert(entry.actions, action)
            end
        end
    end
    bindingIndexes[character] = index
    return index
end

local function bindingForKey(character)
    local layerKeys = getBindingIndex(character)[selectedLayer]
    local entry = layerKeys and layerKeys[selectedKeyToken]
    if entry then
        return table.concat(entry.actions, ", "), entry.icon
    end
end

local function ensureCharacterComparisonWidgets()
    if not frame.characterPanel then
        frame.characterPanel = createPanel(frame, 960, CHARACTER_PANEL_MIN_HEIGHT)
        frame.characterPanel:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -CHARACTER_PANEL_TOP)
    end

    if not frame.selectionTitle then
        frame.selectionTitle = frame.characterPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        frame.selectionTitle:SetPoint("TOPLEFT", frame.characterPanel, "TOPLEFT", 18, -14)
        setTextColor(frame.selectionTitle, COLORS.foreground)
    end
    if not frame.selectionSubtitle then
        frame.selectionSubtitle = frame.characterPanel:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        frame.selectionSubtitle:SetPoint("LEFT", frame.selectionTitle, "RIGHT", 12, 0)
        setTextColor(frame.selectionSubtitle, COLORS.accent)
    end
    if not frame.characterScroll then
        frame.characterScroll = CreateFrame("ScrollFrame", nil, frame.characterPanel)
        frame.characterScroll:SetPoint("TOPLEFT", frame.characterPanel, "TOPLEFT", 12, -48)
        frame.characterScroll:SetPoint("BOTTOMRIGHT", frame.characterPanel, "BOTTOMRIGHT", -12, 10)
        frame.characterContent = CreateFrame("Frame", nil, frame.characterScroll)
        frame.characterContent:SetWidth(900)
        frame.characterContent:SetHeight(1)
        frame.characterScroll:SetScrollChild(frame.characterContent)
    end
    if not frame.characterEmpty then
        frame.characterEmpty = frame.characterPanel:CreateFontString(nil, "OVERLAY", "GameFontDisable")
        frame.characterEmpty:SetPoint("CENTER", frame.characterPanel, "CENTER", 0, -12)
        setText(frame.characterEmpty, "Log in on a character to save its bindings here.")
        setTextColor(frame.characterEmpty, COLORS.muted)
    end
end

local function renderCharacterBindings(characterOrder, characters)
    ensureCharacterComparisonWidgets()
    local keyLabel = bindingDisplayName(selectedKeyToken)
    setText(frame.selectionTitle, keyLabel)
    local layerLabel = selectedLayer == "" and "BASE" or selectedLayer:gsub("%-", "+")
    setText(frame.selectionSubtitle, layerLabel .. "  /  " .. #characterOrder .. " CHARACTERS")
    frame.characterEmpty:SetShown(#characterOrder == 0)

    for index, characterKey in ipairs(characterOrder) do
        local character = characters[characterKey]
        local row = characterRows[index]
        if not row then
            row = createSurface(frame.characterContent, 895, 42, COLORS.panel, COLORS.panelBorder)
            row.icon = row:CreateTexture(nil, "ARTWORK")
            row.icon:SetSize(28, 28)
            row.icon:SetPoint("LEFT", row, "LEFT", 10, 0)
            row.name = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            row.name:SetPoint("LEFT", row.icon, "RIGHT", 10, 0)
            row.name:SetWidth(215)
            row.name:SetJustifyH("LEFT")
            setTextColor(row.name, COLORS.foreground)
            row.action = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            row.action:SetPoint("LEFT", row.name, "RIGHT", 10, 0)
            row.action:SetPoint("RIGHT", row, "RIGHT", -12, 0)
            row.action:SetJustifyH("LEFT")
            row.action:SetWordWrap(true)
            characterRows[index] = row
        end

        local action, icon = bindingForKey(character)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", frame.characterContent, "TOPLEFT", 4, -((index - 1) * CHARACTER_ROW_HEIGHT))
        local background = index % 2 == 0 and COLORS.panel or COLORS.key
        setSurface(row, background, COLORS.panelBorder)
        row.icon:SetTexture(icon or NOT_ASSIGNED_ICON)
        row.icon:SetAlpha(action and (icon == NOT_ASSIGNED_ICON and 0.45 or 1) or 0.45)
        setText(row.name, characterLabel(character))
        setText(row.action, action or "Not assigned")
        if action then
            setTextColor(row.action, COLORS.foreground)
        else
            setTextColor(row.action, COLORS.muted)
        end
        row:Show()
    end

    for index = #characterOrder + 1, #characterRows do
        characterRows[index]:Hide()
    end
    frame.characterContent:SetHeight(math.max(#characterOrder * CHARACTER_ROW_HEIGHT, 1))
end

local function updateRemoveButton(button)
    local isPending = button.characterKey == characterPendingRemoval
    button:SetSize(isPending and 66 or 18, 18)
    setText(button.label, isPending and "Remove?" or "x")
    updateControlButton(button, false)
    if isPending then
        setTextColor(button.label, COLORS.danger)
    elseif not button.isHovered then
        setTextColor(button.label, COLORS.muted)
    end
end

-- The first click asks, the second removes. Moving the mouse away cancels.
local function createRemoveButton(row)
    local button = CreateFrame("Button", nil, row)
    button:SetFrameLevel(row:GetFrameLevel() + 2)
    button:SetPoint("RIGHT", row, "RIGHT", -5, 0)
    button.surface = createButtonSurface(button, COLORS.key, COLORS.keyBorder)
    button.label = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    button.label:SetPoint("CENTER", button, "CENTER")
    button:SetScript("OnEnter", function(self)
        self.isHovered = true
        updateRemoveButton(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine("Remove from this list", 1, 1, 1)
        GameTooltip:AddLine("Deletes the saved keybinds and action bars. A character that still exists is saved again when you log in on it.",
            0.7, 0.7, 0.7, true)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function(self)
        self.isHovered = false
        characterPendingRemoval = nil
        updateRemoveButton(self)
        GameTooltip_Hide()
    end)
    button:SetScript("OnClick", function(self)
        if characterPendingRemoval ~= self.characterKey then
            characterPendingRemoval = self.characterKey
            updateRemoveButton(self)
            return
        end
        characterPendingRemoval = nil
        local characters = KeybindOverviewDB.characters
        actionBarMessage = "Removed " .. characterLabel(characters[self.characterKey]) .. "."
        characters[self.characterKey] = nil
        render()
    end)
    return button
end

local function renderActionBarTracker(characterOrder, characters)
    local currentCharacterKey = getCharacterKey()
    if not selectedActionBarCharacter or not characters[selectedActionBarCharacter] then
        selectedActionBarCharacter = characters[currentCharacterKey] and currentCharacterKey or characterOrder[1]
    end
    local character = selectedActionBarCharacter and characters[selectedActionBarCharacter]
    local canEdit = selectedActionBarCharacter == currentCharacterKey
    local inCombat = InCombatLockdown and InCombatLockdown()

    if selectedActionBarSlot and (not canEdit or not character) then
        selectedActionBarSlot = nil
    end

    local hint
    if actionBarMessage then
        hint = actionBarMessage
    elseif not canEdit then
        hint = "Read-only snapshot. Select your current character to edit or paste."
    elseif inCombat then
        hint = "Action bar editing is unavailable during combat."
    elseif selectedActionBarSlot then
        local bar, _, button = actionBarForSlot(selectedActionBarSlot)
        hint = "Button " .. button .. " selected on " .. bar.name
            .. ". Click an empty button to move it, or right-click to cancel."
    elseif copiedActionBar then
        local sourceCharacter = characters[copiedActionBar.characterKey]
        hint = "Copied " .. ACTION_BARS[copiedActionBar.sourceBar].name .. " from "
            .. (sourceCharacter and (sourceCharacter.name or "saved character") or "saved character")
            .. ". Select your character and click Paste."
    else
        hint = "Copy a source bar, select your character, then paste it. You can also move individual slots."
    end
    setText(frame.actionBarHint, hint)
    setTextColor(frame.actionBarHint, actionBarMessage and COLORS.accent or COLORS.muted)

    for _, button in ipairs(actionBarPasteModeButtons) do
        updateControlButton(button, button.pasteMode == actionBarPasteMode)
    end
    updateControlButton(frame.undoPasteButton, false)
    if not lastActionBarPaste or not canEdit or inCombat then
        setTextColor(frame.undoPasteButton.label, COLORS.muted)
    end

    frame.actionBarEmpty:SetShown(character ~= nil and not character.actionBar)
    frame.actionBarScroll:SetShown(character ~= nil and character.actionBar ~= nil)

    if character and character.actionBar then
        setText(frame.actionBarCharacterTitle, characterLabel(character))
        local actions = {}
        for _, action in ipairs(character.actionBar) do
            actions[action.slot] = action
        end

        local contentOffset = 0
        for bar, barDefinition in ipairs(ACTION_BARS) do
            if barDefinition.category ~= selectedActionBarCategory then
                actionBarHeadings[bar]:Hide()
                actionBarCopyButtons[bar]:Hide()
                actionBarPasteButtons[bar]:Hide()
                for buttonPosition = 1, 12 do
                    actionBarSlotButtons[(bar - 1) * 12 + buttonPosition]:Hide()
                end
            end
        end

        for _, bar in ipairs(ACTION_BAR_ORDER[selectedActionBarCategory]) do
            local barDefinition = ACTION_BARS[bar]
            local heading = actionBarHeadings[bar]
            setText(heading.label, barDefinition.name)
            heading:ClearAllPoints()
            heading:SetPoint("TOPLEFT", frame.actionBarContent, "TOPLEFT", 4, -contentOffset)
            heading:SetShown(true)

            local copyButton = actionBarCopyButtons[bar]
            local pasteButton = actionBarPasteButtons[bar]
            copyButton:ClearAllPoints()
            copyButton:SetPoint("TOPLEFT", frame.actionBarContent, "TOPLEFT", 548, -contentOffset - 3)
            copyButton:SetShown(true)
            copyButton:SetEnabled(character.actionBar ~= nil)
            pasteButton:ClearAllPoints()
            pasteButton:SetPoint("TOPLEFT", frame.actionBarContent, "TOPLEFT", 608, -contentOffset - 3)
            pasteButton:SetShown(true)
            local pasteEnabled = copiedActionBar ~= nil and canEdit and not inCombat
            pasteButton:SetEnabled(pasteEnabled)
            if not pasteEnabled then
                setSurface(pasteButton.surface, COLORS.key, COLORS.keyBorder)
                setTextColor(pasteButton.label, COLORS.muted)
            else
                setTextColor(pasteButton.label, COLORS.foreground)
                updateControlButton(pasteButton, false)
            end

            for buttonPosition = 1, 12 do
                local slot = (bar - 1) * 12 + buttonPosition
                local button = actionBarSlotButtons[slot]
                local action = actions[slot]
                button.action = action
                button.icon:SetTexture(action and action.icon)
                button.icon:SetShown(action ~= nil and action.icon ~= nil)
                setText(button.slotLabel, buttonPosition)
                button.isDropTarget = canEdit and not inCombat and selectedActionBarSlot ~= nil
                    and slot ~= selectedActionBarSlot and action == nil
                button:ClearAllPoints()
                button:SetPoint("TOPLEFT", frame.actionBarContent, "TOPLEFT",
                    8 + (buttonPosition - 1) * 56, -(contentOffset + 26))
                button:SetShown(true)
                updateActionBarSlotButton(button)
            end

            contentOffset = contentOffset + 76
        end
        frame.actionBarContent:SetHeight(math.max(contentOffset, 1))
    else
        setText(frame.actionBarCharacterTitle, "")
        for bar = 1, #ACTION_BARS do
            actionBarHeadings[bar]:Hide()
            actionBarCopyButtons[bar]:Hide()
            actionBarPasteButtons[bar]:Hide()
        end
        for slot = 1, 180 do
            actionBarSlotButtons[slot]:Hide()
        end
    end

    frame.actionBarCharacterEmpty:SetShown(#characterOrder == 0)
    for index, characterKey in ipairs(characterOrder) do
        local row = actionBarCharacterRows[index]
        if not row then
            row = CreateFrame("Button", nil, frame.actionBarCharacterContent)
            row:SetSize(190, 38)
            row.surface = createButtonSurface(row, COLORS.key, COLORS.keyBorder)
            row.label = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            row.label:SetPoint("LEFT", row, "LEFT", 9, 0)
            row.label:SetPoint("RIGHT", row, "RIGHT", -27, 0)
            row.label:SetJustifyH("LEFT")
            setTextColor(row.label, COLORS.foreground)
            row:SetScript("OnClick", function(self)
                selectedActionBarCharacter = self.characterKey
                selectedActionBarSlot = nil
                actionBarMessage = nil
                render()
            end)
            row:SetScript("OnEnter", function(self)
                self.isHovered = true
                updateControlButton(self, self.characterKey == selectedActionBarCharacter)
            end)
            row:SetScript("OnLeave", function(self)
                self.isHovered = false
                updateControlButton(self, self.characterKey == selectedActionBarCharacter)
            end)
            row.removeButton = createRemoveButton(row)
            actionBarCharacterRows[index] = row
        end

        row.characterKey = characterKey
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", frame.actionBarCharacterContent, "TOPLEFT", 2, -((index - 1) * 42))
        setText(row.label, characterLabel(characters[characterKey]))
        updateControlButton(row, characterKey == selectedActionBarCharacter)
        row.removeButton.characterKey = characterKey
        row.removeButton:SetShown(characterKey ~= currentCharacterKey)
        updateRemoveButton(row.removeButton)
        row:Show()
    end

    for index = #characterOrder + 1, #actionBarCharacterRows do
        actionBarCharacterRows[index]:Hide()
    end
    frame.actionBarCharacterContent:SetHeight(math.max(#characterOrder * 42, 1))
end

local function ensureStatusLabel()
    if frame.status then
        return
    end
    frame.status = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    frame.status:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -26, -36)
    setTextColor(frame.status, COLORS.accent)
end

render = function()
    if not frame then
        return
    end
    if not updatesAllowed() then
        frame:Hide()
        return
    end
    ensureStatusLabel()

    local characters = KeybindOverviewDB and KeybindOverviewDB.characters or {}
    local characterOrder = sortedCharacterKeys()
    for _, button in pairs(keyButtons) do
        button.action = nil
        button.actions = {}
        button.seenActions = {}
        button.isBound = false
        setText(button.actionLabel, "")
        button.icon:SetTexture(nil)
        button.icon:SetAlpha(1)
        button.icon:Hide()
    end
    for _, button in pairs(mouseButtons) do
        button.action = nil
        button.actions = {}
        button.seenActions = {}
        button.isBound = false
        setText(button.actionLabel, "")
        button.icon:SetTexture(nil)
        button.icon:SetAlpha(1)
        button.icon:Hide()
    end

    local modifierLabel = selectedLayer
        :gsub("CTRL", "Ctrl")
        :gsub("ALT", "Alt")
        :gsub("SHIFT", "Shift")
        :gsub("%-", "+")
    local keyPrefix = modifierLabel ~= "" and (modifierLabel .. "+") or ""
    for _, characterKey in ipairs(characterOrder) do
        for baseKey, entry in pairs(getBindingIndex(characters[characterKey])[selectedLayer] or {}) do
            local button = keyButtons[baseKey] or mouseButtons[baseKey]
            if button then
                for _, action in ipairs(entry.actions) do
                    if not button.seenActions[action] then
                        button.seenActions[action] = true
                        table.insert(button.actions, action)
                    end
                end
                button.action = table.concat(button.actions, "\n")
                button.isBound = true
                button.keyName = keyPrefix .. bindingDisplayName(baseKey)
                if entry.icon and not button.icon:IsShown() then
                    button.icon:SetTexture(entry.icon)
                    button.icon:SetAlpha(entry.icon == NOT_ASSIGNED_ICON and 0.45 or 1)
                    button.icon:Show()
                end
            end
        end
    end
    setText(frame.status, #characterOrder .. (#characterOrder == 1 and " character saved" or " characters saved"))
    renderCharacterBindings(characterOrder, characters)
    renderActionBarTracker(characterOrder, characters)

    local showingKeybinds = activeView == "keybinds"
    frame.keyboardPanel:SetShown(showingKeybinds)
    frame.characterPanel:SetShown(showingKeybinds)
    frame.actionBarPanel:SetShown(not showingKeybinds)
    if showingKeybinds then
        local desiredPanelHeight = math.max(
            CHARACTER_PANEL_MIN_HEIGHT,
            CHARACTER_PANEL_CONTENT_HEIGHT + #characterOrder * CHARACTER_ROW_HEIGHT
        )
        local requiredHeight = CHARACTER_PANEL_TOP + desiredPanelHeight + CHARACTER_PANEL_BOTTOM_MARGIN
        local availableHeight = UIParent:GetHeight() - 24
        local windowHeight = math.min(math.max(KEYBINDS_WINDOW_HEIGHT, requiredHeight), availableHeight)
        frame:SetSize(WINDOW_WIDTH, windowHeight)
        frame.characterPanel:SetHeight(math.max(
            1,
            windowHeight - CHARACTER_PANEL_TOP - CHARACTER_PANEL_BOTTOM_MARGIN
        ))
        frame.actionBarPanel:SetHeight(672)
    else
        local requiredHeight = #ACTION_BAR_ORDER[selectedActionBarCategory]
            * ACTION_BAR_ROW_HEIGHT + ACTION_BAR_WINDOW_CHROME_HEIGHT
        local availableHeight = UIParent:GetHeight() - 24
        local windowHeight = math.min(requiredHeight, availableHeight)
        frame:SetSize(WINDOW_WIDTH, windowHeight)
        frame.actionBarPanel:SetHeight(windowHeight - 148)
    end
    setText(frame.header, showingKeybinds
        and "CHARACTER BINDINGS  /  READ-ONLY OVERVIEW"
        or "ACTION BARS  /  COPY & EDIT CURRENT CHARACTER")
    frame.layerTitle:SetShown(showingKeybinds)
    for _, button in ipairs(frame.layerButtons) do
        button:SetShown(showingKeybinds)
    end
    frame.layoutButton:SetShown(showingKeybinds)
    for _, button in ipairs(frame.viewButtons) do
        updateControlButton(button, button.viewValue == activeView)
    end
    for _, button in ipairs(actionBarCategoryButtons) do
        updateControlButton(button, button.categoryValue == selectedActionBarCategory)
    end

    for index, layer in ipairs(LAYERS) do
        local button = frame.layerButtons[index]
        button.isSelected = selectedLayer == layer.value
        updateControlButton(button, button.isSelected)
    end

    for _, button in pairs(keyButtons) do
        updateKeyButton(button)
    end
    for _, button in pairs(mouseButtons) do
        updateKeyButton(button)
    end
end

local function createFrame()
    frame = createSurface(UIParent, 1000, 820, COLORS.window, COLORS.panelBorder)
    frame:SetSize(1000, 820)
    frame:SetPoint("CENTER")
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    frame:Hide()
    frame:SetFrameStrata("DIALOG")
    frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    frame.title:SetPoint("TOPLEFT", frame, "TOPLEFT", 22, -18)
    setText(frame.title, "BarScribe")
    setTextColor(frame.title, COLORS.foreground)

    local closeButton = CreateFrame("Button", nil, frame)
    closeButton:SetFrameLevel(frame:GetFrameLevel() + 2)
    closeButton:SetSize(30, 30)
    closeButton:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -14, -10)
    closeButton.surface = createButtonSurface(closeButton, COLORS.window, COLORS.window)
    closeButton.label = closeButton:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    closeButton.label:SetPoint("CENTER", closeButton, "CENTER", 0, 1)
    setText(closeButton.label, "x")
    setTextColor(closeButton.label, COLORS.muted)
    closeButton:SetScript("OnEnter", function(self)
        self.isHovered = true
        updateControlButton(self, false)
        setTextColor(self.label, COLORS.accent)
    end)
    closeButton:SetScript("OnLeave", function(self)
        self.isHovered = false
        updateControlButton(self, false)
        setTextColor(self.label, COLORS.muted)
    end)
    closeButton:SetScript("OnClick", function()
        frame:Hide()
    end)

    frame.header = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    frame.header:SetPoint("TOPLEFT", frame, "TOPLEFT", 22, -44)
    setText(frame.header, "CHARACTER BINDINGS  /  READ-ONLY OVERVIEW")
    setTextColor(frame.header, COLORS.muted)
    frame.status = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    frame.status:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -26, -36)
    setTextColor(frame.status, COLORS.accent)

    frame.viewButtons = {}
    for index, view in ipairs({
        { label = "Keybinds", value = "keybinds" },
        { label = "Action Bars", value = "actionbars" },
    }) do
        local button = CreateFrame("Button", nil, frame)
        button:SetFrameLevel(frame:GetFrameLevel() + 2)
        button:SetSize(112, 28)
        button:SetPoint("TOPLEFT", frame, "TOPLEFT", 300 + (index - 1) * 118, -14)
        button.surface = createButtonSurface(button, COLORS.key, COLORS.keyBorder)
        button.label = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        button.label:SetPoint("CENTER", button, "CENTER")
        setText(button.label, view.label)
        setTextColor(button.label, COLORS.foreground)
        local viewValue = view.value
        button.viewValue = viewValue
        button:SetScript("OnClick", function()
            activeView = viewValue
            render()
        end)
        button:SetScript("OnEnter", function(self)
            self.isHovered = true
            updateControlButton(self, self.viewValue == activeView)
        end)
        button:SetScript("OnLeave", function(self)
            self.isHovered = false
            updateControlButton(self, self.viewValue == activeView)
        end)
        frame.viewButtons[index] = button
    end

    frame.layerTitle = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.layerTitle:SetPoint("TOPLEFT", frame, "TOPLEFT", 20, -78)
    setText(frame.layerTitle, "MODIFIER")
    setTextColor(frame.layerTitle, COLORS.muted)

    frame.layerButtons = {}
    local x = 18
    for index, layer in ipairs(LAYERS) do
        local button = CreateFrame("Button", nil, frame)
        button:SetFrameLevel(frame:GetFrameLevel() + 2)
        button:EnableMouse(true)
        button:RegisterForClicks("LeftButtonUp")
        button:SetSize(index == 8 and 112 or 78, 28)
        button:SetPoint("TOPLEFT", frame, "TOPLEFT", x, -94)
        button.surface = createButtonSurface(button, COLORS.key, COLORS.keyBorder)
        button.label = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        button.label:SetPoint("CENTER", button, "CENTER")
        setText(button.label, layer.label)
        setTextColor(button.label, COLORS.foreground)
        local layerValue = layer.value
        button:SetScript("OnClick", function()
            selectedLayer = layerValue
            render()
        end)
        button:SetScript("OnEnter", function(self)
            self.isHovered = true
            updateControlButton(self, self.isSelected)
        end)
        button:SetScript("OnLeave", function(self)
            self.isHovered = false
            updateControlButton(self, self.isSelected)
        end)
        frame.layerButtons[index] = button
        x = x + button:GetWidth() + 3
    end

    frame.keyboardPanel = createPanel(frame, 960, 352)
    frame.keyboardPanel:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -132)
    local keyboardHint = frame.keyboardPanel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    keyboardHint:SetPoint("BOTTOMLEFT", frame.keyboardPanel, "BOTTOMLEFT", 16, 12)
    setText(keyboardHint, "Select a key to compare its binding across characters")
    setTextColor(keyboardHint, COLORS.muted)

    createKeyboard()
    for index, mouseKey in ipairs(MOUSE_BUTTONS) do
        local button = makeKeyButton(
            frame.keyboardPanel,
            mouseKey.token,
            mouseKey.label,
            12 + 15.7 * KEY_UNIT + (index - 1) * 48,
            10,
            46,
            43
        )
        button.keyName = mouseKey.name
        button.layoutToken = mouseKey.token
        mouseButtons[mouseKey.token] = button
    end

    frame.layoutButton = CreateFrame("Button", nil, frame)
    frame.layoutButton:SetFrameLevel(frame:GetFrameLevel() + 2)
    frame.layoutButton:EnableMouse(true)
    frame.layoutButton:RegisterForClicks("LeftButtonUp")
    frame.layoutButton:SetSize(126, 28)
    frame.layoutButton:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -20, -95)
    frame.layoutButton.surface = createButtonSurface(frame.layoutButton, COLORS.key, COLORS.keyBorder)
    frame.layoutButton.label = frame.layoutButton:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.layoutButton.label:SetPoint("CENTER", frame.layoutButton, "CENTER")
    setTextColor(frame.layoutButton.label, COLORS.foreground)
    frame.layoutButton:SetScript("OnEnter", function(self)
        self.isHovered = true
        updateControlButton(self, false)
    end)
    frame.layoutButton:SetScript("OnLeave", function(self)
        self.isHovered = false
        updateControlButton(self, false)
    end)
    frame.layoutButton:SetScript("OnClick", function()
        keyboardLayout = keyboardLayout == "QWERTY" and "QWERTZ" or "QWERTY"
        applyKeyboardLayout()
        render()
    end)
    applyKeyboardLayout()

    frame.characterPanel = createPanel(frame, 960, CHARACTER_PANEL_MIN_HEIGHT)
    frame.characterPanel:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -CHARACTER_PANEL_TOP)
    frame.selectionTitle = frame.characterPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    frame.selectionTitle:SetPoint("TOPLEFT", frame.characterPanel, "TOPLEFT", 18, -14)
    setTextColor(frame.selectionTitle, COLORS.foreground)
    frame.selectionSubtitle = frame.characterPanel:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    frame.selectionSubtitle:SetPoint("LEFT", frame.selectionTitle, "RIGHT", 12, 0)
    setTextColor(frame.selectionSubtitle, COLORS.accent)

    frame.characterScroll = CreateFrame("ScrollFrame", nil, frame.characterPanel)
    frame.characterScroll:SetPoint("TOPLEFT", frame.characterPanel, "TOPLEFT", 12, -48)
    frame.characterScroll:SetPoint("BOTTOMRIGHT", frame.characterPanel, "BOTTOMRIGHT", -12, 10)
    frame.characterScroll:EnableMouseWheel(true)
    frame.characterScroll:SetScript("OnMouseWheel", function(self, delta)
        local offset = self:GetVerticalScroll() - delta * CHARACTER_ROW_HEIGHT
        self:SetVerticalScroll(math.max(0, math.min(offset, self:GetVerticalScrollRange())))
    end)
    frame.characterContent = CreateFrame("Frame", nil, frame.characterScroll)
    frame.characterContent:SetWidth(900)
    frame.characterContent:SetHeight(1)
    frame.characterScroll:SetScrollChild(frame.characterContent)
    frame.characterEmpty = frame.characterPanel:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    frame.characterEmpty:SetPoint("CENTER", frame.characterPanel, "CENTER", 0, -12)
    setText(frame.characterEmpty, "Log in on a character to save its bindings here.")
    setTextColor(frame.characterEmpty, COLORS.muted)

    frame.actionBarPanel = createPanel(frame, 960, 672)
    frame.actionBarPanel:SetPoint("TOPLEFT", frame, "TOPLEFT", 14, -132)
    frame.actionBarPanel:Hide()

    local actionBarTitle = frame.actionBarPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    actionBarTitle:SetPoint("TOPLEFT", frame.actionBarPanel, "TOPLEFT", 16, -14)
    setText(actionBarTitle, "ACTION BAR TRACKER")
    setTextColor(actionBarTitle, COLORS.muted)

    frame.actionBarCharacterTitle = frame.actionBarPanel:CreateFontString(
        nil, "OVERLAY", "GameFontNormal")
    frame.actionBarCharacterTitle:SetPoint("TOPLEFT", frame.actionBarPanel, "TOPLEFT", 230, -15)
    setTextColor(frame.actionBarCharacterTitle, COLORS.foreground)

    frame.actionBarHint = frame.actionBarPanel:CreateFontString(
        nil, "OVERLAY", "GameFontDisableSmall")
    frame.actionBarHint:SetPoint("TOPLEFT", frame.actionBarPanel, "TOPLEFT", 230, -42)
    frame.actionBarHint:SetPoint("TOPRIGHT", frame.actionBarPanel, "TOPRIGHT", -16, -42)
    frame.actionBarHint:SetHeight(26)
    frame.actionBarHint:SetJustifyH("LEFT")
    frame.actionBarHint:SetWordWrap(true)
    setTextColor(frame.actionBarHint, COLORS.muted)

    for index, category in ipairs(ACTION_BAR_CATEGORIES) do
        local categoryValue = category.value
        local button = CreateFrame("Button", nil, frame.actionBarPanel)
        button:SetFrameLevel(frame.actionBarPanel:GetFrameLevel() + 2)
        button:SetSize(138, 24)
        button:SetPoint("TOPLEFT", frame.actionBarPanel, "TOPLEFT",
            230 + (index - 1) * 146, -74)
        button.surface = createButtonSurface(button, COLORS.key, COLORS.keyBorder)
        button.label = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        button.label:SetPoint("CENTER", button, "CENTER")
        setText(button.label, category.label)
        setTextColor(button.label, COLORS.foreground)
        button.categoryValue = categoryValue
        button:SetScript("OnClick", function()
            selectedActionBarCategory = categoryValue
            actionBarMessage = nil
            frame.actionBarScroll:SetVerticalScroll(0)
            render()
        end)
        button:SetScript("OnEnter", function(self)
            self.isHovered = true
            updateControlButton(self, self.categoryValue == selectedActionBarCategory)
        end)
        button:SetScript("OnLeave", function(self)
            self.isHovered = false
            updateControlButton(self, self.categoryValue == selectedActionBarCategory)
        end)
        actionBarCategoryButtons[index] = button
    end

    for index, mode in ipairs({
        { label = "Replace bar", value = "replace" },
        { label = "Fill empty", value = "fill" },
    }) do
        local modeValue = mode.value
        local button = CreateFrame("Button", nil, frame.actionBarPanel)
        button:SetFrameLevel(frame.actionBarPanel:GetFrameLevel() + 2)
        button:SetSize(96, 22)
        button:SetPoint("TOPLEFT", frame.actionBarPanel, "TOPLEFT", 230 + (index - 1) * 102, -104)
        button.surface = createButtonSurface(button, COLORS.key, COLORS.keyBorder)
        button.label = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        button.label:SetPoint("CENTER", button, "CENTER")
        setText(button.label, mode.label)
        setTextColor(button.label, COLORS.foreground)
        button.pasteMode = modeValue
        button:SetScript("OnClick", function()
            actionBarPasteMode = modeValue
            actionBarMessage = nil
            render()
        end)
        button:SetScript("OnEnter", function(self)
            self.isHovered = true
            updateControlButton(self, self.pasteMode == actionBarPasteMode)
        end)
        button:SetScript("OnLeave", function(self)
            self.isHovered = false
            updateControlButton(self, self.pasteMode == actionBarPasteMode)
        end)
        actionBarPasteModeButtons[index] = button
    end

    local undoButton = CreateFrame("Button", nil, frame.actionBarPanel)
    undoButton:SetFrameLevel(frame.actionBarPanel:GetFrameLevel() + 2)
    undoButton:SetSize(96, 22)
    undoButton:SetPoint("TOPLEFT", frame.actionBarPanel, "TOPLEFT", 434, -104)
    undoButton.surface = createButtonSurface(undoButton, COLORS.key, COLORS.keyBorder)
    undoButton.label = undoButton:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    undoButton.label:SetPoint("CENTER", undoButton, "CENTER")
    setText(undoButton.label, "Undo paste")
    undoButton:SetScript("OnClick", function()
        actionBarMessage = undoLastPaste()
        render()
    end)
    undoButton:SetScript("OnEnter", function(self)
        self.isHovered = true
        updateControlButton(self, false)
    end)
    undoButton:SetScript("OnLeave", function(self)
        self.isHovered = false
        render()
    end)
    frame.undoPasteButton = undoButton

    frame.actionBarCharacterScroll = CreateFrame("ScrollFrame", nil, frame.actionBarPanel)
    frame.actionBarCharacterScroll:SetPoint("TOPLEFT", frame.actionBarPanel, "TOPLEFT", 12, -42)
    frame.actionBarCharacterScroll:SetPoint("BOTTOMRIGHT", frame.actionBarPanel, "BOTTOMLEFT", 210, 12)
    frame.actionBarCharacterScroll:EnableMouseWheel(true)
    frame.actionBarCharacterScroll:SetScript("OnMouseWheel", function(self, delta)
        local offset = self:GetVerticalScroll() - delta * 42
        self:SetVerticalScroll(math.max(0, math.min(offset, self:GetVerticalScrollRange())))
    end)
    frame.actionBarCharacterContent = CreateFrame("Frame", nil, frame.actionBarCharacterScroll)
    frame.actionBarCharacterContent:SetWidth(194)
    frame.actionBarCharacterContent:SetHeight(1)
    frame.actionBarCharacterScroll:SetScrollChild(frame.actionBarCharacterContent)

    frame.actionBarCharacterEmpty = frame.actionBarPanel:CreateFontString(
        nil, "OVERLAY", "GameFontDisable")
    frame.actionBarCharacterEmpty:SetPoint("CENTER", frame.actionBarCharacterScroll, "CENTER")
    setText(frame.actionBarCharacterEmpty, "No characters saved yet.")
    setTextColor(frame.actionBarCharacterEmpty, COLORS.muted)

    frame.actionBarScroll = CreateFrame("ScrollFrame", nil, frame.actionBarPanel)
    frame.actionBarScroll:SetPoint("TOPLEFT", frame.actionBarPanel, "TOPLEFT", 222, -134)
    frame.actionBarScroll:SetPoint("BOTTOMRIGHT", frame.actionBarPanel, "BOTTOMRIGHT", -12, 12)
    frame.actionBarScroll:EnableMouseWheel(true)
    frame.actionBarScroll:SetScript("OnMouseWheel", function(self, delta)
        local offset = self:GetVerticalScroll() - delta * 72
        self:SetVerticalScroll(math.max(0, math.min(offset, self:GetVerticalScrollRange())))
    end)
    frame.actionBarContent = CreateFrame("Frame", nil, frame.actionBarScroll)
    frame.actionBarContent:SetWidth(710)
    frame.actionBarContent:SetHeight(15 * 74)
    frame.actionBarScroll:SetScrollChild(frame.actionBarContent)

    frame.actionBarEmpty = frame.actionBarPanel:CreateFontString(
        nil, "OVERLAY", "GameFontDisable")
    frame.actionBarEmpty:SetPoint("CENTER", frame.actionBarScroll, "CENTER")
    frame.actionBarEmpty:SetWidth(640)
    frame.actionBarEmpty:SetJustifyH("CENTER")
    setText(frame.actionBarEmpty,
        "This character has no saved action bar snapshot. Log in on it after installing this update.")
    setTextColor(frame.actionBarEmpty, COLORS.muted)

    for bar = 1, #ACTION_BARS do
        local barIndex = bar
        local heading = CreateFrame("Frame", nil, frame.actionBarContent)
        heading:SetSize(534, 24)
        heading.label = heading:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        heading.label:SetPoint("LEFT", heading, "LEFT", 8, 0)
        setText(heading.label, ACTION_BARS[barIndex].name)
        setTextColor(heading.label, COLORS.foreground)
        actionBarHeadings[barIndex] = heading

        local copyButton = CreateFrame("Button", nil, frame.actionBarContent)
        copyButton:SetSize(54, 18)
        copyButton:SetPoint("TOPLEFT", frame.actionBarContent, "TOPLEFT", 548, -((barIndex - 1) * 74))
        copyButton.surface = createButtonSurface(copyButton, COLORS.key, COLORS.keyBorder)
        copyButton.label = copyButton:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        copyButton.label:SetPoint("CENTER", copyButton, "CENTER")
        setText(copyButton.label, "COPY")
        setTextColor(copyButton.label, COLORS.foreground)
        copyButton:SetScript("OnClick", function()
            local characters = KeybindOverviewDB and KeybindOverviewDB.characters or {}
            local sourceCharacter = characters[selectedActionBarCharacter]
            if not sourceCharacter or not sourceCharacter.actionBar then
                actionBarMessage = "This character has no saved action bar to copy."
                render()
                return
            end
            local copiedActions = {}
            local sourceSlot = (barIndex - 1) * 12 + 1
            for _, action in ipairs(sourceCharacter.actionBar) do
                if action.slot >= sourceSlot and action.slot < sourceSlot + 12 then
                    copiedActions[action.slot - sourceSlot + 1] = action
                end
            end
            copiedActionBar = {
                characterKey = selectedActionBarCharacter,
                sourceBar = barIndex,
                sourceSlot = sourceSlot,
                actions = copiedActions,
            }
            actionBarMessage = "Copied " .. ACTION_BARS[barIndex].name
                .. " from " .. characterLabel(sourceCharacter) .. "."
            render()
        end)
        copyButton:SetScript("OnEnter", function(self)
            self.isHovered = true
            updateControlButton(self, false)
        end)
        copyButton:SetScript("OnLeave", function(self)
            self.isHovered = false
            updateControlButton(self, false)
        end)
        actionBarCopyButtons[barIndex] = copyButton

        local pasteButton = CreateFrame("Button", nil, frame.actionBarContent)
        pasteButton:SetSize(54, 18)
        pasteButton:SetPoint("TOPLEFT", frame.actionBarContent, "TOPLEFT", 608, -((barIndex - 1) * 74))
        pasteButton.surface = createButtonSurface(pasteButton, COLORS.key, COLORS.keyBorder)
        pasteButton.label = pasteButton:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        pasteButton.label:SetPoint("CENTER", pasteButton, "CENTER")
        setText(pasteButton.label, "PASTE")
        setTextColor(pasteButton.label, COLORS.foreground)
        pasteButton:SetScript("OnClick", function()
            actionBarMessage = pasteCopiedActionBar(barIndex)
            render()
        end)
        pasteButton:SetScript("OnEnter", function(self)
            self.isHovered = true
            updateControlButton(self, false)
        end)
        pasteButton:SetScript("OnLeave", function(self)
            self.isHovered = false
            updateControlButton(self, false)
        end)
        actionBarPasteButtons[barIndex] = pasteButton

        for index = 1, 12 do
            local slot = (barIndex - 1) * 12 + index
            local button = CreateFrame("Button", nil, frame.actionBarContent)
            button:SetSize(50, 46)
            button:SetPoint("TOPLEFT", frame.actionBarContent, "TOPLEFT", 8 + (index - 1) * 56,
                -((barIndex - 1) * 74 + 22))
            button.surface = createButtonSurface(button, COLORS.key, COLORS.keyBorder)
            button.icon = button:CreateTexture(nil, "ARTWORK")
            button.icon:SetSize(30, 30)
            button.icon:SetPoint("TOP", button, "TOP", 0, -3)
            button.slotLabel = button:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
            button.slotLabel:SetPoint("BOTTOM", button, "BOTTOM", 0, 2)
            button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
            button:SetScript("OnEnter", function(self)
                self.isHovered = true
                updateActionBarSlotButton(self)
                if self.action then
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    GameTooltip:AddLine(self.action.name or self.action.type, 1, 1, 1)
                    local actionBar, _, buttonPosition = actionBarForSlot(self.action.slot)
                    GameTooltip:AddLine(actionBar.name .. ", button " .. buttonPosition
                        .. " (" .. self.action.type .. ")",
                        0.7, 0.7, 0.7)
                    if self.action.id then
                        GameTooltip:AddLine("ID: " .. self.action.id, 0.7, 0.7, 0.7)
                    end
                    sizeTooltipToContent()
                else
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    local actionBar, _, buttonPosition = actionBarForSlot(self.slot)
                    GameTooltip:AddLine("Empty " .. actionBar.name .. ", button " .. buttonPosition,
                        0.7, 0.7, 0.7)
                    sizeTooltipToContent()
                end
                GameTooltip:Show()
            end)
            button:SetScript("OnClick", function(self, mouseButton)
                if mouseButton == "RightButton" then
                    selectedActionBarSlot = nil
                    actionBarMessage = nil
                    render()
                    return
                end
                if selectedActionBarCharacter ~= getCharacterKey() then
                    actionBarMessage = "Only your currently logged-in character's action bars can be edited."
                    render()
                    return
                end
                if InCombatLockdown and InCombatLockdown() then
                    actionBarMessage = "Action bar editing is unavailable during combat."
                    render()
                    return
                end
                if not PickupAction or not PlaceAction then
                    actionBarMessage = "This client does not support moving actions through the addon."
                    render()
                    return
                end
                if not selectedActionBarSlot then
                    if not GetActionInfo(self.slot) then
                        actionBarMessage = "Select an occupied slot first."
                    else
                        selectedActionBarSlot = self.slot
                        actionBarMessage = nil
                    end
                    render()
                    return
                end
                if self.slot == selectedActionBarSlot then
                    selectedActionBarSlot = nil
                    actionBarMessage = nil
                    render()
                    return
                end
                if GetActionInfo(self.slot) then
                    local bar, _, button = actionBarForSlot(self.slot)
                    actionBarMessage = bar.name .. ", button " .. button
                        .. " is occupied. Choose an empty button."
                    render()
                    return
                end
                if not GetActionInfo(selectedActionBarSlot) then
                    selectedActionBarSlot = nil
                    actionBarMessage = "The selected action is no longer in that slot. Select it again."
                    render()
                    return
                end

                local sourceSlot = selectedActionBarSlot
                PickupAction(sourceSlot)
                PlaceAction(self.slot)
                if not GetActionInfo(self.slot) then
                    if not GetActionInfo(sourceSlot) then
                        PlaceAction(sourceSlot)
                    end
                    local restored = GetActionInfo(sourceSlot) ~= nil
                    selectedActionBarSlot = nil
                    actionBarMessage = restored
                        and "Move failed. The action was returned to its original slot."
                        or "Move failed. Check your cursor; the action may still be picked up."
                    captureBindings()
                    render()
                    return
                end
                selectedActionBarSlot = nil
                local destinationBar, _, destinationButton = actionBarForSlot(self.slot)
                actionBarMessage = "Moved action to " .. destinationBar.name
                    .. ", button " .. destinationButton .. "."
                captureBindings()
                render()
            end)
            button:SetScript("OnLeave", function(self)
                self.isHovered = false
                updateActionBarSlotButton(self)
                GameTooltip_Hide()
            end)
            button.slot = slot
            actionBarSlotButtons[slot] = button
        end
    end

    frame:SetScript("OnShow", render)
end

local function toggleFrame()
    if not updatesAllowed() then
        return
    end
    if not frame then
        createFrame()
    end
    if frame:IsShown() then
        frame:Hide()
    else
        render()
        frame:Show()
    end
end

SLASH_BARSCRIBE1 = "/barscribe"
SLASH_BARSCRIBE2 = "/keybinds"
SLASH_BARSCRIBE3 = "/kbo"
SlashCmdList.BARSCRIBE = toggleFrame

local events = CreateFrame("Frame")
local updatesSuspended = false
local actionBarRefreshPending = false

local function suspendUpdates()
    if updatesSuspended then
        return
    end
    updatesSuspended = true
    selectedActionBarSlot = nil
    actionBarMessage = nil
    events:UnregisterEvent("PLAYER_LOGIN")
    events:UnregisterEvent("UPDATE_BINDINGS")
    events:UnregisterEvent("ACTIONBAR_SLOT_CHANGED")
    events:UnregisterEvent("ACTIONBAR_PAGE_CHANGED")
    if frame then
        frame:Hide()
    end
end

local function resumeUpdates()
    updatesSuspended = false
    events:RegisterEvent("PLAYER_LOGIN")
    events:RegisterEvent("UPDATE_BINDINGS")
    events:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
    events:RegisterEvent("ACTIONBAR_PAGE_CHANGED")
    captureBindings(true)
    if frame and frame:IsShown() and activeView == "actionbars" then
        render()
    end
end

local function updateSuspensionState()
    if updatesAllowed() then
        if updatesSuspended then
            resumeUpdates()
        end
    else
        suspendUpdates()
    end
end

local function scheduleActionBarRefresh()
    if actionBarRefreshPending then
        return
    end
    actionBarRefreshPending = true
    C_Timer.After(0.2, function()
        actionBarRefreshPending = false
        if not updatesAllowed() then
            updateSuspensionState()
            return
        end
        if updatesSuspended then
            return
        end
        captureCurrentActionBar()
        if frame and frame:IsShown() and activeView == "actionbars" then
            render()
        end
    end)
end

events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("UPDATE_BINDINGS")
events:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
events:RegisterEvent("ACTIONBAR_PAGE_CHANGED")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("ZONE_CHANGED_NEW_AREA")
events:RegisterEvent("PLAYER_UPDATE_RESTING")
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_REGEN_ENABLED"
        or event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA"
        or event == "PLAYER_UPDATE_RESTING" then
        updateSuspensionState()
        return
    end
    if not updatesAllowed() then
        updateSuspensionState()
        return
    end
    if updatesSuspended then
        return
    end
    if event == "ACTIONBAR_SLOT_CHANGED" or event == "ACTIONBAR_PAGE_CHANGED" then
        scheduleActionBarRefresh()
        return
    end
    if event == "PLAYER_LOGIN" then
        captureBindings(true)
    elseif event == "UPDATE_BINDINGS" then
        captureBindings(false)
    end
    if frame and frame:IsShown() then
        render()
    end
end)

updateSuspensionState()
