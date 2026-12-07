class_name TopBar
extends HBoxContainer
## Strip at the top of the menu: three capsules, left to right: level (star, see LevelStar), coins, gems.
## (The hearts live in their own box next to the golden ticket, see HeartCard.)
## Each capsule is a PillBox: the icon sits on its left end, bigger than the capsule, and sticks out of its top, bottom and left edges.
## Coins and gems also have a plus button on the right end of the capsule (PillBox.add_plus()); not wired yet.
## Every capsule icon has the same slot size, ICON_PX (the coin is drawn a little smaller, COIN_SCALE). Call set_values() to refresh the numbers.
## Capsule widths: the free width is shared by the *_RATIO consts (coins widest, level and gems a bit narrower).

const GAP := 12              ## space between capsules; bigger than PillBox.ICON_OUT_X so an icon never touches the capsule before it
const ICON_PX := 36.0        ## size of all capsule icons (design units)
const COIN_SCALE := 0.92     ## the coin icon is this fraction of ICON_PX (1.0 = same as the others)
const PILL_FONT_SIZE := 18   ## size of the numbers in the capsules
const LEVEL_RATIO := 0.92    ## width share of the level capsule (1.0 = an equal share)
const COINS_RATIO := 1.16    ## width share of the coins capsule (the widest)
const GEMS_RATIO := 0.92     ## width share of the gems capsule

var _star: LevelStar
var _level: Label
var _coins: Label
var _gems: Label


func _init() -> void:
	add_theme_constant_override("separation", GAP)
	_star = LevelStar.new(ICON_PX)
	_level = _pill(_star, LEVEL_RATIO, false)
	_coins = _pill(UiWidgets.icon("coin", ICON_PX * COIN_SCALE), COINS_RATIO, true)
	_gems = _pill(UiWidgets.icon("gem", ICON_PX), GEMS_RATIO, true)


func set_values(level: int, coins: int, gems: int) -> void:
	_star.set_level(level)
	_level.text = UiTheme.fa(level)
	_coins.text = UiTheme.fa(coins)
	_gems.text = UiTheme.fa(gems)


## One capsule: `icon` on its left end (centred in an ICON_PX slot), a number label in the middle, `ratio` = its width share,
## `with_plus` = a plus button on the right end. Returns the label.
func _pill(icon: Control, ratio: float, with_plus: bool) -> Label:
	var l := UiWidgets.label("", PILL_FONT_SIZE)
	var p := PillBox.new()
	p.size_flags_stretch_ratio = ratio
	p.setup(icon, l, ICON_PX)
	if with_plus:
		p.add_plus()
	add_child(p)
	return l
