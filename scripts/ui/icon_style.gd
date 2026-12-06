class_name IconStyle
extends RefCounted
## Game icon style for any TextureRect: the icon counterpart of UiTheme.style_text() (which does it for text).
## The set-up is the one of the bottom nav bar icons: sharp scaling of the big painted art (mipmaps), the picture kept in proportion
## and centred in its box, never catching touches, and a small soft shadow under it (UiTheme.add_icon_shadow).
## Call apply() once per icon, after its texture is set. Calling it again on the same icon does nothing.
## Must not: set the icon's size, position, opacity or layout. The caller does that.

const DONE_META := "icon_styled"   ## marks an icon that already has the style, so the shadow is never added twice


static func apply(icon: TextureRect) -> void:
	if icon == null or icon.has_meta(DONE_META):
		return
	icon.set_meta(DONE_META, true)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiTheme.add_icon_shadow(icon)
