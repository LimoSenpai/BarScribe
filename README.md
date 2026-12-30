# BarScribe

Shows the keybindings and action bars of all your characters in one window, and copies action bars between them.

## Use

- Click the minimap button or type `/barscribe` to open the window. `/keybinds` and `/kbo` work too.
- With EllesmereUI DataBars or another data broker display, you can also add BarScribe to a bar from its list of plugins.
- Right-click the minimap button, click the cog in the window or type `/barscribe options` for the options.
- After an update, a "What's new" window shows what changed. The options have a **Release Notes** button to open it again.
- Log in once on each character to save its keybindings and action bars.
- On the Keybinds tab, switch between **Keyboard** and **Grid**.
- On the Action bars tab, **Copy** a bar and **Paste** it over one of your own. **Undo paste** brings the old buttons back.

## Test

`pip install lupa`, then `python tests/test_barscribe.py`. It runs the addon in a small simulated WoW.

## License

MIT, see [LICENSE](LICENSE).
