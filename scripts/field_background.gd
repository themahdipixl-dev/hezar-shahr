class_name FieldBackground
extends Node2D
## Background field image of a level, drawn "cover" style behind the fixed
## 720x1280 play area, so wider/taller screens (iPad, tall phones) show extra
## scenery instead of black bars. A level can override the image with a
## "field" key in level_data.gd.

const VIEW := Vector2(720, 1280)
const DEFAULT_PATH := "res://assets/fields/Tehran_field.webp"
# Width of the field image in play-area units (bigger = more zoom).
# 1554 shows ~46.3% of the image width (1480 = ~48.6% was the old value, 5% less zoom).
const FIELD_WIDTH := 1554.0

var tex: Texture2D = null
var cache := {}


func _init() -> void:
	show_behind_parent = true # draw behind the parent's own _draw()
	modulate = Color.WHITE # never tint/darken the field image
	# Mipmaps keep the big image smooth when it is scaled down.
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


func has_image() -> bool:
	return tex != null


func set_field(path: String) -> void:
	if not cache.has(path):
		cache[path] = _make_tex(path)
	tex = cache[path]
	queue_redraw()


func _make_tex(path: String) -> Texture2D:
	if not ResourceLoader.exists(path):
		return null
	var src = load(path)
	if src == null:
		return null
	var img: Image = src.get_image()
	if img == null:
		return src
	if img.is_compressed():
		img.decompress()
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _draw() -> void:
	if tex == null:
		return
	var vp := get_viewport_rect().size
	var ts := tex.get_size()
	# Fixed zoom (FIELD_WIDTH), but never smaller than needed to cover the screen.
	var s := maxf(FIELD_WIDTH / ts.x, maxf(vp.x / ts.x, vp.y / ts.y))
	var sz := ts * s
	draw_texture_rect(tex, Rect2(VIEW * 0.5 - sz * 0.5, sz), false, Color.WHITE)
