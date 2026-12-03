# Hezar Shahr (هزار شهر)

Marble shooter (Zuma-like) in Godot 4.3, GL Compatibility, portrait 720x1280 (mobile first).
Each season is an Iranian city. Season 1 = Tehran (5 levels).

## Entry point
- `project.godot` runs `res://scenes/main.tscn`, which only attaches `scripts/game.gd` to a Node2D.
- There is no other game scene. Gameplay objects and the HUD are still created in code.
- `tools/path_editor.tscn` is the level editor dev tool (run it with F6 / Run Current Scene), not part of the game.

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
| HUD: labels, ability button, card buttons, overlay | `scripts/hud.gd` |
| Shooter cards (`Cards.list()`: id, name, desc, ability, color) | `scripts/cards.gd` |
| Level data (add/edit levels, layouts, difficulty curve) | `data/levels/<chapter>.json` |
| Level JSON loader, difficulty curve, path generators | `scripts/level_data.gd` |
| Level editor canvas (draw path, switch levels, save) | `tools/path_editor.gd` |
| Level editor touch UI (Path / Level / Chapter / File pages) | `tools/level_panel.gd` |
| Level editor data (load, save, file format, layout copy-on-write) | `tools/chapter_edit.gd` |
| Touch-friendly control builders (buttons, steppers, colour rows) | `tools/ui_kit.gd` |

Abilities: `bomb | wild | slow | rewind`. Ball colour ids: `0..5` palette, `-1` wild, `-2` bomb.
Open only the file for the task; most are 1-6KB. `board.gd` has no drawing/UI, `board_renderer.gd` and `hud.gd` have no rules.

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
- Placeholder visuals to swap for art: `ball_style.gd` (balls), `board_renderer.gd` (lane, shooter, effects), `hud.gd` (buttons/overlay).
- Optional Persian font: `assets/fonts/Vazirmatn.ttf` (loaded by `hud.gd` if present).

## Conventions
- GDScript, tabs for indentation, static typing where practical. JSON files also use tabs.
- User-facing strings are Persian. Keep them as-is, do not translate or "fix" them. (The dev tools in `tools/` use English labels.)
- Colors are hex strings: `Color("RRGGBB")` in code, `"RRGGBB"` in JSON.
- Data (levels, cards) lives in `data/` and `cards.gd`, not in code files that run the game.
- Scripts use `class_name` (Board, Track, BoardRenderer, BallStyle, FieldBackground, Hud, Cards, LevelData; tools: LevelPanel, ChapterEdit, UiKit).
  Avoid circular dependencies between them: Board -> BallStyle/Track; BoardRenderer -> Board/Track/BallStyle/FieldBackground;
  LevelData -> BallStyle; ChapterEdit -> LevelData/FieldBackground; LevelPanel -> UiKit/ChapterEdit/LevelData/BallStyle;
  game.gd and tools/path_editor.gd -> everything; nothing in the game depends on tools/.

## Do not read or touch
- `assets/` binaries (`*.webp`, `*.png`, `*.ttf`, ...), `.godot/`, `*.import`.

## Run and test
- Open `project.godot` in Godot 4.3+ and press F5. No automated tests.
- Headless load check (prints script parse errors): `godot --headless --path . --quit`
- Mobile export: add `*.json` to the export preset's "Filters to export non-resource files" so `data/levels` is included.

## Working on this repo (token saving)
- For small changes name the file and function; do not explore the repo.
- Prefer small, targeted edits over rewriting whole files.
- Keep files small: if one grows past ~8KB, split it by responsibility.

## Roadmap
More cards (Arash, Rostam, Simorgh), Season 2 Isfahan, progress saving, art pass (in progress).
