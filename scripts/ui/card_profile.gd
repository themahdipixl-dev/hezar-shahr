class_name CardProfile
extends Control
## Card popup (پاپ‌آپ کارت): dimmed screen + one chunky 3D panel. Top: the character art on the left (`character_slot`: the card's
## CharacterArt, no frame, hanging down behind the tab row; else placeholder text) and on the right the card picture with the name
## and title under it. Below: three tabs (توانایی / روایت / مشخصات) and the page of the active tab. Swipe sideways on the page or tap a tab to change page.
## Opened by MainMenu when a card tile is tapped; closes on a tap outside the panel.
## Design reference: the HTML mockup "ورق‌های شاهنامه". The pages themselves are built by CardProfilePages.
## Display only: no game rules, no saving.

signal closed

const DIM := Color(0, 0, 0, 0.62)
## Side margin of the panel. Keep it at or below the card grid's side margin (about 12), or the edges of the tiles behind show as two bars.
const MARGIN_SIDE := 10
const MARGIN_TOP := 80
const MARGIN_BOTTOM := 80
const PANEL_FACE := Color("1f3180")
const PANEL_RADIUS := 22
const PANEL_EDGE_H := 8
const PANEL_PAD := 14
const GAP := 10
const PICTURE_PX := 90.0
const ICON_PX := 80.0
## Width of the right column (card picture + name); the character art gets the rest of the row.
const SIDE_W := 105.0
## How far the right column is moved left (x) and down (y) from the panel's top right corner.
const SIDE_SHIFT_X := 12
const SIDE_SHIFT_Y := 12
const SLOT_TEXT := "جای آرت یا انیمیشن\nشخصیت"
const SLOT_SIZE := 13
const NAME_SIZE := 36
const TITLE_SIZE := 17
const TAB_SIZE := 16
const TAB_H_ON := 44.0
const TAB_H_OFF := 40.0
const TAB_GAP := 4
const TAB_RADIUS := 14
const TAB_ON_EDGE := 4
const TAB_OFF_FACE := Color("16245c")
const TAB_OFF_TEXT := Color("b8c2f0")
const BODY_RADIUS := 14
const BODY_EDGE_H := 4
## Top and bottom padding of the page box. It has no side padding: the page's boxes run edge to edge (see CardProfilePages).
const BODY_PAD := 12
## Sideways drag on the page (design units) that counts as a swipe, and how much more sideways than vertical it must be.
const SWIPE_MIN := 40.0
const SWIPE_RATIO := 1.5
const FADE := 0.18
const PAGE_FADE := 0.14
const POP_FROM := 0.9
const POP_TIME := 0.22
## [page id (see CardProfilePages), tab label]. The first tab is on the right (Persian reads right to left).
const TABS := [["ability", "توانایی"], ["story", "روایت"], ["stats", "مشخصات"]]

## Left part of the top row: holds the character art (CharacterArt, no frame) or, without a file, a placeholder text. Animation can go here later.
var character_slot: PanelContainer

var _card: Dictionary
var _profile: Dictionary
var _page := 0
var _holder: MarginContainer
var _body: PanelContainer
var _scroll: ScrollContainer
var _tabs: Array[Button] = []
var _swiping := false
var _swipe_from := Vector2.ZERO


## `card` = one entry of the `cards` list in data/menu_demo.json (needs `id`, `name`, `progress`, `art` or `icon`).
static func make(card: Dictionary) -> CardProfile:
	var p := CardProfile.new()
	p.setup(card)
	return p


func _ready() -> void:
	modulate.a = 0.0
	await get_tree().process_frame
	if is_inside_tree():
		_pop_in()


func setup(card: Dictionary) -> void:
	_card = card
	_profile = CardProfiles.get_profile(str(card.get("id", "")))
	set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_dim())
	_holder = _make_holder()
	add_child(_holder)
	_show_page()


func close() -> void:
	closed.emit()
	queue_free()


## Swipe on the page area. Seen before the GUI, never consumed, so scrolling the page still works.
func _input(e: InputEvent) -> void:
	var b := e as InputEventMouseButton
	if b == null or b.button_index != MOUSE_BUTTON_LEFT or _body == null:
		return
	var p := (_body.make_input_local(b) as InputEventMouseButton).position
	if b.pressed:
		_swiping = Rect2(Vector2.ZERO, _body.size).has_point(p)
		_swipe_from = p
		return
	if not _swiping:
		return
	_swiping = false
	var d := p - _swipe_from
	if absf(d.x) >= SWIPE_MIN and absf(d.x) > absf(d.y) * SWIPE_RATIO:
		_go(_page + (1 if d.x > 0.0 else -1))


func _pop_in() -> void:
	_holder.pivot_offset = size / 2.0
	_holder.scale = Vector2(POP_FROM, POP_FROM)
	var t := create_tween().set_parallel(true)
	t.tween_property(self, "modulate:a", 1.0, FADE)
	t.tween_property(_holder, "scale", Vector2.ONE, POP_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _dim() -> ColorRect:
	var d := ColorRect.new()
	d.color = DIM
	d.set_anchors_preset(Control.PRESET_FULL_RECT)
	d.gui_input.connect(_on_dim_input)
	return d


func _on_dim_input(e: InputEvent) -> void:
	var b := e as InputEventMouseButton
	if b != null and b.pressed and b.button_index == MOUSE_BUTTON_LEFT:
		close()


## The panel (inside margins, so a tap outside it reaches the dim and closes the popup).
func _make_holder() -> MarginContainer:
	var m := MarginContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_theme_constant_override("margin_left", MARGIN_SIDE)
	m.add_theme_constant_override("margin_right", MARGIN_SIDE)
	m.add_theme_constant_override("margin_top", MARGIN_TOP)
	m.add_theme_constant_override("margin_bottom", MARGIN_BOTTOM)
	var panel := UiWidgets.panel(UiTheme.box(PANEL_FACE, UiTheme.NAVY, PANEL_RADIUS, PANEL_EDGE_H, PANEL_PAD))
	m.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", GAP)
	panel.add_child(col)
	col.add_child(_header())
	col.add_child(_tabs_and_body())
	return m


## Character slot on the left, card picture and name on the right. Drawn before the tabs, so the tabs cover the art's lower part.
func _header() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", GAP)
	row.add_child(_character_slot())
	row.add_child(_side_column())
	return row


## The character's art (no frame) if the card has a file in assets/ui/cards/characters/, else a framed box with the placeholder text.
func _character_slot() -> Control:
	var art := CharacterArt.make(str(_card.get("id", "")))
	if art != null:
		character_slot = UiWidgets.panel(StyleBoxEmpty.new())
		character_slot.add_child(art)
	else:
		character_slot = UiWidgets.panel(UiTheme.slot())
		var l := CardProfilePages.text_label(SLOT_TEXT, SLOT_SIZE, CardProfilePages.MUTED)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		character_slot.add_child(l)
	character_slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return character_slot


## Right column: card picture on top, name and title right under it, moved left and down by SIDE_SHIFT_X / SIDE_SHIFT_Y.
func _side_column() -> Control:
	var v := VBoxContainer.new()
	v.custom_minimum_size.x = SIDE_W
	v.add_theme_constant_override("separation", GAP)
	v.add_child(_picture())
	v.add_child(_name_block())
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_right", SIDE_SHIFT_X)
	m.add_theme_constant_override("margin_top", SIDE_SHIFT_Y)
	m.add_child(v)
	return m


func _picture() -> Control:
	var art := str(_card.get("art", ""))
	var pic: Control
	if art != "":
		pic = CardArt.make(art, PICTURE_PX)
	else:
		pic = UiWidgets.icon(str(_card.get("icon", "")), ICON_PX)
	pic.size_flags_horizontal = Control.SIZE_SHRINK_END
	return pic


func _name_block() -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	v.add_child(CardProfilePages.text_label(str(_card.get("name", "")), NAME_SIZE, UiTheme.GOLD, true))
	var title := str(_profile.get("title", ""))
	if title != "":
		v.add_child(CardProfilePages.text_label(title, TITLE_SIZE, UiTheme.CREAM, true))
	return v


## Tab row sitting directly on the page box, so the active tab and the page share one face colour.
func _tabs_and_body() -> Control:
	var v := VBoxContainer.new()
	v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 0)
	v.add_child(_tab_row())
	v.add_child(_page_box())
	return v


## The tabs on a strip in the panel's face colour: it hides the character art behind the row (also in the gaps and rounded corners).
func _tab_row() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", TAB_GAP)
	_tabs.resize(TABS.size())
	for i in range(TABS.size() - 1, -1, -1):
		_tabs[i] = _tab_button(i)
		row.add_child(_tabs[i])
	var face := StyleBoxFlat.new()
	face.bg_color = PANEL_FACE
	var strip := UiWidgets.panel(face)
	strip.add_child(row)
	return strip


func _tab_button(i: int) -> Button:
	var b := Button.new()
	b.text = str(TABS[i][1])
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.size_flags_vertical = Control.SIZE_SHRINK_END
	b.add_theme_font_size_override("font_size", TAB_SIZE)
	var f := UiTheme.font()
	if f != null:
		b.add_theme_font_override("font", f)
	b.pressed.connect(_go.bind(i))
	return b


## The page box: no side padding, so the boxes inside run edge to edge (CardProfilePages insets text and bars itself).
func _page_box() -> Control:
	var s := UiTheme.box(UiTheme.PANEL, UiTheme.NAVY, 0, BODY_EDGE_H, BODY_PAD)
	s.content_margin_left = 0
	s.content_margin_right = 0
	s.corner_radius_bottom_left = BODY_RADIUS
	s.corner_radius_bottom_right = BODY_RADIUS
	_body = UiWidgets.panel(s)
	_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_body.add_child(_scroll)
	return _body


func _go(i: int) -> void:
	var n := clampi(i, 0, TABS.size() - 1)
	if n == _page:
		return
	_page = n
	_show_page()


## Replace the page content with the active tab's page, restyle the tabs, fade the page in.
func _show_page() -> void:
	for c in _scroll.get_children():
		_scroll.remove_child(c)
		c.queue_free()
	_scroll.add_child(CardProfilePages.build(str(TABS[_page][0]), _card, _profile))
	_scroll.scroll_vertical = 0
	_style_tabs()
	_scroll.modulate.a = 0.0
	create_tween().tween_property(_scroll, "modulate:a", 1.0, PAGE_FADE)


func _style_tabs() -> void:
	for i in _tabs.size():
		var on := (i == _page)
		var b := _tabs[i]
		var st := _tab_style(on)
		for k in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(k, st)
		var ink := UiTheme.GOLD if on else TAB_OFF_TEXT
		for c in ["font_color", "font_hover_color", "font_pressed_color"]:
			b.add_theme_color_override(c, ink)
		b.custom_minimum_size.y = TAB_H_ON if on else TAB_H_OFF


## Active tab: same face as the page, gold line on top. Others: darker and lower.
func _tab_style(on: bool) -> StyleBoxFlat:
	var s := UiTheme.flat(UiTheme.PANEL if on else TAB_OFF_FACE, TAB_RADIUS)
	s.corner_radius_bottom_left = 0
	s.corner_radius_bottom_right = 0
	if on:
		s.border_width_top = TAB_ON_EDGE
		s.border_color = UiTheme.GOLD
	return s
