-- What is saved: the keybindings and action bars of every character. Also copies
-- bars between them. Nothing in this file draws anything.
local _, ns = ...

local NOT_ASSIGNED_ICON = "Interface/Icons/INV_Misc_QuestionMark"
local QUESTION_MARK_ID = 134400

local copiedActionBar
local lastActionBarPaste
local getBindingDetails
local captureActionBar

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

-- "Name – Realm", for messages
local function characterLabel(character)
    return (character.name or "Unknown") .. " – " .. (character.realm or "Unknown realm")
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

-- Named as in the game's own settings
local ACTION_BARS = {
    { name = "Action Bar 1", category = "bars", keys = "ACTIONBUTTON" },
    { name = "Bar 1, page 2", category = "bars" },
    { name = "Action Bar 4", category = "bars", keys = "MULTIACTIONBAR3BUTTON" },
    { name = "Action Bar 5", category = "bars", keys = "MULTIACTIONBAR4BUTTON" },
    { name = "Action Bar 3", category = "bars", keys = "MULTIACTIONBAR2BUTTON" },
    { name = "Action Bar 2", category = "bars", keys = "MULTIACTIONBAR1BUTTON" },
    -- These take the place of Action Bar 1, so its keys press them.
    { name = "Stance 1", category = "stances", keys = "ACTIONBUTTON" },
    { name = "Stance 2", category = "stances", keys = "ACTIONBUTTON" },
    { name = "Stance 3", category = "stances", keys = "ACTIONBUTTON" },
    { name = "Stance 4", category = "stances", keys = "ACTIONBUTTON" },
    { name = "Skyriding", category = "other", keys = "ACTIONBUTTON" },
    { name = "Unused slots", category = "other" },
    { name = "Action Bar 6", category = "bars", keys = "MULTIACTIONBAR5BUTTON" },
    { name = "Action Bar 7", category = "bars", keys = "MULTIACTIONBAR6BUTTON" },
    { name = "Action Bar 8", category = "bars", keys = "MULTIACTIONBAR7BUTTON" },
}
ns.ACTION_BARS = ACTION_BARS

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

function captureActionBar()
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
    if ns.selectedCharacter ~= getCharacterKey() then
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
    local result = applyActionsToBar(destinationBar, copiedActionBar.actions, ns.settings.pasteMode)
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

function getBindingDetails(command)
    local slot = actionButtonSlot(command)
    local name = slot and actionNameFromSlot(slot)
    local icon = getBindingIcon(command, slot)
    return name or friendlyCommandName(command), icon
end

-------------------------------------------------------------------------------
-- What the window reads
-------------------------------------------------------------------------------

-- Some icons were not loaded yet when the action was saved.
local function actionIcon(action)
    if action.icon then
        return action.icon
    end
    local id = action.id
    if action.type == "spell" or action.type == "companion" then
        return id and C_Spell.GetSpellTexture(id) or QUESTION_MARK_ID
    elseif action.type == "item" then
        return id and C_Item.GetItemIconByID(id) or QUESTION_MARK_ID
    elseif action.type == "summonmount" and id and id ~= RANDOM_FAVORITE_MOUNT then
        local _, _, icon = C_MountJournal.GetMountInfoByID(id)
        return icon or QUESTION_MARK_ID
    end
    return action.macroIcon or QUESTION_MARK_ID
end

local function actionsBySlot(character)
    local actions = {}
    for _, action in ipairs(character.actionBar or {}) do
        actions[action.slot] = action
    end
    return actions
end

-- What one binding does: { name, icon, isAction, isEmpty, command }. isAction means that it
-- uses an ability, item or macro, and not a command of the game's interface.
local function bindingEntry(binding, character, actions)
    local command = binding.command or ""
    local bar, button = command:match("^(MULTIACTIONBAR%d+)BUTTON(%d+)$")
    button = button or command:match("^ACTIONBUTTON(%d+)$")
    local offset = bar and ACTIONBAR_OFFSETS[bar] or not bar and 0
    if button and offset then
        local slot = offset + tonumber(button)
        local action = actions[slot]
        if action then
            return { name = action.name, icon = actionIcon(action), isAction = true }
        elseif character.actionBar or binding.icon == NOT_ASSIGNED_ICON then
            local definition, _, position = actionBarForSlot(slot)
            return { name = definition.name .. ", button " .. position .. " (empty)", isEmpty = true }
        end
        return { name = binding.action or command, icon = binding.icon, isAction = true }
    end
    -- Bound directly, without a button on a bar
    local kind, target = command:match("^(%u+) (.+)$")
    if kind == "SPELL" then
        return { name = target, icon = C_Spell.GetSpellTexture(target) or QUESTION_MARK_ID, isAction = true }
    elseif kind == "ITEM" then
        local id = tonumber(target:match("^item:(%d+)"))
        local name = id and C_Item.GetItemNameByID(id) or target
        return { name = name, icon = C_Item.GetItemIconByID(id or target) or QUESTION_MARK_ID, isAction = true }
    elseif kind == "MACRO" then
        local _, icon = GetMacroInfo(target)
        return { name = target, icon = icon or QUESTION_MARK_ID, isAction = true }
    end
    return { name = binding.action or friendlyCommandName(command), command = command }
end

local function entryRank(entry)
    return entry.isAction and 1 or entry.isEmpty and 3 or 2
end

-- layer -> key -> entries, abilities first. Kept until the character is saved again.
local bindingIndexes = setmetatable({}, { __mode = "k" })

local function getBindingIndex(character)
    local cached = bindingIndexes[character]
    if cached and cached.bindings == character.bindings and cached.actionBar == character.actionBar then
        return cached.index
    end
    local index, actions = {}, actionsBySlot(character)
    for _, binding in ipairs(character.bindings or {}) do
        local entry = bindingEntry(binding, character, actions)
        for _, key in ipairs(binding.keys or {}) do
            local layer, baseKey = splitBindingKey(key)
            index[layer] = index[layer] or {}
            local entries = index[layer][baseKey] or {}
            index[layer][baseKey] = entries
            local position = #entries + 1
            while position > 1 and entryRank(entries[position - 1]) > entryRank(entry) do
                position = position - 1
            end
            table.insert(entries, position, entry)
        end
    end
    bindingIndexes[character] = {
        bindings = character.bindings, actionBar = character.actionBar, index = index,
    }
    return index
end

-- The entries on a key, the most important first, or nil
function ns.EntriesForKey(character, layer, key)
    local keys = getBindingIndex(character)[layer]
    return keys and keys[key]
end

function ns.KeysOnLayer(character, layer)
    return getBindingIndex(character)[layer] or {}
end

local SHORT_KEYS = {
    MOUSEWHEELUP = "WU", MOUSEWHEELDOWN = "WD", PAGEUP = "PU", PAGEDOWN = "PD",
    INSERT = "Ins", DELETE = "Del", HOME = "Hm", END = "End", SPACE = "Sp",
    BACKSPACE = "Bs", CAPSLOCK = "Cap", ESCAPE = "Esc", ENTER = "Ent", TAB = "Tab",
    UP = "Up", DOWN = "Dn", LEFT = "Lt", RIGHT = "Rt", NUMLOCK = "NL",
    NUMPADDIVIDE = "N/", NUMPADMULTIPLY = "N*", NUMPADMINUS = "N-", NUMPADPLUS = "N+",
    NUMPADDECIMAL = "N.",
}

-- "ALT-SHIFT-Q" becomes "asQ", short enough for the corner of a button
local function shortKey(key)
    local layer, baseKey = splitBindingKey(key)
    local prefix = ""
    for modifier in layer:gmatch("%a+") do
        prefix = prefix .. modifier:sub(1, 1):lower()
    end
    local short = SHORT_KEYS[baseKey] or baseKey:gsub("^NUMPAD", "N"):gsub("^BUTTON", "M")
    return prefix .. short
end

local function longKey(key)
    local layer, baseKey = splitBindingKey(key)
    local prefix = ""
    for modifier in layer:gmatch("%a+") do
        prefix = prefix .. modifier:sub(1, 1) .. modifier:sub(2):lower() .. "+"
    end
    return prefix .. bindingDisplayName(baseKey)
end

-- command -> its keys
function ns.KeysByCommand(character)
    local keys = {}
    for _, binding in ipairs(character.bindings or {}) do
        keys[binding.command or ""] = binding.keys
    end
    return keys
end

function ns.Characters()
    return KeybindOverviewDB and KeybindOverviewDB.characters or {}
end

function ns.CopyBar(bar)
    local source = ns.Characters()[ns.selectedCharacter]
    if not source or not source.actionBar then
        return "This character has no saved action bar to copy."
    end
    local actions, firstSlot = {}, (bar - 1) * 12 + 1
    for _, action in ipairs(source.actionBar) do
        if action.slot >= firstSlot and action.slot < firstSlot + 12 then
            actions[action.slot - firstSlot + 1] = action
        end
    end
    copiedActionBar = { actions = actions, bar = bar, from = characterLabel(source) }
    return "Copied " .. ACTION_BARS[bar].name .. " from " .. characterLabel(source) .. "."
end

-- The name of the copied bar and its character, or nil
function ns.CopiedBar()
    if copiedActionBar then
        return ACTION_BARS[copiedActionBar.bar].name, copiedActionBar.from
    end
end

function ns.CanUndoPaste()
    return lastActionBarPaste ~= nil
end

function ns.RemoveCharacter(characterKey)
    local characters = ns.Characters()
    local message = "Removed " .. characterLabel(characters[characterKey]) .. "."
    characters[characterKey] = nil
    return message
end

local DEFAULT_SETTINGS = {
    tab = "keybinds", -- or "actionbars"
    keybindsView = "keyboard", -- or "grid"
    keyboardLayout = "QWERTZ",
    barCategory = "bars",
    pasteMode = "replace",
    matchEllesmereUI = true,
    -- gridKeys: the keys you picked for the grid. Missing = the most used ones.
}

function ns.LoadSettings()
    KeybindOverviewDB = KeybindOverviewDB or { version = DATABASE_VERSION }
    KeybindOverviewDB.characters = KeybindOverviewDB.characters or {}
    KeybindOverviewDB.settings = KeybindOverviewDB.settings or {}
    ns.settings = KeybindOverviewDB.settings
    for name, value in pairs(DEFAULT_SETTINGS) do
        if ns.settings[name] == nil then
            ns.settings[name] = value
        end
    end
    -- The angle is in degrees, counterclockwise from the right.
    ns.settings.minimap = ns.settings.minimap or { shown = true, angle = 205 }
end

ns.GetCharacterKey = getCharacterKey
ns.UpdatesAllowed = updatesAllowed
ns.CaptureBindings = captureBindings
ns.CaptureCurrentActionBar = captureCurrentActionBar
ns.SortedCharacterKeys = sortedCharacterKeys
ns.ActionBarForSlot = actionBarForSlot
ns.ActionsBySlot = actionsBySlot
ns.ActionIcon = actionIcon
ns.PasteBar = pasteCopiedActionBar
ns.UndoPaste = undoLastPaste
ns.ShortKey = shortKey
ns.LongKey = longKey
