class_name TopBar
extends HBoxContainer
## Strip at the top of the menu: four capsules, left to right: level (star, see LevelStar), hearts (see HeartPill), coins, gems.
## Each capsule is a PillBox: the icon sits on its left end, bigger than the capsule, and sticks out of its top, bottom and left edges.
## Every capsule icon has the same slot size, ICON_PX (the coin is drawn a little smaller, COIN_SCALE). Call set_values() / set_hearts() to refresh the numbers.

const GAP := 12              ## space between capsules; bigger than PillBox.ICON_OUT_X so an icon never touches the capsule before it
const ICON_PX := 36.0        ## size of all four capsule icons (design units)
const COIN_SCALE := 0.92     ## the coin icon is this fraction of ICON_PX (1.0 = same as the others)
const PILL_FONT_SIZE := 14

var _star: LevelStar
var _hearts: HeartPill
var _level: Label
var _coins: Label
var _gems: Label


func _init() -> void:
	add_theme_constant_override("separation", GAP)
	_star = LevelStar.new(ICON_PX)
	_level = _pill(_star)
	_hearts = HeartPill.new(ICON_PX)
	add_child(_hearts)
	_coins = _pill(UiWidgets.icon("coin", ICON_PX * COIN_SCALE))
	_gems = _pill(UiWidgets.icon("gem", ICON_PX))


func set_values(level: int, coins: int, gems: int) -> void:
	_star.set_level(level)
	_level.text = UiTheme.fa(level)
	_coins.text = UiTheme.fa(coins)
	_gems.text = UiTheme.fa(gems)


func set_hearts(count: int, max_count: int, regen_sec: float, next_in_sec: float) -> void:
	_hearts.set_hearts(count, max_count, regen_sec, next_in_sec)


## One capsule: `icon` on its left end (centred in an ICON_PX slot), a number label in the middle. Returns the label.
func _pill(icon: Control) -> Label:
	var l := UiWidgets.label("", PILL_FONT_SIZE)
	var p := PillBox.new()
	p.setup(icon, l, ICON_PX)
	add_child(p)
	return l
