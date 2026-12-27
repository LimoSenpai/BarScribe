-- The Keybinds tab: one character's keyboard with the chosen key on every
-- character beside it, or a grid of all characters and the keys you use.
local _, ns = ...

local UI, COLORS = ns.UI, ns.COLORS

local MOUSE_BUTTONS = {
    { token = "BUTTON1", label = "Left" }, { token = "BUTTON2", label = "Right" },
    { token = "BUTTON3", label = "Mid" }, { token = "BUTTON4", label = "M4" },
    { token = "BUTTON5", label = "M5" }, { token = "MOUSEWHEELUP", label = "Up" },
    { token = "MOUSEWHEELDOWN", label = "Down" },
}

local LAYERS = {
    { label = "No modifier", value = "" },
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
        { token = "PAGEUP", label = "PgUp", x = 17.7 },
        { token = "NUMLOCK", label = "Num", x = 19.2 }, { token = "NUMPADDIVIDE", label = "/", x = 20.2 },
        { token = "NUMPADMULTIPLY", label = "*", x = 21.2 }, { token = "NUMPADMINUS", label = "-", x = 22.2 },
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
        { token = "PAGEDOWN", label = "PgDn", x = 17.7 },
        { token = "NUMPAD7", label = "7", x = 19.2 }, { token = "NUMPAD8", label = "8", x = 20.2 },
        { token = "NUMPAD9", label = "9", x = 21.2 }, { token = "NUMPADPLUS", label = "+", x = 22.2 },
    },
    {
        { token = "CAPSLOCK", label = "Caps", x = 0, width = 1.8 }, { token = "A", label = "A", x = 1.9 },
        { token = "S", label = "S", x = 2.9 }, { token = "D", label = "D", x = 3.9 },
        { token = "F", label = "F", x = 4.9 }, { token = "G", label = "G", x = 5.9 },
        { token = "H", label = "H", x = 6.9 }, { token = "J", label = "J", x = 7.9 },
        { token = "K", label = "K", x = 8.9 }, { token = "L", label = "L", x = 9.9 },
        { token = ";", label = ";", x = 10.9, qwertz = "Ö" }, { token = "'", label = "'", x = 11.9, qwertz = "Ä" },
        { token = "ENTER", label = "Enter", x = 12.9, width = 1.8 },
        { token = "NUMPAD4", label = "4", x = 19.2 }, { token = "NUMPAD5", label = "5", x = 20.2 },
        { token = "NUMPAD6", label = "6", x = 21.2 },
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
        { token = "NUMPAD1", label = "1", x = 19.2 }, { token = "NUMPAD2", label = "2", x = 20.2 },
        { token = "NUMPAD3", label = "3", x = 21.2 },
    },
    {
        { token = "LCTRL", label = "Ctrl", x = 0, width = 1.7 }, { token = "LALT", label = "Alt", x = 1.8, width = 1.5 },
        { token = "SPACE", label = "Space", x = 3.4, width = 6.2 },
        { token = "RALT", label = "Alt", x = 9.7, width = 1.5 }, { token = "RCTRL", label = "Ctrl", x = 11.3, width = 1.7 },
        { token = "LEFT", label = "Left", x = 15.7 }, { token = "DOWN", label = "Down", x = 16.7 },
        { token = "RIGHT", label = "Right", x = 17.7 },
        { token = "NUMPAD0", label = "0", x = 19.2, width = 2 }, { token = "NUMPADDECIMAL", label = ".", x = 21.2 },
    },
}

local UNIT, KEY_HEIGHT = 43, 40 -- From one key to the next, and the key itself
local LOWER_ROWS = 6 * UNIT + 32 -- The mouse, navigation keys and number pad are below the letters
local NAVIGATION_X, NUMPAD_X = 5.6, 10.4 -- In key units
local KEYBOARD_WIDTH, BOX_GAP = 672, 8
local SIDE_ROW, GRID_ROW, GRID_COLUMN, GRID_KEYS = 36, 32, 39, 20

-- What fits on a key, for commands that have no icon
local SHORT_NAMES = {
    MOVEFORWARD = "Fwd", MOVEBACKWARD = "Back", TURNLEFT = "Left", TURNRIGHT = "Right",
    STRAFELEFT = "Left", STRAFERIGHT = "Right", JUMP = "Jump", TOGGLEAUTORUN = "Run",
    TOGGLERUN = "Walk", TOGGLEGAMEMENU = "Menu", TOGGLEWORLDMAP = "Map", TOGGLEQUESTLOG = "Quests",
    TOGGLESPELLBOOK = "Spells", TOGGLETALENTS = "Talents", TOGGLEACHIEVEMENT = "Achv",
    TOGGLECHARACTER0 = "Char", TOGGLECHARACTER2 = "Rep", TOGGLECHARACTER4 = "Curr",
    TOGGLEGUILDTAB = "Guild", TOGGLESOCIAL = "Social", TOGGLEGROUPFINDER = "Group", TOGGLELFG = "Group",
    TOGGLECOLLECTIONS = "Coll", TOGGLEPROFESSIONBOOK = "Prof", TOGGLEENCOUNTERJOURNAL = "Guide",
    TOGGLEBACKPACK = "Bag", OPENALLBAGS = "Bags", TOGGLECHARACTER3 = "Pet",
    TARGETNEARESTENEMY = "Target", TARGETNEARESTFRIEND = "Friend", INTERACTTARGET = "Use",
    OPENCHAT = "Chat", OPENCHATSLASH = "Chat", REPLY = "Reply", CHATPAGEUP = "Chat", CHATPAGEDOWN = "Chat",
    CAMERAZOOMIN = "Zoom", CAMERAZOOMOUT = "Zoom", MINIMAPZOOMIN = "Zoom", MINIMAPZOOMOUT = "Zoom",
    NAMEPLATES = "Plates", SCREENSHOT = "Photo", TOGGLEUI = "Hide UI", TOGGLESHEATH = "Sheath",
    SITORSTAND = "Sit", EXTRAACTIONBUTTON1 = "Extra", TOGGLEPINGLISTENER = "Ping",
    TOGGLEHOUSINGDASHBOARD = "Housing",
}

local view -- The frames of this tab, once made
local layer, selectedKey = "", "Q"
local choosingKeys = false
local keyOrder = {} -- token -> its place on the keyboard

do
    local place = 0
    local function add(token)
        if token and not keyOrder[token] then
            place = place + 1
            keyOrder[token] = place
        end
    end
    for _, row in ipairs(KEY_ROWS) do
        for _, key in ipairs(row) do
            add(key.token)
            add(key.qwertz)
        end
    end
    for _, key in ipairs(MOUSE_BUTTONS) do
        add(key.token)
    end
end

local function keyName(key)
    return ns.LongKey(layer == "" and key or layer .. "-" .. key)
end

local function shortName(entry)
    if entry.isEmpty then
        return "empty"
    end
    return SHORT_NAMES[entry.command] or entry.name:match("^%S+") or ""
end

-- Shrinks a name to fit its key. A very long one is also cut off, so that it
-- never runs over the next key.
local MIN_NAME_SCALE = 0.65

local function fitName(text, name, width)
    text:SetText(name)
    text:SetTextScale(1)
    while #name > 1 and text:GetUnboundedStringWidth() * MIN_NAME_SCALE > width do
        -- A whole character, which can be more than one byte
        name = name:gsub("[%z\1-\127\194-\244][\128-\191]*$", "")
        text:SetText(name .. "..")
    end
    UI.Fit(text, width)
end

local function showEntries(owner, title, entries)
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:SetText(title, 1, 1, 1)
    for _, entry in ipairs(entries or {}) do
        GameTooltip:AddLine(entry.name)
    end
    if not entries then
        GameTooltip:AddLine("Nothing on this key", unpack(COLORS.gray))
    end
    GameTooltip:Show()
end

-------------------------------------------------------------------------------
-- The keys of the grid
-------------------------------------------------------------------------------

-- The keys with an ability on the most characters
local function mostUsedKeys(limit)
    local count, keys = {}, {}
    for _, character in pairs(ns.Characters()) do
        for key, entries in pairs(ns.KeysOnLayer(character, layer)) do
            if entries[1].isAction and keyOrder[key] then
                if not count[key] then
                    table.insert(keys, key)
                end
                count[key] = (count[key] or 0) + 1
            end
        end
    end
    table.sort(keys, function(left, right)
        if count[left] ~= count[right] then
            return count[left] > count[right]
        end
        return keyOrder[left] < keyOrder[right]
    end)
    for index = #keys, limit + 1, -1 do
        keys[index] = nil
    end
    return keys
end

local function gridKeys(limit)
    local keys = {}
    if ns.settings.gridKeys then
        for key in pairs(ns.settings.gridKeys) do
            table.insert(keys, key)
        end
    else
        keys = mostUsedKeys(limit)
    end
    table.sort(keys, function(left, right)
        return (keyOrder[left] or 0) < (keyOrder[right] or 0)
    end)
    for index = #keys, limit + 1, -1 do
        keys[index] = nil
    end
    return keys
end

local function chosenCount()
    local count = 0
    for _ in pairs(ns.settings.gridKeys or {}) do
        count = count + 1
    end
    return count
end

local function toggleGridKey(key)
    local chosen = ns.settings.gridKeys
    if chosen[key] then
        chosen[key] = nil
    elseif chosenCount() < GRID_KEYS then
        chosen[key] = true
    end
end

local function startChoosing()
    if not ns.settings.gridKeys then
        ns.settings.gridKeys = {}
        for _, key in ipairs(mostUsedKeys(GRID_KEYS)) do
            ns.settings.gridKeys[key] = true
        end
    end
    choosingKeys = true
    ns.Refresh()
end

-------------------------------------------------------------------------------
-- Keyboard
-------------------------------------------------------------------------------

local function paintKey(button)
    local entry = button.entries and button.entries[1]
    if choosingKeys then
        button:SetState(ns.settings.gridKeys[button.token] and "selected" or button.isHovered and "hover"
            or entry and "filled" or "empty")
    else
        button:SetState(button.token == selectedKey and "selected" or button.isHovered and "hover"
            or entry and "filled" or "empty")
    end
end

local function createKey(parent, key, x, y, width)
    local button = UI.Cell(parent, width, KEY_HEIGHT)
    button:SetPoint("TOPLEFT", x, -y)
    button.icon:SetSize(KEY_HEIGHT - 2, KEY_HEIGHT - 2)
    button.icon:SetPoint("LEFT", 1, 0)
    button.key = key
    button.corner:SetPoint("TOPLEFT", 3, -3)
    button.name = UI.Text(button.top, "GameFontHighlightSmall", "CENTER")
    button.name:SetPoint("BOTTOM", 0, 4)
    button:SetScript("OnEnter", function(self)
        self.isHovered = true
        paintKey(self)
        showEntries(self, keyName(self.token), self.entries)
    end)
    button:SetScript("OnLeave", function(self)
        self.isHovered = false
        paintKey(self)
        GameTooltip_Hide()
    end)
    button:SetScript("OnClick", function(self)
        if choosingKeys then
            toggleGridKey(self.token)
        else
            selectedKey = self.token
        end
        ns.Refresh()
    end)
    table.insert(view.keys, button)
end

local function createKeyboard(parent)
    local pane = UI.Pane(parent)
    pane:SetPoint("TOPLEFT")
    pane:SetPoint("BOTTOMLEFT")
    pane:SetWidth(KEYBOARD_WIDTH)
    pane.title = UI.Header(pane)

    local map = CreateFrame("Frame", nil, pane)
    map:SetPoint("TOPLEFT", 14, -36)
    map:SetSize(644, LOWER_ROWS + 5 * UNIT)
    for rowIndex, row in ipairs(KEY_ROWS) do
        for _, key in ipairs(row) do
            local x, y = key.x, (rowIndex - 1) * UNIT + (rowIndex > 1 and 6 or 0)
            if key.x >= 19 then
                x, y = key.x - 19.2 + NUMPAD_X, LOWER_ROWS + (rowIndex - 2) * UNIT
            elseif key.x >= 15.7 then
                -- There is a gap between Page Down and the arrows on a keyboard. Close it.
                x = key.x - 15.7 + NAVIGATION_X
                y = LOWER_ROWS + (rowIndex > 3 and rowIndex - 3 or rowIndex - 2) * UNIT
            end
            createKey(map, key, x * UNIT, y, (key.width or 1) * UNIT - 3)
        end
    end
    for index, key in ipairs(MOUSE_BUTTONS) do
        createKey(map, key, (index - 1) % 4 * UNIT, LOWER_ROWS + math.floor((index - 1) / 4) * UNIT, UNIT - 3)
    end
    for label, x in pairs({ Mouse = 0, Navigation = NAVIGATION_X, ["Number pad"] = NUMPAD_X }) do
        local text = UI.Text(map, "GameFontHighlightSmall")
        text:SetPoint("BOTTOMLEFT", map, "TOPLEFT", x * UNIT, -LOWER_ROWS + 4)
        text:SetText(label)
        UI.Color(text, COLORS.gray)
    end
    return pane
end

local function refreshKeyboard(character)
    view.keyboard.title:SetText(choosingKeys and "Click the keys you want in the grid"
        or character and UI.CharacterName(character) or "")
    local isQwertz = ns.settings.keyboardLayout == "QWERTZ"
    for _, button in ipairs(view.keys) do
        local key = button.key
        button.token = isQwertz and key.qwertz or key.token
        button.entries = character and ns.EntriesForKey(character, layer, button.token)
        local entry = button.entries and button.entries[1]
        button.icon:SetTexture(entry and entry.icon)
        button.icon:SetShown(entry ~= nil and entry.icon ~= nil)
        button.corner:SetText(isQwertz and key.qwertz or key.label)
        UI.Color(button.corner, entry and COLORS.white or COLORS.dim)
        UI.Fit(button.corner, button:GetWidth() - 6)
        UI.Color(button.name, COLORS.gray)
        fitName(button.name, entry and not entry.icon and shortName(entry) or "", button:GetWidth() - 4)
        button:SetShown(isQwertz or not key.qwertzOnly)
        paintKey(button)
    end
end

-------------------------------------------------------------------------------
-- The chosen key on every character
-------------------------------------------------------------------------------

local function createSide(parent)
    local pane = UI.Pane(parent)
    pane:SetPoint("TOPLEFT", view.keyboard, "TOPRIGHT", BOX_GAP, 0)
    pane:SetPoint("BOTTOMRIGHT")
    pane.title = UI.Header(pane)
    pane.scroll = UI.Scroll(pane, UI.PAGE_WIDTH - KEYBOARD_WIDTH - BOX_GAP)
    pane.rows = {}
    return pane
end

local function createSideRow(index)
    local row = UI.Row(view.side.scroll.content, SIDE_ROW, index)
    row.icon = UI.Icon(row, 26)
    row.icon:SetPoint("LEFT", 9, 0)
    row.name = UI.Text(row, "GameFontHighlight")
    row.name:SetPoint("TOPLEFT", 44, -4)
    row.action = UI.Text(row, "GameFontHighlightSmall")
    row.action:SetPoint("BOTTOMLEFT", 44, 5)
    row.action:SetPoint("BOTTOMRIGHT", -6, 5)
    row:SetScript("OnEnter", function(self)
        showEntries(self, keyName(selectedKey), self.entries)
    end)
    row:SetScript("OnLeave", GameTooltip_Hide)
    row:SetScript("OnClick", function(self)
        ns.SelectCharacter(self.characterKey)
    end)
    return row
end

local function refreshSide(order, characters)
    local side = view.side
    side.scroll:SetContentHeight(#order * SIDE_ROW)
    side.title:SetText(UI.Accented(keyName(selectedKey)) .. " on every character")
    for index, characterKey in ipairs(order) do
        local row = side.rows[index] or createSideRow(index)
        side.rows[index] = row
        local character = characters[characterKey]
        local entries = ns.EntriesForKey(character, layer, selectedKey)
        local entry = entries and entries[1]
        row.characterKey, row.entries = characterKey, entries
        row.icon:SetTexture(entry and entry.icon)
        row.icon:SetShown(entry ~= nil and entry.icon ~= nil)
        row.name:SetText(UI.CharacterName(character))
        UI.Fit(row.name, side.scroll:GetContentWidth() - 48)
        row.action:SetText(entry and entry.name or "Nothing on this key")
        UI.Color(row.action, entry and COLORS.white or COLORS.dim)
        row.selected:SetShown(characterKey == ns.selectedCharacter)
        row:Show()
    end
    for index = #order + 1, #side.rows do
        side.rows[index]:Hide()
    end
end

-------------------------------------------------------------------------------
-- Choosing the keys of the grid
-------------------------------------------------------------------------------

local function createChooser(parent)
    local pane = UI.Pane(parent)
    pane:SetAllPoints(view.side)
    UI.Header(pane):SetText("Keys in the grid")
    pane.count = UI.Text(pane, "GameFontHighlight")
    pane.count:SetPoint("TOPLEFT", 12, -42)
    local help = UI.Text(pane, "GameFontHighlightSmall")
    help:SetPoint("TOPLEFT", 12, -64)
    help:SetPoint("TOPRIGHT", -12, -64)
    help:SetWordWrap(true)
    help:SetText("The keys you choose are used with every modifier. Most used keys picks them for you again, for each modifier.")
    UI.Color(help, COLORS.gray)
    local done = UI.Button(pane, "Done", 90, function()
        choosingKeys = false
        ns.Refresh()
    end)
    done:SetPoint("TOPLEFT", 12, -112)
    local automatic = UI.Button(pane, "Most used keys", 130, function()
        ns.settings.gridKeys = nil
        choosingKeys = false
        ns.Refresh()
    end)
    automatic:SetPoint("LEFT", done, "RIGHT", 6, 0)
    return pane
end

-------------------------------------------------------------------------------
-- Grid
-------------------------------------------------------------------------------

local function createGrid(parent)
    local pane = UI.Pane(parent)
    pane:SetAllPoints()
    pane.title = UI.Header(pane)
    pane.title:SetText("Character")
    pane.scroll = UI.Scroll(pane, UI.PAGE_WIDTH)
    pane.empty = UI.Text(pane, "GameFontHighlight", "CENTER")
    pane.empty:SetPoint("CENTER", 100, 0)
    UI.Color(pane.empty, COLORS.gray)
    pane.rows, pane.heads = {}, {}
    for column = 1, GRID_KEYS do
        local head = CreateFrame("Button", nil, pane)
        head:SetSize(GRID_COLUMN, 26)
        local hover = head:CreateTexture(nil, "HIGHLIGHT")
        hover:SetColorTexture(1, 1, 1, 0.08)
        hover:SetAllPoints()
        head.text = UI.Text(head, "GameFontHighlightSmall", "CENTER")
        head.text:SetPoint("CENTER")
        head:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(keyName(self.key), 1, 1, 1)
            GameTooltip:Show()
        end)
        head:SetScript("OnLeave", GameTooltip_Hide)
        head:SetScript("OnClick", function(self)
            selectedKey = self.key
            ns.Refresh()
        end)
        pane.heads[column] = head
    end
    return pane
end

local function createGridRow(index)
    local row = UI.Row(view.grid.scroll.content, GRID_ROW, index)
    row.name = UI.Text(row, "GameFontHighlight")
    row.name:SetPoint("LEFT", 11, 0)
    row:SetScript("OnClick", function(self)
        ns.SelectCharacter(self.characterKey)
    end)
    row.cells = {}
    for column = 1, GRID_KEYS do
        local cell = CreateFrame("Button", nil, row)
        cell:SetSize(GRID_COLUMN, GRID_ROW)
        cell.column = cell:CreateTexture(nil, "BACKGROUND")
        cell.column:SetAllPoints()
        ns.WithAccent(function(r, g, b)
            cell.column:SetColorTexture(r, g, b, 0.08)
        end)
        cell.icon = UI.Icon(cell, 26)
        cell.icon:SetPoint("CENTER")
        cell.name = UI.Text(cell, "GameFontHighlightSmall", "CENTER")
        cell.name:SetPoint("CENTER")
        cell:SetScript("OnEnter", function(self)
            row:LockHighlight()
            showEntries(self, keyName(self.key), self.entries)
        end)
        cell:SetScript("OnLeave", function()
            row:UnlockHighlight()
            GameTooltip_Hide()
        end)
        cell:SetScript("OnClick", function(self)
            selectedKey = self.key
            ns.SelectCharacter(row.characterKey)
        end)
        row.cells[column] = cell
    end
    return row
end

local function refreshGrid(order, characters)
    local grid = view.grid
    grid.scroll:SetContentHeight(#order * GRID_ROW)
    -- Names are never cut off, so long ones leave room for fewer keys.
    local nameWidth = 0
    for index, characterKey in ipairs(order) do
        local row = grid.rows[index] or createGridRow(index)
        grid.rows[index] = row
        row.characterKey = characterKey
        row.name:SetText(UI.CharacterName(characters[characterKey]))
        nameWidth = math.max(nameWidth, row.name:GetUnboundedStringWidth())
    end
    local width = grid.scroll:GetContentWidth()
    local limit = math.min(GRID_KEYS, math.floor((width - nameWidth - 20) / GRID_COLUMN))
    local keys = gridKeys(limit)
    local left = width - #keys * GRID_COLUMN

    for column, head in ipairs(grid.heads) do
        local key = keys[column]
        head:SetShown(key ~= nil)
        if key then
            head.key = key
            head:SetPoint("TOPLEFT", 3 + left + (column - 1) * GRID_COLUMN, -1)
            head.text:SetText(ns.ShortKey(key))
            if key == selectedKey then
                head.text:SetTextColor(ns.Accent())
            else
                UI.Color(head.text, COLORS.header)
            end
        end
    end
    for index, row in ipairs(grid.rows) do
        local character = characters[order[index]]
        row:SetShown(character ~= nil)
        if character then
            row.selected:SetShown(order[index] == ns.selectedCharacter)
            for column, cell in ipairs(row.cells) do
                local key = keys[column]
                cell:SetShown(key ~= nil)
                if key then
                    local entries = ns.EntriesForKey(character, layer, key)
                    local entry = entries and entries[1]
                    cell.key, cell.entries = key, entries
                    cell:SetPoint("LEFT", left + (column - 1) * GRID_COLUMN, 0)
                    cell.icon:SetTexture(entry and entry.icon)
                    cell.icon:SetShown(entry ~= nil and entry.icon ~= nil)
                    UI.Color(cell.name, COLORS.gray)
                    fitName(cell.name, entry and not entry.icon and not entry.isEmpty and shortName(entry) or "",
                        GRID_COLUMN - 4)
                    cell.column:SetShown(key == selectedKey)
                end
            end
        end
    end
    grid.empty:SetText(#keys == 0 and "No character uses an ability with this modifier." or "")
end

-------------------------------------------------------------------------------

local function build(parent)
    view = CreateFrame("Frame", nil, parent)
    view:SetAllPoints()
    view.keys, view.layers = {}, {}

    local previous
    for _, info in ipairs(LAYERS) do
        local button = UI.Button(view, info.label, 0, function()
            layer = info.value
            ns.Refresh()
        end)
        button.value = info.value
        button:SetWidth(button:GetFontString():GetUnboundedStringWidth() + 20)
        if previous then
            button:SetPoint("LEFT", previous, "RIGHT", 4, 0)
        else
            button:SetPoint("TOPLEFT")
        end
        view.layers[info.value] = button
        previous = button
    end

    view.modes = {}
    for index, info in ipairs({ { "grid", "Grid" }, { "keyboard", "Keyboard" } }) do
        local button = UI.Button(view, info[2], 80, function()
            ns.settings.keybindsView = info[1]
            choosingKeys = false
            ns.Refresh()
        end)
        button:SetPoint("TOPRIGHT", -(index - 1) * 84, 0)
        view.modes[info[1]] = button
    end
    view.layout = UI.Button(view, "", 80, function()
        ns.settings.keyboardLayout = ns.settings.keyboardLayout == "QWERTY" and "QWERTZ" or "QWERTY"
        ns.Refresh()
    end)
    view.layout:SetPoint("RIGHT", view.modes.keyboard, "LEFT", -12, 0)
    UI.Tooltip(view.layout, "Keyboard layout", "Click to change between QWERTZ and QWERTY.")
    view.choose = UI.Button(view, "Choose keys", 100, startChoosing)
    view.choose:SetPoint("RIGHT", view.modes.keyboard, "LEFT", -12, 0)

    local body = CreateFrame("Frame", nil, view)
    body:SetPoint("TOPLEFT", 0, -UI.BOX_TOP)
    body:SetPoint("BOTTOMRIGHT")
    view.keyboard = createKeyboard(body)
    view.side = createSide(body)
    view.chooser = createChooser(body)
    view.grid = createGrid(body)
    return view
end

local function refresh(order, characters)
    local mode = ns.settings.keybindsView
    for value, button in pairs(view.layers) do
        button:SetChosen(value == layer)
    end
    for value, button in pairs(view.modes) do
        button:SetChosen(value == mode)
    end
    local showKeyboard = mode == "keyboard" or choosingKeys
    view.layout:SetText(ns.settings.keyboardLayout)
    view.layout:SetShown(showKeyboard)
    view.choose:SetShown(not showKeyboard)
    view.keyboard:SetShown(showKeyboard)
    view.side:SetShown(showKeyboard and not choosingKeys)
    view.chooser:SetShown(choosingKeys)
    view.grid:SetShown(not showKeyboard)
    if showKeyboard then
        refreshKeyboard(characters[ns.selectedCharacter])
    else
        refreshGrid(order, characters)
    end
    if choosingKeys then
        view.chooser.count:SetText(chosenCount() .. " of " .. GRID_KEYS .. " chosen")
        return "Click a key to add it to the grid or take it out."
    elseif showKeyboard then
        refreshSide(order, characters)
        return "Click a key to compare it. Click a character to see its keyboard."
    end
    return "Point at an icon for its name. Click a character to choose it."
end

ns.tabs.keybinds = { label = "Keybinds", Build = build, Refresh = refresh }
