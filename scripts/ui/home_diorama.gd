class_name HomeDiorama
extends TextureRect
## The painted city diorama in the middle of the home tab.
## One image per city: `assets/ui/home/<city>_diorama.webp` (transparent, ~1024 px wide). A missing image hides it.
## Display only: no buttons, no shadow, no game logic.

const ART_DIR := "res://assets/ui/home/"
const ART_SUFFIX := "_diorama.webp"
const HEIGHT := 320.0    ## fixed height of the diorama (the width follows the image's aspect ratio)


func _init(city: String = "tehran") -> void:
	var path := art_path(city)
	if not ResourceLoader.exists(path):
		visible = false
		return
	texture = load(path)
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(0, HEIGHT)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_SHRINK_CENTER


## Image path of a city's diorama (`tehran` -> `res://assets/ui/home/tehran_diorama.webp`).
static func art_path(city: String) -> String:
	return ART_DIR + city + ART_SUFFIX
