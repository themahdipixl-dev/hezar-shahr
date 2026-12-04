class_name HzScreens
extends RefCounted
## The five sections of the page (shop, cards, home, leaders, clan), one builder each.
## Content is copied from the HTML as-is (Persian text and digits untouched).
## Must not: handle tab switching or scrolling.

const GAP := 14          ## `section { gap: 14px }`
const LINE_90 := 90.0 * HzTheme.LINE   ## line box of the 90px inline icon in the offer card


static func shop() -> Control:
	var s := _section()
	s.add_child(_h2("فروشگاه"))
	var g := _grid(3, 10)
	s.add_child(g)
	g.add_child(_tile("chest", "صندوق نقره‌ای", _buy(HzButton.new("۸۰", "gold", 13, "gem", 10.0, 6.0, true))))
	g.add_child(_tile("coin", "۱٬۰۰۰ سکه", _buy(HzButton.new("۶۰", "gold", 13, "gem", 10.0, 6.0, true))))
	g.add_child(_tile("gem", "۵۰۰ الماس", _buy(HzButton.new("۱۹٬۰۰۰ تومان", "gold", 13, "", 10.0, 6.0, true))))
	var offer := HzWidgets.panel(HzTheme.card())
	s.add_child(offer)
	var v := HzWidgets.vbox(0)
	offer.add_child(v)
	v.add_child(HzWidgets.label("پیشنهاد ویژه امروز", 16, HzTheme.CREAM, HzTheme.W_BOLD))
	v.add_child(HzWidgets.spacer(6))
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(0, LINE_90)
	var big := HzWidgets.icon("chest", 90.0)
	big.set_anchors_preset(Control.PRESET_CENTER_TOP)
	big.position = Vector2(-45.0, 90.0 * (HzTheme.ASCENT - 1.0))
	holder.add_child(big)
	v.add_child(holder)
	v.add_child(HzWidgets.spacer(6))
	v.add_child(HzWidgets.centered(HzButton.new("بخر: ۲۹٬۰۰۰ تومان", "green")))
	return s


static func cards() -> Control:
	var s := _section()
	s.add_child(_h2("کارت‌ها"))
	var g := _grid(3, 10)
	s.add_child(g)
	g.add_child(_tile("bomb", "آرش", _lvl(0.70)))
	g.add_child(_tile("wild", "رستم", _lvl(0.40)))
	g.add_child(_tile("slow", "سیمرغ", _lvl(0.20)))
	g.add_child(_tile("back", "زروان", _lvl(0.55)))
	g.add_child(_tile("lock", "اصفهان\nبه‌زودی", null, 0.7))
	g.add_child(_tile("lock", "شیراز\nبه‌زودی", null, 0.7))
	return s


static func home(on_play: Callable) -> Control:
	var s := _section()
	var hero := HzWidgets.panel(HzTheme.hero())
	s.add_child(hero)
	var v := HzWidgets.vbox(0)
	hero.add_child(v)
	var small := HzWidgets.label("فصل ۱", 13, Color(HzTheme.CREAM, 0.9), HzTheme.W_BOLD)
	v.add_child(small)
	v.add_child(HzWidgets.spacer(2))
	v.add_child(HzWidgets.shadowed(HzWidgets.label("تهران", 30, HzTheme.CREAM, HzTheme.W_BLACK), Color("064650"), 3))
	v.add_child(HzWidgets.spacer(6))
	v.add_child(HzWidgets.centered(HzWidgets.icon("home", 132.0, 8.0, 0.3)))
	v.add_child(HzWidgets.spacer(6))
	var play := HzButton.new("بازی", "green", 26, "", 56.0, 12.0)
	play.pressed.connect(on_play)
	v.add_child(HzWidgets.centered(play))
	s.add_child(_path())
	var g := _grid(4, 8)
	s.add_child(g)
	g.add_child(_slot("chest", "باز کن"))
	g.add_child(_slot("chest", "۳ ساعت"))
	g.add_child(_slot("chest", "۸ ساعت"))
	var empty := _slot("lock", "خالی")
	empty.modulate.a = 0.6
	g.add_child(empty)
	return s


static func leaders() -> Control:
	var s := _section()
	s.add_child(_h2("رتبه‌بندی"))
	s.add_child(_row("۱", "آرمان", "۴٬۸۹۰", "r1"))
	s.add_child(_row("۲", "نیلوفر", "۴٬۶۱۰", "r2"))
	s.add_child(_row("۳", "کیان", "۴٬۳۰۵", "r3"))
	s.add_child(_row("۴", "مهسا", "۳٬۹۸۰"))
	s.add_child(_row("۲۴", "تو", "۱٬۲۴۰", "", true))
	return s


static func clan() -> Control:
	var s := _section()
	s.add_child(_h2("کلن"))
	var head := HzWidgets.panel(HzTheme.card())
	s.add_child(head)
	var h := HzWidgets.hbox(12)
	head.add_child(h)
	var ic := HzWidgets.icon("clan", 84.0)
	ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(ic)
	var t := HzWidgets.vbox(0)
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(t)
	t.add_child(HzWidgets.label("نگهبانان دماوند", 20, HzTheme.CREAM, HzTheme.W_BLACK, HORIZONTAL_ALIGNMENT_LEFT))
	t.add_child(HzWidgets.spacer(2))
	t.add_child(HzWidgets.label("۲۴ از ۵۰ عضو", 13, Color(HzTheme.CREAM, 0.85), HzTheme.W_BODY, HORIZONTAL_ALIGNMENT_LEFT))
	t.add_child(HzWidgets.spacer(2))
	t.add_child(HzWidgets.label("جام‌ها: ۳۲٬۴۰۰", 13, Color(HzTheme.CREAM, 0.85), HzTheme.W_BODY, HORIZONTAL_ALIGNMENT_LEFT))
	var two := HzWidgets.hbox(10)
	s.add_child(two)
	var chat := HzButton.new("چت", "green")
	var invite := HzButton.new("دعوت", "gold")
	chat.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	invite.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	two.add_child(chat)
	two.add_child(invite)
	s.add_child(_row("۱", "آرمان (سرپرست)", "۴٬۸۹۰", "r1"))
	s.add_child(_row("۲", "نیلوفر", "۴٬۶۱۰"))
	s.add_child(_row("۳", "کیان", "۴٬۳۰۵"))
	return s


# ---------------------------------------------------------------- pieces

static func _section() -> VBoxContainer:
	return HzWidgets.vbox(GAP)


## `h2 { margin: 6px 0 0; 22px / 900; text-shadow: 0 3px 0 #0b1238 }`
static func _h2(text: String) -> Control:
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_top", 6)
	m.add_child(HzWidgets.shadowed(HzWidgets.label(text, 22, HzTheme.CREAM, HzTheme.W_BLACK, HORIZONTAL_ALIGNMENT_LEFT), HzTheme.INK, 3))
	return m


static func _grid(cols: int, gap: int) -> GridContainer:
	var g := GridContainer.new()
	g.columns = cols
	g.add_theme_constant_override("h_separation", gap)
	g.add_theme_constant_override("v_separation", gap)
	return g


## `.tile`: icon, text line(s), then an optional extra block (price button / level bar).
static func _tile(icon_name: String, text: String, extra: Control = null, alpha := 1.0) -> Control:
	var p := HzWidgets.panel(HzTheme.tile())
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.modulate.a = alpha
	var v := HzWidgets.vbox(0)
	p.add_child(v)
	v.add_child(HzWidgets.centered(HzWidgets.icon(icon_name, 60.0)))
	v.add_child(HzWidgets.spacer(4))
	v.add_child(HzWidgets.label(text, 13, HzTheme.CREAM, HzTheme.W_BOLD))
	if extra != null:
		v.add_child(extra)
	return p


## Price button under a tile text (`margin-top: 6px`).
static func _buy(b: HzButton) -> Control:
	var v := HzWidgets.vbox(0)
	v.add_child(HzWidgets.spacer(6))
	v.add_child(HzWidgets.centered(b))
	return v


## `.lvl`: 8px bar, margin 6px 10px 0, green fill of `frac` width.
static func _lvl(frac: float) -> Control:
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_top", 6)
	m.add_theme_constant_override("margin_left", 10)
	m.add_theme_constant_override("margin_right", 10)
	var bar := Panel.new()
	bar.custom_minimum_size = Vector2(0, 8)
	bar.add_theme_stylebox_override("panel", HzBox.solid(HzTheme.INK, 4.0))
	var fill := Panel.new()
	var fb := HzBox.grad([[0.0, Color("8ff5a0")], [1.0, Color("2fc25b")]], 4.0)
	fb.square_right = true
	fill.add_theme_stylebox_override("panel", fb)
	fill.set_anchors_preset(Control.PRESET_FULL_RECT)
	fill.anchor_right = frac
	bar.add_child(fill)
	m.add_child(bar)
	return m


static func _slot(icon_name: String, text: String) -> Control:
	var p := HzWidgets.panel(HzTheme.slot())
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := HzWidgets.vbox(0)
	p.add_child(v)
	v.add_child(HzWidgets.centered(HzWidgets.icon(icon_name, 48.0)))
	v.add_child(HzWidgets.spacer(2))
	v.add_child(HzWidgets.label(text, 11, HzTheme.CREAM, HzTheme.W_BOLD))
	return p


## `.card.path`: five level nodes joined by bars (done, done, current, locked, locked).
static func _path() -> Control:
	var card := HzWidgets.panel(HzTheme.card())
	var h := HzWidgets.hbox(0)
	card.add_child(h)
	var kinds := ["", "", "now", "lock", "lock"]
	var nums := ["۱", "۲", "۳", "۴", "۵"]
	for i in 5:
		h.add_child(_node(nums[i], kinds[i]))
		if i < 4:
			h.add_child(_bar())
	return card


static func _node(text: String, kind: String) -> Control:
	var n := HzWidgets.panel(HzTheme.node(kind))
	n.custom_minimum_size = Vector2(46, 46)
	n.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var ink := Color("5a2f05")
	if kind == "now":
		ink = Color("06330f")
	elif kind == "lock":
		ink = Color("d5dbf0")
	n.add_child(HzWidgets.label(text, 18, ink, HzTheme.W_BLACK))
	return n


static func _bar() -> Control:
	var m := MarginContainer.new()
	m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	m.add_theme_constant_override("margin_left", 2)
	m.add_theme_constant_override("margin_right", 2)
	var b := Panel.new()
	b.custom_minimum_size = Vector2(0, 6)
	b.add_theme_stylebox_override("panel", HzBox.solid(HzTheme.INK, 3.0))
	m.add_child(b)
	return m


## `.row`: rank bubble, name, cup, trophies (left to right).
static func _row(rank: String, who: String, trophies: String, kind := "", me := false) -> Control:
	var ink := Color("4a2604") if me else HzTheme.CREAM
	var p := HzWidgets.panel(HzTheme.row(me))
	var h := HzWidgets.hbox(10)
	p.add_child(h)
	h.add_child(_rank(rank, kind))
	var n := HzWidgets.label(who, 16, ink, HzTheme.W_BOLD, HORIZONTAL_ALIGNMENT_LEFT)
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(n)
	var cup := HzWidgets.icon("cup", 28.0)
	cup.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(cup)
	h.add_child(HzWidgets.label(trophies, 16, ink, HzTheme.W_BOLD))
	return p


static func _rank(text: String, kind: String) -> Control:
	var ink := HzTheme.CREAM
	match kind:
		"r1":
			ink = Color("5a2f05")
		"r2":
			ink = Color("2a3350")
		"r3":
			ink = Color("4a2204")
	var b := HzWidgets.panel(HzTheme.rank(kind))
	b.custom_minimum_size = Vector2(34, 34)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.add_child(HzWidgets.label(text, 16, ink, HzTheme.W_BLACK))
	return b
