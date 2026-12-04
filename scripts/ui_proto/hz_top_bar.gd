class_name HzTopBar
extends MarginContainer
## Top strip: level star + three pills (trophies, coins, gems), left to right like the page
## (`.top`, direction ltr). Must not: read game data (values are passed in).

const PILL_H := 34.0
const PILL_TOP := 6.0
const LV := 46.0


func _init(level: String, trophies: String, coins: String, gems: String) -> void:
	add_theme_constant_override("margin_left", 10)
	add_theme_constant_override("margin_right", 10)
	add_theme_constant_override("margin_top", 10)
	add_theme_constant_override("margin_bottom", 6)
	var row := HzWidgets.hbox(6)
	add_child(row)
	row.add_child(_level(level))
	row.add_child(_pill("cup", trophies))
	row.add_child(_pill("coin", coins))
	row.add_child(_pill("gem", gems))


func _level(text: String) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(LV, LV)
	c.add_child(HzWidgets.icon("star", LV))
	var l := HzWidgets.label(text, 16, Color.WHITE, HzTheme.W_BLACK)
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.add_child(HzWidgets.shadowed(l, Color("7a4308"), 2))
	return c


func _pill(icon_name: String, text: String) -> Control:
	var wrap := MarginContainer.new()
	wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wrap.add_theme_constant_override("margin_top", int(PILL_TOP))
	var p := HzWidgets.panel(HzTheme.pill())
	p.custom_minimum_size = Vector2(0, PILL_H)
	p.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	wrap.add_child(p)
	var h := HzWidgets.hbox(5)
	p.add_child(h)
	var ic := HzWidgets.icon(icon_name, 30.0)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(ic)
	var l := HzWidgets.label(text, 14, HzTheme.CREAM, HzTheme.W_BOLD, HORIZONTAL_ALIGNMENT_LEFT)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	return wrap
