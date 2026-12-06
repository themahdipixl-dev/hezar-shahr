class_name LevelStar
extends Control
## Level badge of the top bar: a five-pointed star with the level number on it.
## Over the dull star (Off_star.png) one point of the bright star (On_star.png) is drawn for every level
## finished since the last reward, so a full star = POINTS levels = one reward.
## Both pictures must be the same size with the star in the same place.
## Only draws: it does not give rewards or save progress.

const OFF_ART := "Off_star"
const ON_ART := "On_star"
const POINTS := 5                        ## points on the star = levels per reward
const SIZE_PX := 64.0                    ## badge size (design units)
const STAR_CENTER := Vector2(0.5, 0.55)  ## middle of the star inside the picture (fraction of width / height)
const REACH := 1.2                       ## length of a lit wedge (fraction of the badge size), long enough to cover the star
const ARC_STEPS := 4                     ## corners on the outer edge of a wedge
const NUMBER_SIZE := 20
const NUMBER_OUTLINE := Color("3a1466")  ## dark purple

var _off: Texture2D
var _on: Texture2D
var _lit := 0
var _label: Label


func _init() -> void:
	custom_minimum_size = Vector2(SIZE_PX, SIZE_PX)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_off = UiIcons.png(OFF_ART)
	_on = UiIcons.png(ON_ART)
	_label = UiWidgets.label("", NUMBER_SIZE, UiTheme.CREAM, HORIZONTAL_ALIGNMENT_CENTER, true, NUMBER_OUTLINE)
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.anchor_right = 1.0
	_label.anchor_top = STAR_CENTER.y - 0.5
	_label.anchor_bottom = STAR_CENTER.y + 0.5
	add_child(_label)


## Show the player's level. Lit points = levels finished in the current group of POINTS (level 6 = none, level 7 = one...).
func set_level(level: int) -> void:
	_label.text = UiTheme.fa(level)
	_lit = posmod(level - 1, POINTS)
	queue_redraw()


func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	if _off != null:
		draw_texture_rect(_off, Rect2(Vector2.ZERO, size), false)
	if _on == null:
		return
	for i in _lit:
		_draw_point(i)


## Bright star clipped to one slice (point 0 faces up, then clockwise).
func _draw_point(index: int) -> void:
	var c := size * STAR_CENTER
	var step := TAU / POINTS
	var mid := -PI * 0.5 + step * index
	var wedge := PackedVector2Array([c])
	for k in ARC_STEPS + 1:
		var a := mid - step * 0.5 + step * k / ARC_STEPS
		wedge.append(c + Vector2(cos(a), sin(a)) * size.x * REACH)
	var box := PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0.0), size, Vector2(0.0, size.y)])
	for raw in Geometry2D.intersect_polygons(wedge, box):
		var poly: PackedVector2Array = raw
		var uvs := PackedVector2Array()
		for p in poly:
			uvs.append(p / size)
		draw_polygon(poly, PackedColorArray([Color.WHITE]), uvs, _on)
