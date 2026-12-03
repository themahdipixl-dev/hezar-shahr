# Menu UI (main menu screens)

Full-screen main menu in the style of Clash Royale with stylized 3D icons. Built in code, no scenes.
Open only the file for the task. Text is Persian; digits via `UiTheme.fa()`.

| Task | File |
|------|------|
| Colours, font, chunky box / button styles, `fa()` digits | `ui_theme.gd` |
| Small builders: label, icon, button, tile, row, progress | `ui_widgets.gd` |
| Load an icon by name (`assets/ui/icons/<name>.svg`) | `ui_icons.gd` |
| Demo content (names, prices, trophies...) | `data/menu_demo.json` via `menu_data.gd` |
| Top strip: level, trophies, coins, gems | `top_bar.gd` |
| Bottom tabs (order, labels, icons: `TABS`) | `nav_bar.gd` |
| Assembles bar + screens + tabs, `open()` / `close()`, `play_pressed` | `main_menu.gd` |
| Home tab (hero + Play, level path, chest slots) | `screens/home_screen.gd` |
| Shop tab | `screens/shop_screen.gd` |
| Cards tab | `screens/cards_screen.gd` |
| Leaderboard tab | `screens/leaders_screen.gd` |
| Clan tab | `screens/clan_screen.gd` |
| Icon art (15 SVGs) | `assets/ui/icons/*.svg` |

Tabs, left to right: shop, cards, home, leaders, clan. Default tab: home.
Icon names: coin gem star cup shop cards home crown clan chest bomb wild slow back lock.

## How it is wired
`game.gd` creates `MainMenu`, calls `menu.build(self)` once and `menu.open("home")` at start.
The Play button emits `play_pressed`; `game.gd` closes the menu and starts level 0.
The menu is a CanvasLayer (layer 100) with an opaque background, so it covers the game and HUD.

## Adding things
- New screen: `screens/<x>_screen.gd` (`class_name XScreen extends VBoxContainer`, build in `_init`), add its id to `NavBar.TABS` and `MainMenu.IDS`, add a case in `MainMenu._make()`.
- New icon: add `assets/ui/icons/<name>.svg` (viewBox 0 0 64 64, 160x160), use its name anywhere.
- New look for all buttons / cards: only `ui_theme.gd`.
- Real player data: replace `MenuData.get_data()`; screens do not parse anything themselves.

## Notes
- Written without running Godot: open the project once in the editor so the new `class_name`s and SVG imports are registered, then check the Output panel.
- Icons are plain SVG (gradients + highlights + a darker offset layer for the 3D look), imported by Godot as textures.
- Boxes use `StyleBoxFlat` (flat colour, thick bottom edge, shadow); there are no gradient fills on panels yet.
