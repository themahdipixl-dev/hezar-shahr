class_name UiIcons
extends RefCounted
## Loads menu icons by name from assets/ui/icons/<name>.svg (cached).
## Names: coin gem star cup shop cards home crown clan chest bomb wild slow back lock.
## A missing file gives null (the icon is simply not shown).

const DIR := "res://assets/ui/icons/"

static var _cache := {}


static func tex(icon_name: String) -> Texture2D:
	if _cache.has(icon_name):
		return _cache[icon_name]
	var t: Texture2D = null
	var path := DIR + icon_name + ".svg"
	if ResourceLoader.exists(path):
		t = load(path)
	_cache[icon_name] = t
	return t
