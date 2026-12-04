class_name HzWidgets
extends RefCounted
## Small builders shared by every screen: text label, icon with CSS-like drop shadow, spacer,
## styled panel. Must not: hold screen content or state.


## Text exactly like the page: Vazirmatn, LTR paragraph (the HTML has no dir="rtl"), no outline.
static func label(text: String, size: int, color := HzTheme.CREAM, weight := HzTheme.W_BODY, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.text = text
	l.text_direction = Control.TEXT_DIRECTION_LTR
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", HzTheme.font(weight))
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


## Same label with `text-shadow: 0 dy 0 colour`.
static func shadowed(l: Label, color: Color, dy := 2) -> Label:
	l.add_theme_color_override("font_shadow_color", color)
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", dy)
	return l


## Icon of `px` size with `filter: drop-shadow(0 dy 0 rgba(0,0,0,a))` (default of every `svg.i`).
static func icon(icon_name: String, px: float, shadow_dy := 2.0, shadow_a := 0.35) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(px, px)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if shadow_a > 0.0:
		var s := _tex(icon_name)
		s.modulate = Color(0, 0, 0, shadow_a)
		s.offset_top = shadow_dy
		s.offset_bottom = shadow_dy
		c.add_child(s)
	c.add_child(_tex(icon_name))
	return c


static func _tex(icon_name: String) -> TextureRect:
	var t := TextureRect.new()
	t.texture = HzIcons.tex(icon_name)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.set_anchors_preset(Control.PRESET_FULL_RECT)
	return t


static func spacer(h: float, w := 0.0) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(w, h)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


static func panel(style: StyleBox) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", style)
	return p


## Vertical box without the default 4px gap.
static func vbox(gap := 0) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	return v


static func hbox(gap := 0) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", gap)
	return h


## Centres a control horizontally (like `display:block; margin:0 auto` / `text-align:center`).
static func centered(c: Control) -> Control:
	c.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return c
