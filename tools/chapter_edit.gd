class_name ChapterEdit
extends RefCounted
## Data helpers of the level editor (tools/): chapter JSON <-> dictionaries. No UI.
## Chapter format: see scripts/level_data.gd (same file, data/levels/<id>.json).
## Dependencies: LevelData, FieldBackground.

const INT_KEYS := ["colors", "count", "steps", "sub", "rows", "relief_every"]
const HEAD_KEYS := ["id", "title", "field", "bg", "track", "curve"]


static func blank(id: String) -> Dictionary:
	return {
		"id": id,
		"title": id,
		"field": FieldBackground.DEFAULT_PATH,
		"bg": "3A3340",
		"track": "5A4F57",
		"curve": {"colors": [3, 6], "count": [40, 140], "speed": [55.0, 90.0], "power": 1.0, "relief_every": 5, "relief": 0.15},
		"layouts": {"snake_4rows": {"kind": "snake", "rows": 4, "sub": 12}},
		"levels": [{"name": id, "layout": "snake_4rows"}],
	}


static func load_chapter(id: String) -> Dictionary:
	var path := LevelData.DIR + id + ".json"
	if FileAccess.file_exists(path):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary:
			normalize(parsed)
			return parsed
	return blank(id)


## JSON numbers are floats: make the int keys and path points ints again so saving keeps the file tidy.
static func normalize(ch: Dictionary) -> void:
	if not (ch.get("layouts") is Dictionary):
		ch["layouts"] = {}
	if not (ch.get("levels") is Array):
		ch["levels"] = []
	for lay in ch["layouts"].values():
		_ints(lay)
		if lay.get("points") is Array:
			var arr: Array = []
			for p in lay["points"]:
				arr.append([int(p[0]), int(p[1])])
			lay["points"] = arr
	for lv in ch["levels"]:
		_ints(lv)
	if ch.get("curve") is Dictionary:
		var cv: Dictionary = ch["curve"]
		for k in ["colors", "count"]:
			if cv.get(k) is Array and cv[k].size() >= 2:
				cv[k] = [int(cv[k][0]), int(cv[k][1])]
		_ints(cv)


static func _ints(d: Dictionary) -> void:
	for k in INT_KEYS:
		if d.has(k) and (d[k] is float or d[k] is int):
			d[k] = int(d[k])


static func layout_of(ch: Dictionary, lv: Dictionary) -> Dictionary:
	var lay: Dictionary = ch["layouts"].get(str(lv.get("layout", "")), {})
	return lay


## How many levels use the layout.
static func users(ch: Dictionary, lay_name: String) -> int:
	var n := 0
	for lv in ch["levels"]:
		if str(lv.get("layout", "")) == lay_name:
			n += 1
	return n


static func new_name(ch: Dictionary, base: String) -> String:
	var i := 2
	while ch["layouts"].has("%s_%d" % [base, i]):
		i += 1
	return "%s_%d" % [base, i]


## The layout of level `lv`, ready to edit. A layout shared with other levels is copied
## first (and the level pointed at the copy), so an edit changes only this level.
## A missing layout is created. Compare lv["layout"] before/after to see if a copy was made.
static func own_layout(ch: Dictionary, lv: Dictionary) -> Dictionary:
	var lay_name := str(lv.get("layout", ""))
	var layouts: Dictionary = ch["layouts"]
	if not layouts.has(lay_name):
		lay_name = new_name(ch, "layout")
		layouts[lay_name] = {"kind": "snake", "rows": 4, "sub": 12}
		lv["layout"] = lay_name
	elif users(ch, lay_name) > 1:
		var copy_name := new_name(ch, lay_name)
		layouts[copy_name] = layouts[lay_name].duplicate(true)
		lv["layout"] = copy_name
		lay_name = copy_name
	return layouts[lay_name]


## Path of a layout (any kind) in play-area coordinates.
static func gen(lay: Dictionary) -> PackedVector2Array:
	match str(lay.get("kind", "")):
		"spiral":
			return LevelData.spiral(float(lay.get("turns", 2.0)), float(lay.get("r0", 310.0)), float(lay.get("r1", 90.0)), int(lay.get("steps", 120)))
		"snake":
			return LevelData.snake(maxi(2, int(lay.get("rows", 4))))
		"points":
			return LevelData.from_points(lay.get("points", []))
	return PackedVector2Array()


## Changes the kind of a layout in place. spiral/snake -> points keeps the current shape
## (sampled to at most ~24 points); to spiral/snake starts from default parameters.
static func set_kind(lay: Dictionary, kind: String) -> void:
	if str(lay.get("kind", "")) == kind:
		return
	var path := gen(lay)
	lay.clear()
	match kind:
		"spiral":
			lay.merge({"kind": "spiral", "turns": 2.0, "r0": 310.0, "r1": 90.0, "steps": 120, "sub": 4})
		"snake":
			lay.merge({"kind": "snake", "rows": 4, "sub": 12})
		_:
			lay.merge({"kind": "points", "sub": 10, "points": _sample(path, 24)})


static func _sample(path: PackedVector2Array, max_pts: int) -> Array:
	var out: Array = []
	if path.is_empty():
		return out
	var step := maxi(1, ceili(float(path.size()) / max_pts))
	var i := 0
	while i < path.size():
		out.append([roundi(path[i].x), roundi(path[i].y)])
		i += step
	var last := path[path.size() - 1]
	var lp := [roundi(last.x), roundi(last.y)]
	if out[out.size() - 1] != lp:
		out.append(lp)
	return out


## Removes layouts no level uses. Returns how many were removed.
static func prune(ch: Dictionary) -> int:
	var dead: Array = []
	for n in ch["layouts"].keys():
		if users(ch, str(n)) == 0:
			dead.append(n)
	for n in dead:
		ch["layouts"].erase(n)
	return dead.size()


## Same layout as the hand-written files: one layout per line, one level per block.
static func to_text(ch: Dictionary) -> String:
	var parts := PackedStringArray()
	for k in HEAD_KEYS:
		if ch.has(k):
			parts.append('\t"%s": %s' % [k, JSON.stringify(ch[k], "", false)])
	for k in ch.keys():
		if not (k in HEAD_KEYS) and k != "layouts" and k != "levels":
			parts.append('\t"%s": %s' % [k, JSON.stringify(ch[k], "", false)])
	var lays := PackedStringArray()
	for n in ch["layouts"].keys():
		lays.append('\t\t"%s": %s' % [n, JSON.stringify(ch["layouts"][n], "", false)])
	parts.append('\t"layouts": {\n%s\n\t}' % ",\n".join(lays))
	var lvs := PackedStringArray()
	for lv in ch["levels"]:
		lvs.append("\t\t" + JSON.stringify(lv, "\t", false).replace("\n", "\n\t\t"))
	parts.append('\t"levels": [\n%s\n\t]' % ",\n".join(lvs))
	return "{\n" + ",\n".join(parts) + "\n}\n"


## Writes res://data/levels/<id>.json. Returns a message for the user.
## If the folder is read-only the JSON goes to the clipboard instead.
static func save_chapter(ch: Dictionary) -> String:
	var text := to_text(ch)
	var path := LevelData.DIR + str(ch.get("id", "chapter")) + ".json"
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(text)
		f.close()
		return "Saved " + path
	DisplayServer.clipboard_set(text)
	return "Cannot write %s (error %d). JSON copied to clipboard instead." % [path, FileAccess.get_open_error()]
