class_name HomeDiorama
extends CenterContainer
## The painted city diorama in the middle of the home tab. No shadow, just the image.
## One image per city: `assets/ui/home/<city>_diorama.webp` (transparent, ~1024 px wide). A missing image hides it.
## Display only: no buttons, no game logic.

const ART_DIR := "res://assets/ui/home/"
const ART_SUFFIX := "_diorama.webp"
const HEIGHT := 320.0    ## fixed height of the diorama (the width follows the image's aspect ratio)


func _init(city: String = "tehran") -> void:
	var path := art_path(city)
	if not ResourceLoader.exists(path):
		visible = false
		return
	var tex: Texture2D = load(path)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(0, HEIGHT)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var art_size := Vector2(HEIGHT * tex.get_width() / tex.get_height(), HEIGHT)
	add_child(_make_image(tex, art_size))


## Image path of a city's diorama (`tehran` -> `res://assets/ui/home/tehran_diorama.webp`).
static func art_path(city: String) -> String:
	return ART_DIR + city + ART_SUFFIX


func _make_image(tex: Texture2D, art_size: Vector2) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.custom_minimum_size = art_size
	return r
