class_name HzButton
extends Button
## The `.btn` of the page: gold or green, gradient face, thick edge; sinks 5px while pressed.
## Optional 22px icon before the text. Emits the normal Button `pressed`.
## Must not: know what it does when pressed (nothing is wired in the prototype).

const ICON_PX := 22.0
const GAP := 6

var _row: HBoxContainer
var _up: HzBox
var _down: HzBox


func _init(text_value: String, kind := "gold", font_size := 16, icon_name := "", pad_h := 18.0, pad_v := 10.0, small := false) -> void:
	_up = HzTheme.button(kind, pad_h, pad_v, small, false)
	_down = HzTheme.button(kind, pad_h, pad_v, small, true)
	focus_mode = Control.FOCUS_NONE
	for s in ["normal", "hover", "disabled"]:
		add_theme_stylebox_override(s, _up)
	add_theme_stylebox_override("pressed", _down)
	add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_row = HzWidgets.hbox(GAP)
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if icon_name != "":
		_row.add_child(HzWidgets.icon(icon_name, ICON_PX))
	var ink := Color("06330f") if kind == "green" else Color("5a2f05")
	_row.add_child(HzWidgets.label(text_value, font_size, ink, HzTheme.W_BLACK))
	add_child(_row)
	custom_minimum_size = _row.get_combined_minimum_size() + Vector2(pad_h * 2.0, pad_v * 2.0)
	_place(_up)
	button_down.connect(_place.bind(_down))
	button_up.connect(_place.bind(_up))


func _place(style: StyleBox) -> void:
	_row.set_anchors_preset(Control.PRESET_FULL_RECT)
	_row.offset_left = style.content_margin_left
	_row.offset_right = -style.content_margin_right
	_row.offset_top = style.content_margin_top
	_row.offset_bottom = -style.content_margin_bottom
