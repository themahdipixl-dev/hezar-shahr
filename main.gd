extends Node2D
## Hezar Shahr - minimal marble shooter prototype (Godot 4.x)
## Tap/click to shoot. Tap the shooter to swap balls.

const R := 28.0
const D := R * 2.0
const TOTAL_BALLS := 50
const BASE_SPEED := 30.0
const RUSH_SPEED := 260.0
const CATCHUP := 700.0
const SHOT_SPEED := 1500.0
const SHOOTER_POS := Vector2(360, 1060)

# Matte palette: terracotta, saffron, turquoise, lapis, olive
var palette: Array[Color] = [
	Color("#c8553d"), Color("#e0a458"), Color("#3a8f8c"),
	Color("#3d5a80"), Color("#8a9a5b"),
]
var bg_color := Color("#efe6d8")
var track_color := Color("#d9ccb6")
var ink := Color("#5b4a3a")
var field_tex: Texture2D = preload("res://assets/fields/Tehran_field.webp")


class Ball:
	var color: int
	var d: float
	var off := Vector2.ZERO

	func _init(c: int, dist: float) -> void:
		color = c
		d = dist


var pts := PackedVector2Array()
var cum := PackedFloat32Array()
var path_len := 0.0

var chain: Array[Ball] = []
var front_d := 0.0
var spawn_left := TOTAL_BALLS
var score := 0
var state := "play" # play | win | lose

var cur_color := 0
var next_color := 0
var shot_active := false
var shot_pos := Vector2.ZERO
var shot_dir := Vector2.UP
var shot_color := 0


func _ready() -> void:
	randomize()
	_build_path()
	_new_game()


func _new_game() -> void:
	chain.clear()
	front_d = 0.0
	spawn_left = TOTAL_BALLS
	score = 0
	state = "play"
	shot_active = false
	cur_color = randi() % palette.size()
	next_color = randi() % palette.size()


# ---------- Path ----------
func _build_path() -> void:
	var wp: Array[Vector2] = [
		Vector2(-60, 150), Vector2(200, 150), Vector2(560, 150), Vector2(640, 200),
		Vector2(640, 320), Vector2(560, 370), Vector2(200, 370), Vector2(100, 420),
		Vector2(100, 540), Vector2(200, 590), Vector2(560, 590), Vector2(640, 640),
		Vector2(640, 740), Vector2(570, 800), Vector2(360, 820),
	]
	pts.clear()
	cum.clear()
	var n := wp.size()
	for i in n - 1:
		var p0 := wp[maxi(i - 1, 0)]
		var p1 := wp[i]
		var p2 := wp[i + 1]
		var p3 := wp[mini(i + 2, n - 1)]
		for s in 24:
			pts.append(p1.cubic_interpolate(p2, p0, p3, s / 24.0))
	pts.append(wp[n - 1])
	var acc := 0.0
	cum.append(0.0)
	for i in range(1, pts.size()):
		acc += pts[i].distance_to(pts[i - 1])
		cum.append(acc)
	path_len = acc


func pos_at(dist: float) -> Vector2:
	if dist <= 0.0:
		return pts[0] + (pts[1] - pts[0]).normalized() * dist
	if dist >= path_len:
		return pts[pts.size() - 1]
	var lo := 0
	var hi := cum.size() - 1
	while hi - lo > 1:
		var mid := (lo + hi) >> 1
		if cum[mid] <= dist:
			lo = mid
		else:
			hi = mid
	var seg := cum[hi] - cum[lo]
	var t := (dist - cum[lo]) / seg if seg > 0.0 else 0.0
	return pts[lo].lerp(pts[hi], t)


# ---------- Game loop ----------
func _process(delta: float) -> void:
	if state == "play":
		_update_chain(delta)
		_update_shot(delta)
	queue_redraw()


func _update_chain(delta: float) -> void:
	var speed := RUSH_SPEED if spawn_left > TOTAL_BALLS - 14 else BASE_SPEED
	front_d += speed * delta
	while spawn_left > 0 and front_d - chain.size() * D >= 0.0:
		chain.append(Ball.new(randi() % palette.size(), front_d - chain.size() * D))
		spawn_left -= 1
	for i in chain.size():
		var b := chain[i]
		b.d = move_toward(b.d, front_d - i * D, CATCHUP * delta)
		b.off = b.off.lerp(Vector2.ZERO, minf(1.0, 12.0 * delta))
	if chain.is_empty() and spawn_left == 0:
		state = "win"
	elif not chain.is_empty() and front_d >= path_len:
		state = "lose"


func _update_shot(delta: float) -> void:
	if not shot_active:
		return
	shot_pos += shot_dir * SHOT_SPEED * delta
	if shot_pos.x < -100 or shot_pos.x > 820 or shot_pos.y < -100 or shot_pos.y > 1380:
		shot_active = false
		return
	var best := -1
	var best_dist := D * 0.9
	for i in chain.size():
		var dd := shot_pos.distance_to(pos_at(chain[i].d))
		if dd < best_dist:
			best_dist = dd
			best = i
	if best >= 0:
		_insert_shot(best)


func _insert_shot(i: int) -> void:
	var hit := chain[i]
	var ahead := pos_at(hit.d + D)
	var behind := pos_at(hit.d - D)
	var k := i if shot_pos.distance_to(ahead) < shot_pos.distance_to(behind) else i + 1
	var nb := Ball.new(shot_color, hit.d)
	nb.off = shot_pos - pos_at(nb.d)
	chain.insert(k, nb)
	front_d += D # balls ahead of the insertion get pushed forward
	shot_active = false
	_check_matches(k)


func _check_matches(k: int) -> void:
	var c := chain[k].color
	var a := k
	var b := k
	while a > 0 and chain[a - 1].color == c:
		a -= 1
	while b < chain.size() - 1 and chain[b + 1].color == c:
		b += 1
	var cnt := b - a + 1
	if cnt >= 3:
		for i in cnt:
			chain.remove_at(a)
		score += cnt * 10 + (cnt - 3) * 10
		if a == 0:
			front_d -= cnt * D


func _pick_color() -> int:
	if chain.is_empty():
		return randi() % palette.size()
	return chain.pick_random().color


# ---------- Input ----------
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if state != "play":
			_new_game()
			return
		var p := get_global_mouse_position()
		if p.distance_to(SHOOTER_POS) < 70.0:
			var tmp := cur_color
			cur_color = next_color
			next_color = tmp
		elif not shot_active:
			shot_dir = (p - SHOOTER_POS).normalized()
			shot_pos = SHOOTER_POS + shot_dir * 46.0
			shot_color = cur_color
			shot_active = true
			cur_color = next_color
			next_color = _pick_color()


# ---------- Drawing ----------
func _draw_ball(p: Vector2, c: int, scale_f := 1.0) -> void:
	var col := palette[c]
	var r := R * scale_f
	draw_circle(p, r, col.darkened(0.22))
	draw_circle(p, r - 4.0 * scale_f, col)
	draw_circle(p + Vector2(-5, -6) * scale_f, r * 0.45, col.lightened(0.10))


func _draw() -> void:
	draw_texture_rect(field_tex, Rect2(Vector2.ZERO, Vector2(720, 1280)), false)
	draw_polyline(pts, track_color, D + 16.0, true)
	var end_p := pts[pts.size() - 1]
	draw_circle(end_p, 44.0, Color("#8c7b64"))
	draw_circle(end_p, 30.0, Color("#4a3d30"))

	for i in range(chain.size() - 1, -1, -1):
		var b := chain[i]
		_draw_ball(pos_at(b.d) + b.off, b.color)

	# shooter
	var aim := (get_global_mouse_position() - SHOOTER_POS).normalized()
	if aim == Vector2.ZERO:
		aim = Vector2.UP
	if state == "play":
		draw_dashed_line(SHOOTER_POS, SHOOTER_POS + aim * 520.0, Color(0, 0, 0, 0.14), 3.0, 12.0)
	draw_line(SHOOTER_POS, SHOOTER_POS + aim * 74.0, ink, 34.0, true)
	draw_circle(SHOOTER_POS, 54.0, ink)
	draw_circle(SHOOTER_POS, 40.0, ink.lightened(0.12))
	_draw_ball(SHOOTER_POS + aim * 30.0, cur_color, 0.85)
	_draw_ball(SHOOTER_POS + Vector2(-92, 34), next_color, 0.55)

	if shot_active:
		_draw_ball(shot_pos, shot_color)

	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(30, 70), "HEZAR SHAHR", HORIZONTAL_ALIGNMENT_LEFT, -1, 40, ink)
	draw_string(font, Vector2(30, 112), "Score: %d" % score, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, ink)
	if state != "play":
		draw_rect(Rect2(Vector2.ZERO, Vector2(720, 1280)), Color(bg_color, 0.8))
		var msg := "CITY SAVED!" if state == "win" else "THE CITY FELL"
		draw_string(font, Vector2(0, 600), msg, HORIZONTAL_ALIGNMENT_CENTER, 720, 72, ink)
		draw_string(font, Vector2(0, 670), "Tap to restart", HORIZONTAL_ALIGNMENT_CENTER, 720, 34, ink)
