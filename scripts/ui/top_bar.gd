class_name TopBar
extends HBoxContainer
## Strip at the top of the menu: level badge, trophies, coins, gems.
## Call set_values() to refresh the numbers.

var _level: Label
var _trophies: Label
var _coins: Label
var _gems: Label


func _init() -> void:
	add_theme_constant_override("separation", 6)
	add_child(_badge())
	_trophies = _pill("cup")
	_coins = _pill("coin")
	_gems = _pill("gem")


func set_values(level: int, trophies: int, coins: int, gems: int) -> void:
	_level.text = UiTheme.fa(level)
	_trophies.text = UiTheme.fa(trophies)
	_coins.text = UiTheme.fa(coins)
	_gems.text = UiTheme.fa(gems)


func _badge() -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(52, 52)
	var star := UiWidgets.icon("star", 52)
	star.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.add_child(star)
	_level = UiWidgets.label("", 18, Color.WHITE)
	_level.set_anchors_preset(Control.PRESET_FULL_RECT)
	_level.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	c.add_child(_level)
	return c


func _pill(icon_name: String) -> Label:
	var p := UiWidgets.panel(UiTheme.pill())
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	p.add_child(h)
	h.add_child(UiWidgets.icon(icon_name, 30))
	var l := UiWidgets.label("", 15)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	add_child(p)
	return l
