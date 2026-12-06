class_name HeartPill
extends PillBox
## Hearts capsule of the top bar: the heart icon (with the number of hearts left drawn on it) sits on the capsule's left end,
## the time until the next heart is the text in the middle of the capsule (hidden while the hearts are full).
## The timer text sits in a plain Control holder, so its size and visibility never change the capsule's size or the position of anything else in it (plus button, icon, neighbours).
## Counts down and adds a heart by itself. Display only: it does not spend hearts on a lost level and saves nothing.
## The icon size comes from the caller (TopBar.ICON_PX). Capsule layout and look: PillBox, UiTheme.pill().

const COUNT_FONT_SIZE := 16
const COUNT_COLOR := Color.WHITE
const COUNT_OUTLINE := Color("7a1020")   ## dark red outline of the number on the heart
const COUNT_DY := -2.0                    ## moves the number up (negative) or down so it sits in the middle of the heart
const TIMER_FONT_SIZE := 14

var _count := 0
var _max := 5
var _regen := 1200.0    ## seconds for one heart to come back
var _left := 0.0        ## seconds until the next heart
var _count_label: Label
var _timer_label: Label


func _init(icon_px: float) -> void:
	var heart := UiWidgets.icon("heart", icon_px)
	_count_label = UiWidgets.label("", COUNT_FONT_SIZE, COUNT_COLOR, HORIZONTAL_ALIGNMENT_CENTER, true, COUNT_OUTLINE)
	_count_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_count_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_count_label.offset_top = COUNT_DY
	_count_label.offset_bottom = COUNT_DY
	heart.add_child(_count_label)
	_timer_label = UiWidgets.label("", TIMER_FONT_SIZE, UiTheme.CREAM)
	_timer_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_timer_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_timer_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.clip_contents = true
	holder.add_child(_timer_label)
	setup(heart, holder)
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
