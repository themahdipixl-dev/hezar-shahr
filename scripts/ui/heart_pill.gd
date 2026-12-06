class_name HeartPill
extends PanelContainer
## Hearts capsule of the top bar: heart icon, "count/max" and, while below max, the time until the next heart.
## Counts down and adds a heart by itself. Display only: it does not spend hearts on a lost level and saves nothing.
## The icon size comes from the caller (TopBar.ICON_PX).

const COUNT_FONT_SIZE := 15
const TIMER_FONT_SIZE := 11
const TIMER_LINE_GAP := -2    ## pulls the timer closer to the count
const INNER_GAP := 4

var _count := 0
var _max := 5
var _regen := 1200.0    ## seconds for one heart to come back
var _left := 0.0        ## seconds until the next heart
var _count_label: Label
var _timer_label: Label


func _init(icon_px: float) -> void:
	add_theme_stylebox_override("panel", UiTheme.pill())
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", INNER_GAP)
	add_child(h)
	h.add_child(UiWidgets.icon("heart", icon_px))
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", TIMER_LINE_GAP)
	h.add_child(v)
	_count_label = UiWidgets.label("", COUNT_FONT_SIZE)
	v.add_child(_count_label)
	_timer_label = UiWidgets.label("", TIMER_FONT_SIZE, UiTheme.CREAM)
	v.add_child(_timer_label)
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
	_count_label.text = UiTheme.fa(_count) + "/" + UiTheme.fa(_max)
	_timer_label.visible = _count < _max
	var s := maxi(0, ceili(_left))
	_timer_label.text = _two(s / 60) + ":" + _two(s % 60)


func _two(n: int) -> String:
	return UiTheme.fa(n / 10) + UiTheme.fa(n % 10)
