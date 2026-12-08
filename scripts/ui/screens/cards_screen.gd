class_name CardsScreen
extends VBoxContainer
## Cards tab: grid of shooter cards with level progress; locked ones are dimmed.
## A card with an `art` key in the data shows its painted card picture (CardArt) instead of an icon.

const ICON_PX := 64.0
## Width of a card picture; its height follows the frame's aspect ratio.
const ART_PX := 100.0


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
		var art := str(item.get("art", ""))
		var extra: Control
		if locked:
			extra = UiWidgets.label("به‌زودی", 12)
		else:
			extra = UiWidgets.progress(float(item.get("progress", 0.0)))
		var px := ART_PX if art != "" else ICON_PX
		var t := UiWidgets.tile(str(item.get("icon", "")), str(item.get("name", "")), extra, px, art)
		if locked:
			t.modulate = Color(1, 1, 1, 0.7)
		g.add_child(t)
	return g
