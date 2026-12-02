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
- `data/levels/`: one JSON per chapter (city): layouts (path shapes), levels and the difficulty curve
- `tools/path_editor.tscn`: dev tool to draw hand-made paths on the art (run with F6)
- `assets/fields/`: level background images (`Tehran_field.webp`)
- Optional Persian font: put `Vazirmatn.ttf` in `assets/fonts/`

Art is being added step by step; the remaining code-drawn shapes (balls, lane, shooter, HUD) are placeholders that will be replaced by real art.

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
