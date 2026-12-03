class_name TrackEnds
extends RefCounted
## Street manholes at both ends of the ball track: balls come out of the start
## manhole and fall into the end manhole (the hole). Art: assets/tracks/manhole_start.png
## (open pit, lid pushed aside) and manhole_end.png (open pit). Balls shrink a little
## near each end so they look like they come out of / drop into the pit.
## Without the images, BoardRenderer keeps its old white circle.

const START_PATH := "res://assets/tracks/manhole_start.png"
const END_PATH := "res://assets/tracks/manhole_end.png"
## Drawn size in play-area units (track is 62 wide, balls are 48).
const SIZE := 96.0
## Distance from an end over which balls scale from 0.45 up to full size.
const FADE := 56.0

var start_tex: Texture2D
var end_tex: Texture2D


func _init() -> void:
	if ResourceLoader.exists(START_PATH):
		start_tex = load(START_PATH)
	if ResourceLoader.exists(END_PATH):
		end_tex = load(END_PATH)


func available() -> bool:
	return start_tex != null and end_tex != null


func draw(ci: CanvasItem, track: Track) -> void:
	if not available() or track.pts.size() < 2:
		return
	var half := Vector2(SIZE, SIZE) * 0.5
	ci.draw_texture_rect(start_tex, Rect2(track.pts[0] - half, Vector2(SIZE, SIZE)), false)
	ci.draw_texture_rect(end_tex, Rect2(track.pts[track.pts.size() - 1] - half, Vector2(SIZE, SIZE)), false)


## Ball scale for a ball at distance d along the path (1.0 when there is no art).
func ball_scale(track: Track, d: float) -> float:
	if not available():
		return 1.0
	var near := minf(maxf(d, 0.0), track.path_len - d)
	return lerpf(0.45, 1.0, clampf(near / FADE, 0.0, 1.0))
