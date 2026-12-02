extends Node2D
## Path editor. Open tools/path_editor.tscn and press F6 (Run Current Scene).
## It shows the chapter's field image and lets you click out a path, previewed
## with the same smoothing (Track) and ball spacing as the game.
## Touch: pick a mode with the buttons at the bottom, then tap / drag.
##   Add / Move: tap empty space adds a point, drag a point moves it
##   Insert:     tap inserts a point on the nearest line segment
##   Delete:     tap a point to delete it
##   Undo / Clear (tap twice) / Copy / Paste buttons
## Mouse and keyboard still work:
##   Left click: add    Shift + left click: insert    Left drag: move
##   Right click: delete    Z: undo   X: clear   C: copy layout JSON   V: paste JSON
## Paste the copied JSON into "layouts" of data/levels/<chapter>.json.
## Start the path outside the screen edge (balls enter from there) and end it at
## the hole. Coordinates are the game's 720x1280 play area.

enum Mode { ADD, INSERT, DELETE }

@export var field_path: String = FieldBackground.DEFAULT_PATH

const VIEW := FieldBackground.VIEW
const PICK := 40.0
const SUB := 10
const HELPS := {
	Mode.ADD: "Tap: add point | Drag a point: move it",
	Mode.INSERT: "Tap: insert a point on the nearest segment",
	Mode.DELETE: "Tap a point: delete it",
}

var pts: Array[Vector2] = []
var track := Track.new()
var field: FieldBackground
var label: Label
var drag := -1
var msg := ""
var mode := Mode.ADD
var clear_armed := false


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
	label.position = Vector2(10, 24)
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 6)
	layer.add_child(label)
	_build_ui(layer)


func _build_ui(layer: CanvasLayer) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	layer.add_child(box)
	box.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE, Control.PRESET_MODE_MINSIZE)
	box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var modes := HBoxContainer.new()
	modes.add_theme_constant_override("separation", 6)
	box.add_child(modes)
	var group := ButtonGroup.new()
	modes.add_child(_mode_btn("Add / Move", Mode.ADD, group))
	modes.add_child(_mode_btn("Insert", Mode.INSERT, group))
	modes.add_child(_mode_btn("Delete", Mode.DELETE, group))
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 6)
	box.add_child(actions)
	actions.add_child(_btn("Undo", _undo))
	actions.add_child(_btn("Clear", _clear))
	actions.add_child(_btn("Copy", _copy))
	actions.add_child(_btn("Paste", _paste))


func _btn(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 84)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 26)
	b.modulate = Color(1, 1, 1, 0.92)
	b.pressed.connect(cb)
	return b


func _mode_btn(text: String, m: Mode, group: ButtonGroup) -> Button:
	var b := _btn(text, _set_mode.bind(m))
	b.toggle_mode = true
	b.button_group = group
	b.button_pressed = (m == mode)
	return b


func _set_mode(m: Mode) -> void:
	mode = m
	drag = -1
	clear_armed = false
	msg = ""


func _process(_dt: float) -> void:
	var cap := int(track.path_len / Board.D)
	label.text = "points %d | length %d | fits ~%d balls\n%s\n%s" % [
		pts.size(), int(track.path_len), cap, HELPS[mode], msg]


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


## Adds a point and returns its index.
func _add_point(p: Vector2, insert: bool) -> int:
	p = _snap(p)
	var idx := pts.size()
	if insert and pts.size() >= 2:
		var best := 0
		var best_d := INF
		for i in range(pts.size() - 1):
			var cp := Geometry2D.get_closest_point_to_segment(p, pts[i], pts[i + 1])
			var d := cp.distance_to(p)
			if d < best_d:
				best_d = d
				best = i
		idx = best + 1
		pts.insert(idx, p)
	else:
		pts.append(p)
	_rebuild()
	return idx


func _delete_at(wp: Vector2) -> void:
	var i := _nearest_point(wp)
	if i >= 0:
		pts.remove_at(i)
		_rebuild()


func _rebuild() -> void:
	clear_armed = false
	if pts.size() >= 2:
		track.build(PackedVector2Array(pts), SUB)
	else:
		track = Track.new()
	queue_redraw()


func _press(wp: Vector2, shift: bool) -> void:
	if mode == Mode.DELETE:
		_delete_at(wp)
		return
	drag = _nearest_point(wp)
	if drag < 0:
		# the new point follows the finger until release, so it can be fine-tuned
		drag = _add_point(wp, shift or mode == Mode.INSERT)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var wp := _to_world(event.position)
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_press(wp, event.shift_pressed)
			else:
				drag = -1
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			_delete_at(wp)
	elif event is InputEventMouseMotion and drag >= 0 and drag < pts.size():
		pts[drag] = _snap(_to_world(event.position))
		_rebuild()
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_Z:
				_undo()
			KEY_X:
				_do_clear()
			KEY_C:
				_copy()
			KEY_V:
				_paste()


func _undo() -> void:
	if not pts.is_empty():
		pts.pop_back()
		_rebuild()
		msg = ""


func _do_clear() -> void:
	pts.clear()
	_rebuild()
	msg = "Cleared"


## Button version: needs a second tap within 2 seconds so it is not hit by accident.
func _clear() -> void:
	if pts.is_empty():
		return
	if clear_armed:
		_do_clear()
		return
	clear_armed = true
	msg = "Tap Clear again to erase all points"
	get_tree().create_timer(2.0).timeout.connect(_disarm_clear)


func _disarm_clear() -> void:
	if clear_armed:
		clear_armed = false
		msg = ""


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
		draw_circle(pts[i], 12.0, col)
		draw_arc(pts[i], 12.0, 0.0, TAU, 16, Color.BLACK, 2.0)
		draw_string(font, pts[i] + Vector2(16, -12), str(i), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)
