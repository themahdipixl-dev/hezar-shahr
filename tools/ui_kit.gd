class_name UiKit
extends RefCounted
## Touch-friendly control builders shared by the dev tools in tools/.

const H := 76.0
const FONT := 24
const GOLD := Color(1.0, 0.85, 0.3)


static func button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, H)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", FONT)
	b.pressed.connect(cb)
	return b


## Fixed-width button (for "<", ">", "+", "-").
static func small(text: String, cb: Callable, w := 84.0) -> Button:
	var b := button(text, cb)
	b.custom_minimum_size = Vector2(w, H)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return b


## Highlights a button (current tab / mode).
static func mark(b: Button, on: bool) -> Button:
	b.modulate = GOLD if on else Color.WHITE
	return b


static func label(text: String, min_w := 0.0, expand := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", FONT)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.clip_text = true
	l.custom_minimum_size = Vector2(min_w, H)
	if expand:
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


## Small grey wrapped hint text.
static func note(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", 20)
	l.modulate = Color(1, 1, 1, 0.7)
	return l


static func row(items: Array) -> HBoxContainer:
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 6)
	for c in items:
		r.add_child(c)
	return r


## "title  [-] value [+]". cb(new_value: float) runs after every change.
static func stepper(title: String, value: float, step: float, lo: float, hi: float, cb: Callable, decimals := 0) -> HBoxContainer:
	var shown := label(String.num(value, decimals), 110)
	shown.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var st := [value]
	var bump := func(dir: float) -> void:
		var v: float = snappedf(clampf(float(st[0]) + dir * step, lo, hi), step)
		st[0] = v
		shown.text = String.num(v, decimals)
		cb.call(v)
	return row([
		label(title, 190, true),
		small("-", func() -> void: bump.call(-1.0)),
		shown,
		small("+", func() -> void: bump.call(1.0)),
	])


## "title  [text field]". cb(text: String) runs on every edit.
static func text_row(title: String, value: String, cb: Callable) -> HBoxContainer:
	var e := LineEdit.new()
	e.text = value
	e.custom_minimum_size = Vector2(0, H)
	e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	e.text_direction = Control.TEXT_DIRECTION_AUTO
	e.add_theme_font_size_override("font_size", FONT)
	e.text_changed.connect(cb)
	return row([label(title, 150), e])


## "title  [colour button]". cb(hex: String) gets "RRGGBB" (upper case, no #).
static func color_row(title: String, hex: String, cb: Callable) -> HBoxContainer:
	var p := ColorPickerButton.new()
	p.color = Color(hex)
	p.edit_alpha = false
	p.custom_minimum_size = Vector2(0, H)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.color_changed.connect(_on_color.bind(cb))
	return row([label(title, 150), p])


static func _on_color(c: Color, cb: Callable) -> void:
	cb.call(c.to_html(false).to_upper())


## Switch row. cb(on: bool) runs on change.
static func check(text: String, on: bool, cb: Callable) -> CheckButton:
	var c := CheckButton.new()
	c.text = text
	c.button_pressed = on
	c.custom_minimum_size = Vector2(0, H)
	c.focus_mode = Control.FOCUS_NONE
	c.add_theme_font_size_override("font_size", FONT)
	c.toggled.connect(cb)
	return c
