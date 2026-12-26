# Changelog

Changes since the last release go under Unreleased and become the release notes.

## Unreleased

- New window in the look of the other LimoUI addons. It follows EllesmereUI if you use it, and otherwise has the game's standard look with the color of your class. You can turn the EllesmereUI look off in the options.
- The Keybinds tab has two views. **Keyboard** shows one character's keys, with the chosen key on every character beside it. **Grid** shows all characters and their most used keys at once, and **Choose keys** lets you pick the keys yourself.
- The Action bars tab shows the key on each button. The bars are named as in the game's settings, such as Action Bar 2.
- Names are in the color of their class.
- A minimap button. Click it to open or close BarScribe, right-click it for the options, and drag it to move it. You can turn it off in the options.
- The window closes with Escape, and remembers its tab, view and keyboard layout.
- Buttons whose icon was not loaded when they were saved now show it.
- Keybind Overview is now **BarScribe**. Open it with `/barscribe`; `/keybinds` and `/kbo` still work.
- WoW names saved settings after the addon folder. To keep your settings, close WoW and copy `keybind-overview.lua` to `BarScribe.lua` in `WTF\Account\<account>\SavedVariables`.
