class_name TopBar
extends HBoxContainer
## Strip at the top of the menu: level star (see LevelStar), coins, gems.
## Call set_values() to refresh the numbers.

const GAP := 6
const PILL_ICON_PX := 30.0
const PILL_FONT_SIZE := 15

var _star: LevelStar
var _coins: Label
var _gems: Label


func _init() -> void:
	add_theme_constant_override("separation", GAP)
	_star = LevelStar.new()
	add_child(_star)
	_coins = _pill("coin")
	_gems = _pill("gem")


func set_values(level: int, coins: int, gems: int) -> void:
	_star.set_level(level)
	_coins.text = UiTheme.fa(coins)
	_gems.text = UiTheme.fa(gems)


func _pill(icon_name: String) -> Label:
	var p := UiWidgets.panel(UiTheme.pill())
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	p.add_child(h)
	h.add_child(UiWidgets.icon(icon_name, PILL_ICON_PX))
	var l := UiWidgets.label("", PILL_FONT_SIZE)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	add_child(p)
	return l
