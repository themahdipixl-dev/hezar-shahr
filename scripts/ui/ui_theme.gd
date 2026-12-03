class_name UiTheme
extends RefCounted
## Colours, font and the chunky "3D" boxes (flat face + thick darker bottom edge + drop shadow)
## shared by every menu screen. Change the look of the whole menu here.

const NAVY := Color("0b1238")
const LAPIS := Color("1b2a72")
const LAPIS_DARK := Color("101a4d")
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
const FONT_PATH := "res://assets/fonts/Vazirmatn.ttf"

static var _font: Font
static var _font_checked := false


static func font() -> Font:
	if not _font_checked:
		_font_checked = true
		if ResourceLoader.exists(FONT_PATH):
			_font = load(FONT_PATH)
	return _font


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
