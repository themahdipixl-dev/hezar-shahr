class_name PillBox
extends Control
## One top-bar capsule (a rectangle with rounded corners): the SVG background (UiTheme.pill()), a text in the middle and an icon on the left end.
## The icon is bigger than the capsule, so it sticks out of the capsule's top, bottom and left edges.
## Optional plus button (add_plus()): pinned to the capsule's own right edge and to the vertical centre of the capsule's face (anchors), so it does not depend on the text, the icon or any other child.
## Only layout: it knows no numbers or game data. Fill it with setup(icon, content).

const PILL_H := 30.0       ## capsule height (design units); matches the 64x30 viewBox of pill_bg.svg
const FACE_H := 28.0       ## height of the capsule's face in pill_bg.svg (the soft shadow under it takes the other 2 units)
const ICON_OUT_X := 6.0    ## how far the icon sticks out past the capsule's left edge
const TEXT_GAP := 4.0      ## space between the icon and the text area
const PLUS_ART := "plus"   ## assets/ui/icons/plus.svg
const PLUS_PX := 12.0      ## size of the plus button
const PLUS_INSET := 4.0    ## space between the plus button and the capsule's right edge (smaller = more to the right)
const PLUS_DY := -1.0      ## fine tuning: moves the plus up (negative) or down; 0 = exactly the centre of the capsule's face
const PLUS_TEXT_GAP := 2.0 ## space between the text area and the plus button

var _body: PanelContainer
var _plus: TextureRect


func _init() -> void:
	_build()


## `icon`: any square Control whose custom_minimum_size is its size (drawn over the capsule's left end).
## `content`: what fills the middle of the capsule. A Label is centred vertically; any other Control (e.g. a holder whose size must not change the capsule) is used as it is.
## `slot_px`: size of the space reserved for the icon (default: the icon's own size). A smaller icon is centred in it,
## so one icon can be made smaller without moving the text or the other icons.
func setup(icon: Control, content: Control, slot_px := 0.0) -> void:
	_build()
	var px := icon.custom_minimum_size.x
	var slot := maxf(slot_px, px)
	var style := UiTheme.pill()
	style.content_margin_left = maxf(slot - ICON_OUT_X + TEXT_GAP, UiTheme.PILL_PAD_X)
	_body.add_theme_stylebox_override("panel", style)
	_apply_right_margin()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if content is Label:
		(content as Label).vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_body.add_child(content)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.position = Vector2(-ICON_OUT_X + (slot - px) * 0.5, (PILL_H - px) * 0.5)
	icon.size = Vector2(px, px)
	add_child(icon)
	if _plus != null:
		move_child(_plus, -1)


## Adds the plus button on the right end of the capsule and keeps the text clear of it. Safe to call before or after setup().
func add_plus() -> void:
	_build()
	if _plus != null:
		return
	var t := UiIcons.tex(PLUS_ART)
	if t == null:
		return
	_plus = TextureRect.new()
	_plus.texture = t
	_plus.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_plus.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_plus.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plus.anchor_left = 1.0
	_plus.anchor_right = 1.0
	_plus.anchor_top = FACE_H * 0.5 / PILL_H
	_plus.anchor_bottom = FACE_H * 0.5 / PILL_H
	_plus.offset_left = -(PLUS_PX + PLUS_INSET)
	_plus.offset_right = -PLUS_INSET
	_plus.offset_top = -PLUS_PX * 0.5 + PLUS_DY
	_plus.offset_bottom = PLUS_PX * 0.5 + PLUS_DY
	add_child(_plus)
	_apply_right_margin()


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


## Right margin of the text area: the normal padding, or more when a plus button sits on the right end.
func _apply_right_margin() -> void:
	if not _body.has_theme_stylebox_override("panel"):
		return
	var reserve := UiTheme.PILL_PAD_X
	if _plus != null:
		reserve = maxf(reserve, PLUS_PX + PLUS_INSET + PLUS_TEXT_GAP)
	_body.get_theme_stylebox("panel").content_margin_right = reserve
