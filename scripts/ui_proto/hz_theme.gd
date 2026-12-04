class_name HzTheme
extends RefCounted
## Colours, font and the box styles of the HTML prototype (one factory per CSS class).
## Change the look of the whole menu here. Must not: build screens.

const INK := Color("0b1238")
const LAPIS := Color("1b2a72")
const LAPIS2 := Color("101a4d")
const PAGE := Color("0a0f2e")
const GOLD := Color("f5b82e")
const GOLD_D := Color("a8620f")
const CREAM := Color("fff4d6")
const FONT_PATH := "res://assets/ui/fonts/YekanBakh-Bold [@ClubEdits].ttf"
const W_BODY := 500          ## weight ids the screens ask for; the one game font has a single weight (Bold), so all map to it
const W_BOLD := 800
const W_BLACK := 900
const ASCENT := 1.0254       ## font ascent / font size (measured on the old Vazirmatn, re-measure for Yekan Bakh)
const LINE := 1.5625         ## line height / font size (measured on the old Vazirmatn, re-measure for Yekan Bakh)

static var _font: Font
static var _font_checked := false


## Yekan Bakh Bold, the one game font. `_weight` is accepted so callers keep their weight ids. Falls back to the default font if the file is missing.
static func font(_weight := W_BODY) -> Font:
	if not _font_checked:
		_font_checked = true
		_font = ThemeDB.fallback_font
		if ResourceLoader.exists(FONT_PATH):
			_font = load(FONT_PATH)
	return _font


static func _two(top: String, bottom: String) -> Array:
	return [[0.0, Color(top)], [1.0, Color(bottom)]]


static func card() -> HzBox:
	var b := HzBox.grad(_two("2b3d9c", "1d2a78"), 20.0).set_padding(14, 14, 14, 14)
	b.inset_color = Color("ffffff40")
	b.edge_h = 5.0
	b.edge_color = INK
	b.drop_blur = 16.0
	b.drop_dy = 10.0
	b.drop_color = Color("00000077")
	return b


static func hero() -> HzBox:
	var b := HzBox.grad([[0.0, Color("35c9c3")], [0.7, Color("14908f")], [1.0, Color("0c6a73")]], 20.0).set_padding(14, 18, 14, 20)
	b.inset_color = Color("ffffff66")
	b.inset_h = 3.0
	b.edge_h = 6.0
	b.edge_color = Color("064650")
	b.drop_blur = 18.0
	b.drop_dy = 12.0
	b.drop_color = Color("00000077")
	return b


## Button face. kind: "gold" | "green". small = the `.tile .btn` variant. pressed = `.btn:active`.
static func button(kind: String, pad_h: float, pad_v: float, small := false, pressed := false) -> HzBox:
	var green := kind == "green"
	var stops: Array = [[0.0, Color("8ff5a0")], [0.55, Color("2fc25b")], [1.0, Color("1f9a45")]] if green \
		else [[0.0, Color("ffe27a")], [0.55, Color("f5b82e")], [1.0, Color("e39a1c")]]
	var b := HzBox.grad(stops, 12.0 if small else 16.0)
	b.inset_color = Color("ffffffaa") if green else Color("ffffff99")
	b.edge_color = Color("146b2d") if green else GOLD_D
	b.edge_h = 1.0 if pressed else (4.0 if small else 6.0)
	if not small and not pressed:
		b.drop_blur = 14.0
		b.drop_dy = 10.0
		b.drop_color = Color("00000066")
	var dy := 5.0 if pressed else 0.0
	b.face_dy = dy
	return b.set_padding(pad_h, pad_v + dy, pad_h, pad_v - dy)


static func tile() -> HzBox:
	var b := HzBox.grad(_two("2b3d9c", "1d2a78"), 16.0).set_padding(4, 10, 4, 8)
	b.inset_color = Color("ffffff44")
	b.edge_h = 5.0
	b.edge_color = INK
	return b


static func slot() -> HzBox:
	var b := HzBox.grad(_two("26358a", "18236a"), 14.0).set_padding(2, 8, 2, 8)
	b.inset_color = Color("ffffff30")
	b.edge_h = 4.0
	b.edge_color = INK
	return b


static func row(me := false) -> HzBox:
	var b := HzBox.grad(_two("ffe27a", "f5b82e") if me else _two("2b3d9c", "1d2a78"), 16.0).set_padding(12, 8, 12, 8)
	b.inset_color = Color("ffffff99") if me else Color("ffffff44")
	b.edge_h = 4.0
	b.edge_color = GOLD_D if me else INK
	return b


## Level node of the path card. kind: "" (done), "now", "lock".
static func node(kind := "") -> HzBox:
	var stops := _two("ffe27a", "f5b82e")
	var inset := Color("ffffff99")
	var edge := GOLD_D
	if kind == "now":
		stops = _two("8ff5a0", "2fc25b")
		inset = Color("ffffffaa")
		edge = Color("146b2d")
	elif kind == "lock":
		stops = _two("8591b8", "56628c")
		inset = Color("ffffff55")
		edge = Color("2b3560")
	var b := HzBox.grad(stops, 23.0)
	b.inset_color = inset
	b.edge_h = 4.0
	b.edge_color = edge
	if kind == "now":
		b.ring_w = 4.0
		b.ring_color = Color("ffffff88")
	return b


## Round rank bubble. kind: "" | "r1" | "r2" | "r3".
static func rank(kind := "") -> HzBox:
	match kind:
		"r1":
			return HzBox.grad(_two("fff3a0", "f5b82e"), 17.0)
		"r2":
			return HzBox.grad(_two("ffffff", "9aa8c0"), 17.0)
		"r3":
			return HzBox.grad(_two("ffc08a", "c06a2a"), 17.0)
	return HzBox.solid(Color("0b1238aa"), 17.0)


static func pill() -> HzBox:
	var b := HzBox.grad(_two("0b1238", "1a2562"), 17.0).set_padding(0, 0, 8, 0)
	b.inner_shadow = 0.55
	b.inner_shadow_h = 6.0
	b.edge_h = 2.0
	b.edge_color = Color("ffffff22")
	return b


static func nav() -> HzBox:
	var b := HzBox.grad(_two("0f1a55", "070d2e"), 0.0)
	b.edge_h = -4.0
	b.edge_color = Color("070d2e")
	b.drop_blur = 14.0
	b.drop_dy = -6.0
	b.drop_color = Color("00000088")
	return b


static func nav_on() -> HzBox:
	var b := HzBox.grad(_two("35c9c3", "14908f"), 16.0)
	b.inset_color = Color("ffffff66")
	b.edge_h = 4.0
	b.edge_color = Color("064650")
	return b
