class_name NavBar
extends PanelContainer
## Bottom tab bar, left to right: shop, cards, home, leaderboard, clan.
## Full-width bar attached to the bottom edge of the screen (not a floating island).
## Tabs are chunky segments that touch each other; the active one turns gold, rises above
## the bar and its icon grows with a small bounce.
## Emits `selected(id)` when a tab is pressed; select(id) only highlights.

signal selected(id: String)

const TABS := [
	{"id": "shop", "label": "فروشگاه", "icon": "shop"},
	{"id": "cards", "label": "کارت‌ها", "icon": "cards"},
	{"id": "home", "label": "خانه", "icon": "home"},
	{"id": "leaders", "label": "رتبه‌بندی", "icon": "crown"},
	{"id": "clan", "label": "کلن", "icon": "clan"},
]

const BAR_H := 84.0       ## height of an inactive tab (design units)
const LIFT := 10.0        ## how much taller the active tab is (it rises above the others)
const EDGE_H := 5         ## thick darker bottom edge of every segment
const SEPARATOR_W := 2    ## dark line between inactive segments
const TOP_RADIUS := 12    ## rounded top corners of the active tab
const ICON_OFF := 38.0
const ICON_ON := 52.0
const FONT_SIZE := 14
const INK_OFF := Color("8fa2e6")
const INK_ON := UiTheme.GOLD_TEXT
const FACE_OFF := UiTheme.LAPIS
const BAR_COLOR := Color("070d2e")
const ANIM := 0.3

var _buttons := {}
var _icon_w := {}
var _ink := {}
var _tab_tween := {}
var _press_tween := {}
var _stack: Control
var _row: HBoxContainer
var _style_off: StyleBoxFlat
var _style_on: StyleBoxFlat
var _current := ""
var _pad_bottom := 0.0


func _init() -> void:
	_style_off = _make_style(false)
	_style_on = _make_style(true)
	_apply_panel()
	_stack = Control.new()
	_stack.custom_minimum_size = Vector2(0, BAR_H + LIFT)
	add_child(_stack)

	_row = HBoxContainer.new()
	_row.set_anchors_preset(Control.PRESET_FULL_RECT)
	_row.add_theme_constant_override("separation", 0)
	_stack.add_child(_row)

	var f := UiTheme.font()
	for t in TABS:
		var id: String = t.id
		var b := Button.new()
		b.text = t.label
		b.icon = UiIcons.tex(t.icon)
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, BAR_H)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.size_flags_vertical = Control.SIZE_SHRINK_END
		b.add_theme_font_size_override("font_size", FONT_SIZE)
		b.add_theme_constant_override("h_separation", 2)
		if f != null:
			b.add_theme_font_override("font", f)
		b.pressed.connect(func() -> void: selected.emit(id))
		b.button_down.connect(_press.bind(id, 0.92))
		b.button_up.connect(_press.bind(id, 1.0))
		b.resized.connect(func() -> void: b.pivot_offset = b.size * 0.5)
		_row.add_child(b)
		_buttons[id] = b
		_icon_w[id] = ICON_OFF
		_ink[id] = INK_OFF
		_look_style(false, id)
		_look_size(ICON_OFF, id)
		_look_ink(1.0, id, INK_OFF, INK_OFF)
	select("home")


## Extra space under the tabs (phone home indicator / notch), in design units.
func set_bottom_inset(units: float) -> void:
	_pad_bottom = maxf(0.0, units)
	_apply_panel()


func select(id: String) -> void:
	if not _buttons.has(id):
		return
	var first := _current == ""
	_current = id
	for k in _buttons:
		_animate_tab(k, k == id, first)


func _make_style(on: bool) -> StyleBoxFlat:
	var s := UiTheme.flat(UiTheme.GOLD if on else FACE_OFF, 0)
	s.border_width_bottom = EDGE_H
	if on:
		s.border_color = UiTheme.GOLD_DARK
		s.corner_radius_top_left = TOP_RADIUS
		s.corner_radius_top_right = TOP_RADIUS
	else:
		s.border_color = UiTheme.NAVY
		s.border_width_right = SEPARATOR_W
	return s


func _apply_panel() -> void:
	var s := UiTheme.flat(BAR_COLOR, 0)
	s.border_width_top = 3
	s.border_color = Color("1a2562")
	s.shadow_color = Color(0, 0, 0, 0.45)
	s.shadow_size = 10
	s.shadow_offset = Vector2(0, -3)
	s.content_margin_left = 0
	s.content_margin_right = 0
	s.content_margin_top = 0
	s.content_margin_bottom = _pad_bottom
	add_theme_stylebox_override("panel", s)


func _animate_tab(id: String, on: bool, instant: bool) -> void:
	var to_w := ICON_ON if on else ICON_OFF
	var to_ink := INK_ON if on else INK_OFF
	var to_h := BAR_H + LIFT if on else BAR_H
	var from_w: float = _icon_w[id]
	var from_ink: Color = _ink[id]
	var b: Button = _buttons[id]
	_icon_w[id] = to_w
	_ink[id] = to_ink
	_look_style(on, id)
	if _tab_tween.has(id) and _tab_tween[id].is_valid():
		_tab_tween[id].kill()
	if instant:
		b.custom_minimum_size.y = to_h
		_look_size(to_w, id)
		_look_ink(1.0, id, to_ink, to_ink)
		return
	var t := create_tween().set_parallel(true)
	t.tween_method(_look_size.bind(id), from_w, to_w, ANIM).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_method(_look_ink.bind(id, from_ink, to_ink), 0.0, 1.0, ANIM * 0.8)
	t.tween_property(b, "custom_minimum_size:y", to_h, ANIM).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tab_tween[id] = t


func _look_style(on: bool, id: String) -> void:
	var b: Button = _buttons[id]
	var s := _style_on if on else _style_off
	for k in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(k, s)


func _look_size(w: float, id: String) -> void:
	(_buttons[id] as Button).add_theme_constant_override("icon_max_width", int(round(w)))


func _look_ink(t: float, id: String, from: Color, to: Color) -> void:
	var c := from.lerp(to, clampf(t, 0.0, 1.0))
	var b: Button = _buttons[id]
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_focus_color"]:
		b.add_theme_color_override(k, c if k.begins_with("font") else Color.WHITE)


## Small squash when the finger is down, springs back on release.
func _press(id: String, s: float) -> void:
	var b: Button = _buttons[id]
	if _press_tween.has(id) and _press_tween[id].is_valid():
		_press_tween[id].kill()
	var t := b.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(b, "scale", Vector2(s, s), 0.14 if s < 1.0 else 0.22)
	_press_tween[id] = t
