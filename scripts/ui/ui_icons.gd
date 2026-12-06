class_name UiIcons
extends RefCounted
## Loads menu icons by name from assets/ui/icons/ (cached).
## tex(): SVG icons `<name>.svg`. Names: cup shop cards home crown clan chest bomb wild slow back lock.
## The names in ALIASES (coin gem star heart) load the painted PNG instead, so data and screens keep using the short names.
## png(): painted PNG art `<name>.png` (case-sensitive, e.g. "Chest"), used by the nav bar, the top bar and the aliases.
## A missing file gives null (the icon is simply not shown).

const DIR := "res://assets/ui/icons/"
const ALIASES := {"coin": "Coin", "gem": "Almas", "star": "On_star", "heart": "Heart"}

static var _cache := {}


static func tex(icon_name: String) -> Texture2D:
	if ALIASES.has(icon_name):
		return png(ALIASES[icon_name])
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
