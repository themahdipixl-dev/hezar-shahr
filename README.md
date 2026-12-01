# Hezar Shahr (هزار شهر)

Marble shooter where every season is an Iranian city and you build the army with AI.

## Run
1. Install Godot 4.3+
2. Import `project.godot` and press F5.

The main scene is `scenes/main.tscn`, which runs `scripts/game.gd`.
(`main.tscn` / `main.gd` in the repo root are the original single-level prototype, kept for reference.)

## Controls
- Tap / click: shoot
- Tap the shooter: swap balls
- Tap the ability bar when it is charged (100%): use the selected card's ability
- Tap a card at the bottom to switch shooter

## Project layout
- `scripts/game.gd`: core gameplay, UI and drawing (everything is drawn in code, no art assets needed)
- `scripts/cards.gd`: shooter cards and their abilities
- `scripts/level_data.gd`: levels and path generators (spiral / snake)
- Optional Persian font: put `Vazirmatn.ttf` in `assets/fonts/`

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
- [ ] More cards (Arash, Rostam, Simorgh, ...)
- [ ] Season 2: Isfahan levels
- [ ] Progress saving
- [ ] Art pass (matte Royal-Kingdom style)
