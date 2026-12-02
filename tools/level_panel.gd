class_name LevelPanel
extends PanelContainer
## Touch UI of the level editor (tools/path_editor.gd): level navigation plus the
## Path / Level / Chapter / File pages. It edits the chapter dictionary in place
## (same format as data/levels/<id>.json). `edited` fires after every data change;
## `action` asks the canvas to do something (undo, copy, save, next level, ...).
## Dependencies: UiKit, ChapterEdit, LevelData, BallStyle.

signal edited
signal action(what: String, arg: Variant)

const PAGES := ["Path", "Level", "Chapter", "File"]
const KINDS := ["points", "spiral", "snake"]
const SHEET_H := 430.0

var chapter: Dictionary = {}
var cur := 0
var shown := -1
var armed := ""
var mode := 0
var nav: Label
var tabs: Array[Button] = []
var scroll: ScrollContainer
var page: VBoxContainer


func _ready() -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.07, 0.09, 0.9)
	sb.set_content_margin_all(8)
	add_theme_stylebox_override("panel", sb)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 6)
	add_child(root)
	scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, SHEET_H)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.scroll_deadzone = 24
	scroll.visible = false
	root.add_child(scroll)
	page = VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 6)
	scroll.add_child(page)
	nav = UiKit.label("", 0, true)
	root.add_child(UiKit.row([
		UiKit.small("<", _act.bind("prev")),
		nav,
		UiKit.small(">", _act.bind("next")),
		UiKit.small("+", _act.bind("new")),
		UiKit.small("Dup", _act.bind("dup"), 100.0),
		UiKit.small("Del", _confirm.bind("del", "Tap Del again to delete this level"), 100.0),
	]))
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 6)
	root.add_child(bar)
	for i in PAGES.size():
		var b := UiKit.button(PAGES[i], _tab.bind(i))
		tabs.append(b)
		bar.add_child(b)


func set_chapter(ch: Dictionary, idx: int) -> void:
	chapter = ch
	cur = idx
	armed = ""
	_refresh_nav()
	_build_page()


func _lv() -> Dictionary:
	return chapter["levels"][cur]


func _refresh_nav() -> void:
	var n: int = chapter["levels"].size()
	nav.text = "%d/%d  %s" % [cur + 1, n, str(_lv().get("name", chapter.get("title", "")))]


func _act(what: String) -> void:
	action.emit(what, null)


## First tap arms, second tap within 2 s runs it (for destructive buttons).
func _confirm(what: String, text: String) -> void:
	if armed == what:
		armed = ""
		action.emit(what, null)
		return
	armed = what
	action.emit("msg", text)
	get_tree().create_timer(2.0).timeout.connect(_disarm.bind(what))


func _disarm(what: String) -> void:
	if armed == what:
		armed = ""


func _tab(i: int) -> void:
	shown = -1 if shown == i else i
	scroll.scroll_vertical = 0
	_build_page()


func _build_page() -> void:
	for c in page.get_children():
		page.remove_child(c)
		c.queue_free()
	scroll.visible = shown >= 0
	for i in tabs.size():
		UiKit.mark(tabs[i], i == shown)
	match shown:
		0:
			_page_path()
		1:
			_page_level()
		2:
			_page_chapter()
		3:
			_page_file()


# ---------------------------------------------------------------- Path page

func _page_path() -> void:
	var lv := _lv()
	var lay_name := str(lv.get("layout", ""))
	var lay := ChapterEdit.layout_of(chapter, lv)
	var kind := str(lay.get("kind", ""))
	page.add_child(UiKit.row([
		UiKit.small("<", _cycle.bind(-1)),
		UiKit.label("%s (used by %d)" % [lay_name, ChapterEdit.users(chapter, lay_name)], 0, true),
		UiKit.small(">", _cycle.bind(1)),
		UiKit.small("New", _new_layout, 100.0),
	]))
	var kinds := HBoxContainer.new()
	kinds.add_theme_constant_override("separation", 6)
	for k in KINDS:
		kinds.add_child(UiKit.mark(UiKit.button(k.capitalize(), _set_kind.bind(k)), kind == k))
	page.add_child(kinds)
	match kind:
		"spiral":
			page.add_child(_lay_num("Turns", "turns", 2.0, 0.5, 0.5, 6.0, 1))
			page.add_child(_lay_num("Radius start", "r0", 310.0, 10.0, 60.0, 600.0))
			page.add_child(_lay_num("Radius end", "r1", 90.0, 10.0, 20.0, 400.0))
			page.add_child(_lay_num("Steps", "steps", 120.0, 10.0, 20.0, 400.0, 0, true))
			page.add_child(_lay_num("Smooth (sub)", "sub", 4.0, 1.0, 1.0, 20.0, 0, true))
		"snake":
			page.add_child(_lay_num("Rows", "rows", 4.0, 1.0, 2.0, 8.0, 0, true))
			page.add_child(_lay_num("Smooth (sub)", "sub", 12.0, 1.0, 1.0, 20.0, 0, true))
		"points":
			page.add_child(_lay_num("Smooth (sub)", "sub", 10.0, 1.0, 1.0, 20.0, 0, true))
			var modes := HBoxContainer.new()
			modes.add_theme_constant_override("separation", 6)
			var names := ["Add/Move", "Insert", "Delete"]
			for i in names.size():
				modes.add_child(UiKit.mark(UiKit.button(names[i], _set_mode.bind(i)), mode == i))
			page.add_child(modes)
			page.add_child(UiKit.row([
				UiKit.button("Undo", _act.bind("undo")),
				UiKit.button("Clear", _confirm.bind("clear", "Tap Clear again to erase all points")),
				UiKit.button("Copy", _act.bind("copy")),
				UiKit.button("Paste", _act.bind("paste")),
			]))
			page.add_child(UiKit.note("Tap the map to add a point, drag a point to move it. First point outside the screen edge, last point = the hole."))
		_:
			page.add_child(UiKit.note("Unknown layout. Press Points, Spiral or Snake."))


func _lay_num(title: String, key: String, def: float, step: float, lo: float, hi: float, decimals := 0, as_int := false) -> Control:
	var lay := ChapterEdit.layout_of(chapter, _lv())
	return UiKit.stepper(title, float(lay.get(key, def)), step, lo, hi, _on_lay_num.bind(key, as_int), decimals)


func _on_lay_num(v: float, key: String, as_int: bool) -> void:
	var lv := _lv()
	var before := str(lv.get("layout", ""))
	var lay := ChapterEdit.own_layout(chapter, lv)
	lay[key] = int(v) if as_int else v
	edited.emit()
	if str(lv.get("layout", "")) != before:
		action.emit("msg", "Layout was shared: this level now has its own copy")
		_build_page.call_deferred()


func _set_mode(m: int) -> void:
	mode = m
	action.emit("mode", m)
	_build_page.call_deferred()


func _set_kind(kind: String) -> void:
	var lay := ChapterEdit.own_layout(chapter, _lv())
	ChapterEdit.set_kind(lay, kind)
	edited.emit()
	_build_page.call_deferred()


func _cycle(dir: int) -> void:
	var names: Array = chapter["layouts"].keys()
	if names.is_empty():
		return
	var lv := _lv()
	var i := posmod(names.find(str(lv.get("layout", ""))) + dir, names.size())
	lv["layout"] = names[i]
	edited.emit()
	_build_page.call_deferred()


## Copies the current layout under a new name and points this level at it.
func _new_layout() -> void:
	var lv := _lv()
	var src := ChapterEdit.layout_of(chapter, lv)
	if src.is_empty():
		src = {"kind": "snake", "rows": 4, "sub": 12}
	var n := ChapterEdit.new_name(chapter, str(lv.get("layout", "layout")))
	chapter["layouts"][n] = src.duplicate(true)
	lv["layout"] = n
	edited.emit()
	_build_page.call_deferred()


# --------------------------------------------------------------- Level page

func _page_level() -> void:
	var lv := _lv()
	page.add_child(UiKit.text_row("Name", str(lv.get("name", "")), _on_text.bind("name")))
	page.add_child(UiKit.text_row("Tagline", str(lv.get("tagline", "")), _on_text.bind("tagline")))
	page.add_child(UiKit.note("Auto = the value comes from the chapter's difficulty curve."))
	_opt_num("Colors", "colors", 4.0, 1.0, 2.0, float(BallStyle.palette.size()), 0, true)
	_opt_num("Balls", "count", 50.0, 5.0, 5.0, 400.0, 0, true)
	_opt_num("Speed", "speed", 60.0, 0.5, 10.0, 200.0, 1, false)
	_opt_color("Background", "bg")
	_opt_color("Lane", "track")
	page.add_child(UiKit.text_row("Field", str(lv.get("field", "")), _on_text.bind("field")))
	page.add_child(UiKit.note("Field: image path for this level only. Empty = the chapter's field."))


func _opt_num(title: String, key: String, def: float, step: float, lo: float, hi: float, decimals: int, as_int: bool) -> void:
	var lv := _lv()
	var auto := not lv.has(key)
	page.add_child(UiKit.check(title + ": auto", auto, _on_auto.bind(key, def, as_int)))
	if not auto:
		page.add_child(UiKit.stepper(title, float(lv[key]), step, lo, hi, _on_lv_num.bind(key, as_int), decimals))


func _on_auto(on: bool, key: String, def: float, as_int: bool) -> void:
	var lv := _lv()
	if on:
		lv.erase(key)
	else:
		lv[key] = int(def) if as_int else def
	edited.emit()
	_build_page.call_deferred()


func _on_lv_num(v: float, key: String, as_int: bool) -> void:
	_lv()[key] = int(v) if as_int else v
	edited.emit()


func _opt_color(title: String, key: String) -> void:
	var lv := _lv()
	var inherit := not lv.has(key)
	page.add_child(UiKit.check(title + ": chapter default", inherit, _on_inherit.bind(key)))
	if not inherit:
		page.add_child(UiKit.color_row(title, str(lv[key]), _on_lv_val.bind(key)))


func _on_inherit(on: bool, key: String) -> void:
	var lv := _lv()
	if on:
		lv.erase(key)
	else:
		lv[key] = str(chapter.get(key, "FFFFFF"))
	edited.emit()
	_build_page.call_deferred()


func _on_lv_val(v: String, key: String) -> void:
	_lv()[key] = v
	edited.emit()


func _on_text(text: String, key: String) -> void:
	var lv := _lv()
	if text == "" and key != "tagline":
		lv.erase(key)
	else:
		lv[key] = text
	if key == "name":
		_refresh_nav()
	edited.emit()


# ------------------------------------------------------------- Chapter page

func _page_chapter() -> void:
	page.add_child(UiKit.label("Chapter: " + str(chapter.get("id", "")), 0, true))
	page.add_child(UiKit.text_row("Title", str(chapter.get("title", "")), _on_ch_val.bind("title")))
	page.add_child(UiKit.text_row("Field", str(chapter.get("field", "")), _on_ch_val.bind("field")))
	page.add_child(UiKit.color_row("Background", str(chapter.get("bg", "3A3340")), _on_ch_val.bind("bg")))
	page.add_child(UiKit.color_row("Lane", str(chapter.get("track", "5A4F57")), _on_ch_val.bind("track")))
	page.add_child(UiKit.note("Difficulty curve: levels with Auto values go from 'first' to 'last'."))
	_curve_pair("Colors", "colors", [3, float(BallStyle.palette.size())], 1.0, 2.0, float(BallStyle.palette.size()), 0, true)
	_curve_pair("Balls", "count", [40, 140], 5.0, 5.0, 400.0, 0, true)
	_curve_pair("Speed", "speed", [55.0, 90.0], 0.5, 10.0, 200.0, 1, false)
	page.add_child(_curve_num("Power", "power", 1.0, 0.1, 0.5, 3.0, 1, false))
	page.add_child(_curve_num("Relief every", "relief_every", 5.0, 1.0, 0.0, 20.0, 0, true))
	page.add_child(_curve_num("Relief", "relief", 0.15, 0.05, 0.0, 0.5, 2, false))


func _on_ch_val(v: String, key: String) -> void:
	chapter[key] = v
	edited.emit()


func _curve() -> Dictionary:
	if not (chapter.get("curve") is Dictionary):
		chapter["curve"] = {}
	return chapter["curve"]


## Two steppers (first / last level). A missing curve key is created from `def`.
func _curve_pair(title: String, key: String, def: Array, step: float, lo: float, hi: float, decimals: int, as_int: bool) -> void:
	var cv := _curve()
	if not cv.has(key):
		cv[key] = def.duplicate()
	var arr: Array = cv[key]
	page.add_child(UiKit.stepper(title + " first", float(arr[0]), step, lo, hi, _on_curve.bind(key, 0, as_int), decimals))
	page.add_child(UiKit.stepper(title + " last", float(arr[1]), step, lo, hi, _on_curve.bind(key, 1, as_int), decimals))


func _on_curve(v: float, key: String, idx: int, as_int: bool) -> void:
	var arr: Array = _curve()[key]
	arr[idx] = int(v) if as_int else v
	edited.emit()


func _curve_num(title: String, key: String, def: float, step: float, lo: float, hi: float, decimals: int, as_int: bool) -> Control:
	return UiKit.stepper(title, float(_curve().get(key, def)), step, lo, hi, _on_curve_num.bind(key, as_int), decimals)


func _on_curve_num(v: float, key: String, as_int: bool) -> void:
	_curve()[key] = int(v) if as_int else v
	edited.emit()


# ---------------------------------------------------------------- File page

func _page_file() -> void:
	var id := str(chapter.get("id", "chapter"))
	page.add_child(UiKit.note("Save writes %s%s.json. If the project folder is read-only, the JSON is copied to the clipboard instead." % [LevelData.DIR, id]))
	page.add_child(UiKit.row([
		UiKit.button("Save", _act.bind("save")),
		UiKit.button("Reload", _confirm.bind("reload", "Tap Reload again: unsaved changes are lost")),
	]))
	page.add_child(UiKit.row([
		UiKit.button("Copy all", _act.bind("copy_all")),
		UiKit.button("Paste all", _confirm.bind("paste_all", "Tap Paste all again: replaces this chapter")),
	]))
	page.add_child(UiKit.button("Remove unused layouts", _act.bind("prune")))
