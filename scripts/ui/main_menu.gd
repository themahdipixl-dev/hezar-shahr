class_name MainMenu
extends CanvasLayer
## Full-screen main menu: TopBar + one screen at a time + NavBar. Opaque, drawn over the game.
## Game calls build(), open(), close() and listens to `play_pressed`.
## Add a screen: make scripts/ui/screens/<x>_screen.gd, add it to NavBar.TABS and to _make().

signal play_pressed

const MAX_W := 720.0
const IDS := ["shop", "cards", "home", "leaders", "clan"]

var top := TopBar.new()
var nav := NavBar.new()

var _margin: MarginContainer
var _scroll: ScrollContainer
var _screens := {}


func build(parent: Node) -> void:
	layer = 100
	visible = false
	parent.add_child(self)
	var bg := ColorRect.new()
	bg.color = UiTheme.LAPIS_DARK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	_margin = MarginContainer.new()
	_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_margin)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	_margin.add_child(col)
	col.add_child(top)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(_scroll)
	var holder := VBoxContainer.new()
	holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(holder)
	for id in IDS:
		var s: Control = _make(id)
		s.visible = false
		holder.add_child(s)
		_screens[id] = s
	col.add_child(nav)
	nav.selected.connect(_show)
	get_viewport().size_changed.connect(_fit)
	_fit()
	var p: Dictionary = MenuData.get_data().get("player", {})
	top.set_values(int(p.get("level", 1)), int(p.get("trophies", 0)), int(p.get("coins", 0)), int(p.get("gems", 0)))


func open(id := "home") -> void:
	visible = true
	_show(id)


func close() -> void:
	visible = false


func _make(id: String) -> Control:
	match id:
		"shop":
			return ShopScreen.new()
		"cards":
			return CardsScreen.new()
		"leaders":
			return LeadersScreen.new()
		"clan":
			return ClanScreen.new()
	var h := HomeScreen.new()
	h.play_pressed.connect(func() -> void: play_pressed.emit())
	return h


func _show(id: String) -> void:
	for k in _screens:
		_screens[k].visible = (k == id)
	_scroll.scroll_vertical = 0
	nav.select(id)


## Keep the content at most MAX_W wide and centred on wide windows.
func _fit() -> void:
	var w := get_viewport().get_visible_rect().size.x
	var side := int(maxf(12.0, (w - MAX_W) * 0.5))
	_margin.add_theme_constant_override("margin_left", side)
	_margin.add_theme_constant_override("margin_right", side)
	_margin.add_theme_constant_override("margin_top", 10)
	_margin.add_theme_constant_override("margin_bottom", 10)
