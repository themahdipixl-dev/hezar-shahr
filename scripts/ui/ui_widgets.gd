class_name UiWidgets
extends RefCounted
## Small builders for the controls every menu screen uses. Screens compose these;
## the look itself comes from UiTheme, IconStyle and UiIcons.


## `outlined` = game text style (outline + shadow, see UiTheme.style_text); `outline_color` = dark shade of the box behind the text.
## The text colour is always `color`.
static func label(text: String, size := 18, color := UiTheme.CREAM, align := HORIZONTAL_ALIGNMENT_CENTER, outlined := true, outline_color := UiTheme.NAVY) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if outlined:
		UiTheme.style_text(l, size, outline_color)
	var f := UiTheme.font()
	if f != null:
		l.add_theme_font_override("font", f)
	return l


static func title(text: String) -> Label:
	return label(text, 28, UiTheme.CREAM, HORIZONTAL_ALIGNMENT_RIGHT)


## Menu icon in the game icon style (see IconStyle: shadow, sharp scaling, proportions).
static func icon(icon_name: String, px: float) -> TextureRect:
	var t := TextureRect.new()
	t.texture = UiIcons.tex(icon_name)
	t.custom_minimum_size = Vector2(px, px)
	t.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	IconStyle.apply(t)
	return t


static func panel(style: StyleBox) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", style)
	return p


## Chunky pressable button. kind: "gold" or "green".
static func button(text: String, kind := "gold", icon_name := "", font_size := 22) -> Button:
	var st := UiTheme.button_styles(kind)
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("normal", st.up)
	b.add_theme_stylebox_override("hover", st.up)
	b.add_theme_stylebox_override("pressed", st.down)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for c in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(c, st.text)
	b.add_theme_font_size_override("font_size", font_size)
	var f := UiTheme.font()
	if f != null:
		b.add_theme_font_override("font", f)
	if icon_name != "":
		b.icon = UiIcons.tex(icon_name)
		b.add_theme_constant_override("icon_max_width", font_size + 6)
	return b


## Price text for shop items: {price, currency: "gem" | "toman"}.
static func price_text(item: Dictionary) -> String:
	var n: int = int(item.get("price", 0))
	if str(item.get("currency", "gem")) == "toman":
		return UiTheme.fa(n) + " تومان"
	return UiTheme.fa(n)


## Card with icon on top, title under it and an optional extra control (button, bar...).
## With `art_name` set, the top is the card picture (CardArt, `icon_px` = its width) instead of the icon.
static func tile(icon_name: String, title_text: String, extra: Control = null, icon_px := 60.0, art_name := "") -> PanelContainer:
	var p := panel(UiTheme.card())
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	p.add_child(v)
	if art_name != "":
		v.add_child(CardArt.make(art_name, icon_px))
	else:
		v.add_child(icon(icon_name, icon_px))
	v.add_child(label(title_text, 14))
	if extra != null:
		v.add_child(extra)
	return p


static func progress(frac: float) -> ProgressBar:
	var p := ProgressBar.new()
	p.min_value = 0.0
	p.max_value = 1.0
	p.value = frac
	p.show_percentage = false
	p.custom_minimum_size = Vector2(0, 10)
	p.add_theme_stylebox_override("background", UiTheme.flat(UiTheme.NAVY, 5))
	p.add_theme_stylebox_override("fill", UiTheme.flat(UiTheme.GREEN, 5))
	return p


## Round numbered bubble. kind: "r1" gold, "r2" silver, "r3" bronze, else dark.
static func rank_bubble(text: String, kind := "") -> PanelContainer:
	var face := UiTheme.NAVY
	var ink := UiTheme.CREAM
	match kind:
		"r1":
			face = UiTheme.GOLD
			ink = UiTheme.GOLD_TEXT
		"r2":
			face = Color("c3ccdd")
			ink = Color("2a3350")
		"r3":
			face = Color("d38a4a")
			ink = Color("4a2204")
	var b := panel(UiTheme.box(face, face.darkened(0.35), 19, 3, 0))
	b.custom_minimum_size = Vector2(38, 38)
	var l := label(text, 16, ink, HORIZONTAL_ALIGNMENT_CENTER, false)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size_flags_vertical = Control.SIZE_EXPAND_FILL
	b.add_child(l)
	return b


## Leaderboard / member row (laid out right-to-left): rank, name, cup icon, trophies.
static func row(rank: int, name_text: String, trophies: int, me := false) -> PanelContainer:
	var face := UiTheme.GOLD if me else UiTheme.PANEL
	var edge := UiTheme.GOLD_DARK if me else UiTheme.NAVY
	var ink := UiTheme.GOLD_TEXT if me else UiTheme.CREAM
	var p := panel(UiTheme.box(face, edge, 16, 4, 8))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	p.add_child(h)
	h.add_child(label(UiTheme.fa(trophies), 16, ink, HORIZONTAL_ALIGNMENT_CENTER, not me))
	h.add_child(icon("cup", 28))
	var n := label(name_text, 17, ink, HORIZONTAL_ALIGNMENT_RIGHT, not me)
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(n)
	h.add_child(rank_bubble(UiTheme.fa(rank), "r%d" % rank if rank <= 3 else ""))
	return p
