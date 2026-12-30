-- The release notes of BarScribe. LimoUINews.lua has the window, which the LimoUI
-- addons share. Nothing in it scrolls, so keep the titles to a few words.
local _, ns = ...

local CURRENT_VERSION = "v0.9.2"
local ICONS = "Interface\\Icons\\"

-- The newest version first. In each, put what matters most at the top.
--   group: "new", "improved", "fixed" or "more"
--   id:    "news.<id>" is the title and "news.<id>.text" the details, below
local RELEASES = {
    {
        version = "v0.9.2",
        { group = "new", id = "news_window", icon = ICONS .. "INV_Letter_15" },
        { group = "improved", id = "limoui", icon = ICONS .. "INV_Misc_Gear_01" },
    },
}

local TEXTS = {
    ["news.title"] = "What's new in BarScribe %s",
    ["news.title.all"] = "What's new",
    ["news.older"] = "Older notes",
    ["news.newer"] = "Newer notes",
    ["news.new"] = "New",
    ["news.improved"] = "Improved",
    ["news.news_window"] = "Release notes",
    ["news.news_window.text"] = "After an update, this window shows what changed. You can open it again from the options.",
    ["news.limoui"] = "Settings in LimoUI",
    ["news.limoui.text"] = "With LimoUI installed, BarScribe's settings are a page in the LimoUI window. Without it nothing changes.",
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
