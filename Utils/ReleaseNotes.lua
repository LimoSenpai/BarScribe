-- The release notes of BarScribe. LimoUINews.lua has the window, which the LimoUI
-- addons share. Nothing in it scrolls, so keep the titles to a few words.
local _, ns = ...

local CURRENT_VERSION = "v0.10.0"
local ICONS = "Interface\\Icons\\"

-- The newest version first. In each, put what matters most at the top.
--   group: "new", "improved", "fixed" or "more"
--   id:    "news.<id>" is the title and "news.<id>.text" the details, below
local RELEASES = {
    {
        version = "v0.10.0",
        { group = "new", id = "limoui", icon = ICONS .. "INV_Misc_Gear_01" },
        { group = "new", id = "broker", icon = ICONS .. "INV_Misc_Spyglass_03" },
        { group = "more", id = "news_window", icon = ICONS .. "INV_Letter_15" },
    },
}

local TEXTS = {
    ["news.title"] = "What's new in BarScribe %s",
    ["news.title.all"] = "What's new",
    ["news.older"] = "Older notes",
    ["news.newer"] = "Newer notes",
    ["news.new"] = "New",
    ["news.improved"] = "Improved",
    ["news.more"] = "Also",
    ["news.news_window"] = "Release notes",
    ["news.news_window.text"] = "After an update, this window shows what changed, together with your other LimoUI addons. You can reopen it with Release Notes in the options.",
    ["news.limoui"] = "Settings in LimoUI",
    ["news.limoui.text"] = "With LimoUI installed, BarScribe's settings are a page in the LimoUI window. The cog, the minimap button's right click and /barscribe options open it. Without LimoUI nothing changes.",
    ["news.broker"] = "Data broker entry",
    ["news.broker.text"] = "BarScribe can now be added to EllesmereUI DataBars (Plugin list) and other data broker displays. Left click opens the window, right click the options.",
}

local function IsNewer(version, than)
    local a, b = version:gmatch("%d+"), than:gmatch("%d+")
    for _ = 1, 3 do
        local x, y = tonumber(a()) or 0, tonumber(b()) or 0
        if x ~= y then
            return x > y
        end
    end
    return false
end

local function MarkSeen()
    ns.settings.seenVersion = CURRENT_VERSION
end

LimoUINews:Register({
    name = "BarScribe",
    version = CURRENT_VERSION,
    releases = RELEASES,
    text = function(key)
        return TEXTS[key] or key
    end,
    markSeen = MarkSeen,
    skin = function(window)
        ns.SkinNews(window)
    end,
})

-- Nothing is news to someone who is new to the addon
ns.SkipNews = MarkSeen

function ns.AnnounceNews()
    local seen = ns.settings.seenVersion
    if not seen or IsNewer(RELEASES[1].version, seen) then
        LimoUINews:Announce("BarScribe")
    end
end

function ns.ToggleNews()
    if LimoUINews:IsShowing("BarScribe") then
        LimoUINews:Hide()
    else
        LimoUINews:Show("BarScribe")
    end
end
