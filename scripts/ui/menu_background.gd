class_name MenuBackground
extends RefCounted
## Full-screen main menu background: the painted blue scales image, scaled to cover the screen (the sides or the
## top/bottom are cropped, the picture is never stretched), with a dark dim over it and a black fade at the top and
## bottom edges. Falls back to the UiTheme gradient if the image is missing (the dim and fades are still added).
## Only builds the background node; it holds no menu content and no layout.
## To change the picture: put the new image in assets/ui/background/ and change ART. In the Import dock turn
## **Mipmaps > Generate** on for it (it is drawn smaller than its size).

const ART := "res://assets/ui/background/blue_puffy_scales.png"

## Even dark layer over the whole picture. Alpha 0 = no dim, 1 = black.
const DIM_COLOR := Color(0, 0, 0, 0.25)
## Black at the very top/bottom edge, fading to transparent. Alpha is the strength at the edge.
const EDGE_COLOR := Color(0, 0, 0, 0.7)
## How much of the screen height each fade covers (0.22 = top 22% and bottom 22%).
const EDGE_FRACTION := 0.22
## Pixel size of the generated fade texture (it is stretched to the real size).
const EDGE_TEX_SIZE := Vector2i(4, 256)


## Opaque full-screen background node for MainMenu (added first, so it sits behind everything).
static func make() -> TextureRect:
	var bg := _make_picture()
	bg.add_child(_make_dim())
	bg.add_child(_make_edge(true))
	bg.add_child(_make_edge(false))
	return bg


static func _make_picture() -> TextureRect:
	if not ResourceLoader.exists(ART):
		return UiTheme.backdrop()
	var r := TextureRect.new()
	r.texture = load(ART)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	return r


static func _make_dim() -> ColorRect:
	var d := ColorRect.new()
	d.color = DIM_COLOR
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	d.set_anchors_preset(Control.PRESET_FULL_RECT)
	return d


## One black-to-transparent fade. top = true: strongest at the top edge; false: strongest at the bottom edge.
static func _make_edge(top: bool) -> TextureRect:
	var grad := Gradient.new()
	grad.colors = PackedColorArray([EDGE_COLOR, Color(0, 0, 0, 0)])
	grad.offsets = PackedFloat32Array([0.0, 1.0])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = EDGE_TEX_SIZE.x
	tex.height = EDGE_TEX_SIZE.y
	tex.fill = GradientTexture2D.FILL_LINEAR
	tex.fill_from = Vector2(0, 0) if top else Vector2(0, 1)
	tex.fill_to = Vector2(0, 1) if top else Vector2(0, 0)
	var e := TextureRect.new()
	e.texture = tex
	e.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	e.stretch_mode = TextureRect.STRETCH_SCALE
	e.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if top:
		e.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
		e.anchor_bottom = EDGE_FRACTION
		e.offset_bottom = 0.0
	else:
		e.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		e.anchor_top = 1.0 - EDGE_FRACTION
		e.offset_top = 0.0
	return e
