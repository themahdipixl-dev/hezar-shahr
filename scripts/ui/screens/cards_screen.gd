class_name CardsScreen
extends VBoxContainer
## Cards tab: grid of shooter cards with level progress; locked ones are dimmed.
## A card with an `art` key in the data shows its painted card picture (CardArt) instead of an icon.
## Tapping an unlocked card emits `card_opened` (MainMenu then shows its CardProfile page).

signal card_opened(card: Dictionary)

const ICON_PX := 64.0
## Width of a card picture; its height follows the frame's aspect ratio.
const ART_PX := 100.0
## A press and release closer than this (screen px) is a tap; farther is a scroll drag.
const TAP_SLOP := 12.0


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
		else:
			_make_tappable(t, item)
		g.add_child(t)
	return g


## The tile reports a tap but still lets the scroll container see the drag.
func _make_tappable(t: Control, item: Dictionary) -> void:
	t.mouse_filter = Control.MOUSE_FILTER_PASS
	_let_clicks_through(t)
	t.gui_input.connect(_on_tile_input.bind(t, item))


func _let_clicks_through(n: Node) -> void:
	for c in n.get_children():
		var ctl := c as Control
		if ctl != null and ctl.mouse_filter == Control.MOUSE_FILTER_STOP:
			ctl.mouse_filter = Control.MOUSE_FILTER_PASS
		_let_clicks_through(c)


func _on_tile_input(e: InputEvent, t: Control, item: Dictionary) -> void:
	var b := e as InputEventMouseButton
	if b == null or b.button_index != MOUSE_BUTTON_LEFT:
		return
	if b.pressed:
		t.set_meta("press_pos", b.global_position)
		return
	var start: Vector2 = t.get_meta("press_pos", Vector2.INF)
	if start.distance_to(b.global_position) <= TAP_SLOP:
		card_opened.emit(item)
