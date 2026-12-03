class_name TrackEnds
extends RefCounted
## Wells at both ends of the ball track, plus a loose lid over the start well.
## Art (assets/tracks/):
##   manhole_end.png  open pit, drawn at BOTH ends (start and the hole)
##   manhole_lid.png  lid, drawn ON TOP of the balls at the start only, pushed back
##                    along the path so balls come out from under it (optional)
## manhole_start.png is not used any more.
## Balls shrink a little near each end so they look like they come out of / drop into the pit.
## Without the well image, BoardRenderer keeps its old white circle.

const WELL_PATH := "res://assets/tracks/manhole_end.png"
const LID_PATH := "res://assets/tracks/manhole_lid.png"
## Drawn sizes in play-area units (track is 62 wide, balls are 48).
const SIZE := 96.0
const LID_SIZE := 76.0
## How far the lid sits behind the start point, against the path direction.
const LID_BACK := 16.0
## Distance from an end over which balls scale from 0.45 up to full size.
const FADE := 56.0

var well_tex: Texture2D
var lid_tex: Texture2D


func _init() -> void:
	if ResourceLoader.exists(WELL_PATH):
		well_tex = load(WELL_PATH)
	if ResourceLoader.exists(LID_PATH):
		lid_tex = load(LID_PATH)


func available() -> bool:
	return well_tex != null


## Wells at both ends. Call before the balls.
func draw(ci: CanvasItem, track: Track) -> void:
	if not available() or track.pts.size() < 2:
		return
	var half := Vector2(SIZE, SIZE) * 0.5
	ci.draw_texture_rect(well_tex, Rect2(track.pts[0] - half, Vector2(SIZE, SIZE)), false)
	ci.draw_texture_rect(well_tex, Rect2(track.pts[track.pts.size() - 1] - half, Vector2(SIZE, SIZE)), false)


## Lid over the start well. Call AFTER the balls so they come out from under it.
func draw_lid(ci: CanvasItem, track: Track) -> void:
	if lid_tex == null or track.pts.size() < 2:
		return
	var ahead := track.pts[mini(3, track.pts.size() - 1)]
	var dir := (ahead - track.pts[0]).normalized()
	var c := track.pts[0] - dir * LID_BACK
	var half := Vector2(LID_SIZE, LID_SIZE) * 0.5
	ci.draw_texture_rect(lid_tex, Rect2(c - half, Vector2(LID_SIZE, LID_SIZE)), false)


## Ball scale for a ball at distance d along the path (1.0 when there is no art).
func ball_scale(track: Track, d: float) -> float:
	if not available():
		return 1.0
	var near := minf(maxf(d, 0.0), track.path_len - d)
	return lerpf(0.45, 1.0, clampf(near / FADE, 0.0, 1.0))
