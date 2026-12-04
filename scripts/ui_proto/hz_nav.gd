class_name HzNav
extends Control
## Bottom bar of the page: five equal tabs; the active one is wider (flex 1.45), turquoise,
## lifted 12px, with a bigger icon (44 instead of 34). Left to right: shop, cards, home, leaders, clan.
## Width / lift / colour animate for 0.15s like `transition: all .15s`.
## Emits `selected(id)`. Must not: know about screens.

signal selected(id: String)

const TABS := [
	{"id": "shop", "label": "فروشگاه", "icon": "shop"},
	{"id": "cards", "label": "کارت‌ها", "icon": "cards"},
	{"id": "home", "label": "خانه", "icon": "home"},
	{"id": "leaders", "label": "رتبه‌بندی", "icon": "crown"},
	{"id": "clan", "label": "کلن", "icon": "clan"},
]
const PAD_TOP := 8.0
const PAD_SIDE := 6.0
const PAD_BOTTOM := 10.0
const ITEM_PAD := 4.0
const ICON_OFF := 34.0
const ICON_ON := 44.0
const LIFT := 12.0
const FONT := 11
const W_ON := 1.45
const ANIM := 0.15
const DIM := Color("9fb0ea")

var _items := {}          ## id -> {face, pill, icon, label, btn}
var _from := {}
var _to := {}
var _k := 1.0
var _current := ""
var _inset := 0.0
var _tween: Tween


func _init() -> void:
	var bg := Panel.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.add_theme_stylebox_override("panel", HzTheme.nav())
	add_child(bg)
	for t in TABS:
		_make_tab(t)
		_from[t.id] = 1.0
		_to[t.id] = 1.0
	resized.connect(_layout)
	_update_height()


## Height of the row of tabs (the active icon is the tallest part).
static func row_height() -> float:
	return ITEM_PAD + ICON_ON + FONT * HzTheme.LINE + ITEM_PAD


func set_bottom_inset(px: float) -> void:
	_inset = maxf(0.0, px)
	_update_height()
	_layout()


func select(id: String) -> void:
	if not _items.has(id) or id == _current:
		return
	var first := _current == ""
	_from = _blend()
	_current = id
	for t in TABS:
		_to[t.id] = W_ON if t.id == id else 1.0
	if _tween != null and _tween.is_valid():
		_tween.kill()
	if first or not is_inside_tree():
		_from = _to.duplicate()
		_k = 1.0
		_layout()
		return
	_k = 0.0
	_layout()
	_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_method(func(v: float) -> void:
		_k = v
		_layout(), 0.0, 1.0, ANIM)


func _update_height() -> void:
	custom_minimum_size = Vector2(0, PAD_TOP + row_height() + PAD_BOTTOM + _inset)


func _make_tab(t: Dictionary) -> void:
	var id: String = t.id
	var face := Control.new()
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(face)
	var pill := Panel.new()
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pill.set_anchors_preset(Control.PRESET_FULL_RECT)
	pill.add_theme_stylebox_override("panel", HzTheme.nav_on())
	face.add_child(pill)
	var icon := HzWidgets.icon(t.icon, ICON_OFF)
	icon.custom_minimum_size = Vector2.ZERO
	face.add_child(icon)
	var label := HzWidgets.label(t.label, FONT, DIM, HzTheme.W_BOLD)
	face.add_child(label)
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	for s in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
	b.pressed.connect(func() -> void: selected.emit(id))
	add_child(b)
	_items[id] = {"face": face, "pill": pill, "icon": icon, "label": label, "btn": b}


func _blend() -> Dictionary:
	var w := {}
	for t in TABS:
		w[t.id] = lerpf(_from[t.id], _to[t.id], _k)
	return w


func _layout() -> void:
	if _current == "" or size.x <= 0.0:
		return
	var weights := _blend()
	var total := 0.0
	for t in TABS:
		total += weights[t.id]
	var unit := (size.x - PAD_SIDE * 2.0) / total
	var h := row_height()
	var x := PAD_SIDE
	for t in TABS:
		var id: String = t.id
		var w: float = weights[id] * unit
		var o := clampf((weights[id] - 1.0) / (W_ON - 1.0), 0.0, 1.0)
		var it: Dictionary = _items[id]
		var face: Control = it.face
		face.position = Vector2(x, PAD_TOP - LIFT * o)
		face.size = Vector2(w, h)
		(it.pill as Control).modulate.a = o
		var active := id == _current
		var s := ICON_ON if active else ICON_OFF
		var icon: Control = it.icon
		icon.size = Vector2(s, s)
		icon.position = Vector2((w - s) * 0.5, ITEM_PAD)
		var label: Label = it.label
		label.position = Vector2(0.0, ITEM_PAD + s)
		label.size = Vector2(w, FONT * HzTheme.LINE)
		label.add_theme_color_override("font_color", DIM.lerp(Color.WHITE, o))
		var b: Button = it.btn
		b.position = Vector2(x, PAD_TOP - LIFT)
		b.size = Vector2(w, h + LIFT)
		x += w
