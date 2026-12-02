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
| Levels and path generators (spiral / snake); new city = new static func | `scripts/level_data.gd` |

Abilities: `bomb | wild | slow | rewind`. Ball colour ids: `0..5` palette, `-1` wild, `-2` bomb.
Open only the file for the task; most are 1-6KB. `board.gd` has no drawing/UI, `board_renderer.gd` and `hud.gd` have no rules.

## Art
Art is being made and will progressively replace the code-drawn placeholders.
- Field image: `assets/fields/Tehran_field.webp` (~5MB, in use as the level background).
  Never open, re-encode or modify it unless asked. A level can use another image via a `field` key in `level_data.gd`.
- Placeholder visuals to swap for art: `ball_style.gd` (balls), `board_renderer.gd` (lane, shooter, effects), `hud.gd` (buttons/overlay).
- Optional Persian font: `assets/fonts/Vazirmatn.ttf` (loaded by `hud.gd` if present).

## Conventions
- GDScript, tabs for indentation, static typing where practical.
- User-facing strings are Persian. Keep them as-is, do not translate or "fix" them.
- Colors are hex strings via `Color("RRGGBB")`.
- Data (levels, cards) lives in `cards.gd` / `level_data.gd`, not in code files that run the game.
- Scripts use `class_name` (Board, Track, BoardRenderer, BallStyle, FieldBackground, Hud, Cards, LevelData).
  Avoid circular dependencies between them: Board -> BallStyle/Track; BoardRenderer -> Board/Track/BallStyle/FieldBackground;
  game.gd -> everything; nothing depends on game.gd.

## Do not read or touch
- `assets/` binaries (`*.webp`, `*.png`, `*.ttf`, ...), `.godot/`, `*.import`.

## Run and test
- Open `project.godot` in Godot 4.3+ and press F5. No automated tests.
- Headless load check (prints script parse errors): `godot --headless --path . --quit`

## Working on this repo (token saving)
- For small changes name the file and function; do not explore the repo.
- Prefer small, targeted edits over rewriting whole files.
- Keep files small: if one grows past ~8KB, split it by responsibility.

## Roadmap
More cards (Arash, Rostam, Simorgh), Season 2 Isfahan, progress saving, art pass (in progress).
