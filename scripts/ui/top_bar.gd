class_name TopBar
extends HBoxContainer
## Strip at the top of the menu: four capsules, left to right: level (star, see LevelStar), hearts (see HeartPill), coins, gems.
## Call set_values() / set_hearts() to refresh the numbers.

const GAP := 6
const PILL_ICON_PX := 30.0
const PILL_FONT_SIZE := 15

var _star: LevelStar
var _hearts: HeartPill
var _level: Label
var _coins: Label
var _gems: Label


func _init() -> void:
	add_theme_constant_override("separation", GAP)
	_star = LevelStar.new()
	_level = _pill(_star)
	_hearts = HeartPill.new()
	add_child(_hearts)
	_coins = _pill(UiWidgets.icon("coin", PILL_ICON_PX))
	_gems = _pill(UiWidgets.icon("gem", PILL_ICON_PX))


func set_values(level: int, coins: int, gems: int) -> void:
	_star.set_level(level)
	_level.text = UiTheme.fa(level)
	_coins.text = UiTheme.fa(coins)
	_gems.text = UiTheme.fa(gems)


func set_hearts(count: int, max_count: int, regen_sec: float, next_in_sec: float) -> void:
	_hearts.set_hearts(count, max_count, regen_sec, next_in_sec)


## One capsule: `icon` then a number label. Returns the label.
func _pill(icon: Control) -> Label:
	var p := UiWidgets.panel(UiTheme.pill())
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	p.add_child(h)
	h.add_child(icon)
	var l := UiWidgets.label("", PILL_FONT_SIZE)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	add_child(p)
	return l
