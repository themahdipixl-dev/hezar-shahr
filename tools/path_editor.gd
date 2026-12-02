extends Node2D
## Path editor. Open tools/path_editor.tscn and press F6 (Run Current Scene).
## It shows the chapter's field image and lets you click out a path, previewed
## with the same smoothing (Track) and ball spacing as the game.
##   Left click: add a point at the end      Shift + left click: insert on the line
##   Left drag: move a point                 Right click: delete a point
##   Z: undo last point   X: clear   C: copy layout JSON   V: paste JSON to edit it
## Paste the copied JSON into "layouts" of data/levels/<chapter>.json.
## Start the path outside the screen edge (balls enter from there) and end it at
## the hole. Coordinates are the game's 720x1280 play area.

@export var field_path: String = FieldBackground.DEFAULT_PATH

const VIEW := FieldBackground.VIEW
const PICK := 26.0
const SUB := 10
const HELP := "LMB add/drag | Shift+LMB insert | RMB delete | Z undo | X clear | C copy | V paste"

var pts: Array[Vector2] = []
var track := Track.new()
var field: FieldBackground
var label: Label
var drag := -1
var msg := ""


func _ready() -> void:
	var cam := Camera2D.new()
	cam.position = VIEW * 0.5
	add_child(cam)
	field = FieldBackground.new()
	add_child(field)
	field.set_field(field_path)
	get_viewport().size_changed.connect(field.queue_redraw)
	var layer := CanvasLayer.new()
	add_child(layer)
	label = Label.new()
	label.position = Vector2(10, 8)
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 6)
	layer.add_child(label)


func _process(_dt: float) -> void:
	var cap := int(track.path_len / Board.D)
	label.text = "points %d | length %d | fits ~%d balls\n%s\n%s" % [
		pts.size(), int(track.path_len), cap, HELP, msg]


func _to_world(p: Vector2) -> Vector2:
	return get_canvas_transform().affine_inverse() * p


func _snap(p: Vector2) -> Vector2:
	return Vector2(roundf(p.x), roundf(p.y))


func _nearest_point(p: Vector2) -> int:
	var best := -1
	var best_d := PICK
	for i in range(pts.size()):
		var d := pts[i].distance_to(p)
		if d < best_d:
			best_d = d
			best = i
	return best


func _add_point(p: Vector2, insert: bool) -> void:
	p = _snap(p)
	if insert and pts.size() >= 2:
		var best := 0
		var best_d := INF
		for i in range(pts.size() - 1):
			var cp := Geometry2D.get_closest_point_to_segment(p, pts[i], pts[i + 1])
			var d := cp.distance_to(p)
			if d < best_d:
				best_d = d
				best = i
		pts.insert(best + 1, p)
	else:
		pts.append(p)
	_rebuild()


func _rebuild() -> void:
	if pts.size() >= 2:
		track.build(PackedVector2Array(pts), SUB)
	else:
		track = Track.new()
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var wp := _to_world(event.position)
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				drag = _nearest_point(wp)
				if drag < 0:
					_add_point(wp, event.shift_pressed)
			else:
				drag = -1
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			var i := _nearest_point(wp)
			if i >= 0:
				pts.remove_at(i)
				_rebuild()
	elif event is InputEventMouseMotion and drag >= 0:
		pts[drag] = _snap(_to_world(event.position))
		_rebuild()
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_Z:
				if not pts.is_empty():
					pts.pop_back()
					_rebuild()
			KEY_X:
				pts.clear()
				_rebuild()
			KEY_C:
				_copy()
			KEY_V:
				_paste()


func _layout_json() -> String:
	var arr: Array = []
	for p in pts:
		arr.append([int(p.x), int(p.y)])
	return JSON.stringify({"kind": "points", "sub": SUB, "points": arr})


func _copy() -> void:
	if pts.size() < 2:
		msg = "Need at least 2 points"
		return
	var text := _layout_json()
	DisplayServer.clipboard_set(text)
	print(text)
	msg = "Copied layout JSON (also printed in Output)"


func _paste() -> void:
	var parsed = JSON.parse_string(DisplayServer.clipboard_get())
	var raw: Array = []
	if parsed is Dictionary:
		raw = parsed.get("points", [])
	elif parsed is Array:
		raw = parsed
	if raw.size() < 2:
		msg = "Clipboard has no path"
		return
	pts.clear()
	for p in raw:
		pts.append(Vector2(float(p[0]), float(p[1])))
	_rebuild()
	msg = "Pasted %d points" % pts.size()


func _draw() -> void:
	# the 720x1280 play area and the shooter
	draw_rect(Rect2(Vector2.ZERO, VIEW), Color(1, 1, 1, 0.6), false, 2.0)
	draw_circle(Board.SHOOTER_POS, 50.0, Color(0.3, 0.8, 1.0, 0.5))
	if track.pts.size() > 1:
		draw_polyline(track.pts, Color(1, 1, 1, 0.22), 52.0, true)
		# ball spacing preview
		var d := 0.0
		while d <= track.path_len:
			draw_circle(track.pos_at(d), Board.R, Color(1, 1, 1, 0.3))
			d += Board.D
		draw_polyline(track.pts, Color(1.0, 0.85, 0.3, 0.9), 3.0, true)
		var hole := track.pts[track.pts.size() - 1]
		draw_arc(hole, 46.0, 0.0, TAU, 32, Color(1, 1, 1, 0.8), 5.0)
	# control points: green = start, red = end
	var font := ThemeDB.fallback_font
	for i in range(pts.size()):
		var col := Color.WHITE
		if i == 0:
			col = Color(0.4, 1.0, 0.5)
		elif i == pts.size() - 1:
			col = Color(1.0, 0.4, 0.4)
		draw_circle(pts[i], 10.0, col)
		draw_arc(pts[i], 10.0, 0.0, TAU, 16, Color.BLACK, 2.0)
		draw_string(font, pts[i] + Vector2(14, -10), str(i), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
