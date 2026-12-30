"""Runs BarScribe in a small simulated WoW: pip install lupa, then python tests/test_barscribe.py"""
from pathlib import Path
import lupa.lua51 as lupa

ROOT = Path(__file__).resolve().parent.parent
failed = []


def check(label, ok, detail=""):
    print(("ok    " if ok else "FAIL  ") + label + (f"  [{detail}]" if detail != "" else ""))
    if not ok:
        failed.append(label)


SAVED = r'''
local function bars(first) local t = {}; for i = 1, 12 do t[i] = { slot = i, type = "spell", id = first + i, name = "Ability " .. first + i, icon = first + i } end return t end
KeybindOverviewDB = { version = 1, characters = {
  A = { name = "Brightmantle", realm = "Marécage de Zangar", class = "PALADIN", updatedAt = "x", actionBar = bars(100), bindings = {
    { command = "ACTIONBUTTON1", action = "Old name", keys = { "BINDING_HEADER_ACTIONBAR", "Q" } },
    { command = "ACTIONBUTTON2", action = "Old name", keys = { "BINDING_HEADER_ACTIONBAR", "SHIFT-Q" } },
    { command = "HOUSING_ROTATEROOMLEFT", action = "Housing Rotateroom Left", keys = { "BINDING_HEADER_HOUSING", "Q" } },
    { command = "NOKEY", action = "None", keys = { "BINDING_HEADER_MISC" } } } },
  B = { name = "Frostwick", realm = "Silvermoon", class = "MAGE", updatedAt = "x", bindings = {
    { command = "ACTIONBUTTON3", action = "Blink", icon = 42, keys = { "BINDING_HEADER_ACTIONBAR", "E" } } } },
} }
'''
SETUP = r'''
BINDINGS = {
    { "MOVEFORWARD", "BINDING_HEADER_MOVEMENT", "W", "UP" },
    { "NOKEY", "BINDING_HEADER_MISC" },
    { "MINUSKEY", nil, "CTRL--" },
    { "UMLAUT", "Some Addon", "ALT-SHIFT-ü" },
    { "ACTIONBUTTON1", "BINDING_HEADER_ACTIONBAR", "Q" },
    { "ACTIONBUTTON4", "BINDING_HEADER_ACTIONBAR", "R" },
    { "SPELL Fireball", "BINDING_HEADER_ACTIONBAR", "F" },
    { "MULTIACTIONBAR1BUTTON2", "BINDING_HEADER_ACTIONBAR2", "ALT-SHIFT-Q" },
    { "MULTIACTIONBAR5BUTTON1", "BINDING_HEADER_ACTIONBAR6", "NUMPAD1" },
}
SLOTS[1], SLOTS[2], SLOTS[3] = { type = "spell", id = 10 }, { type = "macro", id = 121 }, { type = "spell", id = 11 }
SLOTS[13], SLOTS[14], SLOTS[16], SLOTS[17] = { type = "spell", id = 12 }, { type = "spell", id = 12 }, { type = "flyout", id = 5 }, { type = "spell", id = 12, notLoaded = true }
SLOTS[62] = { type = "spell", id = 12 }
SLOTS[145] = { type = "spell", id = 900 }
'''


def load(before=""):
    lua = lupa.LuaRuntime(unpack_returned_tuples=True)
    lua.execute((ROOT / "tests/wow.lua").read_text(encoding="utf8"))
    lua.execute(SETUP + before)
    ns = lua.table()
    toc = (ROOT / "BarScribe.toc").read_text(encoding="utf8").splitlines()
    for name in [l for l in toc if l.endswith(".lua")]:
        chunk = lua.eval("function(s, n) return assert(loadstring(s, n)) end")((ROOT / name.replace("\\", "/")).read_text(encoding="utf8"), "@" + name)
        chunk("BarScribe", ns)
    lua.globals().fire("ADDON_LOADED", "BarScribe")
    lua.globals().fire("PLAYER_LOGIN")
    return lua, lua.globals(), ns


def rect(o, seen=()):
    """left, top, right, bottom of an object, y going down; None for what the anchors leave open"""
    if o.id in seen:
        raise AssertionError("anchors go around in a circle")
    if o.parent is None:
        return [0, 0, o.w, o.h]
    xs, ys = {}, {}
    for point, p in o.points.items():
        l, t, r, b = rect(p.relative, (*seen, o.id))
        at = p.relativePoint
        x = l if "LEFT" in at else r if "RIGHT" in at else (l + r) / 2
        y = t if "TOP" in at else b if "BOTTOM" in at else (t + b) / 2
        xs["l" if "LEFT" in point else "r" if "RIGHT" in point else "c"] = x + p.x
        ys["t" if "TOP" in point else "b" if "BOTTOM" in point else "c"] = y - p.y
    text = o.kind == "FontString"
    w = o.w or (o.GetUnboundedStringWidth(o) * o.scale if text else 0)
    h = o.h or (12 if text else 0)

    def span(d, low, high, size):
        if low in d and high in d:
            return d[low], d[high]
        if low in d:
            return d[low], d[low] + size
        if high in d:
            return d[high] - size, d[high]
        c = d.get("c", 0)
        return c - size / 2, c + size / 2
    (l, r), (t, b) = span(xs, "l", "r", w), span(ys, "t", "b", h)
    return [l, t, r, b]


def ns_message(g):
    return [o.text for o in visible(g) if o.kind == "FontString" and "characters saved" not in str(o.text)
            and set(o.points.keys()) == {"BOTTOMLEFT", "BOTTOMRIGHT"}]


def visible(g):
    return [o for o in g.objects.values() if o.parent is not None and o.IsVisible(o)]


def buttons(g, text):
    return [o for o in visible(g) if o.kind == "Button" and o.GetFontString(o) and o.text == text]


def inside(a, b, slack=0.6):
    return a[0] >= b[0] - slack and a[1] >= b[1] - slack and a[2] <= b[2] + slack and a[3] <= b[3] + slack


def overlap(a, b):
    return a[0] < b[2] - 0.5 and b[0] < a[2] - 0.5 and a[1] < b[3] - 0.5 and b[1] < a[3] - 0.5


def is_inside(o, frame):
    """whether an object belongs to a frame (Lua objects have to be compared by id)"""
    while o is not None and o.id != frame.id:
        o = o.parent
    return o is not None


def check_layout(g, name):
    window = rect(g.BarScribeWindow)
    out, clash = [], []
    items = []
    for o in visible(g):
        if not is_inside(o, g.BarScribeWindow) or o.kind == "Texture" or not list(o.points.keys()):
            continue
        r = rect(o)
        if not inside(r, window):
            out.append((o.kind, o.text))
        if o.kind == "Button" or (o.kind == "FontString" and o.text):
            items.append((o, r))
    for i, (a, ra) in enumerate(items):
        for b, rb in items[i + 1:]:
            if a.parent.id == b.parent.id and overlap(ra, rb):
                clash.append((a.text or a.kind, b.text or b.kind))
    check(f"{name}: nothing sticks out of the window", items and not out, out[:4] or f"{len(items)} parts")
    check(f"{name}: nothing overlaps", not clash, clash[:4] or "")


if __name__ == "__main__":
    lua, g, ns = load(SAVED)
    chars = g.KeybindOverviewDB.characters
    mine = {b.command: b for b in chars["Player-Test"].bindings.values()}
    check("old saved data is cleaned", list(chars.A.bindings[1]["keys"].values()) == ["Q"] and len(list(chars.A.bindings.values())) == 3)
    check("both keys of a binding are saved", list(mine["MOVEFORWARD"]["keys"].values()) == ["W", "UP"])
    check("actions without a key are not saved", "NOKEY" not in mine)
    macro = [a for a in chars["Player-Test"].actionBar.values() if a.type == "macro"][0]
    check("a macro showing a spell is saved with its text", macro.macroBody == "#showtooltip\n/cast Kick")

    minimap = g.BarScribeMinimapButton
    check("the minimap button shows BarScribe's icon", minimap.shown and minimap.icon.texture == r"Interface\AddOns\BarScribe\Media\minimap.tga")
    minimap.Click(minimap)
    window = g.BarScribeWindow
    check("the minimap button opens the window", window.shown)
    minimap.Click(minimap)
    broker = lua.eval('LibStub("LibDataBroker-1.1"):GetDataObjectByName("BarScribe")')
    check("the data broker is a launcher with BarScribe's icon",
          broker.type == "launcher" and broker.icon == r"Interface\AddOns\BarScribe\icon.tga")
    broker.OnClick(None, "LeftButton")
    check("a click on the data broker opens the window", window.shown)
    broker.OnClick(None, "LeftButton")
    check("and another click closes it", not window.shown)
    check("a second click closes it", not window.shown)
    check("Escape closes it", "BarScribeWindow" in list(g.UISpecialFrames.values()))
    g.SlashCmdList.BARSCRIBE("")
    check("/barscribe opens it", window.shown)

    # Keyboard
    check_layout(g, "keyboard")
    keys = lambda: {o.token: o for o in visible(g) if o.token}
    missing = [k for k in ["NUMPAD1", "NUMPAD0", "NUMPADPLUS", "Ü", "Ö", "Ä", "^", "<", "PAGEUP", "UP", "DOWN", "DELETE", "Z", "Y", "BUTTON4", "MOUSEWHEELUP"] if k not in keys()]
    check("all keys are on the keyboard", not missing, missing or f"{len(keys())} keys")
    check("an ability shows its icon", keys()["Q"].icon.shown and keys()["Q"].icon.texture == 777)
    check("a command shows a short name", keys()["W"].name.text == "Fwd" and not keys()["W"].icon.shown)
    check("a spell bound to a key without a button shows its icon", keys()["F"].icon.texture == 555)
    check("a key for an empty button says so", keys()["R"].name.text == "empty")
    side = lambda: {o.characterKey: o for o in visible(g) if o.characterKey and o.action}
    check("the ability comes before the housing key", side()["A"].action.text == "Ability 101")
    check("the whole realm name is shown", "Marécage de Zangar" in side()["A"].name.text)
    side()["A"].Click(side()["A"])
    check("a click on a character shows its keyboard", keys()["Q"].icon.texture == 101 and not keys()["W"].entries)
    side()["Player-Test"].Click(side()["Player-Test"])
    b = buttons(g, "Alt+Shift")[0]; b.Click(b)
    check("modifiers in any order are found", keys()["Q"].icon.shown and keys()["Ü"].entries is not None)
    b = buttons(g, "Ctrl")[0]; b.Click(b)
    k = next(o for o in keys().values() if o.token == "-")
    k.Fire(k, "OnEnter")
    check("Ctrl and minus is found", k.entries is not None and g.GameTooltip.lines[1] == "Ctrl+-", g.GameTooltip.lines[1])
    b = buttons(g, "QWERTZ")[0]; b.Click(b)
    check("QWERTY shows [ and hides <", "[" in keys() and "<" not in keys() and g.KeybindOverviewDB.settings.keyboardLayout == "QWERTY")
    b = buttons(g, "QWERTY")[0]; b.Click(b)
    b = buttons(g, "No modifier")[0]; b.Click(b)

    # Grid
    b = buttons(g, "Grid")[0]; b.Click(b)
    check_layout(g, "grid")
    heads = lambda: [o.key for o in visible(g) if o.kind == "Button" and o.text and type(o.text) is not str and o.key and o.entries is None and o.icon is None]
    check("the grid picks the keys with abilities", heads() == ["1", "Q", "E", "F"] or heads() == ["Q", "E", "F", "NUMPAD1"], heads())
    b = buttons(g, "Choose keys")[0]; b.Click(b)
    check_layout(g, "choosing keys")
    b = keys()["T"]; b.Click(b)
    b = keys()["E"]; b.Click(b)
    b = buttons(g, "Done")[0]; b.Click(b)
    check("you can choose the keys of the grid", heads() == ["Q", "T", "F", "NUMPAD1"], heads())
    b = buttons(g, "Keyboard")[0]; b.Click(b)
    check("back to the keyboard", "Q" in keys())

    # Action bars
    b = buttons(g, "Action bars")[0]; b.Click(b)
    check_layout(g, "action bars")
    slots = lambda: {o.slot: o for o in visible(g) if o.slot}
    check("the key is on the button", slots()[1].corner.text == "Q" and slots()[62].corner.text == "asQ" and slots()[145].corner.text == "N1")
    check("an icon that was not loaded is looked up", slots()[17].icon.texture == 555)
    lua.execute('KNOWN[11] = nil; SLOTS[15] = { type = "spell", id = 12 }')
    state = lambda: {i: (g.SLOTS[i].type, g.SLOTS[i].id) for i in range(13, 25) if g.SLOTS[i]}
    original = state()
    copy, paste = buttons(g, "Copy"), buttons(g, "Paste")
    check("nothing can be pasted before a copy", not paste[1].enabled)
    copy[0].Click(copy[0]); paste[1].Click(paste[1])
    after = state()
    check("paste copies what it can", after.get(13) == ("spell", 10) and after.get(14) == ("macro", 121), after)
    check("paste keeps a button it cannot replace", after.get(15) == ("spell", 12))
    check("paste reuses the macro and leaves the cursor empty", g.created == 0 and g.cursor is None)
    b = buttons(g, "Undo paste")[0]; b.Click(b)
    check("undo brings the old buttons back", all(state().get(i) == original[i] for i in original), state())
    s = slots(); s[13].Click(s[13]); s[24].Click(s[24])
    check("a button can be moved", 13 not in state() and state().get(24) == ("spell", 12))
    rows = lambda: {o.characterKey: o for o in visible(g) if o.characterKey and o.remove}
    rows()["A"].Click(rows()["A"])
    check("another character's bars can't be pasted on", not buttons(g, "Paste")[0].enabled)
    s = slots(); s[1].Click(s[1])
    check("or changed", g.SLOTS[1] is not None and "Only the action bars" in str(ns_message(g)))
    for name in ["Stances and forms", "Other"]:
        b = buttons(g, name)[0]; b.Click(b)
        check_layout(g, name.lower())

    remove = rows()["A"].remove
    remove.Click(remove)
    check("one click only asks", chars.A is not None and remove.text.text == "Remove?")
    remove.Fire(remove, "OnLeave"); remove.Click(remove)
    check("moving away cancels", chars.A is not None)
    remove.Click(remove)
    check("a second click removes the character", chars.A is None and "A" not in rows() and chars.B is not None)
    check("your current character has no remove button", not rows()["Player-Test"].remove.shown)

    # Many characters scroll
    lua.execute('for i = 1, 30 do KeybindOverviewDB.characters["C" .. i] = { name = "Testalt" .. i, realm = "Marécage de Zangar", class = "ROGUE", bindings = {}, actionBar = {} } end')
    ns.Refresh()
    check("a long list scrolls", any(o.kind == "EventFrame" for o in visible(g)))

    lua.execute("combat = true"); g.fire("PLAYER_REGEN_DISABLED")
    check("it closes in combat", not window.shown)
    g.SlashCmdList.BARSCRIBE("")
    check("and stays closed", not window.shown)
    lua.execute("combat = false"); g.fire("PLAYER_REGEN_ENABLED")

    minimap.Click(minimap, "RightButton")
    options = g.BarScribeOptions
    check("a right click opens the options", options.shown)
    options.minimap = next(o for o in visible(g) if o.kind == "Button" and o.w == 32)
    options.minimap.Click(options.minimap)
    check("the minimap button can be turned off", not minimap.shown and not g.KeybindOverviewDB.settings.minimap.shown)

    # A new player, and EllesmereUI
    skin = r'''
    painted = {}
    EllesmereUI = { RegisterSkin = function(name, apply)
        apply(setmetatable({ GetAccentColor = function() return 0.2, 0.4, 0.6 end, OnLooksChanged = function(f) looksChanged = f end },
            { __index = function(_, k) return function(o) painted[k] = (painted[k] or 0) + 1 end end }))
    end }
    '''
    lua, g, ns = load(skin)
    g.SlashCmdList.BARSCRIBE("")
    check("EllesmereUI paints the window", g.painted.Shell == 1 and g.painted.Button > 10 and ns.Accent()[0] == 0.2)
    tab = g.BarScribeWindow.tabs.keybinds
    check("EllesmereUI keeps the line under the chosen tab", tab.line.shown and not tab.locked)
    g.looksChanged()
    check_layout(g, "new player with EllesmereUI")
    lua, g, ns = load(skin + "KeybindOverviewDB = { version = 2, characters = {}, settings = { matchEllesmereUI = false } }")
    g.SlashCmdList.BARSCRIBE("")
    tab, other = g.BarScribeWindow.tabs.keybinds, g.BarScribeWindow.tabs.actionbars
    check("the standard look keeps the chosen tab lit, with white text",
          tab.locked and tab.normalFont == "GameFontHighlight" and not tab.line.shown)
    check("the other tab is not lit", not other.locked and other.normalFont == "GameFontNormal")
    check("the EllesmereUI look can be turned off", g.painted.Shell is None and ns.Accent()[1] == 1)
    # The "What's new" window
    old = "KeybindOverviewDB = { version = 2, characters = {}, settings = {} }"
    lua, g, ns = load(old)
    g.runTimers()
    news = g.LimoUI_ReleaseNotes
    check("an existing player sees the release notes", news is not None and news.IsShown(news))
    news.Hide(news)
    check("closing them counts as seen", g.KeybindOverviewDB.settings.seenVersion == "v0.10.0")
    lua, g, ns = load()
    g.runTimers()
    check("a new player gets no notes", g.LimoUI_ReleaseNotes is None and g.KeybindOverviewDB.settings.seenVersion == "v0.10.0")
    g.SlashCmdList.BARSCRIBE("options")
    b = buttons(g, "Release Notes")[0]; b.Click(b)
    check("the options open the notes", g.LimoUI_ReleaseNotes.IsShown(g.LimoUI_ReleaseNotes))
    b.Click(b)
    check("and close them", not g.LimoUI_ReleaseNotes.IsShown(g.LimoUI_ReleaseNotes))
    lua, g, ns = load(skin + old)
    g.runTimers()
    check("EllesmereUI paints the notes", g.LimoUI_ReleaseNotes.IsShown(g.LimoUI_ReleaseNotes) and g.painted.Shell == 1)

    # With LimoUI, the settings are a page in its window
    lua, g, ns = load("opened = {}; function LimoUI_TogglePage(folder) opened[#opened + 1] = folder end")
    g.SlashCmdList.BARSCRIBE("options")
    check("with LimoUI the settings open there", g.opened[1] == "BarScribe" and g.BarScribeOptions is None)
    page = g.LimoUIPages.BarScribe
    minimap, match = page.groups[1].options[1], page.groups[1].options[2]
    minimap.set(False)
    check("the page turns the minimap button off",
          not minimap.get() and not g.BarScribeMinimapButton.shown)
    match.set(False)
    check("the page stores the look setting", not match.get() and not match.reload)
    page.open()
    check("the page opens the window", g.BarScribeWindow.shown)
    news_button = page.groups[1].options[3]
    news_button.onClick()
    check("the page opens the release notes",
          news_button.type == "button" and g.LimoUI_ReleaseNotes.IsShown(g.LimoUI_ReleaseNotes))
    raise SystemExit(1 if failed else 0)
