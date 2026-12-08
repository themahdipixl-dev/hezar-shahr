# Hezar Shahr (هزار شهر)

Marble shooter where every season is an Iranian city and you build the army with AI.

## Run
1. Install Godot 4.3+
2. Import `project.godot` and press F5.

The main scene is `scenes/main.tscn`, which runs `scripts/game.gd`.

## Controls
- Tap / click: shoot
- Tap the shooter: swap balls
- Tap the ability bar when it is charged (100%): use the selected card's ability
- Tap a card at the bottom to switch shooter

## Project layout
- `scripts/game.gd`: game flow (menu / play / win / lose), input, wiring of the parts below
- `scripts/board.gd`: gameplay rules and state (chain, matching, shooting, abilities, score)
- `scripts/track.gd`: the path the chain travels on
- `scripts/board_renderer.gd`: draws the play area (lane, balls, shooter, effects)
- `scripts/ball_style.gd`: ball colours and ball drawing
- `scripts/field_background.gd`: background field image
- `scripts/hud.gd`: HUD, card buttons and the win/lose overlay
- `scripts/cards.gd`: shooter cards and their abilities
- `scripts/level_data.gd`: loads level JSON, applies the difficulty curve, generates paths
- `scripts/ui/`: main menu (shop / cards / home / leaderboard / clan tabs, bottom nav bar); start with `scripts/ui/README.md`
- `scripts/ui/menu_background.gd`: the full-screen background image of the main menu
- `scripts/ui/card_art.gd`: a card picture (painted character art under the gold card frame), used by the Cards tab
- `scripts/ui_proto/`: pixel-exact port of the HTML menu prototype (`Hz*` classes), preview only, not used by the game yet; start with `scripts/ui_proto/README.md`
- `scenes/ui_proto.tscn`: preview scene for `scripts/ui_proto/` (run with F6)
- `data/levels/`: one JSON per chapter (city): layouts (path shapes), levels and the difficulty curve
- `tools/path_editor.tscn`: dev tool to draw hand-made paths on the art (run with F6)
- `assets/fields/`: level background images (`Tehran_field.webp`)
- `assets/ui/background/`: main menu background image (`blue_puffy_scales.png`, used by `scripts/ui/menu_background.gd`)
- `assets/ui/fonts/`: the game font, Lalezar (`Lalezar-Regular.ttf`, set as the project default font)
- `assets/ui/banners/`: big painted menu banners (`golden_ticket_frame.webp`, the golden ticket, used by `scripts/ui/battle_pass_banner.gd`)
- `assets/ui/cards/`: card pictures (`card_frame.png` gold frame, one `<card id>.webp` portrait per card, e.g. `rostam.webp`; used by `scripts/ui/card_art.gd`)

Art is being added step by step; the remaining code-drawn shapes (balls, lane, shooter, HUD) are placeholders that will be replaced by real art.

## Code organization
The project is kept tidy so any change (edit, add, remove) can go straight to the right file without searching:
- One job per file, named after that job; one `class_name` per file, matching the file name. Files stay small (~8KB), split when they grow.
- Files live in the folder for their kind: `scripts/` (game), `scripts/ui/` (menu), `tools/` (dev tools), `data/` (content), `assets/` (art).
- Tunable numbers (sizes, colours, times) are named constants at the top of the file; content lives in `data/`, not in code.
- Every file starts with a short `##` comment saying what it does.
- When a file is added, renamed or deleted, the file maps (this "Project layout", `CLAUDE.md`, `scripts/ui/README.md`) are updated in the same change.
- Deleted means gone: no dead code, commented-out code or leftover copies.

## Levels
A chapter file (`data/levels/tehran.json`) has a background `field`, a set of `layouts` (path shapes) and a list of `levels`.
Each level names a layout, so one path can be reused at different difficulties. A level that leaves out `colors`, `count` and `speed`
gets them from the chapter's difficulty `curve`, so a new level can be as short as `{ "layout": "snake_4rows" }`.
Hand-made paths (`kind: points`) are drawn with the path editor and pasted into `layouts`.

## Cards
| Card | Ability |
|------|---------|
| Cannoneer (توپچی) | Explosive ball |
| Storyteller (نقال) | Wild ball |
| Clockmaker (ساعت‌ساز) | Slows the chain |
| Mountaineer (کوهنورد) | Pushes the chain back |

## Roadmap
- [x] Shooter cards with abilities (first 4)
- [x] Season 1: Tehran levels (5 levels)
- [x] Level data in JSON (chapter / layout / level)
- [x] Difficulty curve and path editor (first version)
- [ ] 20-30 levels per chapter using the curve and hand-made paths
- [ ] More cards (Arash, Rostam, Simorgh, ...)
- [ ] Season 2: Isfahan levels
- [ ] Progress saving
- [ ] Art pass (matte Royal-Kingdom style), in progress: field background done for Tehran
