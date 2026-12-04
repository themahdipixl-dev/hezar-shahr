class_name HzMenu
extends Control
## Exact Godot port of "هزار شهر – پروتوتایپ UI.html": top bar, five sections, bottom nav,
## all built in code. Sizes are the CSS pixels of the page (430 wide); `_app` is scaled to fit
## the screen. Run scenes/ui_proto.tscn. The Play button only emits `play_pressed`.
## Must not: hold game rules.

signal play_pressed

const DESIGN_W := 430.0       ## `#app { max-width: 430px }`
const MIN_H := 640.0
const SLIDE := 8.0            ## `@keyframes in`: translateY(8px) -> 0, opacity 0 -> 1
const FADE := 0.2
const IDS := ["shop", "cards", "home", "leaders", "clan"]

var _app: Control
var _col: VBoxContainer
var _scroll: ScrollContainer
var _nav := HzNav.new()
var _wraps := {}
var _anim: Tween
var _scale := 1.0


func _ready() -> void:
	var page := ColorRect.new()
	page.color = HzTheme.PAGE
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(page)
	_app = Control.new()
	_app.clip_contents = true
	add_child(_app)
	_app.add_child(HzBackground.new())
	_col = VBoxContainer.new()
	_col.add_theme_constant_override("separation", 0)
	_col.set_anchors_preset(Control.PRESET_FULL_RECT)
	_app.add_child(_col)
	_col.add_child(HzTopBar.new("۷", "۱٬۲۴۰", "۳٬۴۵۰", "۱۲۰"))
	_build_main()
	_col.add_child(_nav)
	_nav.selected.connect(show_tab)
	get_viewport().size_changed.connect(_fit)
	_fit()
	show_tab("home")


func show_tab(id: String) -> void:
	if not _wraps.has(id):
		id = "home"
	for k in _wraps:
		_wraps[k].visible = (k == id)
	_scroll.scroll_vertical = 0
	_nav.select(id)
	if _anim != null and _anim.is_valid():
		_anim.kill()
	var w: MarginContainer = _wraps[id]
	w.modulate.a = 0.0
	w.add_theme_constant_override("margin_top", int(SLIDE))
	_anim = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_anim.tween_property(w, "modulate:a", 1.0, FADE)
	_anim.tween_method(func(v: float) -> void: w.add_theme_constant_override("margin_top", int(v)), SLIDE, 0.0, FADE)


## `main { padding: 6px 14px 16px; overflow: auto }`
func _build_main() -> void:
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_col.add_child(_scroll)
	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_left", 14)
	pad.add_theme_constant_override("margin_right", 14)
	pad.add_theme_constant_override("margin_top", 6)
	pad.add_theme_constant_override("margin_bottom", 16)
	_scroll.add_child(pad)
	var holder := VBoxContainer.new()
	pad.add_child(holder)
	for id in IDS:
		var w := MarginContainer.new()
		w.add_child(_make(id))
		w.visible = false
		holder.add_child(w)
		_wraps[id] = w


func _make(id: String) -> Control:
	match id:
		"shop":
			return HzScreens.shop()
		"cards":
			return HzScreens.cards()
		"leaders":
			return HzScreens.leaders()
		"clan":
			return HzScreens.clan()
	return HzScreens.home(func() -> void: play_pressed.emit())


## Scale the 430px page to the screen width, keep it centred when the window is wider.
func _fit() -> void:
	var vp := get_viewport_rect().size
	_scale = maxf(1.0, minf(vp.x / DESIGN_W, vp.y / MIN_H))
	var w := minf(DESIGN_W, vp.x / _scale)
	_app.scale = Vector2(_scale, _scale)
	_app.size = Vector2(w, vp.y / _scale)
	_app.position = Vector2((vp.x - w * _scale) * 0.5, 0.0)
	var top := _safe_inset(true) / _scale
	_col.offset_top = top
	_nav.set_bottom_inset(_safe_inset(false) / _scale)


## Phone notch / home indicator in viewport units (0 on desktop). Page: env(safe-area-inset-*).
func _safe_inset(top: bool) -> float:
	if not OS.has_feature("mobile"):
		return 0.0
	var win := DisplayServer.window_get_size()
	if win.y <= 0:
		return 0.0
	var safe := DisplayServer.get_display_safe_area()
	var px := float(safe.position.y) if top else float(win.y) - float(safe.position.y + safe.size.y)
	return maxf(0.0, px) * get_viewport_rect().size.y / float(win.y)
