class_name NavBar
extends PanelContainer
## Bottom tab bar, left to right: shop, cards, home, leaderboard, clan.
## Style "expanding pill": only the active tab is wide, lifted above the bar and shows its label;
## the other tabs are narrow and show just an icon, with thin separators between them.
## The bar background is the SVG `nav_bg.svg` (stylized 3D): its top lip keeps its size, the rest is stretched.
## The pill is the painted image `Nav_pill.png`: scaled uniformly to the tab width (no distortion),
## only its flat middle band is stretched in height so it reaches the bottom edge of the screen.
## Tab icons are painted PNGs from assets/ui/icons/ (`UiIcons.png`); `scale` in TABS shrinks one icon.
## One tween value drives everything (tab widths, pill, icon size, label fade).
## Only the pill springs past its target; tab widths, icons and labels use the clamped value so neighbours do not jitter.
## Emits `selected(id)` when a tab is pressed; select(id) only highlights.
## Must not: know about screens or game state.

signal selected(id: String)

const TABS := [
	{"id": "shop", "label": "فروشگاه", "icon": "Chest", "scale": 0.8},
	{"id": "cards", "label": "کارت‌ها", "icon": "Cards", "scale": 1.0},
	{"id": "home", "label": "خانه", "icon": "Home", "scale": 1.0},
	{"id": "leaders", "label": "رتبه‌بندی", "icon": "Leaderboard", "scale": 0.9},
	{"id": "clan", "label": "کلن", "icon": "Clan", "scale": 0.8},
]

const BG_ART := "nav_bg"       ## bar background SVG (assets/ui/icons/nav_bg.svg), drawn over the flat BAR_COLOR fallback
const BG_PX_PER_UNIT := 2.0    ## the SVG is drawn at 2 texture pixels per design unit (it is 256 px wide for crispness)
const BG_TOP_UNITS := 18.0     ## height of the top lip (design units) that is never stretched
const PILL_ART := "Nav_pill"  ## image of the active-tab highlight (assets/ui/icons/Nav_pill.png)
const PILL_SLICE_TOP := 0.32     ## top part of the image (rounded corners) that is never stretched, as a fraction of its height
const PILL_SLICE_BOTTOM := 0.10  ## bottom part that is never stretched, as a fraction of its height
const PAD_X := 6.0         ## panel side padding (design units)
const PAD_TOP := 4.0       ## panel top padding
const BAR_H := 68.0        ## height of the tab row (design units)
const LIFT := 12.0         ## how far the active pill rises above the row
const GAP := 6.0           ## space between tabs
const W_ON := 1.7          ## width weight of the active tab
const W_OFF := 1.0         ## width weight of an inactive tab
const ICON_OFF := 50.0     ## inactive icon size
const ICON_ON := 60.0      ## active icon size
const ICON_DIM := 1.0      ## opacity of an inactive icon (1.0 = same colours as the active one, lower = faded)
const FONT_SIZE := 18
const LABEL_H := 30.0      ## label box height; must fit the font's full line height or clip_text cuts the text
const LABEL_LIFT := 6.0    ## how far the label sits up into the icon's bottom edge
const PILL_INSET := 4.0    ## pill is this much narrower than its tab on each side
const SEP_W := 2.0         ## separator line width
const SEP_INSET := 18.0    ## separator is this much shorter than the row at top and bottom
const SEP_COLOR := Color(1, 1, 1, 0.09)
const PRESS_SCALE := 0.9
const BAR_COLOR := Color("070d2e")
const ANIM := 0.35

var _items := {}           ## id -> {btn, face, icon, label, scale}
var _seps: Array[ColorRect] = []
var _from := {}            ## id -> width weight at the start of the tween
var _to := {}              ## id -> width weight at the end of the tween
var _k := 1.0              ## tween progress 0..1 (TRANS_BACK may overshoot a little)
var _pill_from := Rect2()
var _pill_now := Rect2()   ## where the pill is drawn (design units)
var _tween: Tween
var _press_tween := {}
var _stack: Control
var _bg_tex: Texture2D
var _bg_ctl: Control       ## covers the whole bar, draws the background SVG behind everything
var _pill: NinePatchRect
var _current := ""
var _pad_bottom := 8.0


func _init() -> void:
	_apply_panel()
	_stack = Control.new()
	_stack.custom_minimum_size = Vector2(0, BAR_H)
	add_child(_stack)

	_bg_tex = UiIcons.tex(BG_ART)
	if _bg_tex != null:
		_bg_ctl = Control.new()
		_bg_ctl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_bg_ctl.draw.connect(_draw_bg)
		_stack.add_child(_bg_ctl)
		resized.connect(_fit_bg)

	# Highlight behind the tabs: painted image, scaled to the active tab.
	_pill = NinePatchRect.new()
	_pill.texture = UiIcons.png(PILL_ART)
	_pill.axis_stretch_horizontal = NinePatchRect.AXIS_STRETCH_MODE_STRETCH
	_pill.axis_stretch_vertical = NinePatchRect.AXIS_STRETCH_MODE_STRETCH
	_pill.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pill.visible = false
	_stack.add_child(_pill)
	_slice_pill()

	for i in TABS.size() - 1:
		var sep := ColorRect.new()
		sep.color = SEP_COLOR
		sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_stack.add_child(sep)
		_seps.append(sep)

	for t in TABS:
		_make_tab(t)
		_from[t.id] = W_OFF
		_to[t.id] = W_OFF
	_stack.resized.connect(_layout)
	select("home")


## Extra space under the tabs (phone home indicator / notch), in design units.
func set_bottom_inset(units: float) -> void:
	_pad_bottom = 8.0 + maxf(0.0, units)
	_apply_panel()
	_layout()


func select(id: String) -> void:
	if not _items.has(id) or id == _current:
		return
	var first := _current == ""
	_from = _blend()
	_pill_from = _pill_now
	_current = id
	_to = _target_weights(id)
	if _tween != null and _tween.is_valid():
		_tween.kill()
	if first or not is_inside_tree():
		_from = _to.duplicate()
		_set_k(1.0)
		_pill.visible = true
		return
	_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_method(_set_k, 0.0, 1.0, ANIM)


func _make_tab(t: Dictionary) -> void:
	var id: String = t.id
	var face := Control.new()
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stack.add_child(face)

	var icon := TextureRect.new()
	icon.texture = UiIcons.png(t.icon)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.add_child(icon)

	var label := Label.new()
	label.text = t.label
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.clip_text = true
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", FONT_SIZE)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_outline_color", UiTheme.TURQ_DARK)
	label.add_theme_constant_override("outline_size", UiTheme.OUTLINE_SIZE)
	var f := UiTheme.font()
	if f != null:
		label.add_theme_font_override("font", f)
	face.add_child(label)

	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	for s in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
	b.pressed.connect(func() -> void: selected.emit(id))
	b.button_down.connect(_press.bind(id, PRESS_SCALE))
	b.button_up.connect(_press.bind(id, 1.0))
	_stack.add_child(b)

	_items[id] = {"btn": b, "face": face, "icon": icon, "label": label, "scale": float(t.get("scale", 1.0))}


## Background control covers the whole bar (the stack sits inside the panel padding).
func _fit_bg() -> void:
	_bg_ctl.position = Vector2(-PAD_X, -PAD_TOP)
	_bg_ctl.size = size


## Top lip drawn at its own size, the rest of the SVG stretched down to the bottom edge.
func _draw_bg() -> void:
	var w := _bg_ctl.size.x
	var h := _bg_ctl.size.y
	var tw := float(_bg_tex.get_width())
	var th := float(_bg_tex.get_height())
	var top_px := BG_TOP_UNITS * BG_PX_PER_UNIT
	_bg_ctl.draw_texture_rect_region(_bg_tex, Rect2(0.0, 0.0, w, BG_TOP_UNITS), Rect2(0.0, 0.0, tw, top_px))
	_bg_ctl.draw_texture_rect_region(_bg_tex, Rect2(0.0, BG_TOP_UNITS, w, maxf(h - BG_TOP_UNITS, 0.0)), Rect2(0.0, top_px, tw, th - top_px))


## Fixes the never-stretched top and bottom bands of the pill image (sides are not stretched at all).
func _slice_pill() -> void:
	var tex := _pill.texture
	if tex == null:
		return
	_pill.patch_margin_top = roundi(tex.get_height() * PILL_SLICE_TOP)
	_pill.patch_margin_bottom = roundi(tex.get_height() * PILL_SLICE_BOTTOM)
	_pill.patch_margin_left = roundi(tex.get_width() * 0.3)
	_pill.patch_margin_right = roundi(tex.get_width() * 0.3)


## Draws the pill in `r`: uniform scale by width, only the middle band grows to reach the height.
func _place_pill(r: Rect2) -> void:
	_pill_now = r
	var tex := _pill.texture
	if tex == null:
		return
	var s := maxf(r.size.x, 1.0) / float(tex.get_width())
	_pill.pivot_offset = Vector2.ZERO
	_pill.scale = Vector2(s, s)
	_pill.position = r.position
	_pill.size = Vector2(tex.get_width(), maxf(r.size.y, 1.0) / s)


func _apply_panel() -> void:
	var s := UiTheme.flat(BAR_COLOR, 0)
	s.border_width_top = 3
	s.border_color = Color("1a2562")
	s.shadow_color = Color(0, 0, 0, 0.45)
	s.shadow_size = 10
	s.shadow_offset = Vector2(0, -3)
	s.content_margin_left = PAD_X
	s.content_margin_right = PAD_X
	s.content_margin_top = PAD_TOP
	s.content_margin_bottom = _pad_bottom
	add_theme_stylebox_override("panel", s)


func _target_weights(active: String) -> Dictionary:
	var w := {}
	for t in TABS:
		w[t.id] = W_ON if t.id == active else W_OFF
	return w


## Width weights at the current tween progress. Uses the clamped progress: the spring overshoot
## (TRANS_BACK) would otherwise make the neighbouring tabs shrink and grow again at the end (jitter).
func _blend() -> Dictionary:
	var k := clampf(_k, 0.0, 1.0)
	var w := {}
	for t in TABS:
		w[t.id] = lerpf(_from[t.id], _to[t.id], k)
	return w


## Rectangle of one tab (row space, y 0..BAR_H) for the given width weights.
func _rect_of(weights: Dictionary, id: String) -> Rect2:
	var total := 0.0
	for t in TABS:
		total += weights[t.id]
	var unit := (_stack.size.x - GAP * (TABS.size() - 1)) / maxf(total, 0.001)
	var x := 0.0
	for t in TABS:
		var w: float = weights[t.id] * unit
		if t.id == id:
			return Rect2(x, 0.0, w, BAR_H)
		x += w + GAP
	return Rect2()


## Pill covers the active tab, rises LIFT above the row and runs down to the screen edge.
func _pill_rect(tab: Rect2) -> Rect2:
	return Rect2(tab.position.x + PILL_INSET, -LIFT, maxf(0.0, tab.size.x - PILL_INSET * 2.0), BAR_H + LIFT + _pad_bottom)


func _set_k(k: float) -> void:
	_k = k
	_layout()


func _layout() -> void:
	if _current == "" or _stack.size.x <= 0.0:
		return
	var weights := _blend()
	var open := {}             ## id -> 0 (inactive) .. 1 (active)
	for t in TABS:
		var id: String = t.id
		var r := _rect_of(weights, id)
		var o := clampf((weights[id] - W_OFF) / (W_ON - W_OFF), 0.0, 1.0)
		open[id] = o
		var it: Dictionary = _items[id]
		var b: Button = it.btn
		b.position = r.position
		b.size = r.size
		var face: Control = it.face
		face.position = r.position
		face.size = r.size
		face.pivot_offset = r.size * 0.5
		var s := lerpf(ICON_OFF, ICON_ON, o)
		var top := lerpf((BAR_H - ICON_OFF) * 0.5, 8.0 - LIFT, o)
		var icon: TextureRect = it.icon
		var si: float = s * it.scale           ## drawn icon size, centred in the s x s box so the label does not move
		icon.position = Vector2(roundf((r.size.x - si) * 0.5), roundf(top + (s - si) * 0.5))
		icon.size = Vector2(si, si)
		icon.modulate.a = lerpf(ICON_DIM, 1.0, o)
		var label: Label = it.label
		label.position = Vector2(0.0, top + s - LABEL_LIFT)
		label.size = Vector2(r.size.x, LABEL_H)
		label.modulate.a = o
	_layout_separators(weights, open)
	var to := _pill_rect(_rect_of(_to, _current))
	var from := _pill_from if _pill_from.size.x > 0.0 else to
	_place_pill(Rect2(from.position.lerp(to.position, _k), from.size.lerp(to.size, _k)))


## Thin line in the middle of each gap; fades out next to the active tab.
func _layout_separators(weights: Dictionary, open: Dictionary) -> void:
	for i in _seps.size():
		var left: String = TABS[i].id
		var right: String = TABS[i + 1].id
		var r := _rect_of(weights, left)
		var sep := _seps[i]
		sep.position = Vector2(r.end.x + GAP * 0.5 - SEP_W * 0.5, SEP_INSET)
		sep.size = Vector2(SEP_W, BAR_H - SEP_INSET * 2.0)
		sep.modulate.a = 1.0 - maxf(open[left], open[right])


## Small squash when the finger is down, springs back on release.
func _press(id: String, s: float) -> void:
	var face: Control = _items[id].face
	if _press_tween.has(id) and _press_tween[id].is_valid():
		_press_tween[id].kill()
	var t := face.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(face, "scale", Vector2(s, s), 0.14 if s < 1.0 else 0.22)
	_press_tween[id] = t
