class_name TrackArt
extends RefCounted
## Draws the ball channel from a tileable cross-section strip
## (assets/tracks/track_strip.png: asphalt rim | trench wall | channel | wall | rim). The strip is
## stretched across WIDTH and repeated along the path. The mesh is built once per track.
## draw_mesh has no anti-aliasing, so both outer edges get a thin anti-aliased
## line on top to hide the jagged mesh boundary. The line must have the colour
## of the field asphalt (= the strip's outer rim) so it blends in and is not seen.
## No drop shadow around the track: it showed up as a dark halo; the trench wall
## in the strip already gives the depth.

const TEX_PATH := "res://assets/tracks/track_strip.png"
## Whole strip (both rims + walls + channel). The channel itself is ~80% of it.
## Balls are Board.D = 48 apart, so keep this around 1.25x that (60-66).
const WIDTH := 62.0
## Field asphalt colour (sampled from the field image: 71, 74, 83), used for the smoothing line.
const EDGE_COL := Color("474a53")
const EDGE_W := 2.0

var tex: Texture2D
var mesh: ArrayMesh
var _left := PackedVector2Array()
var _right := PackedVector2Array()
var _n := -1
var _len := -1.0


func _init() -> void:
	if ResourceLoader.exists(TEX_PATH):
		tex = load(TEX_PATH)


func available() -> bool:
	return tex != null


func draw(ci: CanvasItem, track: Track) -> void:
	if tex == null or track.pts.size() < 2:
		return
	if mesh == null or _n != track.pts.size() or not is_equal_approx(_len, track.path_len):
		_build(track)
	ci.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	ci.draw_mesh(mesh, tex)
	ci.draw_polyline(_left, EDGE_COL, EDGE_W, true)
	ci.draw_polyline(_right, EDGE_COL, EDGE_W, true)


func _build(track: Track) -> void:
	var pts := track.pts
	var n := pts.size()
	var half := WIDTH * 0.5
	var tile_len := WIDTH * float(tex.get_width()) / float(tex.get_height())
	var verts := PackedVector2Array()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	_left = PackedVector2Array()
	_right = PackedVector2Array()
	var t := Vector2.RIGHT
	for i in range(n):
		var d := pts[mini(i + 1, n - 1)] - pts[maxi(i - 1, 0)]
		if d.length_squared() > 0.0001:
			t = d.normalized()
		var nrm := Vector2(-t.y, t.x) * half
		var u := track.cum[i] / tile_len
		verts.append(pts[i] - nrm)
		verts.append(pts[i] + nrm)
		_left.append(pts[i] - nrm)
		_right.append(pts[i] + nrm)
		uvs.append(Vector2(u, 0.003))
		uvs.append(Vector2(u, 0.997))
		if i > 0:
			var a := (i - 1) * 2
			idx.append_array([a, a + 1, a + 2, a + 1, a + 3, a + 2])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_INDEX] = idx
	mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_n = n
	_len = track.path_len
