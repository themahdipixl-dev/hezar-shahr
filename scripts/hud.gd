class_name Hud
extends RefCounted
## HUD and menu controls built in code: title/score/left labels, ability button,
## card buttons and the win/lose/start overlay. Holds no game rules; game.gd
## passes in callbacks (build) and values to show (refresh).

var cream := Color("F4EBDD")

var layer: CanvasLayer
var root_ctrl: Control
var title_label: Label
var score_label: Label
var left_label: Label
var ability_btn: Button
var card_btns: Array = []
var overlay: Panel
var ov_title: Label
var ov_sub: Label
var ov_btn: Button
var menu_btn: Button


func _flat(col: Color, selected: bool = false) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.set_corner_radius_all(22)
	if selected:
		s.set_border_width_all(5)
		s.border_color = cream
	return s


func _style_btn(btn: Button, col: Color, selected: bool = false) -> void:
	btn.add_theme_stylebox_override("normal", _flat(col, selected))
	btn.add_theme_stylebox_override("hover", _flat(col.lightened(0.06), selected))
	btn.add_theme_stylebox_override("pressed", _flat(col.darkened(0.1), selected))
	btn.add_theme_stylebox_override("disabled", _flat(col.darkened(0.45), selected))
	btn.add_theme_color_override("font_color", cream)
	btn.add_theme_color_override("font_disabled_color", cream.darkened(0.4))
	btn.add_theme_font_size_override("font_size", 26)


func _label(text: String, pos: Vector2, size: Vector2, fsize: int, align: HorizontalAlignment) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.size = size
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", fsize)
	l.add_theme_color_override("font_color", cream)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## parent: node to attach the UI layer to. The layer is shifted by game.gd on
## resize so the 720x1280 UI stays centered.
## on_menu (optional): called by the "menu" button on the win/lose overlay.
func build(parent: Node, cards: Array, on_ability: Callable, on_card: Callable, on_overlay: Callable, on_menu: Callable = Callable()) -> void:
	layer = CanvasLayer.new()
	parent.add_child(layer)
	root_ctrl = Control.new()
	root_ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root_ctrl)
	# Optional Persian font: drop Vazirmatn.ttf into assets/fonts/
	if ResourceLoader.exists("res://assets/fonts/Vazirmatn.ttf"):
		var th := Theme.new()
		th.default_font = load("res://assets/fonts/Vazirmatn.ttf")
		root_ctrl.theme = th

	title_label = _label("", Vector2(360, 18), Vector2(340, 44), 30, HORIZONTAL_ALIGNMENT_RIGHT)
	score_label = _label("", Vector2(20, 18), Vector2(300, 44), 30, HORIZONTAL_ALIGNMENT_LEFT)
	left_label = _label("", Vector2(20, 60), Vector2(300, 36), 22, HORIZONTAL_ALIGNMENT_LEFT)
	root_ctrl.add_child(title_label)
	root_ctrl.add_child(score_label)
	root_ctrl.add_child(left_label)

	ability_btn = Button.new()
	ability_btn.position = Vector2(20, 1070)
	ability_btn.size = Vector2(680, 70)
	ability_btn.pressed.connect(on_ability)
	root_ctrl.add_child(ability_btn)

	for i in range(cards.size()):
		var b := Button.new()
		b.position = Vector2(20 + i * 175, 1155)
		b.size = Vector2(165, 105)
		b.text = "%s\n%s" % [cards[i].name, cards[i].desc]
		b.add_theme_font_size_override("font_size", 22)
		b.pressed.connect(on_card.bind(i))
		root_ctrl.add_child(b)
		card_btns.append(b)

	overlay = Panel.new()
	overlay.position = Vector2(60, 380)
	overlay.size = Vector2(600, 440)
	overlay.add_theme_stylebox_override("panel", _flat(Color(0.165, 0.145, 0.188, 0.72)))
	root_ctrl.add_child(overlay)
	ov_title = _label("", Vector2(0, 60), Vector2(600, 80), 54, HORIZONTAL_ALIGNMENT_CENTER)
	ov_sub = _label("", Vector2(0, 170), Vector2(600, 50), 30, HORIZONTAL_ALIGNMENT_CENTER)
	overlay.add_child(ov_title)
	overlay.add_child(ov_sub)
	ov_btn = Button.new()
	ov_btn.position = Vector2(150, 260)
	ov_btn.size = Vector2(300, 90)
	_style_btn(ov_btn, Color("B5543F"))
	ov_btn.add_theme_font_size_override("font_size", 34)
	ov_btn.pressed.connect(on_overlay)
	overlay.add_child(ov_btn)

	menu_btn = Button.new()
	menu_btn.text = "منو"
	menu_btn.position = Vector2(150, 365)
	menu_btn.size = Vector2(300, 56)
	_style_btn(menu_btn, Color("3A4A8C"))
	menu_btn.add_theme_font_size_override("font_size", 26)
	if on_menu.is_valid():
		menu_btn.pressed.connect(on_menu)
	overlay.add_child(menu_btn)


func mark_selected(cards: Array, i: int) -> void:
	for k in range(card_btns.size()):
		_style_btn(card_btns[k], cards[k].color, k == i)
		card_btns[k].add_theme_font_size_override("font_size", 22)


## Called every frame with the values to display.
func refresh(title: String, score: int, left: int, card: Dictionary, charge: float, armed: bool, is_ready: bool) -> void:
	title_label.text = title
	score_label.text = "امتیاز: %d" % score
	left_label.text = "باقی‌مانده: %d" % left
	ability_btn.disabled = not is_ready
	if armed:
		ability_btn.text = "آماده‌ی شلیک!"
	else:
		ability_btn.text = "%s: %s (%d٪)" % [card.name, card.desc, int(charge)]
	_style_btn(ability_btn, card.color)


func show_overlay(title: String, sub: String, btn: String) -> void:
	ov_title.text = title
	ov_sub.text = sub
	ov_btn.text = btn
	overlay.show()


func hide_overlay() -> void:
	overlay.hide()
