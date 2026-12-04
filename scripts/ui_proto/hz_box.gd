class_name HzBox
extends StyleBox
## Gradient "chunky 3D" box that reproduces the CSS used by the HTML prototype:
## vertical gradient face, inset top highlight, solid offset edge (`0 5px 0 colour`),
## soft drop shadow, optional ring and inner shadow. Drawn as 1px bands, so rounded
## corners keep an exact gradient. Needs no textures or shaders.
## Must not: know about screens, text or layout (content margins are set by HzTheme).

const STEP := 1.0

var stops: Array = []              ## [[offset 0..1, Color], ...] from top to bottom
var radius := 16.0                 ## corner radius (px)
var square_right := false          ## true: right corners are square (progress fill)
var edge_color := Color(0, 0, 0, 0)
var edge_h := 0.0                  ## `0 Npx 0 colour`; negative draws the edge above
var inset_color := Color(0, 0, 0, 0)
var inset_h := 2.0                 ## `inset 0 Npx 0 colour`
var inner_shadow := 0.0            ## alpha of the dark band under the top edge
var inner_shadow_h := 6.0
var drop_color := Color(0, 0, 0, 0)
var drop_blur := 0.0               ## CSS blur radius of the drop shadow
var drop_dy := 0.0
var ring_w := 0.0                  ## `0 0 0 Npx colour`
var ring_color := Color(0, 0, 0, 0)
var face_dy := 0.0                 ## face is drawn this far down (pressed button)

var _flat := StyleBoxFlat.new()


## Box with a gradient face. `stops` = [[0.0, top], [0.55, mid], [1.0, bottom]].
static func grad(face_stops: Array, corner: float) -> HzBox:
	var b := HzBox.new()
	b.stops = face_stops
	b.radius = corner
	return b


static func solid(color: Color, corner: float) -> HzBox:
	return grad([[0.0, color], [1.0, color]], corner)


func set_padding(l: float, t: float, r: float, b: float) -> HzBox:
	content_margin_left = l
	content_margin_top = t
	content_margin_right = r
	content_margin_bottom = b
	return self


func _get_draw_rect(rect: Rect2) -> Rect2:
	return rect.grow(maxf(ring_w, drop_blur) + absf(drop_dy) + absf(edge_h) + face_dy + 4.0)


func _draw(canvas: RID, rect: Rect2) -> void:
	var face := Rect2(rect.position + Vector2(0.0, face_dy), rect.size)
	var rad := minf(radius, minf(face.size.x, face.size.y) * 0.5)
	if drop_blur > 0.0 and drop_color.a > 0.0:
		_draw_drop(canvas, face, rad)
	if ring_w > 0.0:
		var rr := face.grow(ring_w)
		_fill(canvas, rr, rad + ring_w, func(_y: float) -> Color: return ring_color)
	if edge_h != 0.0:
		var er := Rect2(face.position + Vector2(0.0, edge_h), face.size)
		_fill(canvas, er, rad, func(_y: float) -> Color: return edge_color)
	_fill(canvas, face, rad, func(y: float) -> Color: return _color_at((y - face.position.y) / face.size.y))
	if inset_color.a > 0.0:
		_draw_inset(canvas, face, rad)
	if inner_shadow > 0.0:
		_fill(canvas, face, rad, func(y: float) -> Color:
			var k := 1.0 - (y - face.position.y) / inner_shadow_h
			return Color(0, 0, 0, inner_shadow * clampf(k, 0.0, 1.0)), face.position.y + inner_shadow_h)


func _draw_drop(canvas: RID, face: Rect2, rad: float) -> void:
	_flat.bg_color = Color(0, 0, 0, 0)
	_flat.set_corner_radius_all(int(rad))
	_flat.shadow_color = drop_color
	_flat.shadow_size = int(drop_blur * 0.75)
	_flat.shadow_offset = Vector2(0.0, drop_dy)
	_flat.draw(canvas, face)


func _color_at(t: float) -> Color:
	t = clampf(t, 0.0, 1.0)
	for i in range(1, stops.size()):
		var a: Array = stops[i - 1]
		var b: Array = stops[i]
		if t <= float(b[0]):
			var span := maxf(float(b[0]) - float(a[0]), 0.0001)
			return (a[1] as Color).lerp(b[1] as Color, (t - float(a[0])) / span)
	return (stops[stops.size() - 1] as Array)[1]


## Horizontal span [left, right] of a rounded rect at height y.
func _span(r: Rect2, rad: float, y: float) -> Vector2:
	var dy := 0.0
	if y < r.position.y + rad:
		dy = r.position.y + rad - y
	elif y > r.end.y - rad:
		dy = y - (r.end.y - rad)
	var ins := rad - sqrt(maxf(rad * rad - dy * dy, 0.0))
	var right_ins := 0.0 if square_right else ins
	return Vector2(r.position.x + ins, r.end.x - right_ins)


func _ys(r: Rect2, rad: float, extra_top := 0.0) -> PackedFloat32Array:
	var list: Array = [r.position.y, r.end.y]
	var k := STEP
	while k < rad + extra_top:
		list.append(r.position.y + k)
		list.append(r.end.y - k)
		k += STEP
	for s in stops:
		list.append(r.position.y + float(s[0]) * r.size.y)
	if extra_top > 0.0:
		list.append(r.position.y + extra_top)
	list.sort()
	var out := PackedFloat32Array()
	for y in list:
		if y < r.position.y - 0.001 or y > r.end.y + 0.001:
			continue
		if out.is_empty() or y - out[out.size() - 1] > 0.01:
			out.append(y)
	return out


## Fill a rounded rect with per-height colours (the callable returns the colour at y).
func _fill(canvas: RID, r: Rect2, rad: float, color_at: Callable, y_max := INF) -> void:
	var ys := _ys(r, rad)
	if y_max < r.end.y:
		var cut := PackedFloat32Array()
		for y in ys:
			if y < y_max - 0.01:
				cut.append(y)
		cut.append(y_max)
		ys = cut
	var pts := PackedVector2Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	for y in ys:
		var sp := _span(r, rad, y)
		var c: Color = color_at.call(y)
		pts.append(Vector2(sp.x, y))
		pts.append(Vector2(sp.y, y))
		cols.append(c)
		cols.append(c)
	for i in range(ys.size() - 1):
		var a := i * 2
		idx.append_array(PackedInt32Array([a, a + 1, a + 2, a + 1, a + 3, a + 2]))
	if idx.is_empty():
		return
	RenderingServer.canvas_item_add_triangle_array(canvas, idx, pts, cols)


## Top highlight: the face minus the face shifted down by inset_h.
func _draw_inset(canvas: RID, face: Rect2, rad: float) -> void:
	var inner := Rect2(face.position + Vector2(0.0, inset_h), face.size)
	var inner_top := inner.position.y
	var ys := _ys(face, rad, inset_h)
	var pts := PackedVector2Array()
	var idx := PackedInt32Array()
	for i in range(ys.size() - 1):
		var y0 := ys[i]
		var y1 := ys[i + 1]
		var o0 := _span(face, rad, y0)
		var o1 := _span(face, rad, y1)
		if (y0 + y1) * 0.5 < inner_top:
			_quad(pts, idx, o0.x, o0.y, o1.x, o1.y, y0, y1)
			continue
		var i0 := _span(inner, rad, maxf(y0, inner_top))
		var i1 := _span(inner, rad, maxf(y1, inner_top))
		_quad(pts, idx, o0.x, minf(maxf(i0.x, o0.x), o0.y), o1.x, minf(maxf(i1.x, o1.x), o1.y), y0, y1)
		_quad(pts, idx, maxf(minf(i0.y, o0.y), o0.x), o0.y, maxf(minf(i1.y, o1.y), o1.x), o1.y, y0, y1)
	if idx.is_empty():
		return
	var cols := PackedColorArray()
	cols.resize(pts.size())
	cols.fill(inset_color)
	RenderingServer.canvas_item_add_triangle_array(canvas, idx, pts, cols)


func _quad(pts: PackedVector2Array, idx: PackedInt32Array, l0: float, r0: float, l1: float, r1: float, y0: float, y1: float) -> void:
	if r0 - l0 <= 0.01 and r1 - l1 <= 0.01:
		return
	var a := pts.size()
	pts.append(Vector2(l0, y0))
	pts.append(Vector2(r0, y0))
	pts.append(Vector2(l1, y1))
	pts.append(Vector2(r1, y1))
	idx.append_array(PackedInt32Array([a, a + 1, a + 2, a + 1, a + 3, a + 2]))
