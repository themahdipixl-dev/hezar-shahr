class_name LevelData
extends RefCounted
## Chapter 1: Tehran. Add new chapters (cities) as new static funcs.

const CENTER := Vector2(360, 520)


static func tehran() -> Array:
	return [
		{
			"name": "میدان توپخانه",
			"tagline": "آغاز ماجرا",
			"kind": "spiral", "turns": 2.0, "r0": 310.0, "r1": 90.0, "steps": 120, "sub": 4,
			"colors": 3, "count": 40, "speed": 55.0,
			"bg": Color("3A3340"), "track": Color("5A4F57"),
		},
		{
			"name": "بازار تهران",
			"tagline": "شلوغ و رنگارنگ",
			"kind": "spiral", "turns": 2.5, "r0": 320.0, "r1": 90.0, "steps": 150, "sub": 4,
			"colors": 4, "count": 55, "speed": 62.0,
			"bg": Color("40342F"), "track": Color("62514A"),
		},
		{
			"name": "کاخ گلستان",
			"tagline": "پیچ‌وخم باغ‌های قاجاری",
			"kind": "snake", "rows": 4,
			"sub": 12,
			"colors": 4, "count": 60, "speed": 65.0,
			"bg": Color("2F3A3A"), "track": Color("4F6260"),
		},
		{
			"name": "برج میلاد",
			"tagline": "سه دور تا آسمان",
			"kind": "spiral", "turns": 3.0, "r0": 330.0, "r1": 80.0, "steps": 180, "sub": 4,
			"colors": 5, "count": 70, "speed": 70.0,
			"bg": Color("2D3342"), "track": Color("4A5268"),
		},
		{
			"name": "دماوند",
			"tagline": "مرحله‌ی آخر فصل تهران",
			"kind": "snake", "rows": 5,
			"sub": 12,
			"colors": 5, "count": 90, "speed": 75.0,
			"bg": Color("35303F"), "track": Color("574E66"),
		},
	]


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
