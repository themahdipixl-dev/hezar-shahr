class_name HomeScreen
extends VBoxContainer
## Home tab: season hero card with the Play button, level path, chest slots.

signal play_pressed


func _init() -> void:
	add_theme_constant_override("separation", 14)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var d := MenuData.get_data()
	add_child(_hero(d.get("season", {})))
	add_child(_path(d.get("progress", {})))
	add_child(_chests(d.get("chests", [])))


func _hero(season: Dictionary) -> Control:
	var p := UiWidgets.panel(UiTheme.hero())
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	p.add_child(v)
	v.add_child(UiWidgets.label(str(season.get("label", "")), 16, UiTheme.CREAM, HORIZONTAL_ALIGNMENT_CENTER, true, UiTheme.TURQ_DARK))
	v.add_child(UiWidgets.label(str(season.get("title", "")), 34, UiTheme.CREAM, HORIZONTAL_ALIGNMENT_CENTER, true, UiTheme.TURQ_DARK))
	v.add_child(UiWidgets.icon("home", 150))
	var b := UiWidgets.button("بازی", "green", "", 30)
	b.custom_minimum_size = Vector2(240, 0)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(func() -> void: play_pressed.emit())
	v.add_child(b)
	return p


## Numbered level nodes joined by bars: done (gold), current (green), locked (grey).
func _path(progress: Dictionary) -> Control:
	var p := UiWidgets.panel(UiTheme.card())
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 2)
	p.add_child(h)
	var total: int = int(progress.get("levels", 5))
	var current: int = int(progress.get("current", 1))
	for i in total:
		if i > 0:
			var bar := ColorRect.new()
			bar.color = UiTheme.NAVY
			bar.custom_minimum_size = Vector2(8, 6)
			bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			h.add_child(bar)
		h.add_child(_node(i + 1, current))
	return p


func _node(number: int, current: int) -> Control:
	var face := UiTheme.GOLD
	var edge := UiTheme.GOLD_DARK
	var ink := UiTheme.GOLD_TEXT
	if number == current:
		face = UiTheme.GREEN
		edge = UiTheme.GREEN_DARK
		ink = UiTheme.GREEN_TEXT
	elif number > current:
		face = UiTheme.LOCKED
		edge = UiTheme.LOCKED_DARK
		ink = Color("d5dbf0")
	var n := UiWidgets.panel(UiTheme.box(face, edge, 24, 4, 0))
	n.custom_minimum_size = Vector2(48, 48)
	var l := UiWidgets.label(UiTheme.fa(number), 20, ink, HORIZONTAL_ALIGNMENT_CENTER, false)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	n.add_child(l)
	return n


## Chest slots; an item with `"locked": true` is dimmed (empty / not available).
func _chests(list: Array) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	for raw in list:
		var item: Dictionary = raw
		var p := UiWidgets.panel(UiTheme.slot())
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if bool(item.get("locked", false)):
			p.modulate = Color(1, 1, 1, 0.6)
		var v := VBoxContainer.new()
		p.add_child(v)
		v.add_child(UiWidgets.icon(str(item.get("icon", "chest")), 52))
		v.add_child(UiWidgets.label(str(item.get("text", "")), 12))
		h.add_child(p)
	return p
