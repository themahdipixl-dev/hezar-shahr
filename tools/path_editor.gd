extends Node2D
## Level editor (dev tool, touch friendly). Open tools/path_editor.tscn and press F6
## (Run Current Scene). Edits data/levels/<chapter_id>.json: paths, names, colours,
## ball counts, speeds, difficulty curve. Touch UI: tools/level_panel.gd (pages Path /
## Level / Chapter / File), data helpers: tools/chapter_edit.gd. Save on the File page.
## Canvas (layouts of kind "points"): tap adds a point, drag moves it; the Insert and
## Delete modes are on the Path page. Mouse/keyboard: Shift+click insert, right click
## delete, Z undo, X clear, C copy path JSON, V paste path JSON.
## Start a path outside the screen edge (balls enter from there) and end it at the hole.
## Coordinates are the game's 720x1280 play area.

enum Mode { ADD, INSERT, DELETE }

@export var chapter_id := "tehran"

const VIEW := FieldBackground.VIEW
const PICK := 40.0

var chapter: Dictionary = {}
var cur := 0
var pts: Array[Vector2] = []
var track := Track.new()
var field: FieldBackground
var field_cur := ""
var label: Label
var panel: LevelPanel
var drag := -1
var msg := ""
var mode: int = Mode.ADD


func _ready() -> void:
	var cam := Camera2D.new()
	cam.position = VIEW * 0.5
	add_child(cam)
	field = FieldBackground.new()
	add_child(field)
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
	# full-screen box: an empty spacer on top, the panel at the bottom
	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(spacer)
	panel = LevelPanel.new()
	root.add_child(panel)
	panel.edited.connect(_on_edited)
	panel.action.connect(_on_action)
	chapter = ChapterEdit.load_chapter(chapter_id)
	_select(0)


func _lv() -> Dictionary:
	return chapter["levels"][cur]


func _process(_dt: float) -> void:
	var cap := int(track.path_len / Board.D)
	var warn := ""
	var want := int(_lv().get("count", 0))
	if want > cap:
		warn = " | %d balls do not fit!" % want
	label.text = "level %d/%d | points %d | length %d | fits ~%d balls%s\n%s" % [
		cur + 1, chapter["levels"].size(), pts.size(), int(track.path_len), cap, warn, msg]


# ------------------------------------------------------------ chapter / levels

func _select(i: int) -> void:
	cur = clampi(i, 0, chapter["levels"].size() - 1)
	drag = -1
	_load_path()
	panel.set_chapter(chapter, cur)


## Rebuilds points, track and field image from the data of the current level.
func _load_path() -> void:
	var lv := _lv()
	var lay := ChapterEdit.layout_of(chapter, lv)
	pts.clear()
	if str(lay.get("kind", "")) == "points":
		for p in lay.get("points", []):
			pts.append(Vector2(p[0], p[1]))
	var path := ChapterEdit.gen(lay)
	if path.size() >= 2:
		track.build(path, int(lay.get("sub", 10)))
	else:
		track = Track.new()
	var fp := str(lv.get("field", chapter.get("field", FieldBackground.DEFAULT_PATH)))
	if fp != field_cur and ResourceLoader.exists(fp):
		field_cur = fp
		field.set_field(fp)
	queue_redraw()


func _on_edited() -> void:
	_load_path()


func _add_level(copy: bool) -> void:
	var lv := _lv()
	var n: Dictionary
	if copy:
		n = lv.duplicate(true)
	else:
		n = {"name": "Level %d" % (chapter["levels"].size() + 1), "layout": str(lv.get("layout", ""))}
	chapter["levels"].insert(cur + 1, n)
	_select(cur + 1)
	msg = "Level added (not saved yet)"


func _del_level() -> void:
	if chapter["levels"].size() <= 1:
		msg = "Cannot delete the only level"
		return
	chapter["levels"].remove_at(cur)
	_select(cur)
	msg = "Level deleted (not saved yet)"


func _on_action(what: String, arg: Variant) -> void:
	match what:
		"msg":
			msg = str(arg)
		"mode":
			mode = int(arg)
			drag = -1
		"undo":
			_undo()
		"clear":
			_do_clear()
		"copy":
			_copy()
		"paste":
			_paste()
		"prev":
			_select(cur - 1)
		"next":
			_select(cur + 1)
		"new":
			_add_level(false)
		"dup":
			_add_level(true)
		"del":
			_del_level()
		"save":
			msg = ChapterEdit.save_chapter(chapter)
		"reload":
			chapter = ChapterEdit.load_chapter(chapter_id)
			_select(cur)
			msg = "Reloaded from file"
		"copy_all":
			DisplayServer.clipboard_set(ChapterEdit.to_text(chapter))
			msg = "Copied the whole chapter JSON"
		"paste_all":
			_paste_all()
		"prune":
			msg = "Removed %d unused layouts" % ChapterEdit.prune(chapter)
			panel.set_chapter(chapter, cur)


func _paste_all() -> void:
	var parsed = JSON.parse_string(DisplayServer.clipboard_get())
	if not (parsed is Dictionary and parsed.get("levels") is Array and parsed.get("layouts") is Dictionary and parsed["levels"].size() > 0):
		msg = "Clipboard has no chapter JSON"
		return
	ChapterEdit.normalize(parsed)
	chapter = parsed
	_select(0)
	msg = "Pasted chapter (not saved yet)"


# --------------------------------------------------------------- point editing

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


func _can_edit() -> bool:
	var lay := ChapterEdit.layout_of(chapter, _lv())
	if str(lay.get("kind", "")) == "points":
		return true
	msg = "This path is generated. Path tab > Points to draw it by hand."
	return false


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
	_commit()
	return idx


func _delete_at(wp: Vector2) -> void:
	var i := _nearest_point(wp)
	if i >= 0:
		pts.remove_at(i)
		_commit()


## Writes pts into the level's layout (copied first if other levels share it).
func _commit() -> void:
	var lv := _lv()
	var before := str(lv.get("layout", ""))
	var lay := ChapterEdit.own_layout(chapter, lv)
	var arr: Array = []
	for p in pts:
		arr.append([roundi(p.x), roundi(p.y)])
	lay["points"] = arr
	_rebuild()
	if str(lv.get("layout", "")) != before:
		msg = "Layout was shared: this level now has its own copy"
		panel.set_chapter(chapter, cur)


func _rebuild() -> void:
	var lay := ChapterEdit.layout_of(chapter, _lv())
	if pts.size() >= 2:
		track.build(PackedVector2Array(pts), int(lay.get("sub", 10)))
	else:
		track = Track.new()
	queue_redraw()


func _press(wp: Vector2, shift: bool) -> void:
	get_viewport().gui_release_focus()
	if not _can_edit():
		return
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
			if _can_edit():
				_delete_at(wp)
	elif event is InputEventMouseMotion and drag >= 0 and drag < pts.size():
		pts[drag] = _snap(_to_world(event.position))
		_commit()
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
	if _can_edit() and not pts.is_empty():
		pts.pop_back()
		_commit()
		msg = ""


func _do_clear() -> void:
	if _can_edit():
		pts.clear()
		_commit()
		msg = "Cleared"


func _copy() -> void:
	if pts.size() < 2:
		msg = "Need at least 2 points"
		return
	var arr: Array = []
	for p in pts:
		arr.append([roundi(p.x), roundi(p.y)])
	var lay := ChapterEdit.layout_of(chapter, _lv())
	var text := JSON.stringify({"kind": "points", "sub": int(lay.get("sub", 10)), "points": arr}, "", false)
	DisplayServer.clipboard_set(text)
	print(text)
	msg = "Copied path JSON"


func _paste() -> void:
	var parsed = JSON.parse_string(DisplayServer.clipboard_get())
	var raw: Array = []
	if parsed is Dictionary:
		var pp = parsed.get("points", [])
		if pp is Array:
			raw = pp
	elif parsed is Array:
		raw = parsed
	if raw.size() < 2:
		msg = "Clipboard has no path"
		return
	pts.clear()
	for p in raw:
		pts.append(Vector2(float(p[0]), float(p[1])))
	var lay := ChapterEdit.own_layout(chapter, _lv())
	ChapterEdit.set_kind(lay, "points")
	_commit()
	panel.set_chapter(chapter, cur)
	msg = "Pasted %d points" % pts.size()


# ----------------------------------------------------------------------- draw

func _draw() -> void:
	# the 720x1280 play area and the shooter
	draw_rect(Rect2(Vector2.ZERO, VIEW), Color(1, 1, 1, 0.6), false, 2.0)
	draw_circle(Board.SHOOTER_POS, 50.0, Color(0.3, 0.8, 1.0, 0.5))
	var lv := _lv()
	var lane := Color(str(lv.get("track", chapter.get("track", "FFFFFF"))))
	if track.pts.size() > 1:
		draw_polyline(track.pts, Color(lane, 0.75), 52.0, true)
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
