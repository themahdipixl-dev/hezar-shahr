class_name CardsScreen
extends VBoxContainer
## Cards tab: grid of shooter cards with level progress; locked ones are dimmed.


func _init() -> void:
	add_theme_constant_override("separation", 14)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(UiWidgets.title("کارت‌ها"))
	add_child(_grid(MenuData.get_data().get("cards", [])))


func _grid(list: Array) -> Control:
	var g := GridContainer.new()
	g.columns = 3
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	for raw in list:
		var item: Dictionary = raw
		var locked := bool(item.get("locked", false))
		var extra: Control
		if locked:
			extra = UiWidgets.label("به‌زودی", 12)
		else:
			extra = UiWidgets.progress(float(item.get("progress", 0.0)))
		var t := UiWidgets.tile(str(item.get("icon", "")), str(item.get("name", "")), extra, 64.0)
		if locked:
			t.modulate = Color(1, 1, 1, 0.7)
		g.add_child(t)
	return g
