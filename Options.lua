-- The options. With LimoUI they are a page in its window, without it a small
-- window of their own.
local _, ns = ...

local UI = ns.UI
local ROW_HEIGHT = 30
local options -- Made when it is first opened
local startedWithEllesmereUI

StaticPopupDialogs["BARSCRIBE_RELOAD_LOOK"] = {
    text = "The new look of BarScribe starts after a reload.",
    button1 = "Reload now",
    button2 = "Later",
    OnAccept = function()
        ReloadUI()
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

-- An on/off switch: gray, or in the accent color when it is on
local function createSwitch(parent, isOn, setOn)
    local switch = CreateFrame("Button", nil, parent)
    switch:SetSize(32, 16)
    local track = switch:CreateTexture(nil, "ARTWORK")
    track:SetTexture(ns.MEDIA .. "switch-track.png")
    track:SetAllPoints()
    local knob = switch:CreateTexture(nil, "OVERLAY")
    knob:SetTexture(ns.MEDIA .. "switch-knob.png")
    knob:SetSize(12, 12)

    local function paint()
        knob:ClearAllPoints()
        local shade = 1
        if isOn() then
            knob:SetPoint("RIGHT", -2, 0)
            local r, g, b = ns.Accent()
            track:SetVertexColor(r, g, b)
            -- A white knob disappears on a very light color, such as Priest's
            -- or Rogue's
            if 0.2126 * r + 0.7152 * g + 0.0722 * b > 0.85 then
                shade = 0.15
            end
        else
            knob:SetPoint("LEFT", 2, 0)
            track:SetVertexColor(0.35, 0.35, 0.35)
        end
        knob:SetVertexColor(shade, shade, shade)
    end
    switch:SetScript("OnClick", function()
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
        setOn(not isOn())
        paint()
    end)
    ns.WithAccent(paint)
    return switch
end

-- One line: the name on the left, the switch on the right
local function createOption(pane, index, label, explanation, isOn, setOn)
    local row = CreateFrame("Frame", nil, pane)
    row:SetPoint("TOPLEFT", 1, -8 - (index - 1) * ROW_HEIGHT)
    row:SetPoint("TOPRIGHT", -1, -8 - (index - 1) * ROW_HEIGHT)
    row:SetHeight(ROW_HEIGHT)
    row:EnableMouse(true)
    local name = UI.Text(row, "GameFontHighlight")
    name:SetPoint("LEFT", 10, 0)
    name:SetText(label)
    UI.Tooltip(row, label, explanation)
    local switch = createSwitch(row, isOn, setOn)
    switch:SetPoint("RIGHT", -10, 0)
    return switch
end

-- A line with a button instead of a switch
local function createNewsRow(pane, index)
    local row = CreateFrame("Frame", nil, pane)
    row:SetPoint("TOPLEFT", 1, -8 - (index - 1) * ROW_HEIGHT)
    row:SetPoint("TOPRIGHT", -1, -8 - (index - 1) * ROW_HEIGHT)
    row:SetHeight(ROW_HEIGHT)
    local name = UI.Text(row, "GameFontHighlight")
    name:SetPoint("LEFT", 10, 0)
    name:SetText("What's new")
    local button = UI.Button(row, "Release Notes", 110, ns.ToggleNews)
    button:SetPoint("RIGHT", -10, 0)
end

local MINIMAP = {
    name = "Show a minimap button",
    tooltip = "A button at the edge of the minimap that opens BarScribe. Drag it to move it.",
    get = function()
        return ns.settings.minimap.shown
    end,
    set = function(on)
        ns.settings.minimap.shown = on
        ns.UpdateMinimapButton()
    end,
}

local isInstalled = EllesmereUI ~= nil
local MATCH = {
    name = "Match EllesmereUI",
    tooltip = isInstalled and "Turn this off to give BarScribe the game's standard look. Needs a reload."
        or "EllesmereUI is not installed, so BarScribe has the game's standard look.",
    reload = isInstalled, -- LimoUI then offers the reload
    get = function()
        return ns.settings.matchEllesmereUI
    end,
    set = function(on)
        ns.settings.matchEllesmereUI = on
    end,
}

-- LimoUI reads this when it opens the page. It needs nothing from LimoUI itself.
LimoUIPages = LimoUIPages or {}
LimoUIPages.BarScribe = {
    open = function()
        ns.Toggle()
    end,
    groups = {
        { title = "Options", options = {
            { type = "switch", name = MINIMAP.name, tooltip = MINIMAP.tooltip, get = MINIMAP.get, set = MINIMAP.set },
            {
                type = "switch", name = MATCH.name, tooltip = MATCH.tooltip, reload = MATCH.reload,
                get = MATCH.get, set = MATCH.set,
            },
            {
                type = "button", name = "What's new", text = "Release Notes",
                onClick = function()
                    ns.ToggleNews()
                end,
            },
        } },
    },
}

local function build()
    startedWithEllesmereUI = ns.settings.matchEllesmereUI
    options = UI.Window("BarScribeOptions", "BarScribe options", "DIALOG", 100)
    options:Hide()
    options:SetSize(340, 150)
    options:SetPoint("CENTER")
    local pane = UI.Pane(options)
    pane:SetPoint("TOPLEFT", 8, -34)
    pane:SetPoint("BOTTOMRIGHT", -8, 10)

    options.minimap = createOption(pane, 1, MINIMAP.name, MINIMAP.tooltip, MINIMAP.get, MINIMAP.set)
    options.match = createOption(pane, 2, MATCH.name, MATCH.tooltip, MATCH.get, function(on)
        MATCH.set(on)
        if isInstalled and on ~= startedWithEllesmereUI then
            StaticPopup_Show("BARSCRIBE_RELOAD_LOOK")
        else
            StaticPopup_Hide("BARSCRIBE_RELOAD_LOOK")
        end
    end)
    createNewsRow(pane, 3)
end

function ns.ToggleOptions()
    if LimoUI_TogglePage then
        LimoUI_TogglePage("BarScribe")
        return
    end
    if not options then
        build()
    end
    options:SetShown(not options:IsShown())
    if options:IsShown() then
        options:Raise()
    end
end
