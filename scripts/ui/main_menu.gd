class_name MainMenu
extends CanvasLayer
## Full-screen main menu: TopBar + (HeartCard | BattlePassBanner) + one screen at a time + Play button + NavBar. Opaque, drawn over the game.
## Game calls build(), open(), close() and listens to `play_pressed`.
## Add a screen: make scripts/ui/screens/<x>_screen.gd, add it to NavBar.TABS and to _make().
## A tapped card in the Cards tab opens a CardProfile page over the whole menu (see _open_profile).
##
## Size space: every size in scripts/ui/ (fonts, icons, paddings) is written for a phone about
## DESIGN_W (430) units wide, like the HTML prototype. The game viewport is 720 wide, so the menu
## content lives in `_root`, which _fit() scales up (about 1.67x) and resizes to match the screen.
## To make the whole menu bigger / smaller change DESIGN_W (smaller = bigger UI), not the screens.
##
## Layout: `_root` > `outer` (VBox, no margins) > [ `_margin` (top bar + banner row + scrolling screen + Play button), NavBar ].
## The banner row is an HBox: `heart_card` (left, a tall box as high as the ticket) and the BattlePassBanner (right, the rest).
## Their widths are HEART_RATIO : BANNER_RATIO. A bigger BANNER_RATIO makes the ticket bigger (and taller), but keep
## the heart box narrower than it is tall. BANNER_DOWN pushes the whole row a little lower (more space under the top bar).
## The Play button (`PlayButton`, stylized 3D) sits above the NavBar, centred, lifted PLAY_LIFT units off the nav bar;
## it emits `play_pressed`. Its look and size are in `play_button.gd`.
## Only the TopBar (level, coins, gems) stays on every tab. The banner row and the Play button belong to the home tab
## and are hidden on all other tabs (see _show), so they do not carry over into the other pages.
## The NavBar is outside the margin, so it spans the full screen width and touches the bottom edge.
## The scrolling screen's holder fills the free height, so a screen can centre its content vertically (home tab).

signal play_pressed

const DESIGN_W := 430.0
const DESIGN_H := 760.0
const MAX_SCALE := 3.0
const IDS := ["shop", "cards", "home", "leaders", "clan"]
const HOME_ID := "home"
const FADE := 0.22
const BANNER_RATIO := 0.86
const HEART_RATIO := 0.14
const BANNER_GAP := 8
const BANNER_DOWN := 4       ## extra space above the banner row (design units)
const PLAY_LIFT := 60.0      ## space under the Play button, above the NavBar (design units); bigger = button sits higher

var top := TopBar.new()
var pass_banner := BattlePassBanner.new()
var heart_card := HeartCard.new()
var nav := NavBar.new()

var _root: Control
var _margin: MarginContainer
var _scroll: ScrollContainer
var _banner_row: Control
var _play_holder: Control
var _screens := {}
var _last := ""
var _fade: Tween
var _profile: CardProfile


func build(parent: Node) -> void:
	layer = 100
	visible = false
	parent.add_child(self)
	add_child(MenuBackground.make())
	_root = Control.new()
	add_child(_root)
	var outer := VBoxContainer.new()
	outer.set_anchors_preset(Control.PRESET_FULL_RECT)
	outer.add_theme_constant_override("separation", 0)
	_root.add_child(outer)
	_margin = MarginContainer.new()
	_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(_margin)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	_margin.add_child(col)
	col.add_child(top)
	_banner_row = _make_banner_row()
	col.add_child(_banner_row)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(_scroll)
	var holder := VBoxContainer.new()
	holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.add_child(holder)
	for id in IDS:
		var s: Control = _make(id)
		s.visible = false
		holder.add_child(s)
		_screens[id] = s
	_play_holder = _make_play_button()
	col.add_child(_play_holder)
	outer.add_child(nav)
	nav.selected.connect(_show)
	get_viewport().size_changed.connect(_fit)
	_fit()
	_fill_top_bar()
	pass_banner.set_data(MenuData.get_data().get("battle_pass", {}))


func open(id := "home") -> void:
	visible = true
	_last = ""
	_show(id)


func close() -> void:
	if is_instance_valid(_profile):
		_profile.queue_free()
	visible = false


## Row under the top bar: the hearts box on the left, the golden ticket on the right. Wrapped in a margin that adds BANNER_DOWN above it.
func _make_banner_row() -> MarginContainer:
	var holder := MarginContainer.new()
	holder.add_theme_constant_override("margin_top", BANNER_DOWN)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", BANNER_GAP)
	heart_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heart_card.size_flags_stretch_ratio = HEART_RATIO
	row.add_child(heart_card)
	pass_banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pass_banner.size_flags_stretch_ratio = BANNER_RATIO
	pass_banner.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(pass_banner)
	holder.add_child(row)
	return holder


## Stylized 3D Play button (PlayButton), centred, with PLAY_LIFT of empty space under it so it sits higher above the nav bar.
func _make_play_button() -> Control:
	var holder := MarginContainer.new()
	holder.add_theme_constant_override("margin_bottom", int(PLAY_LIFT))
	var b := PlayButton.new()
	b.pressed.connect(func() -> void: play_pressed.emit())
	holder.add_child(b)
	return holder


func _fill_top_bar() -> void:
	var p: Dictionary = MenuData.get_data().get("player", {})
	top.set_values(int(p.get("level", 1)), int(p.get("coins", 0)), int(p.get("gems", 0)))
	var h: Dictionary = p.get("hearts", {})
	heart_card.set_hearts(int(h.get("count", 5)), int(h.get("max", 5)), float(h.get("regen_sec", 1200)), float(h.get("next_in", 0)))


func _make(id: String) -> Control:
	match id:
		"shop":
			return ShopScreen.new()
		"cards":
			var c := CardsScreen.new()
			c.card_opened.connect(_open_profile)
			return c
		"leaders":
			return LeadersScreen.new()
		"clan":
			return ClanScreen.new()
	var h := HomeScreen.new()
	h.play_pressed.connect(func() -> void: play_pressed.emit())
	return h


## Card profile page over the whole menu (top bar and nav bar included). One at a time.
func _open_profile(card: Dictionary) -> void:
	if is_instance_valid(_profile):
		return
	_profile = CardProfile.make(card)
	_root.add_child(_profile)


func _show(id: String) -> void:
	for k in _screens:
		_screens[k].visible = (k == id)
	## Only the top bar stays on every tab; the banner row and the Play button live on the home tab only.
	var on_home := (id == HOME_ID)
	_banner_row.visible = on_home
	_play_holder.visible = on_home
	_scroll.scroll_vertical = 0
	nav.select(id)
	var s: Control = _screens.get(id)
	if _fade != null and _fade.is_valid():
		_fade.kill()
	if s != null:
		s.modulate.a = 1.0
		if _last != "" and _last != id:
			s.modulate.a = 0.0
			_fade = create_tween()
			_fade.tween_property(s, "modulate:a", 1.0, FADE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_last = id


## Scale the content to the screen (>= 1x, so wide windows are not tiny) and keep it at most
## DESIGN_W wide and centred on wide windows. The nav bar ignores the side margins.
func _fit() -> void:
	var vp := get_viewport().get_visible_rect().size
	var s := clampf(minf(vp.x / DESIGN_W, vp.y / DESIGN_H), 1.0, MAX_SCALE)
	_root.scale = Vector2(s, s)
	_root.size = vp / s
	var side := int(maxf(12.0, (_root.size.x - DESIGN_W) * 0.5))
	_margin.add_theme_constant_override("margin_left", side)
	_margin.add_theme_constant_override("margin_right", side)
	_margin.add_theme_constant_override("margin_top", 10)
	_margin.add_theme_constant_override("margin_bottom", 8)
	nav.set_bottom_inset(_safe_bottom() / s)


## Bottom safe-area inset (home indicator) in viewport units; 0 on desktop.
func _safe_bottom() -> float:
	if not OS.has_feature("mobile"):
		return 0.0
	var win := DisplayServer.window_get_size()
	if win.y <= 0:
		return 0.0
	var safe := DisplayServer.get_display_safe_area()
	var inset_px := float(win.y) - float(safe.position.y + safe.size.y)
	return maxf(0.0, inset_px) * get_viewport().get_visible_rect().size.y / float(win.y)
