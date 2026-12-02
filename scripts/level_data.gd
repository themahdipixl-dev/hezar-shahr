class_name LevelData
extends RefCounted
## Loads chapters (cities) from data/levels/<id>.json and builds level paths.
##
## JSON format: { id, title, field, bg, track, curve, layouts: {...}, levels: [...] }.
## A level names a layout (path shape). Anything a level leaves out comes from
## its layout or from the chapter (field, bg, track, title as name). Levels that
## leave out colors/count/speed get them from the chapter's "curve":
##   "curve": { "colors": [from, to], "count": [from, to], "speed": [from, to],
##              "power": 1.0, "relief_every": 5, "relief": 0.15 }
## The curve levels (in file order) go from the first value to the last one;
## power > 1 keeps them easy for longer; every relief_every-th curve level is
## eased by "relief" (0..1 of the curve) as a breather.
## chapter() returns plain dictionaries so the rest of the game does not care
## where the values come from.

const CENTER := Vector2(360, 520)
const DIR := "res://data/levels/"
const INT_KEYS := ["colors", "count", "steps", "sub", "rows"]
const COLOR_KEYS := ["bg", "track"]
const CHAPTER_DEFAULTS := ["field", "bg", "track"]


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
	var merged: Array = []
	var curved: Array = []  # levels that take colors/count/speed from the curve
	for i in range(src_levels.size()):
		var src: Dictionary = src_levels[i]
		var lay_id: String = str(src.get("layout", ""))
		if not layouts.has(lay_id):
			push_error("%s: level %d uses unknown layout '%s'" % [path, i + 1, lay_id])
			continue
		var lv: Dictionary = {"number": i + 1}
		for key in CHAPTER_DEFAULTS:
			if data.has(key):
				lv[key] = data[key]
		if data.has("title"):
			lv["name"] = data["title"]
		lv.merge(layouts[lay_id], true)
		lv.merge(src, true)
		if not (lv.has("colors") and lv.has("count") and lv.has("speed")):
			curved.append(lv)
		merged.append(lv)
	var curve: Dictionary = data.get("curve", {})
	for j in range(curved.size()):
		_apply_curve(curved[j], curve, j, curved.size())
	var out: Array = []
	for lv in merged:
		_normalize(lv)
		var missing := _missing_keys(lv)
		if not missing.is_empty():
			push_error("%s: level %d is missing %s" % [path, lv.number, missing])
			continue
		out.append(lv)
	return out


## k-th of n curve levels: fill whichever of colors/count/speed the level lacks.
static func _apply_curve(lv: Dictionary, curve: Dictionary, k: int, n: int) -> void:
	var t := 0.0 if n <= 1 else float(k) / (n - 1)
	t = pow(t, float(curve.get("power", 1.0)))
	var every := int(curve.get("relief_every", 0))
	if every > 0 and k > 0 and k % every == 0:
		t = maxf(0.0, t - float(curve.get("relief", 0.15)))
	if not lv.has("colors") and curve.has("colors"):
		lv["colors"] = roundi(_lerp_range(curve["colors"], t))
	if not lv.has("count") and curve.has("count"):
		lv["count"] = roundi(_lerp_range(curve["count"], t) / 5.0) * 5
	if not lv.has("speed") and curve.has("speed"):
		lv["speed"] = snappedf(_lerp_range(curve["speed"], t), 0.5)


static func _lerp_range(r: Array, t: float) -> float:
	return lerpf(float(r[0]), float(r[1]), t)


## JSON numbers are floats; the game expects ints and Colors here.
static func _normalize(lv: Dictionary) -> void:
	for k in INT_KEYS:
		if lv.has(k):
			lv[k] = int(lv[k])
	for k in COLOR_KEYS:
		if lv.has(k):
			lv[k] = Color(str(lv[k]))
	if lv.has("colors"):
		var clamped := clampi(lv["colors"], 2, BallStyle.palette.size())
		if clamped != lv["colors"]:
			push_warning("level %d: colors %d clamped to %d" % [lv.get("number", 0), lv["colors"], clamped])
		lv["colors"] = clamped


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
	elif kind == "points":
		need += ["points"]
	var out: Array = []
	for k in need:
		if not lv.has(k):
			out.append(k)
	if kind != "spiral" and kind != "snake" and kind != "points":
		out.append("valid kind (spiral|snake|points)")
	if kind == "points" and lv.has("points"):
		if not (lv["points"] is Array) or lv["points"].size() < 2:
			out.append("points (at least 2 [x, y] pairs)")
	return out


static func path_for(level: Dictionary) -> PackedVector2Array:
	if level.kind == "spiral":
		return spiral(level.turns, level.r0, level.r1, level.steps)
	if level.kind == "points":
		return from_points(level.points)
	return snake(level.rows)


## Hand-made path: [[x, y], ...] in play-area coordinates (see tools/path_editor.gd).
static func from_points(raw: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in raw:
		out.append(Vector2(float(p[0]), float(p[1])))
	return out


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
