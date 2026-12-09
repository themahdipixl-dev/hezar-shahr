class_name CardProfiles
extends RefCounted
## Character profile texts (title, origin, ability, story chapters) from data/card_profiles.json, keyed by card id.
## Read only. The profile page (CardProfile) is the one user; no drawing, no rules.

const PATH := "res://data/card_profiles.json"

static var _cache := {}


## Profile of one card id (e.g. "rostam"); an empty dictionary if the card has none.
static func get_profile(card_id: String) -> Dictionary:
	if _cache.is_empty():
		var f := FileAccess.open(PATH, FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			if parsed is Dictionary:
				_cache = parsed
	return _cache.get(card_id, {})
