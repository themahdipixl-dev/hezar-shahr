class_name Board
extends RefCounted
## Gameplay rules and state (Zuma-style): chain, queue, shooting, matching,
## abilities, score. No drawing and no UI here: BoardRenderer reads this state
## and game.gd drives it.

const R := BallStyle.R
const D := 48.0
const SHOT_SPEED := 1600.0
const SHOOTER_POS := Vector2(360, 1000)
const MIN_MATCH := 3
const BOMB_RADIUS := 130.0
const CHARGE_NEEDED := 100.0
const CHARGE_PER_BALL := 6.0
const HOLE_MARGIN := 20.0

var track: Track
var cards: Array
var level: Dictionary = {}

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


func _init(p_track: Track, p_cards: Array) -> void:
	track = p_track
	cards = p_cards


# ---------------------------------------------------------------- level start / end

func start(p_level: Dictionary) -> void:
	level = p_level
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


func reached_hole() -> bool:
	return not chain.is_empty() and chain[0].d >= track.path_len - HOLE_MARGIN


func is_cleared() -> bool:
	return queue.is_empty() and chain.is_empty()


func balls_left() -> int:
	return queue.size() + chain.size()


func select_card(i: int) -> void:
	card_idx = i
	armed = ""


# ---------------------------------------------------------------- chain logic

func _new_ball(c: int, d: float) -> Dictionary:
	return {"c": c, "d": d, "vis": d, "off": Vector2.ZERO, "gap": false}


func ball_pos(b: Dictionary) -> Vector2:
	return track.pos_at(b.vis) + b.off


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
		effects.append({"p": ball_pos(chain[k]), "col": BallStyle.color_of(chain[k].c), "t": 0.0})
	combo += 1
	score += n * 10 * combo
	charges[card_idx] = minf(CHARGE_NEEDED, charges[card_idx] + n * CHARGE_PER_BALL)
	chain = chain.slice(0, lo) + chain.slice(hi + 1)
	if lo > 0 and lo < chain.size():
		chain[lo].gap = true


func update_chain(dt: float) -> void:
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


## Smooth the drawn positions toward the logical ones and age the effects.
func animate(dt: float) -> void:
	for b in chain:
		b.vis = move_toward(b.vis, b.d, 700.0 * dt)
		b.off = b.off.lerp(Vector2.ZERO, minf(1.0, 14.0 * dt))
	for i in range(effects.size() - 1, -1, -1):
		effects[i].t += dt
		if effects[i].t > 0.4:
			effects.remove_at(i)


# ---------------------------------------------------------------- shooting

func shoot(target: Vector2) -> void:
	if shot != null:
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


## bounds: world-space rect; a shot that leaves it is discarded.
func update_shot(dt: float, bounds: Rect2) -> void:
	if shot == null:
		return
	shot.pos = shot.pos + shot.vel * dt
	var p: Vector2 = shot.pos
	if not bounds.has_point(p):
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
	var ahead: bool = track.closest_d(s.pos) > b.d
	var idx: int
	var nd: float
	if ahead:
		idx = i
		nd = b.d + D
	else:
		idx = i + 1
		nd = b.d - D
	var nb := _new_ball(s.c, nd)
	nb.off = s.pos - track.pos_at(nd)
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
	if charges[card_idx] < CHARGE_NEEDED:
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
