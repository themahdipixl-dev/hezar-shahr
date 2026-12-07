class_name BattlePassBanner
extends VBoxContainer
## "بلیت طلایی" (battle pass) banner under the top bar, drawn from one painted image
## (`assets/ui/banners/golden_ticket_frame.webp`): a gold ticket with an octagon on the left, a title plate,
## a slim progress slot (a transparent hole in the image) and a purple ribbon with a star on the right.
## Layers, bottom to top: the soft shadow, the track rectangle (drawn in code), the progress bar,
## the frame image (its hole shows the bar), the octagon icon, the texts.
## Only shows data (`battle_pass` in data/menu_demo.json, passed to set_data()); no buying, rewards or timers.
## Where each part sits on the image is given as fractions (x, y, w, h) of the image in the consts below.
## The banner keeps the image's aspect ratio: its height follows its width.
## The shadow is a blurred, dark copy of the image drawn a bit lower and in a rectangle a bit bigger than the ticket,
## so the blur is not cut off at the edges (SHADOW_* consts, shader in SHADOW_SHADER).

const FRAME_ART := "res://assets/ui/banners/golden_ticket_frame.webp"
const FALLBACK_RATIO := 1600.0 / 374.0
const TITLE_RECT := Rect2(0.3297, 0.1820, 0.3613, 0.3573)
const BAR_RECT := Rect2(0.1723, 0.7329, 0.6898, 0.1369)
const ICON_RECT := Rect2(0.0672, 0.2320, 0.1172, 0.5008)
const DIAMOND_ICON := "crown"
const TRACK_COLOR := Color("4a2f1c")
const FILL_COLOR := Color("ffe27a")
const TEXT_EDGE := Color("4a2f1c")
const TITLE_SIZE := 22
const COUNT_SIZE := 13
const TIME_SIZE := 11
const TIME_PAD := 8.0
const SHADOW_BLUR := 4.0     ## blur radius of the shadow (design units); bigger = softer
const SHADOW_DY := 3.0       ## shadow offset downwards
const SHADOW_PAD := 10.0     ## extra room around the ticket so the blur can fade out; keep it >= SHADOW_BLUR + SHADOW_DY
const SHADOW_ALPHA := 0.35   ## shadow darkness (same as the icon shadows)
const SHADOW_SHADER := """
shader_type canvas_item;
uniform vec2 pad = vec2(0.0);
uniform vec2 spread = vec2(0.01);
uniform float alpha = 0.35;
void fragment() {
	vec2 uv = (UV - 0.5) * (1.0 + 2.0 * pad) + 0.5;
	float a = 0.0;
	if (uv.x >= 0.0 && uv.x <= 1.0 && uv.y >= 0.0 && uv.y <= 1.0) {
		a = texture(TEXTURE, uv).a;
	}
	for (int ring = 1; ring <= 3; ring++) {
		for (int i = 0; i < 8; i++) {
			float ang = float(i) * 0.785398;
			vec2 p = uv + vec2(cos(ang), sin(ang)) * spread * (float(ring) / 3.0);
			if (p.x >= 0.0 && p.x <= 1.0 && p.y >= 0.0 && p.y <= 1.0) {
				a += texture(TEXTURE, p).a;
			}
		}
	}
	COLOR = vec4(0.0, 0.0, 0.0, a / 25.0 * alpha);
}
"""

var _stage: Control
var _ratio := FALLBACK_RATIO
var _title: Label
var _bar: ProgressBar
var _count: Label
var _time: Label
var _shadow: TextureRect
var _shadow_mat: ShaderMaterial


func _init() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var art := load(FRAME_ART) as Texture2D
	if art != null:
		_ratio = art.get_size().x / art.get_size().y
	_stage = Control.new()
	_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(_stage)
	_stage.add_child(_make_shadow(art))
	_stage.add_child(_make_track())
	_bar = _make_bar()
	_stage.add_child(_bar)
	_stage.add_child(_make_frame(art))
	_stage.add_child(_make_diamond())
	_title = _make_text(TITLE_RECT, TITLE_SIZE, FILL_COLOR, HORIZONTAL_ALIGNMENT_CENTER)
	_count = _make_text(BAR_RECT, COUNT_SIZE, UiTheme.CREAM, HORIZONTAL_ALIGNMENT_CENTER)
	_count.text_direction = Control.TEXT_DIRECTION_LTR
	_time = _make_text(BAR_RECT, TIME_SIZE, UiTheme.CREAM, HORIZONTAL_ALIGNMENT_RIGHT)
	_time.offset_right = -TIME_PAD
	resized.connect(_fit)


## data: {title, done, total, time_left}. An empty dictionary hides the banner.
func set_data(d: Dictionary) -> void:
	visible = not d.is_empty()
	var total := maxi(1, int(d.get("total", 1)))
	var done := clampi(int(d.get("done", 0)), 0, total)
	_title.text = str(d.get("title", "بلیت طلایی"))
	_bar.value = float(done) / float(total)
	_count.text = UiTheme.fa(done) + "/" + UiTheme.fa(total)
	_time.text = str(d.get("time_left", ""))


## Height follows width; the shadow rectangle and its shader numbers follow the real size (they are in image fractions).
func _fit() -> void:
	if size.x <= 0.0:
		return
	var h := size.x / _ratio
	_stage.custom_minimum_size = Vector2(0.0, h)
	_shadow.offset_left = -SHADOW_PAD
	_shadow.offset_right = SHADOW_PAD
	_shadow.offset_top = -SHADOW_PAD + SHADOW_DY
	_shadow.offset_bottom = SHADOW_PAD + SHADOW_DY
	_shadow_mat.set_shader_parameter("pad", Vector2(SHADOW_PAD / size.x, SHADOW_PAD / h))
	_shadow_mat.set_shader_parameter("spread", Vector2(SHADOW_BLUR / size.x, SHADOW_BLUR / h))


## Soft shadow: the frame image drawn black and blurred, in a rectangle bigger than the ticket. Sits under everything else.
func _make_shadow(art: Texture2D) -> TextureRect:
	var t := TextureRect.new()
	t.texture = art
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = SHADOW_SHADER
	_shadow_mat = ShaderMaterial.new()
	_shadow_mat.shader = sh
	_shadow_mat.set_shader_parameter("alpha", SHADOW_ALPHA)
	t.material = _shadow_mat
	t.anchor_left = 0.0
	t.anchor_top = 0.0
	t.anchor_right = 1.0
	t.anchor_bottom = 1.0
	_shadow = t
	return t


## A plain rectangle behind the progress bar, so the slot is never see-through.
func _make_track() -> ColorRect:
	var r := ColorRect.new()
	r.color = TRACK_COLOR
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(r, BAR_RECT)
	return r


func _make_bar() -> ProgressBar:
	var b := UiWidgets.progress(0.0)
	b.custom_minimum_size = Vector2.ZERO
	b.add_theme_stylebox_override("background", UiTheme.flat(Color(0.0, 0.0, 0.0, 0.0), 0))
	b.add_theme_stylebox_override("fill", UiTheme.flat(FILL_COLOR, 0))
	_place(b, BAR_RECT)
	return b


func _make_frame(art: Texture2D) -> TextureRect:
	var t := TextureRect.new()
	t.texture = art
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(t, Rect2(0.0, 0.0, 1.0, 1.0))
	return t


func _make_diamond() -> Control:
	var i := UiWidgets.icon(DIAMOND_ICON, 1.0)
	i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_place(i, ICON_RECT)
	return i


func _make_text(r: Rect2, font_size: int, color: Color, align: HorizontalAlignment) -> Label:
	var l := UiWidgets.label("", font_size, color, align, true, TEXT_EDGE)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.clip_text = true
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(l, r)
	_stage.add_child(l)
	return l


## Pins `c` to the fraction rectangle `r` of the stage (anchors only, no offsets).
func _place(c: Control, r: Rect2) -> void:
	c.anchor_left = r.position.x
	c.anchor_top = r.position.y
	c.anchor_right = r.end.x
	c.anchor_bottom = r.end.y
	c.offset_left = 0.0
	c.offset_top = 0.0
	c.offset_right = 0.0
	c.offset_bottom = 0.0
