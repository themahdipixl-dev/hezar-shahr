# Hezar Shahr (هزار شهر)

Marble shooter (Zuma-like) in Godot 4.3, GL Compatibility, portrait 720x1280 (mobile first).
Each season is an Iranian city. Season 1 = Tehran (5 levels).

## Entry point
- `project.godot` runs `res://scenes/main.tscn`, which only attaches `scripts/game.gd` to a Node2D.
- There is no other scene. Everything (gameplay, UI, drawing) is created and drawn in code.

## Files
- `scripts/game.gd` (~20KB): gameplay, UI, drawing. Large file: do NOT read it whole.
  Search for the specific function or section you need and read only that range.
- `scripts/cards.gd`: shooter cards, `Cards.list()` returns dictionaries
  (`id`, `name`, `desc`, `ability`, `color`). Abilities: `bomb | wild | slow | rewind`.
- `scripts/level_data.gd`: `LevelData.tehran()` returns the level list;
  `path_for(level)` builds the path (`spiral` or `snake`). New city = new static func.

## Conventions
- GDScript with static typing where practical, tabs for indentation.
- User-facing strings are Persian. Keep them as-is, do not translate or "fix" them.
- Colors are hex strings via `Color("RRGGBB")`.
- Data (levels, cards) lives in `cards.gd` / `level_data.gd`, not in `game.gd`.
- Do not add art assets; the style is code-drawn shapes.

## Do not read or touch
- `assets/` (contains a ~5MB `Tehran_field.webp`; reading it wastes a lot of tokens).
- `.godot/`, `*.import`, `*.webp`, `*.png`, `*.ttf` (binary or generated).

## Run and test
- Open `project.godot` in Godot 4.3+ and press F5. No automated tests.
- Headless syntax check: `godot --headless --check-only --script res://scripts/game.gd`

## Working on this repo (token saving)
- For small changes, ask for edits to one function in one file; do not explore the repo.
- Prefer small, targeted edits over rewriting whole files.
- If `game.gd` keeps growing, split it into smaller scripts (UI, turn/shooting logic, effects).

## Roadmap
More cards (Arash, Rostam, Simorgh), Season 2 Isfahan, progress saving, art pass.
