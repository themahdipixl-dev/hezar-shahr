class_name CardProfile
extends Control
## Card profile page (پرونده‌ی کارت): big card picture, name, title, origin, ability and story chapters.
## Each story chapter opens when the card's progress reaches its `at` value, so levelling a card reveals its story.
## Opened by MainMenu when a card tile is tapped; closes on the back button or a tap outside the page.
## Display only: no game rules, no saving. Texts come from CardProfiles (data/card_profiles.json).

signal closed

const DIM := Color(0, 0, 0, 0.62)
const MARGIN_SIDE := 14
const MARGIN_TOP := 24
const MARGIN_BOTTOM := 24
const GAP := 12
const ART_PX := 150.0
const ICON_PX := 110.0
const ABILITY_ICON_PX := 52.0
const LOCK_ICON_PX := 30.0
const NAME_SIZE := 34
const TITLE_SIZE := 18
const ORIGIN_SIZE := 14
const HEAD_SIZE := 20
const BODY_SIZE := 15
const SMALL_SIZE := 13
const BUTTON_SIZE := 22
const MUTED := Color("aab4e0")
const ORIGIN_COLOR := Color("8fd8d5")
const LOCKED_ALPHA := 0.6
const UNLOCK_EPS := 0.001
const FADE := 0.18
const CLOSE_TEXT := "بازگشت"
const ABILITY_LABEL := "توانایی"
const STORY_LABEL := "روایت"
const PROGRESS_LABEL := "پیشرفت کارت: %s٪"
const LOCKED_HINT := "با رسیدن پیشرفت کارت به %s٪ باز می‌شود"


## `card` = one entry of the `cards` list in data/menu_demo.json (needs `id`, `name`, `progress`, `art` or `icon`).
static func make(card: Dictionary) -> CardProfile:
	var p := CardProfile.new()
	p.setup(card)
	return p


func _ready() -> void:
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, FADE)


func setup(card: Dictionary) -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_dim())
	add_child(_page(card, CardProfiles.get_profile(str(card.get("id", "")))))


func close() -> void:
	closed.emit()
	queue_free()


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


## The page: a card-style panel with the scrolling content and the back button under it.
func _page(card: Dictionary, profile: Dictionary) -> Control:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", MARGIN_SIDE)
	margin.add_theme_constant_override("margin_right", MARGIN_SIDE)
	margin.add_theme_constant_override("margin_top", MARGIN_TOP)
	margin.add_theme_constant_override("margin_bottom", MARGIN_BOTTOM)
	var panel := UiWidgets.panel(UiTheme.card())
	margin.add_child(panel)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", GAP)
	panel.add_child(outer)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.add_child(_content(card, profile))
	outer.add_child(scroll)
	var back := UiWidgets.button(CLOSE_TEXT, "green", "", BUTTON_SIZE)
	back.pressed.connect(close)
	outer.add_child(back)
	return margin


func _content(card: Dictionary, profile: Dictionary) -> Control:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", GAP)
	col.add_child(_header(card, profile))
	var ability: Dictionary = profile.get("ability", {})
	if not ability.is_empty():
		col.add_child(_ability(ability))
	var chapters: Array = profile.get("chapters", [])
	if not chapters.is_empty():
		col.add_child(_text(STORY_LABEL, HEAD_SIZE, UiTheme.GOLD, true))
		var progress := float(card.get("progress", 0.0))
		for raw in chapters:
			col.add_child(_chapter(raw, progress))
	return col


## Name, title, origin and progress on the left, the card picture on the right.
func _header(card: Dictionary, profile: Dictionary) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", GAP)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info.add_theme_constant_override("separation", 4)
	info.add_child(_text(str(card.get("name", "")), NAME_SIZE, UiTheme.GOLD, true))
	var title := str(profile.get("title", ""))
	if title != "":
		info.add_child(_text(title, TITLE_SIZE, UiTheme.CREAM, true))
	var origin := str(profile.get("origin", ""))
	if origin != "":
		info.add_child(_text(origin, ORIGIN_SIZE, ORIGIN_COLOR))
	info.add_child(_progress(float(card.get("progress", 0.0))))
	row.add_child(info)
	row.add_child(_picture(card))
	return row


func _picture(card: Dictionary) -> Control:
	var art := str(card.get("art", ""))
	var pic: Control
	if art != "":
		pic = CardArt.make(art, ART_PX)
	else:
		pic = UiWidgets.icon(str(card.get("icon", "")), ICON_PX)
	pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return pic


func _progress(frac: float) -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	v.add_child(_text(PROGRESS_LABEL % UiTheme.fa(roundi(frac * 100.0)), SMALL_SIZE, MUTED))
	v.add_child(UiWidgets.progress(frac))
	return v


func _ability(a: Dictionary) -> Control:
	var box := UiWidgets.panel(UiTheme.slot())
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", GAP)
	box.add_child(row)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 2)
	v.add_child(_text(ABILITY_LABEL, SMALL_SIZE, MUTED))
	v.add_child(_text(str(a.get("name", "")), HEAD_SIZE, UiTheme.GOLD, true))
	v.add_child(_text(str(a.get("desc", "")), BODY_SIZE))
	row.add_child(v)
	row.add_child(UiWidgets.icon(str(a.get("icon", "")), ABILITY_ICON_PX))
	return box


## One story chapter: its text if the card's progress reached `at`, else a dimmed box with a lock and the percent needed.
func _chapter(ch: Dictionary, progress: float) -> Control:
	var box := UiWidgets.panel(UiTheme.slot())
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 4)
	var need := float(ch.get("at", 0.0))
	if progress + UNLOCK_EPS >= need:
		v.add_child(_text(str(ch.get("title", "")), TITLE_SIZE, UiTheme.GOLD, true))
		v.add_child(_text(str(ch.get("text", "")), BODY_SIZE))
		box.add_child(v)
		return box
	v.add_child(_text(str(ch.get("title", "")), TITLE_SIZE, MUTED))
	v.add_child(_text(LOCKED_HINT % UiTheme.fa(roundi(need * 100.0)), SMALL_SIZE, MUTED))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", GAP)
	row.add_child(v)
	row.add_child(UiWidgets.icon("lock", LOCK_ICON_PX))
	box.add_child(row)
	box.modulate = Color(1, 1, 1, LOCKED_ALPHA)
	return box


## Right-aligned wrapping label (Persian text).
func _text(text: String, size: int, color := UiTheme.CREAM, outlined := false) -> Label:
	var l := UiWidgets.label(text, size, color, HORIZONTAL_ALIGNMENT_RIGHT, outlined)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l
