class_name MenuBackground
extends RefCounted
## Full-screen main menu background: the painted blue scales image, scaled to cover the screen (the sides or the
## top/bottom are cropped, the picture is never stretched). Falls back to the UiTheme gradient if the image is missing.
## Only builds the background node; it holds no menu content and no layout.
## To change the picture: put the new image in assets/ui/background/ and change ART. In the Import dock turn
## **Mipmaps > Generate** on for it (it is drawn smaller than its size).

const ART := "res://assets/ui/background/blue_puffy_scales.png"


## Opaque full-screen background node for MainMenu (added first, so it sits behind everything).
static func make() -> TextureRect:
	if not ResourceLoader.exists(ART):
		return UiTheme.backdrop()
	var r := TextureRect.new()
	r.texture = load(ART)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	return r
