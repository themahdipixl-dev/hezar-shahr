class_name NavBar
extends PanelContainer
## Bottom tab bar, left to right: shop, cards, home, leaderboard, clan.
## Emits `selected(id)` when a tab is pressed; select(id) only highlights.

signal selected(id: String)

const TABS := [
	{"id": "shop", "label": "فروشگاه", "icon": "shop"},
	{"id": "cards", "label": "کارت‌ها", "icon": "cards"},
	{"id": "home", "label": "خانه", "icon": "home"},
	{"id": "leaders", "label": "رتبه‌بندی", "icon": "crown"},
	{"id": "clan", "label": "کلن", "icon": "clan"},
]

var _buttons := {}


func _init() -> void:
	add_theme_stylebox_override("panel", UiTheme.flat(Color("070d2e"), 18))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	add_child(row)
	for t in TABS:
		var id: String = t.id
		var b := Button.new()
		b.text = t.label
		b.icon = UiIcons.tex(t.icon)
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, 84)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 13)
		var f := UiTheme.font()
		if f != null:
			b.add_theme_font_override("font", f)
		b.pressed.connect(func() -> void: selected.emit(id))
		row.add_child(b)
		_buttons[id] = b
	select("home")


func select(id: String) -> void:
	for k in _buttons:
		var on: bool = (k == id)
		var b: Button = _buttons[k]
		var st: StyleBox = _tab_style(on)
		for s in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(s, st)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var ink := Color.WHITE if on else Color("9fb0ea")
		for c in ["font_color", "font_hover_color", "font_pressed_color"]:
			b.add_theme_color_override(c, ink)
		b.add_theme_constant_override("icon_max_width", 46 if on else 34)
		b.size_flags_stretch_ratio = 1.5 if on else 1.0


func _tab_style(on: bool) -> StyleBoxFlat:
	var s := UiTheme.flat(UiTheme.TURQ if on else Color(0, 0, 0, 0), 16)
	if on:
		s.border_width_bottom = 4
		s.border_color = UiTheme.TURQ_DARK
	s.set_content_margin_all(4)
	return s
