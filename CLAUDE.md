# Hezar Shahr (هزار شهر)

Marble shooter (Zuma-like) in Godot 4.3, GL Compatibility, portrait 720x1280 (mobile first).
Each season is an Iranian city. Season 1 = Tehran (5 levels).

## Entry point
- `project.godot` runs `res://scenes/main.tscn`, which only attaches `scripts/game.gd` to a Node2D.
- There is no other game scene. Gameplay objects, the HUD and the main menu are all created in code.
- The game starts on the main menu (`scripts/ui/`, CanvasLayer 100, covers everything). Play -> level 1. The win/lose overlay has a "منو" button back to the menu.
- `tools/path_editor.tscn` is the level editor dev tool (run it with F6 / Run Current Scene), not part of the game.
- `scenes/ui_proto.tscn` is a preview scene for the `scripts/ui_proto/` menu prototype (run it with F6), not part of the game.

## Which file to open for what
| Task | File |
|------|------|
| Menu/win/lose flow, input, level switching, wiring | `scripts/game.gd` |
| Gameplay rules: chain movement, matching, shooting, bomb, abilities, score | `scripts/board.gd` |
| Path the chain follows (smoothing, `pos_at`) | `scripts/track.gd` |
| Everything drawn on the play area (lane, balls, shooter, effects) | `scripts/board_renderer.gd` |
| Wells at both path ends, start lid, ball shrink near the ends | `scripts/track_ends.gd` |
| Ball colours and how one ball looks | `scripts/ball_style.gd` |
| Background field image (zoom, cover, loading) | `scripts/field_background.gd` |
| **Menu background** (full-screen painted image behind the whole main menu: which image, cover scaling, gradient fallback) | `scripts/ui/menu_background.gd` (image: `assets/ui/background/blue_puffy_scales.png`) |
| In-game HUD: labels, ability button, card buttons, win/lose overlay | `scripts/hud.gd` |
| Shooter cards (`Cards.list()`: id, name, desc, ability, color) | `scripts/cards.gd` |
| Level data (add/edit levels, layouts, difficulty curve) | `data/levels/<chapter>.json` |
| Level JSON loader, difficulty curve, path generators | `scripts/level_data.gd` |
| **Main menu** (shop / cards / home / leaderboard / clan tabs): anything | `scripts/ui/README.md` first (it has its own file map), then only the one file |
| **Golden ticket banner** (بلیت طلایی, battle pass, painted ticket image under the top strip): where title / bar / icon sit on the image, colours, font sizes | `scripts/ui/battle_pass_banner.gd` (image: `assets/ui/banners/golden_ticket_frame.webp`) |
| **Card picture** (painted character art cropped under the gold card frame, shown in the Cards tab tiles): frame opening position, art folder, file extension | `scripts/ui/card_art.gd` (images: `assets/ui/cards/card_frame.png`, `assets/ui/cards/<card id>.webp`; a card gets its picture from the `art` key in `data/menu_demo.json`) |
| **UI prototype** (exact port of the HTML menu, `Hz*` classes, preview only): anything | `scripts/ui_proto/README.md` first (it has its own file map), then only the one file |
| Menu demo content (names, prices, trophies, chests, hearts, battle pass numbers) | `data/menu_demo.json` |
| Level editor canvas (draw path, switch levels, save) | `tools/path_editor.gd` |
| Level editor touch UI (Path / Level / Chapter / File pages) | `tools/level_panel.gd` |
| Level editor data (load, save, file format, layout copy-on-write) | `tools/chapter_edit.gd` |
| Touch-friendly control builders (buttons, steppers, colour rows) | `tools/ui_kit.gd` |

Abilities: `bomb | wild | slow | rewind`. Ball colour ids: `0..5` palette, `-1` wild, `-2` bomb.
Open only the file for the task; most are 1-6KB. `board.gd` has no drawing/UI, `board_renderer.gd` and `hud.gd` have no rules.
Menu quick map (details in `scripts/ui/README.md`): look/colours -> `ui_theme.gd`; background image -> `menu_background.gd`; top strip (level, hearts, coins, gems) -> `top_bar.gd`; golden ticket banner under the top strip -> `battle_pass_banner.gd`; card picture (art + gold frame) -> `card_art.gd`; one capsule (layout, icon sticking out of it) -> `pill_box.gd`; capsule background (SVG) -> `pill_style.gd` + `assets/ui/icons/pill_bg.svg`; star icon (5 points = 5 levels) -> `level_star.gd`; hearts capsule + regen timer -> `heart_pill.gd`; one tab -> `scripts/ui/screens/<tab>_screen.gd`; tab order/icons -> `nav_bar.gd`.

## Level data (chapter -> layout -> level)
One JSON per chapter (city): `data/levels/tehran.json`.
- Chapter: `id`, `title`, `field` (background image of the whole chapter), `bg`, `track` (default colours), `curve`, `layouts`, `levels`.
- Layout: the path shape, defined once and reusable. `kind: spiral` needs `turns, r0, r1, steps, sub`;
  `kind: snake` needs `rows, sub`; `kind: points` needs `points: [[x, y], ...]` and `sub` (made with the level editor).
- Level: `layout` (name of a layout) plus anything it wants to override: `name`, `tagline`, `colors`, `count`, `speed`, `bg`, `track`, `field`
  (hex colours without #). A level key overrides the same key from its layout; missing keys come from the layout, then the chapter
  (`title` is the default `name`).
- Difficulty curve: a level that omits `colors`/`count`/`speed` gets them from the chapter's `curve`:
  `{ "colors": [from, to], "count": [from, to], "speed": [from, to], "power": 1.0, "relief_every": 5, "relief": 0.15 }`.
  The curve levels (in file order) run from the first value to the last. `power` > 1 stays easy for longer. Every
  `relief_every`-th curve level (not the first) is eased by `relief` as a breather. `count` snaps to 5, `speed` to 0.5, `colors` is clamped to 2..palette size.
  So a new level can be just `{ "layout": "snake_4rows" }`. Levels with all three values set are not part of the curve.
- To make a harder version of an existing path, add a level that names the same layout.
- `LevelData.chapter(id)` returns plain dictionaries (ints and Colors already converted) and logs an error and skips a level
  with an unknown layout or missing keys. `LevelData.tehran()` = `chapter("tehran")`.
- The curve numbers in `tehran.json` are placeholders that continue after level 5; tune them by playing.
- Not done yet: several chapters in sequence, global level numbers, progress saving.

## Level editor
Open `tools/path_editor.tscn`, press F6 (Run Current Scene). It edits `data/levels/<chapter_id>.json` (`chapter_id` export, default `tehran`)
and is made for touch; mouse and keyboard also work. Bottom bar: `< >` switch level, `+` new, `Dup`, `Del` (tap twice), then four tabs
(tap a tab again to hide it):
- **Path**: pick the level's layout (`< >`, `New` copies it), kind Points / Spiral / Snake, its numbers (turns, radii, steps, rows, smoothing).
  Points: modes Add/Move, Insert, Delete, Undo, Clear (tap twice), Copy / Paste path JSON. Tap the map to add a point, drag a point to move it.
  Switching spiral/snake -> Points keeps the current shape as editable points.
- **Level**: name, tagline, colours, balls, speed (each can be `Auto` = from the chapter curve), background / lane colour, field image override.
- **Chapter**: title, field image, default colours, the difficulty curve.
- **File**: Save (writes `res://data/levels/<id>.json`, falls back to the clipboard if the folder is read-only), Reload, Copy all / Paste all, Remove unused layouts.
Editing a layout that other levels also use first makes a copy for that level, so other levels do not change.
The first path point must be outside the screen edge and the last one is the hole. The top label shows how many balls fit the path.
Set `field_path`-style images with the `Field` rows. Nothing is written until Save.

## Main menu (summary; full map in `scripts/ui/README.md`)
Style: chunky "3D" boxes (flat face + thick darker bottom edge) and stylized icons (SVG and painted PNG), ported from the HTML prototype
(`هزار_شهر___پروتوتایپ_UI.html`). Tabs, left to right: shop, cards, home (default), leaderboard, clan.
- Built entirely in code (no scenes). `game.gd` calls `menu.build(self)` once and `menu.open("home")`; Play emits `play_pressed`.
- All content comes from `data/menu_demo.json` through `MenuData.get_data()` (demo values; swap this one function for real player data).
- Top strip: four capsules (`PillBox`) with a stylized 3D SVG background (`pill_bg.svg`, drawn by `PillStyle`, same look as the bottom nav bar). Each icon is big and sits on the capsule's left end, sticking out of its top, bottom and left edges: level (5-point star, one point lights per level, so 5 levels = one reward), hearts (the number of hearts left is drawn on the heart icon; the 20 minute countdown per heart is the text in the middle of the capsule), coins, gems. Art: `On_star.png` (the unlit star is made from it by a shader), `Heart.png`, `Coin.png`, `Almas.png`.
- Golden ticket banner ("بلیت طلایی", battle pass): a painted gold ticket image right under the top strip, shown on every tab. Built by `BattlePassBanner` (`battle_pass_banner.gd`) from `assets/ui/banners/golden_ticket_frame.webp`: crown icon in the octagon on the left, the title ("بلیت طلایی") on the title plate on top, a slim progress bar `done/total` with the time left at its right end (the bar is drawn under the image and shows through a transparent hole in it), purple ribbon with a star on the right (part of the image). Every part is placed with fractions of the image (`TITLE_RECT`, `BAR_RECT`, `ICON_RECT`) and the banner keeps the image's aspect ratio. Numbers from the `battle_pass` key of `data/menu_demo.json` (missing key = hidden). Display only.
- Card pictures: in the Cards tab a card whose entry in `data/menu_demo.json` has an `art` key (e.g. `"art": "rostam"`) shows its painted picture inside the gold frame instead of an icon. Built by `CardArt` (`card_art.gd`) from `assets/ui/cards/card_frame.png` (676x940, transparent, opening at 68,71 size 540x799) and `assets/ui/cards/<art>.webp` (896x1200, cropped to fill the opening, drawn under the frame). `UiWidgets.tile()` takes the `art_name` parameter; `CardsScreen` sets the picture width (`ART_PX`). Cards without `art` keep their icon. Display only.
- Icons: `assets/ui/icons/<n>.svg` (12 small text SVGs, 64x64 viewBox). Names: cup shop cards home crown clan chest bomb wild slow back lock.
  Painted PNGs: `Coin.png`, `Almas.png`, `Heart.png`, `On_star.png` plus the nav icons. The short names `coin`, `gem`, `star`, `heart` still work everywhere (`UiIcons.ALIASES` points them at the PNGs).
- Not wired yet: shop / clan / card buttons do nothing, chests do not open, the 5-level star reward is only drawn (nothing is given), the golden ticket has no rewards or buying and its time is plain text, hearts are not spent on a lost level, coins/gems/hearts are demo numbers, no progress saving.

## UI prototype (summary; full map in `scripts/ui_proto/README.md`)
A second, pixel-exact Godot port of the same HTML prototype (gradient boxes, 430px design width scaled to the screen), kept apart from the
game menu. Classes are prefixed `Hz`, so they do not clash with `UiTheme` / `NavBar`. Nothing in the game uses it yet; preview it with
`scenes/ui_proto.tscn` (F6). To use it in the game, add `HzMenu.new()` to a scene and connect its `play_pressed` signal.
Icons are SVG text inside `hz_icons.gd` (no files needed); the font is Lalezar from `assets/ui/fonts/` (falls back to the default font if missing).

## Art
Art is being made and will progressively replace the code-drawn placeholders.
- Field image: `assets/fields/Tehran_field.webp` (~5MB, in use as the level background).
  Never open, re-encode or modify it unless asked. A chapter or level can use another image via a `field` key.
- Track channel: `assets/tracks/track_strip.png` (tiled by `TrackArt`).
- Path ends (`scripts/track_ends.gd`), transparent PNGs, 256x256:
  - `assets/tracks/manhole_end.png`: open pit, drawn 96 units wide at BOTH the first path point (start) and the last (the hole).
    If it is missing the old white circle is drawn instead.
  - `assets/tracks/manhole_lid.png`: loose lid, drawn 76 units wide ON TOP of the balls at the start only, `LID_BACK` units behind the
    first point (against the path direction), so balls come out from under it. Optional.
- Menu icons: `assets/ui/icons/*.svg` and painted `*.png` (see above). Safe to open, but only when changing an icon.
- Menu banners: `assets/ui/banners/golden_ticket_frame.webp` (1024x386, transparent; the progress slot is a transparent hole), loaded by `battle_pass_banner.gd`.
  In the Import dock turn **Mipmaps > Generate** on for it (it is drawn smaller than 1024 px wide). A new banner image goes in the same folder.
- Card pictures: `assets/ui/cards/card_frame.png` (676x940, transparent gold frame) and one `assets/ui/cards/<card id>.webp` per card (896x1200 painted face-focused portrait; `rostam.webp` exists), loaded by `card_art.gd`.
  In the Import dock turn **Mipmaps > Generate** on for them (they are drawn much smaller). A new card picture goes in the same folder, then add `"art": "<name>"` to that card in `data/menu_demo.json`.
  If the frame image is replaced by one with a different size or opening, update `FRAME_SIZE` and `HOLE_PX` in `card_art.gd`.
- Menu background: `assets/ui/background/blue_puffy_scales.png` (1500x2000, painted blue scales), loaded by `menu_background.gd` and scaled to cover the screen (falls back to the `UiTheme.backdrop()` gradient if it is missing).
  In the Import dock turn **Mipmaps > Generate** on for it (it is drawn smaller than its size). A new background image goes in the same folder, then change `MenuBackground.ART`.
- Placeholder visuals to swap for art: `ball_style.gd` (balls), `board_renderer.gd` (lane, shooter, effects), `hud.gd` (buttons/overlay).
- Font: Lalezar (one weight), `assets/ui/fonts/Lalezar-Regular.ttf`. It is the project default font (`project.godot`, `gui/theme/custom_font`), so `hud.gd` and every Label/Button get it; `ui_theme.gd` and `hz_theme.gd` also load it by path.

## Conventions
- GDScript, tabs for indentation, static typing where practical. JSON files also use tabs.
- User-facing strings are Persian. Keep them as-is, do not translate or "fix" them. (The dev tools in `tools/` use English labels.)
- Colors are hex strings: `Color("RRGGBB")` in code, `"RRGGBB"` in JSON.
- Data (levels, cards, menu demo content) lives in `data/` and `cards.gd`, not in code files that run the game.
- Scripts use `class_name` (Board, Track, BoardRenderer, BallStyle, FieldBackground, Hud, Cards, LevelData; menu: MainMenu, MenuBackground, TopBar, BattlePassBanner, CardArt, PillBox, LevelStar, HeartPill, NavBar,
  HomeScreen, ShopScreen, CardsScreen, LeadersScreen, ClanScreen, UiTheme, PillStyle, UiWidgets, UiIcons, MenuData; UI prototype: HzMenu, HzTopBar, HzNav,
  HzScreens, HzTheme, HzBox, HzButton, HzWidgets, HzBackground, HzIcons; tools: LevelPanel, ChapterEdit, UiKit).
  Avoid circular dependencies between them: Board -> BallStyle/Track; BoardRenderer -> Board/Track/BallStyle/FieldBackground;
  LevelData -> BallStyle; ChapterEdit -> LevelData/FieldBackground; LevelPanel -> UiKit/ChapterEdit/LevelData/BallStyle;
  MainMenu -> MenuBackground -> UiTheme; MainMenu -> TopBar/BattlePassBanner/NavBar/screens -> UiWidgets -> UiTheme/UiIcons; UiWidgets -> CardArt (CardArt depends on nothing); UiTheme -> PillStyle -> UiIcons; TopBar -> PillBox/LevelStar/HeartPill -> UiWidgets/UiTheme/UiIcons; HeartPill -> PillBox -> UiTheme; BattlePassBanner -> UiWidgets/UiTheme; screens read data only through MenuData;
  HzMenu -> HzTopBar/HzNav/HzScreens -> HzButton/HzWidgets -> HzTheme/HzBox/HzIcons (HzBackground is used by HzMenu only);
  game.gd and tools/path_editor.gd -> everything; nothing in the game depends on tools/, nothing in scripts/ui/ depends on Board/Hud,
  nothing in scripts/ui_proto/ depends on anything outside it.
- Menu numbers are shown with Persian digits via `UiTheme.fa(n)`; JSON text that already has Persian digits is used as-is.

## Code organization (keep everything easy to find)
The owner gives short commands (change / add / remove something) and expects them to be done without searching the repo.
So every file and piece of code must be tidy and findable from the file map above. Always:
- **One job per file.** Name the file after that job (`nav_bar.gd`, `shop_screen.gd`). One `class_name` per file, matching the file name
  (`NavBar` -> `nav_bar.gd`). If a file grows past ~8KB or starts doing a second job, split it.
- **Put it in the right folder.** Game rules/drawing -> `scripts/`; menu -> `scripts/ui/` (tabs in `scripts/ui/screens/`); dev tools -> `tools/`;
  content/numbers -> `data/`; art -> `assets/<kind>/`. Do not add a new top-level folder without adding it to the map.
- **Keep the map current in the same change.** When a file is added, renamed, split or deleted, update the table "Which file to open for what"
  here, the `class_name` list under Conventions, `README.md` "Project layout", and `scripts/ui/README.md` for anything in the menu.
  If the map and the code disagree, the task is not finished.
- **Start every script with a `##` comment**: what the file does and what it must not do (e.g. "no drawing, only rules").
- **Order inside a file is always the same**: `class_name`/`extends`, doc comment, signals, constants (all tunable sizes, colours, times as named
  `const`s at the top, no magic numbers in the middle of code), vars, `_init`/`_ready`, public functions, private `_functions`.
  Small functions with clear verb names, so one edit touches one function.
- **Data, not code.** Levels, cards, menu demo content, prices, texts that are data go in `data/` or the one data file for them.
- **Deleting means deleting.** Remove the file, its table row, its `class_name` entry and every reference to it. No commented-out code,
  no unused functions, no leftover copies (`_old`, `_backup`, `_v2`).
- **No duplicate logic.** If two files need the same thing, put it in one place (e.g. `ui_theme.gd`, `ui_widgets.gd`, `tools/ui_kit.gd`) and call it.

## Do not read or touch
- `assets/` binaries (`*.webp`, `*.png`, `*.ttf`, ...), `.godot/`, `*.import`.

## Run and test
- Open `project.godot` in Godot 4.3+ and press F5. No automated tests.
- Headless load check (prints script parse errors): `godot --headless --path . --quit`
- The menu code was written without running Godot: after pulling, open the project once in the editor (registers the new `class_name`s and imports the SVG icons) and read the Output panel.
- Mobile export: add `*.json` to the export preset's "Filters to export non-resource files" so `data/levels` and `data/menu_demo.json` are included.

## Working on this repo (token saving)
- For small changes name the file and function; do not explore the repo.
- Prefer small, targeted edits over rewriting whole files.
- Keep files small: if one grows past ~8KB, split it by responsibility.
- Menu changes: read `scripts/ui/README.md` and the one file it points to; never read the whole `scripts/ui/` folder.
- Use the file map first (it exists so you do not have to search). Only search the repo if the map has no entry, then add the entry.

## Roadmap
More cards (Arash, Rostam, Simorgh), Season 2 Isfahan, progress saving, art pass (in progress),
real player data + working buttons in the menu (shop, chests, clan), the reward every 5 levels (the star in the top strip already shows the count),
golden ticket rewards and real countdown (the banner only shows demo numbers),
spending a heart on a lost level (the hearts capsule already counts down).
