extends Node2D
## Hezar Shahr - core gameplay (Zuma-style marble shooter).
## Everything is drawn in code so the prototype runs with zero art assets.
## The play area is a fixed 720x1280 "safe zone" centered on screen. The field
## image is drawn "cover" style behind it, so wider/taller screens (iPad, tall
## phones) show extra scenery instead of black bars.

const R := 24.0
const D := 48.0
const SHOT_SPEED := 1600.0
const SHOOTER_POS := Vector2(360, 1000)
const VIEW := Vector2(720, 1280)
const MIN_MATCH := 3
const BOMB_RADIUS := 130.0
const CHARGE_NEEDED := 100.0
const CHARGE_PER_BALL := 6.0
const HOLE_MARGIN := 20.0

# Field (background image). A level can override it with a "field" key.
const FIELD_DEFAULT := "res://assets/fields/Tehran_field.webp"
# Width of the field image in play-area units (bigger = more zoom).
# 1480 matches the reference screenshot: ~48.6% of the image width is visible.
const FIELD_WIDTH := 1480.0

enum State { MENU, PLAY, WIN, LOSE }

# Matte palette (no gloss). -1 = wild, -2 = bomb.
var palette: Array = [
	Color("E07A5F"), Color("E9C46A"), Color("6FA58F"),
	Color("5C84B1"), Color("9B7BA8"), Color("D98FA3"),
]
var cream := Color("F4EBDD")

var state: State = State.MENU
var levels: Array = []
var cards: Array = []
var level_idx := 0
var level: Dictionary = {}

# path
var pts := PackedVector2Array()
var cum := PackedFloat32Array()
var path_len := 0.0

# gameplay
var chain: Array = []  # head (most advanced) is index 0
var queue: Array = []
var shot = null
var cur_c := 0
var next_c := 0
var score := 0
var combo := 0
var card_idx := 0
var charges: Array = [0.0, 0.0, 0.0, 0.0]
var armed := ""
var slow_t := 0.0
var aim_target := Vector2(360, 400)
var effects: Array = []

# field background
var bg_node: Node2D
var field_tex: Texture2D = null
var field_cache := {}

# ui
var ui_layer: CanvasLayer
var root_ctrl: Control
var title_label: Label
var score_label: Label
var left_label: Label
var ability_btn: Button
var card_btns: Array = []
var overlay: Panel
var ov_title: Label
var ov_sub: Label
var ov_btn: Button


func _ready() -> void:
	randomize()
	# Camera keeps the 720x1280 play area centered; extra screen space shows scenery.
	var cam := Camera2D.new()
	cam.position = VIEW * 0.5
	add_child(cam)
	# Background node draws behind this node's own _draw(). Mipmaps keep the
	# big image smooth when it is scaled down.
	bg_node = Node2D.new()
	bg_node.show_behind_parent = true
	bg_node.modulate = Color.WHITE # never tint/darken the field image
	bg_node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	bg_node.draw.connect(_draw_field)
	add_child(bg_node)

	levels = LevelData.tehran()
	cards = Cards.list()
	level = levels[0]
	_load_field()
	_build_path(LevelData.path_for(level), level.sub)
	_build_ui()
	_select_card(0)
	get_viewport().size_changed.connect(_on_resize)
	_on_resize()
	_show_overlay("هزار شهر", "فصل ۱ — تهران", "شروع")


# ---------------------------------------------------------------- field / screen

func _visible_rect() -> Rect2:
	var vp := get_viewport_rect().size
	return Rect2(VIEW * 0.5 - vp * 0.5, vp)


func _to_world(p: Vector2) -> Vector2:
	return get_canvas_transform().affine_inverse() * p


func _on_resize() -> void:
	ui_layer.offset = (get_viewport_rect().size - VIEW) * 0.5
	bg_node.queue_redraw()


func _make_field_tex(path: String) -> Texture2D:
	if not ResourceLoader.exists(path):
		return null
	var src = load(path)
	if src == null:
		return null
	var img: Image = src.get_image()
	if img == null:
		return src
	if img.is_compressed():
		img.decompress()
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _load_field() -> void:
	var path: String = level.get("field", FIELD_DEFAULT)
	if not field_cache.has(path):
		field_cache[path] = _make_field_tex(path)
	field_tex = field_cache[path]
	if bg_node != null:
		bg_node.queue_redraw()


func _draw_field() -> void:
	if field_tex == null:
		return
	var area := _visible_rect()
	var ts := field_tex.get_size()
	# Fixed zoom (FIELD_WIDTH), but never smaller than needed to cover the screen.
	var s := maxf(FIELD_WIDTH / ts.x, maxf(area.size.x / ts.x, area.size.y / ts.y))
	var sz := ts * s
	bg_node.draw_texture_rect(field_tex, Rect2(VIEW * 0.5 - sz * 0.5, sz), false, Color.WHITE)


# ---------------------------------------------------------------- path

func _build_path(poly: PackedVector2Array, sub: int) -> void:
	pts = PackedVector2Array()
	cum = PackedFloat32Array()
	var n := poly.size()
	for i in range(n - 1):
		var p0 := poly[maxi(i - 1, 0)]
		var p1 := poly[i]
		var p2 := poly[i + 1]
		var p3 := poly[mini(i + 2, n - 1)]
		for s in range(sub):
			pts.append(p1.cubic_interpolate(p2, p0, p3, float(s) / sub))
	pts.append(poly[n - 1])
	cum.resize(pts.size())
	cum[0] = 0.0
	for i in range(1, pts.size()):
		cum[i] = cum[i - 1] + pts[i].distance_to(pts[i - 1])
	path_len = cum[cum.size() - 1]


func pos_at(d: float) -> Vector2:
	if d <= 0.0:
		return pts[0]
	if d >= path_len:
		return pts[pts.size() - 1]
	var lo := 0
	var hi := cum.size() - 1
	while hi - lo > 1:
		var mid := (lo + hi) >> 1
		if cum[mid] <= d:
			lo = mid
		else:
			hi = mid
	var seg := cum[hi] - cum[lo]
	var t := 0.0 if seg <= 0.0 else (d - cum[lo]) / seg
	return pts[lo].lerp(pts[hi], t)


func closest_d(p: Vector2) -> float:
	var best := INF
	var best_d := 0.0
	for i in range(pts.size()):
		var dd := pts[i].distance_squared_to(p)
		if dd < best:
			best = dd
			best_d = cum[i]
	return best_d


# ---------------------------------------------------------------- level flow

func start_level(i: int) -> void:
	level_idx = i
	level = levels[i]
	_load_field()
	_build_path(LevelData.path_for(level), level.sub)
	chain.clear()
	queue.clear()
	effects.clear()
	shot = null
	armed = ""
	slow_t = 0.0
	combo = 0
	charges = [0.0, 0.0, 0.0, 0.0]
	var prev := -1
	var run := 0
	for k in range(level.count):
		var c := randi() % int(level.colors)
		if prev >= 0 and randf() < 0.38:
			c = prev
		if c == prev and run >= 2:
			c = (c + 1 + randi() % (int(level.colors) - 1)) % int(level.colors)
		run = run + 1 if c == prev else 1
		prev = c
		queue.append(c)
	cur_c = randi() % int(level.colors)
	next_c = randi() % int(level.colors)
	state = State.PLAY
	overlay.hide()


func _check_end() -> void:
	if not chain.is_empty() and chain[0].d >= path_len - HOLE_MARGIN:
		state = State.LOSE
		_show_overlay("باختی!", "زنجیر به مرکز رسید", "دوباره")
	elif queue.is_empty() and chain.is_empty():
		state = State.WIN
		if level_idx + 1 < levels.size():
			_show_overlay("آفرین!", "امتیاز: %d" % score, "مرحله‌ی بعد")
		else:
			_show_overlay("فصل تهران تمام شد!", "امتیاز: %d" % score, "از اول")


# ---------------------------------------------------------------- chain logic

func _new_ball(c: int, d: float) -> Dictionary:
	return {"c": c, "d": d, "vis": d, "off": Vector2.ZERO, "gap": false}


func ball_pos(b: Dictionary) -> Vector2:
	return pos_at(b.vis) + b.off


func _m(c: int, ref: int) -> bool:
	return c == ref or c == -1 or ref == -1


func run_bounds(idx: int) -> Vector2i:
	var ref: int = chain[idx].c
	if ref == -1:
		for j in [idx - 1, idx + 1]:
			if j >= 0 and j < chain.size() and chain[j].c != -1:
				ref = chain[j].c
				break
	var lo := idx
	var hi := idx
	while lo - 1 >= 0 and not chain[lo].gap and _m(chain[lo - 1].c, ref):
		lo -= 1
	while hi + 1 < chain.size() and not chain[hi + 1].gap and _m(chain[hi + 1].c, ref):
		hi += 1
	return Vector2i(lo, hi)


func check_match(idx: int, span_to: int = -1) -> bool:
	var b := run_bounds(idx)
	if b.y - b.x + 1 >= MIN_MATCH and (span_to < 0 or b.y >= span_to):
		remove_run(b.x, b.y)
		return true
	return false


func remove_run(lo: int, hi: int) -> void:
	var n := hi - lo + 1
	for k in range(lo, hi + 1):
		effects.append({"p": ball_pos(chain[k]), "col": _col(chain[k].c), "t": 0.0})
	combo += 1
	score += n * 10 * combo
	charges[card_idx] = minf(CHARGE_NEEDED, charges[card_idx] + n * CHARGE_PER_BALL)
	chain = chain.slice(0, lo) + chain.slice(hi + 1)
	if lo > 0 and lo < chain.size():
		chain[lo].gap = true


func _update_chain(dt: float) -> void:
	var spd: float = level.speed
	if slow_t > 0.0:
		slow_t -= dt
		spd *= 0.25
	var has_gap := false
	for b in chain:
		if b.gap:
			has_gap = true
			break
	if has_gap:
		spd = maxf(spd, 300.0)
	elif not chain.is_empty() and chain[0].d < 220.0 and not queue.is_empty():
		spd = 420.0

	# feed new balls from the queue
	if not queue.is_empty():
		if chain.is_empty():
			chain.append(_new_ball(queue.pop_front(), 0.0))
		else:
			var tail: Dictionary = chain[chain.size() - 1]
			if tail.d >= D:
				var d0: float = tail.d - D
				var nb: Dictionary
				if d0 > 6.0:
					nb = _new_ball(queue.pop_front(), 0.0)
					nb.gap = true
				else:
					nb = _new_ball(queue.pop_front(), d0)
				chain.append(nb)

	if chain.is_empty():
		return
	chain[chain.size() - 1].d += spd * dt

	# push contiguous balls forward; detect gap closing
	var contact := -1
	for i in range(chain.size() - 2, -1, -1):
		var front: Dictionary = chain[i]
		var back: Dictionary = chain[i + 1]
		var dist: float = front.d - back.d
		if back.gap:
			if dist <= D + 1.0 and contact < 0:
				back.gap = false
				front.d = maxf(front.d, back.d + D)
				contact = i
		elif dist < D:
			front.d = back.d + D

	if contact >= 0 and _m(chain[contact].c, chain[contact + 1].c):
		check_match(contact, contact + 1)


# ---------------------------------------------------------------- shooting

func shoot(target: Vector2) -> void:
	if shot != null or state != State.PLAY:
		return
	var dir := (target - SHOOTER_POS).normalized()
	if dir.y > -0.15:
		dir = Vector2(signf(dir.x) * 0.98 if dir.x != 0.0 else 0.0, -0.15).normalized()
	var c := cur_c
	if armed == "bomb":
		c = -2
		armed = ""
	elif armed == "wild":
		c = -1
		armed = ""
	else:
		cur_c = next_c
		next_c = _pick_color()
	combo = 0
	shot = {"pos": SHOOTER_POS + dir * 50.0, "vel": dir * SHOT_SPEED, "c": c}


func _pick_color() -> int:
	var present := {}
	for b in chain:
		if b.c >= 0:
			present[b.c] = true
	for c in queue:
		present[c] = true
	var keys := present.keys()
	if keys.is_empty():
		return randi() % int(level.colors)
	return keys[randi() % keys.size()]


func swap_balls() -> void:
	var t := cur_c
	cur_c = next_c
	next_c = t


func _update_shot(dt: float) -> void:
	if shot == null:
		return
	shot.pos = shot.pos + shot.vel * dt
	var p: Vector2 = shot.pos
	if not _visible_rect().grow(60.0).has_point(p):
		shot = null
		return
	var best := -1
	var bd := INF
	for i in range(chain.size()):
		var b: Dictionary = chain[i]
		if b.d < -R:
			continue
		var dd := ball_pos(b).distance_to(p)
		if dd < bd:
			bd = dd
			best = i
	if best >= 0 and bd < D * 0.9:
		_on_hit(best)


func _on_hit(i: int) -> void:
	var s: Dictionary = shot
	shot = null
	if s.c == -2:
		_bomb(s.pos)
		return
	var b: Dictionary = chain[i]
	var ahead: bool = closest_d(s.pos) > b.d
	var idx: int
	var nd: float
	if ahead:
		idx = i
		nd = b.d + D
	else:
		idx = i + 1
		nd = b.d - D
	var nb := _new_ball(s.c, nd)
	nb.off = s.pos - pos_at(nd)
	if ahead and b.gap:
		nb.gap = true
		b.gap = false
	chain.insert(idx, nb)
	check_match(idx)


func _bomb(center: Vector2) -> void:
	effects.append({"p": center, "col": Color("E9C46A"), "t": 0.0, "big": true})
	var idxs: Array = []
	for i in range(chain.size()):
		if chain[i].d > -R and ball_pos(chain[i]).distance_to(center) <= BOMB_RADIUS:
			idxs.append(i)
	var k := idxs.size() - 1
	while k >= 0:
		var hi: int = idxs[k]
		var lo := hi
		while k - 1 >= 0 and idxs[k - 1] == lo - 1:
			k -= 1
			lo = idxs[k]
		remove_run(lo, hi)
		k -= 1


func activate_ability() -> void:
	if state != State.PLAY or charges[card_idx] < CHARGE_NEEDED:
		return
	match cards[card_idx].ability:
		"bomb":
			armed = "bomb"
		"wild":
			armed = "wild"
		"slow":
			slow_t = 6.0
		"rewind":
			for b in chain:
				b.d -= 220.0
	charges[card_idx] = 0.0


# ---------------------------------------------------------------- loop

func _process(dt: float) -> void:
	if state == State.PLAY:
		_update_chain(dt)
		_update_shot(dt)
		_check_end()
	for b in chain:
		b.vis = move_toward(b.vis, b.d, 700.0 * dt)
		b.off = b.off.lerp(Vector2.ZERO, minf(1.0, 14.0 * dt))
	for i in range(effects.size() - 1, -1, -1):
		effects[i].t += dt
		if effects[i].t > 0.4:
			effects.remove_at(i)
	queue_redraw()
	_refresh_ui()


func _unhandled_input(event: InputEvent) -> void:
	if state != State.PLAY:
		return
	if event is InputEventMouseMotion:
		aim_target = _to_world(event.position)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var wp := _to_world(event.position)
		aim_target = wp
		if wp.distance_to(SHOOTER_POS) < 50.0:
			swap_balls()
		else:
			shoot(wp)


# ---------------------------------------------------------------- drawing

func _col(c: int) -> Color:
	if c >= 0:
		return palette[c]
	if c == -1:
		return Color("CFC6B4")
	return Color("E07A5F")


func _draw_ball(p: Vector2, c: int, sc: float = 1.0) -> void:
	var r := R * sc
	if c == -2:
		draw_circle(p, r, Color("2E2A2B"))
		draw_arc(p, r * 0.7, 0.0, TAU, 24, Color("E07A5F"), 4.0 * sc)
		draw_circle(p + Vector2(0, -r * 0.15), r * 0.28, Color("E9C46A"))
		return
	if c == -1:
		draw_circle(p, r, Color("CFC6B4"))
		for k in range(3):
			var a := TAU * k / 3.0 - PI / 2.0
			draw_circle(p + Vector2(cos(a), sin(a)) * r * 0.5, r * 0.3, palette[k])
		return
	var col: Color = palette[c]
	draw_circle(p, r, col.darkened(0.28))
	draw_circle(p, r - 3.0 * sc, col)
	draw_arc(p, r * 0.5, 0.0, TAU, 24, col.darkened(0.14), 3.0 * sc)


func _draw() -> void:
	var bg: Color = level.bg
	if field_tex == null:
		# Fallback when the field image is missing: flat colour + Alborz silhouette.
		draw_rect(Rect2(-VIEW, VIEW * 3.0), bg)
		var mount := PackedVector2Array([
			Vector2(0, 930), Vector2(110, 850), Vector2(200, 905), Vector2(330, 790),
			Vector2(440, 900), Vector2(560, 830), Vector2(720, 910), Vector2(720, 1280), Vector2(0, 1280)])
		draw_colored_polygon(mount, bg.lightened(0.07))
		draw_rect(Rect2(0, 1040, VIEW.x, 240), bg.darkened(0.2))

	# track: a light, translucent lane so the field image stays bright
	# (no dark outline / dark fill on top of the picture).
	if pts.size() > 1:
		var track_col: Color = level.track
		var lane := track_col.lightened(0.6)
		draw_polyline(pts, Color(lane, 0.20), 60.0, true)
		var hole := pts[pts.size() - 1]
		draw_circle(hole, 46.0, Color(1, 1, 1, 0.16))
		draw_arc(hole, 46.0, 0.0, TAU, 32, Color(1, 1, 1, 0.55), 5.0)

	for b in chain:
		if b.d > -R:
			_draw_ball(ball_pos(b), b.c)

	# aim guide
	if state == State.PLAY:
		var dir := (aim_target - SHOOTER_POS).normalized()
		for k in range(1, 9):
			draw_circle(SHOOTER_POS + dir * (70.0 + k * 38.0), 3.0, Color(1, 1, 1, 0.22))

	# shooter
	var card_col: Color = cards[card_idx].color
	var aim := (aim_target - SHOOTER_POS).normalized()
	draw_line(SHOOTER_POS, SHOOTER_POS + aim * 62.0, card_col.darkened(0.35), 24.0)
	draw_circle(SHOOTER_POS, 50.0, card_col.darkened(0.3))
	draw_circle(SHOOTER_POS, 45.0, card_col)
	var shown := cur_c
	if armed == "bomb":
		shown = -2
	elif armed == "wild":
		shown = -1
	_draw_ball(SHOOTER_POS, shown)
	_draw_ball(SHOOTER_POS + Vector2(-92, 18), next_c, 0.62)

	if shot != null:
		_draw_ball(shot.pos, shot.c)

	for e in effects:
		var k: float = e.t / 0.4
		var col: Color = e.col
		col.a = 1.0 - k
		var rr: float = (BOMB_RADIUS * k) if e.has("big") else (R + 34.0 * k)
		draw_arc(e.p, rr, 0.0, TAU, 24, col, 5.0)


# ---------------------------------------------------------------- UI

func _flat(col: Color, selected: bool = false) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.set_corner_radius_all(22)
	if selected:
		s.set_border_width_all(5)
		s.border_color = cream
	return s


func _style_btn(btn: Button, col: Color, selected: bool = false) -> void:
	btn.add_theme_stylebox_override("normal", _flat(col, selected))
	btn.add_theme_stylebox_override("hover", _flat(col.lightened(0.06), selected))
	btn.add_theme_stylebox_override("pressed", _flat(col.darkened(0.1), selected))
	btn.add_theme_stylebox_override("disabled", _flat(col.darkened(0.45), selected))
	btn.add_theme_color_override("font_color", cream)
	btn.add_theme_color_override("font_disabled_color", cream.darkened(0.4))
	btn.add_theme_font_size_override("font_size", 26)


func _label(text: String, pos: Vector2, size: Vector2, fsize: int, align: HorizontalAlignment) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.size = size
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", fsize)
	l.add_theme_color_override("font_color", cream)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _build_ui() -> void:
	# The layer is shifted in _on_resize() so the 720x1280 UI stays centered.
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)
	root_ctrl = Control.new()
	root_ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(root_ctrl)
	# Optional Persian font: drop Vazirmatn.ttf into assets/fonts/
	if ResourceLoader.exists("res://assets/fonts/Vazirmatn.ttf"):
		var th := Theme.new()
		th.default_font = load("res://assets/fonts/Vazirmatn.ttf")
		root_ctrl.theme = th

	title_label = _label("", Vector2(360, 18), Vector2(340, 44), 30, HORIZONTAL_ALIGNMENT_RIGHT)
	score_label = _label("", Vector2(20, 18), Vector2(300, 44), 30, HORIZONTAL_ALIGNMENT_LEFT)
	left_label = _label("", Vector2(20, 60), Vector2(300, 36), 22, HORIZONTAL_ALIGNMENT_LEFT)
	root_ctrl.add_child(title_label)
	root_ctrl.add_child(score_label)
	root_ctrl.add_child(left_label)

	ability_btn = Button.new()
	ability_btn.position = Vector2(20, 1070)
	ability_btn.size = Vector2(680, 70)
	ability_btn.pressed.connect(activate_ability)
	root_ctrl.add_child(ability_btn)

	for i in range(cards.size()):
		var b := Button.new()
		b.position = Vector2(20 + i * 175, 1155)
		b.size = Vector2(165, 105)
		b.text = "%s\n%s" % [cards[i].name, cards[i].desc]
		b.add_theme_font_size_override("font_size", 22)
		b.pressed.connect(_select_card.bind(i))
		root_ctrl.add_child(b)
		card_btns.append(b)

	overlay = Panel.new()
	overlay.position = Vector2(60, 380)
	overlay.size = Vector2(600, 440)
	overlay.add_theme_stylebox_override("panel", _flat(Color(0.165, 0.145, 0.188, 0.72)))
	root_ctrl.add_child(overlay)
	ov_title = _label("", Vector2(0, 60), Vector2(600, 80), 54, HORIZONTAL_ALIGNMENT_CENTER)
	ov_sub = _label("", Vector2(0, 170), Vector2(600, 50), 30, HORIZONTAL_ALIGNMENT_CENTER)
	overlay.add_child(ov_title)
	overlay.add_child(ov_sub)
	ov_btn = Button.new()
	ov_btn.position = Vector2(150, 280)
	ov_btn.size = Vector2(300, 90)
	_style_btn(ov_btn, Color("B5543F"))
	ov_btn.add_theme_font_size_override("font_size", 34)
	ov_btn.pressed.connect(_on_overlay_button)
	overlay.add_child(ov_btn)


func _select_card(i: int) -> void:
	card_idx = i
	armed = ""
	for k in range(card_btns.size()):
		_style_btn(card_btns[k], cards[k].color, k == i)
		card_btns[k].add_theme_font_size_override("font_size", 22)


func _refresh_ui() -> void:
	title_label.text = "%s — مرحله %d/%d" % [level.name, level_idx + 1, levels.size()]
	score_label.text = "امتیاز: %d" % score
	left_label.text = "باقی‌مانده: %d" % (queue.size() + chain.size())
	var ch: float = charges[card_idx]
	var is_ready := ch >= CHARGE_NEEDED and state == State.PLAY
	ability_btn.disabled = not is_ready
	var cname: String = cards[card_idx].name
	if armed != "":
		ability_btn.text = "آماده‌ی شلیک!"
	else:
		ability_btn.text = "%s: %s (%d٪)" % [cname, cards[card_idx].desc, int(ch)]
	_style_btn(ability_btn, cards[card_idx].color)


func _show_overlay(title: String, sub: String, btn: String) -> void:
	ov_title.text = title
	ov_sub.text = sub
	ov_btn.text = btn
	overlay.show()


func _on_overlay_button() -> void:
	match state:
		State.MENU:
			score = 0
			start_level(0)
		State.LOSE:
			start_level(level_idx)
		State.WIN:
			if level_idx + 1 < levels.size():
				start_level(level_idx + 1)
			else:
				score = 0
				start_level(0)
