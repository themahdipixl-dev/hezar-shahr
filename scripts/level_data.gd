class_name LevelData
extends RefCounted
## Loads chapters (cities) from data/levels/<id>.json and builds level paths.
##
## JSON format: { id, field, layouts: {name: path shape}, levels: [ ... ] }.
## A level names a layout (path shape) and sets its own difficulty (colors,
## count, speed) and look (bg, track). Several levels can share one layout.
## chapter() returns plain dictionaries (chapter field + layout + level merged),
## so the rest of the game does not care where the values come from.

const CENTER := Vector2(360, 520)
const DIR := "res://data/levels/"
const INT_KEYS := ["colors", "count", "steps", "sub", "rows"]
const COLOR_KEYS := ["bg", "track"]


## Season 1.
static func tehran() -> Array:
	return chapter("tehran")


static func chapter(id: String) -> Array:
	var path := DIR + id + ".json"
	var data = _read_json(path)
	if not (data is Dictionary):
		return []
	var layouts: Dictionary = data.get("layouts", {})
	var src_levels: Array = data.get("levels", [])
	var out: Array = []
	for i in range(src_levels.size()):
		var src: Dictionary = src_levels[i]
		var lay_id: String = str(src.get("layout", ""))
		if not layouts.has(lay_id):
			push_error("%s: level %d uses unknown layout '%s'" % [path, i + 1, lay_id])
			continue
		var lv: Dictionary = {}
		if data.has("field"):
			lv["field"] = data["field"]
		lv.merge(layouts[lay_id], true)
		lv.merge(src, true)
		# JSON numbers are floats; the game expects ints and Colors here.
		for k in INT_KEYS:
			if lv.has(k):
				lv[k] = int(lv[k])
		for k in COLOR_KEYS:
			if lv.has(k):
				lv[k] = Color(str(lv[k]))
		var missing := _missing_keys(lv)
		if not missing.is_empty():
			push_error("%s: level %d is missing %s" % [path, i + 1, missing])
			continue
		out.append(lv)
	return out


static func _read_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		push_error("Level file not found: " + path)
		return null
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed == null:
		push_error("Invalid JSON: " + path)
	return parsed


static func _missing_keys(lv: Dictionary) -> Array:
	var need: Array = ["name", "kind", "colors", "count", "speed", "sub", "bg", "track"]
	var kind = lv.get("kind", "")
	if kind == "spiral":
		need += ["turns", "r0", "r1", "steps"]
	elif kind == "snake":
		need += ["rows"]
	var out: Array = []
	for k in need:
		if not lv.has(k):
			out.append(k)
	if kind != "spiral" and kind != "snake":
		out.append("valid kind (spiral|snake)")
	return out


static func path_for(level: Dictionary) -> PackedVector2Array:
	if level.kind == "spiral":
		return spiral(level.turns, level.r0, level.r1, level.steps)
	return snake(level.rows)


static func spiral(turns: float, r0: float, r1: float, steps: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	var start_y := CENTER.y - r0 * 0.9
	out.append(Vector2(CENTER.x, -80.0))
	out.append(Vector2(CENTER.x, start_y - 100.0))
	for i in range(steps + 1):
		var t := float(i) / steps
		var r := lerpf(r0, r1, t)
		var a := -PI / 2.0 + turns * TAU * t
		out.append(CENTER + Vector2(cos(a) * r, sin(a) * r * 0.9))
	return out


static func snake(rows: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	var y0 := 190.0
	var gap := 570.0 / (rows - 1)
	var xl := 90.0
	var xr := 630.0
	out.append(Vector2(-90.0, y0))
	for i in range(rows):
		var y := y0 + gap * i
		var ltr := (i % 2 == 0)
		var xa := xl if ltr else xr
		var xb := xr if ltr else xl
		out.append(Vector2(xa, y))
		if i < rows - 1:
			out.append(Vector2(xb, y))
			var xt := xb + (50.0 if ltr else -50.0)
			out.append(Vector2(xt, y + gap * 0.5))
		else:
			out.append(Vector2(360.0, y))
	return out
