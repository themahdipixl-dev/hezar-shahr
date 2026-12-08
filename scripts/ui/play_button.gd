class_name PlayButton
extends Button
## The big green Play button of the main menu. If the painted image `ART_PATH` exists it is used as the button body
## (the label and play triangle are drawn on top of it); if not, a stylized 3D key is drawn in code instead:
## dark outline, thick darker bottom plate, glossy face (light top band + soft shade at the bottom).
## It sinks when pressed and breathes slowly while idle. It is a normal Button; MainMenu connects `pressed`.
## No game logic and no placement (MainMenu decides where it sits).

const ART_PATH := "res://assets/ui/buttons/play_button.png"   ## painted body, 640x206 transparent PNG
const ART_W := 250.0                  ## painted button width (design units); its height follows the image's aspect ratio
const ART_SINK := 4.0                 ## how far the painted button sinks when pressed
const ART_PRESSED_TINT := Color(0.86, 0.86, 0.86)   ## painted button colour while pressed (darker)

const LABEL := "بازی"
const FONT_SIZE := 32
const SIZE := Vector2(250.0, 66.0)    ## code-drawn fallback only: whole button including the bottom plate (design units)
const RADIUS := 24
const EDGE := 10.0                    ## visible thickness of the bottom plate
const SINK := 7.0                     ## how far the face sinks when pressed
const OUTLINE := 3                    ## dark outline around plate and face
const BAND_PAD := 3.0                 ## gap between the face outline and the gloss / shade bands
const GLOSS_FRAC := 0.46              ## gloss band height as a fraction of the face
const SHADE_FRAC := 0.30              ## bottom shade band height as a fraction of the face
const ICON_SIZE := 28.0               ## play triangle height
const ICON_GAP := 12.0                ## space between triangle and label
const TEXT_OUTLINE := 6               ## label outline thickness in pixels
const PULSE := 0.035                  ## idle breathing: how much bigger it grows (0 = off)
const PULSE_TIME := 1.1               ## seconds for one grow or shrink

const FACE_COLOR := Color("3fd96d")
const PLATE_COLOR := Color("146b2d")
const OUTLINE_COLOR := Color("0a3a18")
const GLOSS_COLOR := Color(1.0, 1.0, 1.0, 0.30)
const SHADE_COLOR := Color(0.0, 0.35, 0.1, 0.22)
const TEXT_COLOR := Color("fff4d6")
const TEXT_SHADOW := Color(0.0, 0.0, 0.0, 0.35)

var _art: Texture2D
var _plate: StyleBoxFlat
var _face: StyleBoxFlat
var _gloss: StyleBoxFlat
var _shade: StyleBoxFlat


func _init() -> void:
	text = ""
	focus_mode = Control.FOCUS_NONE
	custom_minimum_size = SIZE
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for s in ["normal", "hover", "pressed", "focus", "disabled"]:
		add_theme_stylebox_override(s, StyleBoxEmpty.new())
	_load_art()
	_build_styles()
	resized.connect(_center_pivot)


func _ready() -> void:
	_center_pivot()
	if PULSE > 0.0:
		_start_pulse()


func _draw() -> void:
	var down := get_draw_mode() in [DRAW_PRESSED, DRAW_HOVER_PRESSED]
	if _art != null:
		_draw_art(down)
	else:
		_draw_code_button(down)


## Painted body, sunk by ART_SINK and darkened while pressed; label and triangle on top.
func _draw_art(down: bool) -> void:
	var body_h := size.y - ART_SINK
	var y := ART_SINK if down else 0.0
	var tint := ART_PRESSED_TINT if down else Color.WHITE
	draw_texture_rect(_art, Rect2(0.0, y, size.x, body_h), false, tint)
	_draw_content(size.x, y, body_h)


func _draw_code_button(down: bool) -> void:
	var w := size.x
	var body_h := size.y - EDGE
	var y := SINK if down else 0.0
	draw_style_box(_plate, Rect2(0.0, EDGE, w, body_h))
	draw_style_box(_face, Rect2(0.0, y, w, body_h))
	var pad := OUTLINE + BAND_PAD
	draw_style_box(_gloss, Rect2(pad, y + pad, w - pad * 2.0, body_h * GLOSS_FRAC))
	var shade_h := body_h * SHADE_FRAC
	draw_style_box(_shade, Rect2(pad, y + body_h - pad - shade_h, w - pad * 2.0, shade_h))
	_draw_content(w, y, body_h)


## Loads the painted body if it exists and sizes the button to its aspect ratio.
func _load_art() -> void:
	if not ResourceLoader.exists(ART_PATH):
		return
	_art = load(ART_PATH)
	if _art == null:
		return
	var h := ART_W * float(_art.get_height()) / float(_art.get_width())
	custom_minimum_size = Vector2(ART_W, h + ART_SINK)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


func _build_styles() -> void:
	_plate = _make_box(PLATE_COLOR, RADIUS)
	_plate.shadow_color = TEXT_SHADOW
	_plate.shadow_size = 6
	_plate.shadow_offset = Vector2(0.0, 4.0)
	_face = _make_box(FACE_COLOR, RADIUS)
	_gloss = _make_box(GLOSS_COLOR, RADIUS - 8)
	_gloss.border_width_left = 0
	_gloss.border_width_top = 0
	_gloss.border_width_right = 0
	_gloss.border_width_bottom = 0
	_gloss.corner_radius_bottom_left = 14
	_gloss.corner_radius_bottom_right = 14
	_shade = _gloss.duplicate()
	_shade.bg_color = SHADE_COLOR
	_shade.corner_radius_top_left = 14
	_shade.corner_radius_top_right = 14
	_shade.corner_radius_bottom_left = RADIUS - 8
	_shade.corner_radius_bottom_right = RADIUS - 8


func _make_box(color: Color, radius: int) -> StyleBoxFlat:
	var s := UiTheme.flat(color, radius)
	s.set_border_width_all(OUTLINE)
	s.border_color = OUTLINE_COLOR
	s.anti_aliasing = true
	return s


## Play triangle + label, centred together on the face.
func _draw_content(w: float, y: float, body_h: float) -> void:
	var font: Font = UiTheme.font()
	if font == null:
		font = ThemeDB.fallback_font
	var text_w := font.get_string_size(LABEL, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
	var x0 := (w - (ICON_SIZE + ICON_GAP + text_w)) * 0.5
	var cy := y + body_h * 0.5
	_draw_triangle(x0, cy)
	var base := cy + (font.get_ascent(FONT_SIZE) - font.get_descent(FONT_SIZE)) * 0.5
	var pos := Vector2(x0 + ICON_SIZE + ICON_GAP, base)
	draw_string(font, pos + Vector2(0.0, 3.0), LABEL, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, TEXT_SHADOW)
	draw_string_outline(font, pos, LABEL, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, TEXT_OUTLINE, OUTLINE_COLOR)
	draw_string(font, pos, LABEL, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, TEXT_COLOR)


## Cream triangle with a dark outline and a soft shadow, left edge at x, vertically centred on cy.
func _draw_triangle(x: float, cy: float) -> void:
	var half := ICON_SIZE * 0.5
	var pts := PackedVector2Array([
		Vector2(x, cy - half), Vector2(x, cy + half), Vector2(x + ICON_SIZE * 0.9, cy)])
	var shadow := PackedVector2Array()
	for p in pts:
		shadow.append(p + Vector2(0.0, 3.0))
	draw_colored_polygon(shadow, TEXT_SHADOW)
	var ring := pts.duplicate()
	ring.append(pts[0])
	draw_polyline(ring, OUTLINE_COLOR, TEXT_OUTLINE, true)
	draw_colored_polygon(pts, TEXT_COLOR)


func _center_pivot() -> void:
	pivot_offset = size * 0.5


func _start_pulse() -> void:
	var big := Vector2.ONE * (1.0 + PULSE)
	var t := create_tween().set_loops()
	t.tween_property(self, "scale", big, PULSE_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(self, "scale", Vector2.ONE, PULSE_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
