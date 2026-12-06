class_name PillBox
extends Control
## One top-bar capsule (a rectangle with slightly rounded corners): the SVG background (UiTheme.pill()), a text in the middle and an icon on the left end.
## The icon is bigger than the capsule, so it sticks out of the capsule's top, bottom and left edges.
## Only layout: it knows no numbers or game data. Fill it with setup(icon, label).

const PILL_H := 30.0       ## capsule height (design units); matches the 64x30 viewBox of pill_bg.svg
const ICON_OUT_X := 6.0    ## how far the icon sticks out past the capsule's left edge
const TEXT_GAP := 4.0      ## space between the icon and the text area

var _body: PanelContainer


func _init() -> void:
	_build()


## `icon`: any square Control whose custom_minimum_size is its size (drawn over the capsule's left end).
## `label`: the text in the middle of the capsule.
## `slot_px`: size of the space reserved for the icon (default: the icon's own size). A smaller icon is centred in it,
## so one icon can be made smaller without moving the text or the other icons.
func setup(icon: Control, label: Label, slot_px := 0.0) -> void:
	_build()
	var px := icon.custom_minimum_size.x
	var slot := maxf(slot_px, px)
	var style := UiTheme.pill()
	style.content_margin_left = maxf(slot - ICON_OUT_X + TEXT_GAP, UiTheme.PILL_PAD_X)
	_body.add_theme_stylebox_override("panel", style)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_body.add_child(label)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.position = Vector2(-ICON_OUT_X + (slot - px) * 0.5, (PILL_H - px) * 0.5)
	icon.size = Vector2(px, px)
	add_child(icon)


## Creates the capsule body once. Called from _init() and again from setup(), so a subclass can call setup() from its own _init() safely.
func _build() -> void:
	if _body != null:
		return
	custom_minimum_size = Vector2(0.0, PILL_H)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_body = PanelContainer.new()
	_body.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_body)
