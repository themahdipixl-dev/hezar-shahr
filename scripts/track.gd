class_name Track
extends RefCounted
## The path the chain travels on: a smoothed polyline with cumulative lengths.
## build() it from a level's control points, then ask pos_at(distance).

var pts := PackedVector2Array()
var cum := PackedFloat32Array()
var path_len := 0.0


func build(poly: PackedVector2Array, sub: int) -> void:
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
