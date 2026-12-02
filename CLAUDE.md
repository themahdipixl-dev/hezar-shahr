# Hezar Shahr (هزار شهر)

Marble shooter (Zuma-like) in Godot 4.3, GL Compatibility, portrait 720x1280 (mobile first).
Each season is an Iranian city. Season 1 = Tehran (5 levels).

## Entry point
- `project.godot` runs `res://scenes/main.tscn`, which only attaches `scripts/game.gd` to a Node2D.
- There is no other scene. Gameplay objects and the HUD are still created in code.

## Which file to open for what
| Task | File |
|------|------|
| Menu/win/lose flow, input, level switching, wiring | `scripts/game.gd` |
| Gameplay rules: chain movement, matching, shooting, bomb, abilities, score | `scripts/board.gd` |
| Path the chain follows (smoothing, `pos_at`) | `scripts/track.gd` |
| Everything drawn on the play area (lane, balls, shooter, effects) | `scripts/board_renderer.gd` |
| Ball colours and how one ball looks | `scripts/ball_style.gd` |
| Background field image (zoom, cover, loading) | `scripts/field_background.gd` |
| HUD: labels, ability button, card buttons, overlay | `scripts/hud.gd` |
| Shooter cards (`Cards.list()`: id, name, desc, ability, color) | `scripts/cards.gd` |
| Level data (add/edit levels, layouts, difficulty) | `data/levels/<chapter>.json` |
| Level JSON loader + path generators (spiral / snake) | `scripts/level_data.gd` |

Abilities: `bomb | wild | slow | rewind`. Ball colour ids: `0..5` palette, `-1` wild, `-2` bomb.
Open only the file for the task; most are 1-6KB. `board.gd` has no drawing/UI, `board_renderer.gd` and `hud.gd` have no rules.

## Level data (chapter -> layout -> level)
One JSON per chapter (city): `data/levels/tehran.json`.
- Chapter: `id`, `field` (background image shared by the whole chapter), `layouts`, `levels`.
- Layout: the path shape, defined once and reusable. `kind: spiral` needs `turns, r0, r1, steps, sub`; `kind: snake` needs `rows, sub`.
- Level: `layout` (name of a layout), `name`, `tagline`, `colors`, `count`, `speed`, `bg`, `track` (hex without #).
  A level key overrides the same key from its layout; a level can also set its own `field`.
- To make a harder version of an existing path, add a level that names the same layout with higher `colors/count/speed`.
- `LevelData.chapter(id)` merges these into plain dictionaries (ints and Colors already converted) and logs
  an error and skips a level that has an unknown layout or missing keys. `LevelData.tehran()` = `chapter("tehran")`.
- Not done yet: difficulty formula, hand-made paths (`kind: points`), several chapters in sequence, progress saving.

## Art
Art is being made and will progressively replace the code-drawn placeholders.
- Field image: `assets/fields/Tehran_field.webp` (~5MB, in use as the level background).
  Never open, re-encode or modify it unless asked. A chapter or level can use another image via a `field` key.
- Placeholder visuals to swap for art: `ball_style.gd` (balls), `board_renderer.gd` (lane, shooter, effects), `hud.gd` (buttons/overlay).
- Optional Persian font: `assets/fonts/Vazirmatn.ttf` (loaded by `hud.gd` if present).

## Conventions
- GDScript, tabs for indentation, static typing where practical. JSON files also use tabs.
- User-facing strings are Persian. Keep them as-is, do not translate or "fix" them.
- Colors are hex strings: `Color("RRGGBB")` in code, `"RRGGBB"` in JSON.
- Data (levels, cards) lives in `data/` and `cards.gd`, not in code files that run the game.
- Scripts use `class_name` (Board, Track, BoardRenderer, BallStyle, FieldBackground, Hud, Cards, LevelData).
  Avoid circular dependencies between them: Board -> BallStyle/Track; BoardRenderer -> Board/Track/BallStyle/FieldBackground;
  game.gd -> everything; nothing depends on game.gd.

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
