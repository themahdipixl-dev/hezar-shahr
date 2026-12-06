class_name BattlePassBanner
extends VBoxContainer
## "بلیت طلایی" (battle pass) banner under the top bar: a small tab with the title, a gold panel with a
## diamond icon, a progress bar (done/total) with the time left under it, and a hanging ribbon on the right.
## Only shows data (`battle_pass` in data/menu_demo.json, passed to set_data()); no buying, rewards or timers.
## Look: the gold colours come from UiTheme; the banner-only colours and sizes are the consts below.

const TAB_COLOR := Color("d98f14")
const TRACK_COLOR := Color("7a4408")
const FILL_COLOR := Color("ffe27a")
const RIBBON_COLOR := Color("e0951c")
const RIBBON_EDGE := Color("8a4a08")
const DIAMOND_ICON := "crown"
const RIBBON_ICON := "star"
const TITLE_SIZE := 15
const COUNT_SIZE := 15
const TIME_SIZE := 13
const BAR_H := 24.0
const DIAMOND_PX := 46.0
const DIAMOND_ICON_MARGIN := 10.0
const RIBBON_W := 50.0
const RIBBON_ICON_MARGIN := 10.0
const RIBBON_NOTCH := 10.0
const TAB_PAD_X := 14
const TAB_RADIUS := 10
const PANEL_RADIUS := 16
const PANEL_EDGE := 5
const PANEL_PAD := 6
const GAP := 6

var _title: Label
var _bar: ProgressBar
var _count: Label
var _time_pill: PanelContainer
var _time: Label


func _init() -> void:
	add_theme_constant_override("separation", 0)
	add_child(_make_tab())
	var main := UiWidgets.panel(UiTheme.box(UiTheme.GOLD, UiTheme.GOLD_DARK, PANEL_RADIUS, PANEL_EDGE, PANEL_PAD))
	add_child(main)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", GAP)
	main.add_child(row)
	row.add_child(_make_diamond())
	row.add_child(_make_bar_area())
	row.add_child(_make_ribbon())


## data: {title, done, total, time_left}. An empty dictionary hides the banner.
func set_data(d: Dictionary) -> void:
	visible = not d.is_empty()
	var total := maxi(1, int(d.get("total", 1)))
	var done := clampi(int(d.get("done", 0)), 0, total)
	_title.text = str(d.get("title", "بلیت طلایی"))
	_bar.value = float(done) / float(total)
	_count.text = UiTheme.fa(done) + "/" + UiTheme.fa(total)
	var left := str(d.get("time_left", ""))
	_time.text = left
	_time_pill.visible = left != ""


func _make_tab() -> Control:
	var s := UiTheme.flat(TAB_COLOR, TAB_RADIUS)
	s.corner_radius_bottom_left = 0
	s.corner_radius_bottom_right = 0
	s.content_margin_left = TAB_PAD_X
	s.content_margin_right = TAB_PAD_X
	s.content_margin_top = 2
	s.content_margin_bottom = 2
	var tab := UiWidgets.panel(s)
	tab.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_title = UiWidgets.label("", TITLE_SIZE, UiTheme.GOLD_TEXT, HORIZONTAL_ALIGNMENT_CENTER, false)
	tab.add_child(_title)
	return tab


func _make_diamond() -> Control:
	var d := Control.new()
	d.custom_minimum_size = Vector2(DIAMOND_PX, DIAMOND_PX)
	d.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	d.draw.connect(func() -> void:
		var c := d.size * 0.5
		var r := minf(c.x, c.y)
		d.draw_colored_polygon(_diamond(c, r), UiTheme.GOLD_DARK)
		d.draw_colored_polygon(_diamond(c, r - 3.0), FILL_COLOR))
	var icon := UiWidgets.icon(DIAMOND_ICON, DIAMOND_PX - DIAMOND_ICON_MARGIN * 2.0)
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, int(DIAMOND_ICON_MARGIN))
	d.add_child(icon)
	return d


func _make_bar_area() -> Control:
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	v.add_theme_constant_override("separation", 3)
	_bar = UiWidgets.progress(0.0)
	_bar.custom_minimum_size = Vector2(0, BAR_H)
	_bar.add_theme_stylebox_override("background", UiTheme.flat(TRACK_COLOR, int(BAR_H * 0.5)))
	_bar.add_theme_stylebox_override("fill", UiTheme.flat(FILL_COLOR, int(BAR_H * 0.5)))
	_count = UiWidgets.label("", COUNT_SIZE, UiTheme.CREAM, HORIZONTAL_ALIGNMENT_CENTER, true, TRACK_COLOR)
	_count.text_direction = Control.TEXT_DIRECTION_LTR
	_count.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_count.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bar.add_child(_count)
	v.add_child(_bar)
	_time_pill = UiWidgets.panel(UiTheme.flat(TRACK_COLOR, 10))
	_time_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_time = UiWidgets.label("", TIME_SIZE, UiTheme.CREAM, HORIZONTAL_ALIGNMENT_CENTER, false)
	_time_pill.add_child(_time)
	v.add_child(_time_pill)
	return v


func _make_ribbon() -> Control:
	var r := Control.new()
	r.custom_minimum_size = Vector2(RIBBON_W, 0)
	r.resized.connect(r.queue_redraw)
	r.draw.connect(func() -> void:
		var w := r.size.x
		var h := r.size.y
		var pts := PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, h), Vector2(w * 0.5, h - RIBBON_NOTCH), Vector2(0, h)])
		r.draw_colored_polygon(pts, RIBBON_COLOR)
		pts.append(pts[0])
		r.draw_polyline(pts, RIBBON_EDGE, 2.0))
	var icon := UiWidgets.icon(RIBBON_ICON, RIBBON_W - RIBBON_ICON_MARGIN * 2.0)
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, int(RIBBON_ICON_MARGIN))
	r.add_child(icon)
	return r


func _diamond(c: Vector2, r: float) -> PackedVector2Array:
	return PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0)])
