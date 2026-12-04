class_name UiIcons
extends RefCounted
## Loads menu icons by name from assets/ui/icons/ (cached).
## tex(): SVG icons `<name>.svg`. Names: coin gem star cup shop cards home crown clan chest bomb wild slow back lock.
## png(): painted PNG art `<name>.png` (case-sensitive, e.g. "Chest"), used by the nav bar.
## A missing file gives null (the icon is simply not shown).

const DIR := "res://assets/ui/icons/"

static var _cache := {}


static func tex(icon_name: String) -> Texture2D:
	return _load(icon_name, ".svg")


static func png(icon_name: String) -> Texture2D:
	return _load(icon_name, ".png")


static func _load(icon_name: String, ext: String) -> Texture2D:
	var key := icon_name + ext
	if _cache.has(key):
		return _cache[key]
	var t: Texture2D = null
	var path := DIR + key
	if ResourceLoader.exists(path):
		t = load(path)
	_cache[key] = t
	return t
