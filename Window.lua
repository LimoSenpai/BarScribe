-- The window: its frame, tabs and the parts that both tabs are made of.
local _, ns = ...

local COLORS, MEDIA = ns.COLORS, ns.MEDIA
local WIDTH, HEIGHT, SIDE = 1032, 678, 14
local PAGE_TOP, FOOTER = 64, 32
local LIST_TOP = 28 -- Below the header of a box
local TABS = { "keybinds", "actionbars" }

local EDGES = {
    { "TOPLEFT", "TOPRIGHT", "SetHeight" }, { "BOTTOMLEFT", "BOTTOMRIGHT", "SetHeight" },
    { "TOPLEFT", "BOTTOMLEFT", "SetWidth" }, { "TOPRIGHT", "BOTTOMRIGHT", "SetWidth" },
}

local UI = {}
ns.UI = UI
UI.PAGE_WIDTH = WIDTH - 2 * SIDE
UI.BOX_TOP = 30 -- Below the line of buttons
UI.LIST_HEIGHT = HEIGHT - PAGE_TOP - FOOTER - UI.BOX_TOP - LIST_TOP - 3
ns.tabs = {} -- The files of the tabs put themselves here

local window -- Made when it is first opened
local message -- The result of the last click, shown instead of the hint

-------------------------------------------------------------------------------
-- Parts
-------------------------------------------------------------------------------

function UI.Text(parent, font, justify)
    local text = parent:CreateFontString(nil, "ARTWORK", font or "GameFontHighlightSmall")
    text:SetJustifyH(justify or "LEFT")
    text:SetWordWrap(false)
    return ns.Style("text", text)
end

function UI.Color(text, color)
    text:SetTextColor(color[1], color[2], color[3])
end

-- Makes a text smaller instead of cutting it off
function UI.Fit(text, width)
    text:SetTextScale(1)
    local needed = text:GetUnboundedStringWidth()
    if needed > width then
        text:SetTextScale(math.max(0.5, width / needed))
    end
end

local function colorCode(r, g, b)
    return ("|cff%02x%02x%02x"):format(math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
end

function UI.Accented(text)
    return colorCode(ns.Accent()) .. text .. "|r"
end

-- The name in the color of its class, and the whole realm name in gray
function UI.CharacterName(character)
    local color = character.class and character.class ~= "" and C_ClassColor.GetClassColor(character.class)
    local code = color and colorCode(color:GetRGB()) or colorCode(1, 1, 1)
    return code .. (character.name or "Unknown") .. "|r "
        .. colorCode(unpack(COLORS.gray)) .. "– " .. (character.realm or "Unknown realm") .. "|r"
end

local GOLD = { 1, 0.82, 0 } -- The gold of the game's own titles
local GOLD_WIDTH = 2

-- What shows that a button is the chosen one: a gold frame in the game's standard
-- look, an accent line under the button with the EllesmereUI look.
local function createMark(button)
    local mark = CreateFrame("Frame", nil, button)
    mark:SetAllPoints()
    mark:Hide()

    mark.line = mark:CreateTexture(nil, "OVERLAY")
    mark.line:SetPoint("BOTTOMLEFT", 1, 0)
    mark.line:SetPoint("BOTTOMRIGHT", -1, 0)
    mark.line:SetHeight(2)

    mark.frame = {}
    for index, edge in ipairs(EDGES) do
        local texture = mark:CreateTexture(nil, "OVERLAY")
        texture:SetPoint(edge[1])
        texture:SetPoint(edge[2])
        texture[edge[3]](texture, GOLD_WIDTH)
        texture:SetColorTexture(unpack(GOLD))
        mark.frame[index] = texture
    end

    -- Runs again when EllesmereUI hands us its look
    ns.WithAccent(function(r, g, b)
        local isSkinned = ns.IsSkinned()
        mark.line:SetColorTexture(r, g, b)
        mark.line:SetShown(isSkinned)
        for _, texture in ipairs(mark.frame) do
            texture:SetShown(not isSkinned)
        end
    end)
    return mark
end

-- button.mark is shown on the one that is chosen
function UI.Button(parent, label, width, onClick)
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetSize(width, 22)
    button:SetText(label)
    button:SetScript("OnClick", onClick)
    ns.Style("buttons", button)
    button.mark = createMark(button)
    return button
end

function UI.Pane(parent)
    local pane = CreateFrame("Frame", nil, parent, "InsetFrameTemplate")
    local fill = pane:CreateTexture(nil, "BACKGROUND", nil, 2)
    fill:SetColorTexture(0, 0, 0, 0.28)
    fill:SetAllPoints()
    return ns.Style("panes", pane)
end

-- The gray header inside a box, above a thin line
function UI.Header(pane)
    local text = UI.Text(pane, "GameFontHighlightSmall")
    text:SetPoint("TOPLEFT", 12, -8)
    UI.Color(text, COLORS.header)
    local line = pane:CreateTexture(nil, "ARTWORK")
    line:SetColorTexture(1, 1, 1, 0.12)
    line:SetPoint("TOPLEFT", 1, -27)
    line:SetPoint("TOPRIGHT", -1, -27)
    line:SetHeight(1)
    return text
end

function UI.Tooltip(frame, title, line)
    frame:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT")
        GameTooltip:SetText(title, 1, 1, 1)
        if line then
            GameTooltip:AddLine(line, nil, nil, nil, true)
        end
        GameTooltip:Show()
    end)
    frame:SetScript("OnLeave", GameTooltip_Hide)
end

function UI.Icon(parent, size)
    local icon = parent:CreateTexture(nil, "ARTWORK")
    icon:SetSize(size, size)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    return icon
end

-- The list below the header of a box. It only scrolls when it is too long.
function UI.Scroll(pane, paneWidth)
    local scroll = CreateFrame("ScrollFrame", nil, pane, "ScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 3, -LIST_TOP)
    scroll:SetPoint("BOTTOMRIGHT", -3, 3)
    scroll.content = CreateFrame("Frame", nil, scroll)
    scroll.content:SetSize(1, 1)
    scroll:SetScrollChild(scroll.content)
    if scroll.ScrollBar then
        scroll.ScrollBar:ClearAllPoints()
        scroll.ScrollBar:SetPoint("TOPRIGHT", pane, "TOPRIGHT", -6, -34)
        scroll.ScrollBar:SetPoint("BOTTOMRIGHT", pane, "BOTTOMRIGHT", -6, 8)
        ns.Style("scrollBars", scroll.ScrollBar)
    end
    local contentHeight = 1
    function scroll:GetContentWidth()
        return paneWidth - 6 - (contentHeight > UI.LIST_HEIGHT and 16 or 0)
    end
    -- Set this first: the width depends on it.
    function scroll:SetContentHeight(height)
        contentHeight = math.max(height, 1)
        self.content:SetSize(self:GetContentWidth(), contentHeight)
        if self.ScrollBar then
            self.ScrollBar:SetShown(contentHeight > UI.LIST_HEIGHT)
        end
    end
    return scroll
end

-- A line of a list
function UI.Row(parent, height, index)
    local row = CreateFrame("Button", nil, parent)
    row:SetHeight(height)
    row:SetPoint("TOPLEFT", 0, -(index - 1) * height)
    row:SetPoint("TOPRIGHT", 0, -(index - 1) * height)
    local hover = row:CreateTexture(nil, "HIGHLIGHT")
    hover:SetColorTexture(1, 1, 1, 0.08)
    hover:SetAllPoints()
    row.selected = row:CreateTexture(nil, "BACKGROUND")
    row.selected:SetAllPoints()
    ns.WithAccent(function(r, g, b)
        row.selected:SetColorTexture(r, g, b, 0.15)
    end)
    local line = row:CreateTexture(nil, "BORDER")
    line:SetColorTexture(1, 1, 1, 0.07)
    line:SetPoint("BOTTOMLEFT")
    line:SetPoint("BOTTOMRIGHT")
    line:SetHeight(1)
    return row
end

-- A key of the keyboard or a button of an action bar. Its text and its edge are
-- on a frame above the icon.
function UI.Cell(parent, width, height)
    local cell = CreateFrame("Button", nil, parent)
    cell:SetSize(width, height)
    cell.fill = cell:CreateTexture(nil, "BACKGROUND")
    cell.fill:SetAllPoints()
    cell.icon = UI.Icon(cell, height - 2)
    cell.top = CreateFrame("Frame", nil, cell)
    cell.top:SetAllPoints()
    local edges = {}
    for index, edge in ipairs(EDGES) do
        edges[index] = cell.top:CreateTexture(nil, "BORDER")
        edges[index]:SetPoint(edge[1])
        edges[index]:SetPoint(edge[2])
        edges[index][edge[3]](edges[index], 1)
    end
    cell.corner = UI.Text(cell.top, "GameFontHighlightSmall")
    cell.corner:SetShadowColor(0, 0, 0, 1)
    cell.corner:SetShadowOffset(1, -1)

    -- "empty", "filled", "hover", "target" (something can be moved here) or "selected"
    function cell:SetState(state)
        local r, g, b, a = 1, 1, 1, state == "empty" and 0.06 or state == "hover" and 0.5 or 0.14
        if state == "selected" or state == "target" then
            r, g, b = ns.Accent()
            a = state == "selected" and 1 or 0.5
        end
        for index, edge in ipairs(edges) do
            edge:SetColorTexture(r, g, b, a)
            edge[EDGES[index][3]](edge, state == "selected" and 2 or 1)
        end
        if state == "empty" or state == "target" then
            self.fill:SetColorTexture(0, 0, 0, 0.2)
        else
            self.fill:SetColorTexture(0.13, 0.15, 0.16, 0.7)
        end
    end
    return cell
end

function UI.Window(name, title, strata, glowSize)
    local frame = CreateFrame("Frame", name, UIParent, "ButtonFrameTemplate")
    frame.glowSize = glowSize
    ButtonFrameTemplate_HidePortrait(frame)
    ButtonFrameTemplate_HideButtonBar(frame)
    frame.Inset:Hide()
    frame:SetTitle(title)
    frame:SetFrameStrata(strata)
    frame:SetToplevel(true)
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    frame:SetMovable(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    table.insert(UISpecialFrames, name) -- Closes with Escape
    return ns.Style("windows", frame)
end

-------------------------------------------------------------------------------
-- The window itself
-------------------------------------------------------------------------------

local function build()
    window = UI.Window("BarScribeWindow", "BarScribe", "HIGH", 260)
    window:Hide()
    window:SetSize(WIDTH, HEIGHT)
    window:SetPoint("CENTER")

    local options = CreateFrame("Button", nil, window)
    options:SetSize(16, 16)
    options:SetPoint("TOPRIGHT", -32, -4)
    options:SetFrameLevel(window.CloseButton:GetFrameLevel() + 1)
    local cog = options:CreateTexture(nil, "ARTWORK")
    cog:SetTexture(MEDIA .. "options.png")
    cog:SetVertexColor(0.65, 0.65, 0.65)
    cog:SetAllPoints()
    options:SetScript("OnClick", ns.ToggleOptions)
    UI.Tooltip(options, "Options")

    window.tabs, window.pages = {}, {}
    for index, key in ipairs(TABS) do
        local tab = UI.Button(window, ns.tabs[key].label, 110, function()
            ns.settings.tab = key
            message = nil
            ns.Refresh()
        end)
        tab:SetHeight(24)
        tab:SetPoint("TOPLEFT", SIDE + (index - 1) * 112, -32)
        window.tabs[key] = tab

        local page = CreateFrame("Frame", nil, window)
        page:SetPoint("TOPLEFT", SIDE, -PAGE_TOP)
        page:SetPoint("BOTTOMRIGHT", -SIDE, FOOTER)
        ns.tabs[key].Build(page)
        window.pages[key] = page
    end

    window.count = UI.Text(window, nil, "RIGHT")
    window.count:SetPoint("BOTTOMRIGHT", -SIDE, 12)
    UI.Color(window.count, COLORS.gray)
    window.footer = UI.Text(window)
    window.footer:SetPoint("BOTTOMLEFT", SIDE, 12)
    window.footer:SetPoint("BOTTOMRIGHT", window.count, "BOTTOMLEFT", -10, 0)
    window:SetScript("OnShow", ns.Refresh)
end

-- Shown at the bottom until the next click
function ns.SetMessage(text)
    message = text
end

function ns.SelectCharacter(characterKey)
    ns.selectedCharacter = characterKey
    message = nil
    ns.Refresh()
end

-- Draws everything again. Does nothing while the window is closed.
function ns.Refresh()
    if not window or not window:IsShown() then
        return
    end
    if not ns.UpdatesAllowed() then
        window:Hide()
        return
    end
    local characters, order = ns.Characters(), ns.SortedCharacterKeys()
    if not characters[ns.selectedCharacter or ""] then
        local current = ns.GetCharacterKey()
        ns.selectedCharacter = characters[current] and current or order[1]
    end
    for key, page in pairs(window.pages) do
        local isOpen = key == ns.settings.tab
        page:SetShown(isOpen)
        window.tabs[key].mark:SetShown(isOpen)
    end
    local hint = ns.tabs[ns.settings.tab].Refresh(order, characters)
    window.footer:SetText(message or hint)
    if message then
        window.footer:SetTextColor(ns.Accent())
    else
        UI.Color(window.footer, COLORS.gray)
    end
    window.count:SetText(#order .. (#order == 1 and " character saved" or " characters saved"))
end

function ns.CloseWindow()
    if window then
        window:Hide()
    end
end

function ns.Toggle()
    if not ns.UpdatesAllowed() then
        return
    end
    if not window then
        build()
    end
    window:SetShown(not window:IsShown())
end
