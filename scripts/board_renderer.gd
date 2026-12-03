class_name BoardRenderer
extends RefCounted
## Draws the play area on the Game node: fallback backdrop, track lane, balls,
## aim guide, shooter and effects. Reads Board/Track, changes nothing.
## Swap the placeholder shapes here for real art as it gets made.

const VIEW := FieldBackground.VIEW
const SHOOTER_POS := Board.SHOOTER_POS

var board: Board
var track: Track
var art := TrackArt.new()
var ends := TrackEnds.new()


func _init(p_board: Board, p_track: Track) -> void:
	board = p_board
	track = p_track


## Call from the Game node's _draw(). has_field: a field image is available.
func draw(ci: CanvasItem, level: Dictionary, playing: bool, has_field: bool) -> void:
	var bg: Color = level.bg
	if not has_field:
		# Fallback when the field image is missing: flat colour + Alborz silhouette.
		ci.draw_rect(Rect2(-VIEW, VIEW * 3.0), bg)
		var mount := PackedVector2Array([
			Vector2(0, 930), Vector2(110, 850), Vector2(200, 905), Vector2(330, 790),
			Vector2(440, 900), Vector2(560, 830), Vector2(720, 910), Vector2(720, 1280), Vector2(0, 1280)])
		ci.draw_colored_polygon(mount, bg.lightened(0.07))
		ci.draw_rect(Rect2(0, 1040, VIEW.x, 240), bg.darkened(0.2))

	# track: tiled channel art (TrackArt); falls back to a light translucent lane
	# when the strip image is missing. Both ends get a well (TrackEnds); the start
	# lid is drawn after the balls so balls come out from under it.
	if track.pts.size() > 1:
		var hole := track.pts[track.pts.size() - 1]
		if art.available():
			art.draw(ci, track)
		else:
			var track_col: Color = level.track
			var lane := track_col.lightened(0.6)
			ci.draw_polyline(track.pts, Color(lane, 0.20), 60.0, true)
		if ends.available():
			ends.draw(ci, track)
		else:
			ci.draw_circle(hole, 46.0, Color(1, 1, 1, 0.16))
			ci.draw_arc(hole, 46.0, 0.0, TAU, 32, Color(1, 1, 1, 0.55), 5.0)

	for b in board.chain:
		if b.d > -Board.R:
			BallStyle.draw_ball(ci, board.ball_pos(b), b.c, ends.ball_scale(track, b.vis))

	# start lid on top of the balls
	if track.pts.size() > 1:
		ends.draw_lid(ci, track)

	# aim guide
	if playing:
		var dir := (board.aim_target - SHOOTER_POS).normalized()
		for k in range(1, 9):
			ci.draw_circle(SHOOTER_POS + dir * (70.0 + k * 38.0), 3.0, Color(1, 1, 1, 0.22))

	# shooter
	var card_col: Color = board.cards[board.card_idx].color
	var aim := (board.aim_target - SHOOTER_POS).normalized()
	ci.draw_line(SHOOTER_POS, SHOOTER_POS + aim * 62.0, card_col.darkened(0.35), 24.0)
	ci.draw_circle(SHOOTER_POS, 50.0, card_col.darkened(0.3))
	ci.draw_circle(SHOOTER_POS, 45.0, card_col)
	var shown := board.cur_c
	if board.armed == "bomb":
		shown = -2
	elif board.armed == "wild":
		shown = -1
	BallStyle.draw_ball(ci, SHOOTER_POS, shown)
	BallStyle.draw_ball(ci, SHOOTER_POS + Vector2(-92, 18), board.next_c, 0.62)

	if board.shot != null:
		BallStyle.draw_ball(ci, board.shot.pos, board.shot.c)

	for e in board.effects:
		var k: float = e.t / 0.4
		var col: Color = e.col
		col.a = 1.0 - k
		var rr: float = (Board.BOMB_RADIUS * k) if e.has("big") else (Board.R + 34.0 * k)
		ci.draw_arc(e.p, rr, 0.0, TAU, 24, col, 5.0)
