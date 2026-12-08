class_name CardArt
extends Control
## One card picture: painted character art (cropped to fill) under the gold card frame.
## Display only: no text, no progress, no input. Used by UiWidgets.tile for cards that have art.

const FRAME_ART := "res://assets/ui/cards/card_frame.png"
const ART_DIR := "res://assets/ui/cards/"
const ART_EXT := ".webp"
## Size of the frame image in px (the PNG is cropped to the frame's edges).
const FRAME_SIZE := Vector2(676.0, 940.0)
## Opening of the frame in px of the frame image (x, y, width, height): the art shows through here.
const HOLE_PX := Rect2(68.0, 71.0, 540.0, 799.0)


## Card picture `width_px` wide; the height follows the frame's aspect ratio.
## `art_name` = file name without extension in `assets/ui/cards/` (the card id, e.g. "rostam").
static func make(art_name: String, width_px: float) -> CardArt:
	var c := CardArt.new()
	c.setup(art_name, width_px)
	return c


func setup(art_name: String, width_px: float) -> void:
	custom_minimum_size = Vector2(width_px, width_px * FRAME_SIZE.y / FRAME_SIZE.x)
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_art_holder(art_name))
	add_child(_frame())


func _art_holder(art_name: String) -> Control:
	var holder := Control.new()
	holder.clip_contents = true
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.anchor_left = HOLE_PX.position.x / FRAME_SIZE.x
	holder.anchor_top = HOLE_PX.position.y / FRAME_SIZE.y
	holder.anchor_right = HOLE_PX.end.x / FRAME_SIZE.x
	holder.anchor_bottom = HOLE_PX.end.y / FRAME_SIZE.y
	holder.add_child(_picture(ART_DIR + art_name + ART_EXT, TextureRect.STRETCH_KEEP_ASPECT_COVERED))
	return holder


func _frame() -> Control:
	return _picture(FRAME_ART, TextureRect.STRETCH_SCALE)


## Full-size picture; a missing file leaves it empty (the frame alone still shows).
func _picture(path: String, stretch: int) -> TextureRect:
	var t := TextureRect.new()
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = stretch
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.set_anchors_preset(Control.PRESET_FULL_RECT)
	if ResourceLoader.exists(path):
		t.texture = load(path)
	return t
