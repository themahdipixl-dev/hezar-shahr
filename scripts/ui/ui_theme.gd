class_name UiTheme
extends RefCounted
## Colours, font and the chunky "3D" boxes (flat face + thick darker bottom edge + drop shadow)
## shared by every menu screen. Change the look of the whole menu here.
## The one game font is Lalezar; it is also the project default font (project.godot, gui/theme/custom_font).
## Text style (dark outline that grows with the font size + soft shadow below): `style_text()`.

const NAVY := Color("0b1238")
const LAPIS := Color("1b2a72")
const LAPIS_DARK := Color("101a4d")
const LAPIS_LIGHT := Color("2f4bc0")
const PANEL := Color("26358a")
const TURQ := Color("19b5b0")
const TURQ_DARK := Color("064650")
const HERO := Color("14908f")
const GOLD := Color("f5b82e")
const GOLD_DARK := Color("a8620f")
const GOLD_TEXT := Color("5a2f05")
const GREEN := Color("2fc25b")
const GREEN_DARK := Color("146b2d")
const GREEN_TEXT := Color("06330f")
const CREAM := Color("fff4d6")
const LOCKED := Color("56628c")
const LOCKED_DARK := Color("2b3560")
const FONT_PATH := "res://assets/ui/fonts/Lalezar-Regular.ttf"
const OUTLINE_RATIO := 0.14    ## text outline thickness = font size * this (bigger text, thicker outline)
const OUTLINE_MIN := 2         ## thinnest outline in pixels (thin outlines keep small text crisp)
const OUTLINE_MAX := 6         ## thickest outline in pixels
const SHADOW_DY := 2           ## text shadow offset downwards
const SHADOW_COLOR := Color(0, 0, 0, 0.3)

static var _font: Font
static var _font_checked := false


## The game font with sharp rendering settings (the menu is drawn scaled, so soft edges show quickly).
static func font() -> Font:
	if not _font_checked:
		_font_checked = true
		if ResourceLoader.exists(FONT_PATH):
			_font = load(FONT_PATH)
			_sharpen(_font)
	return _font


## Game text style for a Label: outline in `outline_color` (use a dark shade of the box behind the text),
## thickness from the font size, and a soft shadow below. Does not touch the text colour.
static func style_text(c: Control, size: int, outline_color := NAVY) -> void:
	var o := clampi(roundi(size * OUTLINE_RATIO), OUTLINE_MIN, OUTLINE_MAX)
	c.add_theme_color_override("font_outline_color", outline_color)
	c.add_theme_constant_override("outline_size", o)
	c.add_theme_color_override("font_shadow_color", SHADOW_COLOR)
	c.add_theme_constant_override("shadow_offset_x", 0)
	c.add_theme_constant_override("shadow_offset_y", SHADOW_DY)
	c.add_theme_constant_override("shadow_outline_size", o)


## Full-screen menu background: lapis gradient, lighter at the top. Opaque and blocks clicks.
static func backdrop() -> TextureRect:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	g.colors = PackedColorArray([LAPIS_LIGHT, LAPIS, LAPIS_DARK])
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill_from = Vector2(0.5, 0.0)
	tex.fill_to = Vector2(0.5, 1.0)
	tex.width = 8
	tex.height = 256
	var r := TextureRect.new()
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	return r


## Plain rounded box, no margins or shadow.
static func flat(color: Color, radius := 8) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(radius)
	return s


## Chunky box: face colour, thick darker edge at the bottom, soft drop shadow.
static func box(face: Color, edge: Color, radius := 16, edge_h := 6, pad := 10) -> StyleBoxFlat:
	var s := flat(face, radius)
	s.border_width_bottom = edge_h
	s.border_color = edge
	s.content_margin_left = pad
	s.content_margin_right = pad
	s.content_margin_top = pad
	s.content_margin_bottom = pad + edge_h
	s.shadow_color = Color(0, 0, 0, 0.35)
	s.shadow_size = 5
	s.shadow_offset = Vector2(0, 4)
	return s


static func card() -> StyleBoxFlat:
	return box(PANEL, NAVY, 20, 6, 14)


static func hero() -> StyleBoxFlat:
	return box(HERO, TURQ_DARK, 22, 8, 16)


static func slot() -> StyleBoxFlat:
	return box(Color("1d2a78"), NAVY, 14, 4, 8)


static func pill() -> StyleBoxFlat:
	return box(NAVY, Color("1a2562"), 17, 2, 6)


## Styles for a button kind ("gold", "green"): {up, down, text}. `down` sinks the button.
static func button_styles(kind: String) -> Dictionary:
	var face := GOLD
	var edge := GOLD_DARK
	var text := GOLD_TEXT
	if kind == "green":
		face = GREEN
		edge = GREEN_DARK
		text = GREEN_TEXT
	var up := box(face, edge, 16, 6, 10)
	var down := box(face, edge, 16, 1, 10)
	down.content_margin_top = 15.0
	down.shadow_size = 0
	return {"up": up, "down": down, "text": text}


## Integer with Persian digits and ٬ thousands separators.
static func fa(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	for i in s.length():
		if i > 0 and (s.length() - i) % 3 == 0:
			out += "٬"
		out += String.chr(0x06F0 + int(s[i]))
	return ("-" if n < 0 else "") + out


static func _sharpen(f: Font) -> void:
	var ff := f as FontFile
	if ff == null:
		return
	ff.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	ff.hinting = TextServer.HINTING_LIGHT
	ff.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_AUTO
	ff.generate_mipmaps = false
