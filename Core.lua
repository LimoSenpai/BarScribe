-- Events and the /barscribe command.
local ADDON, ns = ...

SLASH_BARSCRIBE1 = "/barscribe"
SLASH_BARSCRIBE2 = "/keybinds"
SLASH_BARSCRIBE3 = "/kbo"
SlashCmdList.BARSCRIBE = function(text)
    if (text or ""):lower():find("option", 1, true) then
        ns.ToggleOptions()
    else
        ns.Toggle()
    end
end

local events = CreateFrame("Frame")
local updatesSuspended = false
local actionBarRefreshPending = false

local function suspendUpdates()
    if updatesSuspended then
        return
    end
    updatesSuspended = true
    ns.CancelMove()
    ns.SetMessage(nil)
    events:UnregisterEvent("PLAYER_LOGIN")
    events:UnregisterEvent("UPDATE_BINDINGS")
    events:UnregisterEvent("ACTIONBAR_SLOT_CHANGED")
    events:UnregisterEvent("ACTIONBAR_PAGE_CHANGED")
    ns.CloseWindow()
end

local function resumeUpdates()
    updatesSuspended = false
    events:RegisterEvent("PLAYER_LOGIN")
    events:RegisterEvent("UPDATE_BINDINGS")
    events:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
    events:RegisterEvent("ACTIONBAR_PAGE_CHANGED")
    ns.CaptureBindings(true)
    ns.Refresh()
end

local function updateSuspensionState()
    if ns.UpdatesAllowed() then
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
        if not ns.UpdatesAllowed() then
            updateSuspensionState()
            return
        end
        if updatesSuspended then
            return
        end
        ns.CaptureCurrentActionBar()
        ns.Refresh()
    end)
end

events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("UPDATE_BINDINGS")
events:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
events:RegisterEvent("ACTIONBAR_PAGE_CHANGED")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("ZONE_CHANGED_NEW_AREA")
events:RegisterEvent("PLAYER_UPDATE_RESTING")
events:SetScript("OnEvent", function(self, event, name)
    if event == "ADDON_LOADED" then
        if name == ADDON then
            self:UnregisterEvent("ADDON_LOADED")
            local isNewUser = not KeybindOverviewDB
            ns.LoadSettings()
            if isNewUser then
                ns.SkipNews()
            end
            ns.StartSkin()
            ns.CreateMinimapButton()
            ns.CreateBroker()
            updateSuspensionState()
        end
        return
    end
    if event == "PLAYER_REGEN_DISABLED" or event == "PLAYER_REGEN_ENABLED"
        or event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA"
        or event == "PLAYER_UPDATE_RESTING" then
        updateSuspensionState()
        return
    end
    if not ns.UpdatesAllowed() then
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
        ns.CaptureBindings(true)
        ns.AnnounceNews()
    elseif event == "UPDATE_BINDINGS" then
        ns.CaptureBindings(false)
    end
    ns.Refresh()
end)
