class_name MenuData
extends RefCounted
## Demo content for the menu screens (names, prices, trophies...) from data/menu_demo.json.
## Replace with real player data later; screens only read through get_data().

const PATH := "res://data/menu_demo.json"

static var _cache := {}


static func get_data() -> Dictionary:
	if _cache.is_empty():
		var f := FileAccess.open(PATH, FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			if parsed is Dictionary:
				_cache = parsed
	return _cache
