# Menu UI (main menu screens)

Full-screen main menu in the style of Clash Royale with stylized 3D icons. Built in code, no scenes.
Ported from the HTML prototype (`هزار_شهر___پروتوتایپ_UI.html`).
Open only the file for the task. Text is Persian; digits via `UiTheme.fa()`.

| Task | File |
|------|------|
| Colours, font, gradient backdrop, chunky box / button styles, `pill()` (top bar capsule style and its content margins `PILL_PAD_*`), `fa()` digits | `ui_theme.gd` |
| Full-screen menu background: the painted image `assets/ui/background/blue_puffy_scales.png` scaled to cover the screen (never stretched; falls back to the `UiTheme.backdrop()` gradient if the image is missing): `ART`, `make()` | `menu_background.gd` |
| Capsule background drawn from `pill_bg.svg` (a rectangle with slightly rounded corners; 3 slices: the two ends keep their size, the middle stretches): `CAP_UNITS`, `PX_PER_UNIT` | `pill_style.gd` |
| One top-bar capsule (layout): SVG background + text in the middle + icon on the left end that sticks out of the top, bottom and left edges: `PILL_H` (capsule height), `ICON_OUT_X` (how far the icon sticks out on the left), `TEXT_GAP`; `setup(icon, label, slot_px)` (a smaller icon is centred in its slot) | `pill_box.gd` |
| Small builders: label, icon, button, tile (icon or card picture on top), row, progress | `ui_widgets.gd` |
| Load an icon by name: `tex()` = `assets/ui/icons/<n>.svg` (names in `ALIASES` = coin gem star heart load the PNG instead), `png()` = painted `assets/ui/icons/<n>.png` | `ui_icons.gd` |
| Demo content (names, prices, coins, hearts...) | `data/menu_demo.json` via `menu_data.gd` |
| Top strip: four capsules (`PillBox`), left to right: level (star), hearts, coins, gems. Order = the order in `_init()`; ONE icon slot size for all four: `ICON_PX`; the coin is a little smaller: `COIN_SCALE`; also `GAP`, `PILL_FONT_SIZE` | `top_bar.gd` |
| **Golden ticket banner** ("بلیت طلایی", battle pass) under the top strip, on every tab: the painted image `assets/ui/banners/golden_ticket_frame.webp` (octagon on the left, title plate on top, slim progress slot = transparent hole, purple ribbon with a star on the right) with the crown icon, the title, the progress bar `done/total` and the time left put on top of it. The bar is drawn under the image. Where each part sits (fractions of the image): `TITLE_RECT`, `BAR_RECT`, `ICON_RECT`; the image: `FRAME_ART`; colours: `TRACK_COLOR`, `FILL_COLOR`, `TEXT_EDGE`; `DIAMOND_ICON`; font sizes `TITLE_SIZE`, `COUNT_SIZE`, `TIME_SIZE`; `TIME_PAD`; `set_data()` (empty data hides it). The banner's height follows its width (the image's aspect ratio). Display only, no rewards or buying | `battle_pass_banner.gd` |
| **Card picture**: painted character art (`assets/ui/cards/<art>.webp`) cropped to fill the opening of the gold frame (`assets/ui/cards/card_frame.png`), frame drawn on top. Frame image size `FRAME_SIZE`, opening `HOLE_PX` (px of the frame image), file paths `FRAME_ART`, `ART_DIR`, `ART_EXT`; `make(art_name, width_px)` (height follows the frame's aspect ratio; a missing file leaves that layer empty). Display only | `card_art.gd` |
| Star icon of the level capsule, from `On_star.png` only: unlit look = shader (`OFF_DESATURATE`, `OFF_TINT`), one point in real colours per level (`POINTS`, `STAR_CENTER`), `set_level()`; size comes from `TopBar.ICON_PX`; no number (the capsule shows it) | `level_star.gd` |
| Hearts capsule (a `PillBox`): heart icon on the left end with the number of hearts left drawn on it (`COUNT_FONT_SIZE`, `COUNT_COLOR`, `COUNT_OUTLINE`, `COUNT_DY`), the countdown to the next heart is the text in the middle of the capsule while below max (`TIMER_FONT_SIZE`), `set_hearts()`; icon size comes from `TopBar.ICON_PX` | `heart_pill.gd` |
| Bottom nav bar: full-width, "expanding pill" style (only the active tab is wide, lifted and shows its label; others are narrow icons with thin separators). Background = `nav_bg.svg` (top lip keeps its size, the rest stretches: `BG_ART`, `BG_PX_PER_UNIT`, `BG_TOP_UNITS`). The pill is the painted image `Nav_pill.png`, scaled by the tab width (only its middle band stretches in height) and reaching the screen's bottom edge. Tab order, labels, PNG icon names, per-icon `scale`: `TABS`; pill image: `PILL_ART`, `PILL_SLICE_TOP`, `PILL_SLICE_BOTTOM`; sizes, weights, colours, times: consts at the top (`PAD_X`, `PAD_TOP`, `BAR_H`, `LIFT`, `GAP`, `W_ON`, `W_OFF`, `ICON_OFF`, `ICON_ON`, `ICON_DIM`, `FONT_SIZE`, `LABEL_H`, `PILL_INSET`, `SEP_W`, `SEP_INSET`, `SEP_COLOR`, `PRESS_SCALE`, `BAR_COLOR`, `ANIM`) | `nav_bar.gd` |
| Assembles background + top bar + battle pass banner + screens + nav bar, tab fade (`FADE`), scaling to the screen, phone safe-area inset, `open()` / `close()`, `play_pressed` | `main_menu.gd` |
| Home tab (hero + Play, level path, chest slots) | `screens/home_screen.gd` |
| Shop tab | `screens/shop_screen.gd` |
| Cards tab (grid of card tiles; a card with an `art` key shows its card picture, size `ART_PX`; others show an icon, size `ICON_PX`) | `screens/cards_screen.gd` |
| Leaderboard tab | `screens/leaders_screen.gd` |
| Clan tab | `screens/clan_screen.gd` |
| Icon art (12 SVGs + `nav_bg.svg` + `pill_bg.svg` + PNGs: Chest Cards Home Leaderboard Clan Nav_pill Coin Almas Heart On_star) | `assets/ui/icons/` |
| Big painted banners (`golden_ticket_frame.webp`) | `assets/ui/banners/` |
| Card pictures (`card_frame.png` + one `<card id>.webp` per card) | `assets/ui/cards/` |
| Menu background image (`blue_puffy_scales.png`) | `assets/ui/background/` |

Tabs, left to right: shop (Chest.png), cards (Cards.png), home (Home.png), leaders (Leaderboard.png), clan (Clan.png). Default tab: home.
SVG icon names: cup shop cards home crown clan chest bomb wild slow back lock (+ `nav_bg`, the nav bar background, and `pill_bg`, the top bar capsule background).
PNG icon art: Coin (alias `coin`), Almas (alias `gem`), Heart (alias `heart`), On_star (alias `star`; `level_star.gd` also makes the unlit star from it).

## Layout (`main_menu.gd`)
`_root` > `outer` (VBox, no margins) > [ `_margin` (top bar + battle pass banner + scrolling screen), `NavBar` ].
The nav bar is outside `_margin`, so it spans the full screen width and touches the bottom edge.
`_fit()` scales the content to the screen; `nav.set_bottom_inset()` adds space under the tabs for the phone home indicator.
The background (`MenuBackground.make()`) is added to the CanvasLayer before `_root`, so it sits behind everything and is not scaled by `_fit()`.

## Which JSON key feeds which screen (`data/menu_demo.json`)
| Key | Used by |
|-----|---------|
| `player` (level, coins, gems, `hearts`: count, max, `regen_sec` = seconds per heart, `next_in` = seconds until the next one) | `main_menu.gd` -> `top_bar.gd` |
| `battle_pass` (`title`, `done`, `total`, `time_left` text; empty or missing = banner hidden) | `main_menu.gd` -> `battle_pass_banner.gd` |
| `season`, `progress`, `chests` (`locked: true` = dimmed) | `home_screen.gd` |
| `shop`, `offer` (`currency`: gem / toman) | `shop_screen.gd` |
| `cards` (`progress` 0..1, or `locked: true`; optional `art` = file name in `assets/ui/cards/` without extension, shows the card picture instead of `icon`) | `cards_screen.gd` |
| `leaders` (`me: true` = gold row) | `leaders_screen.gd` |
| `clan` (name, members, trophies, list) | `clan_screen.gd` |

## How it is wired
`game.gd` creates `MainMenu`, calls `menu.build(self)` once and `menu.open("home")` at start.
The Play button emits `play_pressed`; `game.gd` closes the menu and starts level 0.
The win/lose overlay (in `scripts/hud.gd`) has a "منو" button that calls `game.gd` `_open_menu()` to come back.
The menu is a CanvasLayer (layer 100) with an opaque full-screen background (`MenuBackground`: the painted image, or the `UiTheme` gradient if the image is missing), so it covers the game and HUD.

## Adding things
- New screen: `screens/<x>_screen.gd` (`class_name XScreen extends VBoxContainer`, build in `_init`), add its id to `NavBar.TABS` and `MainMenu.IDS`, add a case in `MainMenu._make()`.
- New icon: add `assets/ui/icons/<n>.svg` (viewBox 0 0 64 64, 160x160), use its name anywhere.
- New painted icon: add `assets/ui/icons/<n>.png` (transparent), load it with `UiIcons.png("<n>")`; to use it through the short name everywhere (`UiWidgets.icon`, JSON `icon` keys), add it to `UiIcons.ALIASES`.
- New nav icon: add `assets/ui/icons/<n>.png` (transparent) and put `<n>` in `NavBar.TABS` (`icon`).
- New card picture: put `<card id>.webp` (about 896x1200, face-focused portrait, important parts away from the corners and the sides because the art is cropped to fill the frame opening) in `assets/ui/cards/`, then add `"art": "<card id>"` to that card in the `cards` list of `data/menu_demo.json`. In the Import dock turn **Mipmaps > Generate** on for it. A different frame image: replace `card_frame.png` and update `FRAME_SIZE` and `HOLE_PX` in `card_art.gd` (measure the opening on the image). Picture size in the grid: `CardsScreen.ART_PX`.
- New look for all buttons / cards: only `ui_theme.gd`.
- New menu background image: put it in `assets/ui/background/` and change `MenuBackground.ART`; in the Import dock turn **Mipmaps > Generate** on for it. The image is scaled to cover the screen, so keep the important part in the middle (the sides or the top/bottom get cropped).
- Nav bar look or animation speed: only the consts at the top of `nav_bar.gd`; nav bar background art: `assets/ui/icons/nav_bg.svg` (keep the top 18 viewBox units = the lip, the SVG is 256x192 px for a 128x96 viewBox).
- Top bar capsule look: the art is `assets/ui/icons/pill_bg.svg` (viewBox 64x30, 128x60 px; a rectangle with corner radius 4; keep the rounded corners within the first and last 6 units, `PillStyle.CAP_UNITS`; the middle is stretched). Capsule height: `PillBox.PILL_H` (it must match the SVG's viewBox height; if you change it, redraw the SVG with the same height). Space around the text: `UiTheme.PILL_PAD_*`. Every capsule is a `PillBox` using `UiTheme.pill()`.
- Top strip icon size (all four the same): only `TopBar.ICON_PX`; the coin is smaller by `TopBar.COIN_SCALE`; how far the icons stick out of the capsules: the icon size against `PillBox.PILL_H` (top and bottom) and `PillBox.ICON_OUT_X` (left). Order: the order of the `_pill` / `HeartPill` calls in `TopBar._init()`.
- Golden ticket banner: change numbers / title / time in the `battle_pass` key of `data/menu_demo.json`; change where the title, bar, icon and texts sit, colours and font sizes in the consts at the top of `battle_pass_banner.gd`; a new banner image = same folder `assets/ui/banners/` (1 transparent PNG/WebP with a transparent hole for the bar), then update `FRAME_ART` and the three `*_RECT` fractions (measure them on the image). In the Import dock turn **Mipmaps > Generate** on for the image. To show it only on the home tab, move `pass_banner` from `main_menu.gd` into `screens/home_screen.gd`. Rewards, buying and the real countdown are not wired.
- Level star: unlit colour = `OFF_DESATURATE` (0 real colours .. 1 grey) and `OFF_TINT` in `level_star.gd`; if the lit points look off-centre, change `STAR_CENTER`. The 5-level reward itself is not wired yet (the star only shows `(level - 1) % 5` lit points).
- Hearts: the number sits on the heart icon (`COUNT_*` in `heart_pill.gd`); the countdown and the +1 heart run inside `heart_pill.gd` for display only; nothing spends a heart when a level is lost and nothing is saved.
- Real player data: replace `MenuData.get_data()`; screens do not parse anything themselves.
- Make a button do something: connect it where it is built (e.g. the price button in `shop_screen.gd`); no button except Play and the tabs is wired yet.

## Notes
- Written without running Godot: open the project once in the editor so the new `class_name`s and SVG/PNG imports are registered, then check the Output panel.
- SVG icons are plain SVG (gradients + highlights + a darker offset layer for the 3D look), imported by Godot as textures.
- The painted PNGs (nav icons, Coin, Almas, Heart, On_star) are large and drawn small: in the Import dock turn **Mipmaps > Generate** on for them (they are drawn with `LINEAR_WITH_MIPMAPS`), otherwise they look jagged.
- Boxes use `StyleBoxFlat` (flat colour, thick bottom edge, shadow); only the full-screen backdrop is a picture (`MenuBackground`, with the `UiTheme` gradient as fallback) and the top bar capsules are SVG (`PillStyle`). Not ported from the prototype: the faint diamond pattern on the background.
