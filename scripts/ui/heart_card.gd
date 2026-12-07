class_name HeartCard
extends PanelContainer
## Hearts box that sits to the left of the golden ticket: a tall rectangle, top to bottom:
## the heart icon (with the number of hearts left drawn on it) and the time until the next heart (hidden while the hearts are full).
## The timer text sits in a Control holder of fixed height, so showing or hiding it never changes the box's size.
## Counts down and adds a heart by itself. Display only: it does not spend hearts on a lost level and saves nothing.
## The box fills the height of its row, so it is as tall as the golden ticket (see MainMenu._make_banner_row()).
## Look: a navy rounded box with a thin darker bottom edge and a soft, wide drop shadow (see _style()).

const ICON_PX := 38.0
const COUNT_FONT_SIZE := 16
const COUNT_COLOR := Color.WHITE
const COUNT_OUTLINE := Color("7a1020")   ## dark red outline of the number on the heart
const COUNT_DY := -2.0                    ## moves the number up (negative) or down so it sits in the middle of the heart
const TIMER_FONT_SIZE := 14
const TIMER_H := 18.0                     ## fixed height of the timer line
const GAP := 1                            ## space between icon and timer
const PAD := 5                            ## padding inside the box
const RADIUS := 14
const EDGE_H := 3                         ## thickness of the darker bottom edge
const EDGE := Color("1a2562")             ## colour of the bottom edge
const SHADOW_COLOR := Color(0.0, 0.0, 0.0, 0.28)
const SHADOW_SIZE := 10                   ## bigger = softer and wider shadow
const SHADOW_DY := 3.0                    ## shadow offset downwards

var _count := 0
var _max := 5
var _regen := 1200.0    ## seconds for one heart to come back
var _left := 0.0        ## seconds until the next heart
var _count_label: Label
var _timer_label: Label


func _init() -> void:
	size_flags_vertical = Control.SIZE_FILL
	add_theme_stylebox_override("panel", _style())
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", GAP)
	add_child(col)

	var heart := UiWidgets.icon("heart", ICON_PX)
	heart.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_count_label = UiWidgets.label("", COUNT_FONT_SIZE, COUNT_COLOR, HORIZONTAL_ALIGNMENT_CENTER, true, COUNT_OUTLINE)
	_count_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_count_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_count_label.offset_top = COUNT_DY
	_count_label.offset_bottom = COUNT_DY
	heart.add_child(_count_label)
	col.add_child(heart)

	_timer_label = UiWidgets.label("", TIMER_FONT_SIZE, UiTheme.CREAM, HORIZONTAL_ALIGNMENT_CENTER)
	_timer_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_timer_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_timer_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(0.0, TIMER_H)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.clip_contents = true
	holder.add_child(_timer_label)
	col.add_child(holder)
	set_process(false)


## `regen_sec`: seconds for one heart to come back. `next_in_sec`: seconds left until the next one (ignored when full).
func set_hearts(count: int, max_count: int, regen_sec: float, next_in_sec: float) -> void:
	_max = max_count
	_count = clampi(count, 0, max_count)
	_regen = regen_sec
	_left = next_in_sec
	set_process(_count < _max)
	_refresh()


func _process(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		_count += 1
		_left = _regen
		if _count >= _max:
			set_process(false)
	_refresh()


func _refresh() -> void:
	_count_label.text = UiTheme.fa(_count)
	_timer_label.visible = _count < _max
	var s := maxi(0, ceili(_left))
	_timer_label.text = _two(floori(s / 60.0)) + ":" + _two(s % 60)


func _two(n: int) -> String:
	return UiTheme.fa(floori(n / 10.0)) + UiTheme.fa(n % 10)


## Navy rounded box, thin darker bottom edge, one soft wide shadow (no hard shadow like UiTheme.box()).
func _style() -> StyleBoxFlat:
	var s := UiTheme.flat(UiTheme.NAVY, RADIUS)
	s.border_width_bottom = EDGE_H
	s.border_color = EDGE
	s.content_margin_left = PAD
	s.content_margin_right = PAD
	s.content_margin_top = PAD
	s.content_margin_bottom = PAD + EDGE_H
	s.shadow_color = SHADOW_COLOR
	s.shadow_size = SHADOW_SIZE
	s.shadow_offset = Vector2(0.0, SHADOW_DY)
	return s
