-- The Action bars tab: the bars of one character with the key on each button.
-- Bars can be copied from any character and pasted onto your own.
local _, ns = ...

local UI, COLORS = ns.UI, ns.COLORS

local LIST_WIDTH, LIST_ROW = 240, 36
local BAR_ROW, SLOT_SIZE, SLOT_STEP = 57, 40, 42
local LABEL_WIDTH = 96
local CATEGORIES = {
    { value = "bars", label = "Action bars", bars = { 1, 2, 6, 5, 3, 4, 13, 14, 15 } },
    { value = "stances", label = "Stances and forms", bars = { 7, 8, 9, 10 } },
    { value = "other", label = "Other", bars = { 11, 12 } },
}

local view -- The frames of this tab, once made
local movingSlot -- The button you picked to move
local removing -- The character whose remove button was clicked once

function ns.CancelMove()
    movingSlot = nil
end

local function canEdit()
    return ns.selectedCharacter == ns.GetCharacterKey() and not InCombatLockdown()
end

-------------------------------------------------------------------------------
-- Characters
-------------------------------------------------------------------------------

local function paintRemove(row)
    local isAsking = removing == row.characterKey
    row.remove.text:SetText(isAsking and "Remove?" or "x")
    row.remove:SetWidth(isAsking and 60 or 18)
    if isAsking then
        UI.Color(row.remove.text, COLORS.warning)
    else
        UI.Color(row.remove.text, COLORS.gray)
    end
    row.remove:SetAlpha((isAsking or row:IsMouseOver()) and 1 or 0)
    -- Make room for the question, without cutting off the name.
    row.name:SetAlpha(isAsking and 0.25 or 1)
end

-- The first click asks, the second removes. Moving the mouse away cancels.
local function createRemove(row)
    local button = CreateFrame("Button", nil, row)
    button:SetSize(18, 18)
    button:SetPoint("RIGHT", -4, 0)
    button.text = UI.Text(button, "GameFontHighlightSmall", "CENTER")
    button.text:SetPoint("CENTER")
    button:SetScript("OnEnter", function(self)
        row:LockHighlight()
        paintRemove(row)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Remove from this list", 1, 1, 1)
        GameTooltip:AddLine("Deletes the saved keybinds and action bars. A character that still exists is saved again when you log in on it.",
            nil, nil, nil, true)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function()
        removing = nil
        row:UnlockHighlight()
        paintRemove(row)
        GameTooltip_Hide()
    end)
    button:SetScript("OnClick", function()
        if removing ~= row.characterKey then
            removing = row.characterKey
            paintRemove(row)
            return
        end
        removing = nil
        ns.SetMessage(ns.RemoveCharacter(row.characterKey))
        ns.Refresh()
    end)
    return button
end

local function createRow(index)
    local row = UI.Row(view.list.content, LIST_ROW, index)
    row.name = UI.Text(row, "GameFontHighlight")
    row.name:SetPoint("LEFT", 9, 0)
    row.remove = createRemove(row)
    row:SetScript("OnEnter", paintRemove)
    row:SetScript("OnLeave", paintRemove)
    row:SetScript("OnClick", function(self)
        movingSlot = nil
        ns.SelectCharacter(self.characterKey)
    end)
    return row
end

local function refreshList(order, characters)
    view.list:SetContentHeight(#order * LIST_ROW)
    for index, characterKey in ipairs(order) do
        local row = view.rows[index] or createRow(index)
        view.rows[index] = row
        row.characterKey = characterKey
        row.name:SetText(UI.CharacterName(characters[characterKey]))
        UI.Fit(row.name, view.list:GetContentWidth() - 34)
        row.selected:SetShown(characterKey == ns.selectedCharacter)
        row.remove:SetShown(characterKey ~= ns.GetCharacterKey())
        paintRemove(row)
        row:Show()
    end
    for index = #order + 1, #view.rows do
        view.rows[index]:Hide()
    end
end

-------------------------------------------------------------------------------
-- Moving one button
-------------------------------------------------------------------------------

local function slotName(slot)
    local bar, _, button = ns.ActionBarForSlot(slot)
    return bar.name .. ", button " .. button
end

-- Returns what to tell you about it
local function moveTo(slot)
    local source = movingSlot
    if GetActionInfo(slot) then
        return slotName(slot) .. " is occupied. Choose an empty button."
    end
    movingSlot = nil
    if not GetActionInfo(source) then
        return "The selected action is no longer in that slot. Select it again."
    end
    PickupAction(source)
    PlaceAction(slot)
    local moved = GetActionInfo(slot) ~= nil
    if not moved and not GetActionInfo(source) then
        PlaceAction(source)
    end
    ns.CaptureBindings()
    if moved then
        return "Moved to " .. slotName(slot) .. "."
    elseif GetActionInfo(source) then
        return "Move failed. The action was returned to its original slot."
    end
    return "Move failed. Check your cursor; the action may still be picked up."
end

local function onSlotClick(self, mouseButton)
    local result
    if mouseButton == "RightButton" or self.slot == movingSlot then
        movingSlot = nil
    elseif ns.selectedCharacter ~= ns.GetCharacterKey() then
        result = "Only the action bars of the character you are playing can be changed."
    elseif InCombatLockdown() then
        result = "Action bars can't be changed in combat."
    elseif movingSlot then
        result = moveTo(self.slot)
    elseif GetActionInfo(self.slot) then
        movingSlot = self.slot
    else
        result = "Select a button with an action first."
    end
    ns.SetMessage(result)
    ns.Refresh()
end

-------------------------------------------------------------------------------
-- Bars
-------------------------------------------------------------------------------

local function paintSlot(cell)
    local state = cell.action and "filled" or "empty"
    if cell.slot == movingSlot then
        state = "selected"
    elseif cell.isHovered then
        state = "hover"
    elseif movingSlot and not cell.action and canEdit() then
        state = "target"
    end
    cell:SetState(state)
end

local function showSlot(cell)
    GameTooltip:SetOwner(cell, "ANCHOR_RIGHT")
    GameTooltip:SetText(cell.action and cell.action.name or "Empty", 1, 1, 1)
    GameTooltip:AddLine(slotName(cell.slot))
    if cell.keys then
        local names = {}
        for index, key in ipairs(cell.keys) do
            names[index] = ns.LongKey(key)
        end
        GameTooltip:AddLine("Key: " .. table.concat(names, ", "))
    end
    GameTooltip:Show()
end

local function createSlot(row, position)
    local cell = UI.Cell(row, SLOT_SIZE, SLOT_SIZE)
    cell:SetPoint("LEFT", LABEL_WIDTH + 11 + (position - 1) * SLOT_STEP, 0)
    cell.icon:SetPoint("CENTER")
    cell.corner:SetPoint("TOPRIGHT", -2, -3)
    cell:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    cell:SetScript("OnEnter", function(self)
        self.isHovered = true
        row:LockHighlight()
        paintSlot(self)
        showSlot(self)
    end)
    cell:SetScript("OnLeave", function(self)
        self.isHovered = false
        row:UnlockHighlight()
        paintSlot(self)
        GameTooltip_Hide()
    end)
    cell:SetScript("OnClick", onSlotClick)
    return cell
end

local function createBar(index)
    local row = UI.Row(view.bars, BAR_ROW, index)
    row.selected:Hide()
    row.label = UI.Text(row, "GameFontHighlight")
    row.label:SetPoint("LEFT", 9, 0)
    row.cells = {}
    for position = 1, 12 do
        row.cells[position] = createSlot(row, position)
    end
    row.paste = UI.Button(row, "Paste", 58, function()
        ns.SetMessage(ns.PasteBar(row.bar))
        ns.Refresh()
    end)
    row.paste:SetPoint("RIGHT", -8, 0)
    row.copy = UI.Button(row, "Copy", 58, function()
        movingSlot = nil
        ns.SetMessage(ns.CopyBar(row.bar))
        ns.Refresh()
    end)
    row.copy:SetPoint("RIGHT", row.paste, "LEFT", -4, 0)
    return row
end

local function refreshBars(character)
    local actions = ns.ActionsBySlot(character)
    local keysByCommand = ns.KeysByCommand(character)
    local bars = {}
    for _, category in ipairs(CATEGORIES) do
        if category.value == ns.settings.barCategory then
            bars = category.bars
        end
    end
    for index, row in ipairs(view.barRows) do
        local bar = bars[index]
        row:SetShown(bar ~= nil)
        if bar then
            local definition = ns.ACTION_BARS[bar]
            row.bar = bar
            row.label:SetText(definition.name)
            UI.Fit(row.label, LABEL_WIDTH)
            row.paste:SetEnabled(ns.CopiedBar() ~= nil and canEdit())
            for position, cell in ipairs(row.cells) do
                cell.slot = (bar - 1) * 12 + position
                cell.action = actions[cell.slot]
                cell.keys = definition.keys and keysByCommand[definition.keys .. position]
                cell.icon:SetTexture(cell.action and ns.ActionIcon(cell.action))
                cell.icon:SetShown(cell.action ~= nil)
                cell.corner:SetText(cell.keys and ns.ShortKey(cell.keys[1]) or "")
                UI.Color(cell.corner, cell.action and COLORS.white or COLORS.dim)
                UI.Fit(cell.corner, SLOT_SIZE - 5)
                paintSlot(cell)
            end
        end
    end
end

-------------------------------------------------------------------------------

local function build(parent)
    view = CreateFrame("Frame", nil, parent)
    view:SetAllPoints()
    view.rows, view.barRows = {}, {}
    view.categories, view.pasteModes = {}, {}

    local previous
    for _, category in ipairs(CATEGORIES) do
        local button = UI.Button(view, category.label, 0, function()
            ns.settings.barCategory = category.value
            ns.SetMessage(nil)
            ns.Refresh()
        end)
        button:SetWidth(button:GetFontString():GetUnboundedStringWidth() + 24)
        if previous then
            button:SetPoint("LEFT", previous, "RIGHT", 4, 0)
        else
            button:SetPoint("TOPLEFT")
        end
        view.categories[category.value] = button
        previous = button
    end

    view.undo = UI.Button(view, "Undo paste", 90, function()
        ns.SetMessage(ns.UndoPaste())
        ns.Refresh()
    end)
    view.undo:SetPoint("TOPRIGHT")
    previous = view.undo
    for _, mode in ipairs({ { "fill", "Fill empty", -12 }, { "replace", "Replace bar", -4 } }) do
        local button = UI.Button(view, mode[2], 96, function()
            ns.settings.pasteMode = mode[1]
            ns.SetMessage(nil)
            ns.Refresh()
        end)
        button:SetPoint("RIGHT", previous, "LEFT", mode[3], 0)
        view.pasteModes[mode[1]] = button
        previous = button
    end
    local pasteLabel = UI.Text(view, "GameFontHighlightSmall")
    pasteLabel:SetPoint("RIGHT", previous, "LEFT", -8, 0)
    pasteLabel:SetText("Paste:")
    UI.Color(pasteLabel, COLORS.gray)

    local listPane = UI.Pane(view)
    listPane:SetPoint("TOPLEFT", 0, -UI.BOX_TOP)
    listPane:SetPoint("BOTTOMLEFT")
    listPane:SetWidth(LIST_WIDTH)
    UI.Header(listPane):SetText("Characters")
    view.list = UI.Scroll(listPane, LIST_WIDTH)

    local barPane = UI.Pane(view)
    barPane:SetPoint("TOPLEFT", listPane, "TOPRIGHT", 8, 0)
    barPane:SetPoint("BOTTOMRIGHT")
    view.title = UI.Header(barPane)
    view.bars = CreateFrame("Frame", nil, barPane)
    view.bars:SetPoint("TOPLEFT", 3, -28)
    view.bars:SetPoint("BOTTOMRIGHT", -3, 3)
    for index = 1, #CATEGORIES[1].bars do
        view.barRows[index] = createBar(index)
    end
    view.empty = UI.Text(barPane, "GameFontHighlight", "CENTER")
    view.empty:SetPoint("CENTER")
    UI.Color(view.empty, COLORS.gray)
    return view
end

local function refresh(order, characters)
    if not canEdit() then
        movingSlot = nil
    end
    for value, button in pairs(view.categories) do
        button.mark:SetShown(value == ns.settings.barCategory)
    end
    for value, button in pairs(view.pasteModes) do
        button.mark:SetShown(value == ns.settings.pasteMode)
    end
    view.undo:SetEnabled(ns.CanUndoPaste() and canEdit())
    refreshList(order, characters)

    local character = characters[ns.selectedCharacter]
    local hasBars = character ~= nil and character.actionBar ~= nil
    view.title:SetText(character and UI.CharacterName(character) or "")
    view.bars:SetShown(hasBars)
    view.empty:SetText(hasBars and "" or character and "Log in on this character to save its action bars."
        or "Log in on a character to save it here.")
    if hasBars then
        refreshBars(character)
    end

    local copiedName, copiedFrom = ns.CopiedBar()
    if movingSlot then
        return slotName(movingSlot) .. " selected. Click an empty button to move it there, or right-click to cancel."
    elseif copiedName then
        return "Copied " .. copiedName .. " from " .. copiedFrom .. ". "
            .. (canEdit() and "Click Paste on one of your bars." or "Select the character you are playing to paste it.")
    elseif not canEdit() then
        return "Copy a bar here, then select the character you are playing to paste it."
    end
    return "Copy a bar from any character and paste it here. Click a button to move it."
end

ns.tabs.actionbars = { label = "Action bars", Build = build, Refresh = refresh }
