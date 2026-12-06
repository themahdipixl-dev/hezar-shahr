class_name LevelStar
extends Control
## Star icon for the level capsule of the top bar, made from one picture only (On_star.png).
## The whole star is drawn first in a washed-out, slightly cool colour (same brightness, not darker; made by a shader),
## then one point in the real colours is drawn over it for every level finished since the last reward,
## so a full star = POINTS levels = one reward.
## Only draws: no number (the capsule shows it), no rewards, no progress saving. Its size comes from the caller (TopBar.ICON_PX).

const ART := "On_star"
const POINTS := 5                        ## points on the star = levels per reward
const STAR_CENTER := Vector2(0.5, 0.55)  ## middle of the star inside the picture (fraction of width / height)
const REACH := 1.2                       ## length of a lit wedge (fraction of the icon size), long enough to cover the star
const ARC_STEPS := 4                     ## corners on the outer edge of a wedge
const OFF_DESATURATE := 0.8              ## unlit star: 0 = real colours, 1 = grey
const OFF_TINT := Color(0.9, 0.95, 1.1)  ## unlit star: colour multiplier (a value above 1 lifts a channel, so it is not darker)
const OFF_SHADER := """
shader_type canvas_item;
uniform float desaturate = 0.8;
uniform vec3 tint = vec3(1.0);
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec3 grey = vec3(dot(c.rgb, vec3(0.299, 0.587, 0.114)));
	COLOR = vec4(mix(c.rgb, grey, desaturate) * tint, c.a);
}
"""

static var _off_mat: ShaderMaterial

var _art: Texture2D
var _lit := 0


func _init(px: float) -> void:
	custom_minimum_size = Vector2(px, px)
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_art = UiIcons.png(ART)
	var off := TextureRect.new()
	off.texture = _art
	off.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	off.stretch_mode = TextureRect.STRETCH_SCALE
	off.mouse_filter = Control.MOUSE_FILTER_IGNORE
	off.show_behind_parent = true
	off.material = _off_material()
	off.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(off)


## Lit points = levels finished in the current group of POINTS (level 6 = none, level 7 = one...).
func set_level(level: int) -> void:
	_lit = posmod(level - 1, POINTS)
	queue_redraw()


func _draw() -> void:
	if _art == null or size.x <= 0.0 or size.y <= 0.0:
		return
	for i in _lit:
		_draw_point(i)


## Real-colour star clipped to one slice (point 0 faces up, then clockwise).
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
		draw_polygon(poly, PackedColorArray([Color.WHITE]), uvs, _art)


static func _off_material() -> ShaderMaterial:
	if _off_mat == null:
		var sh := Shader.new()
		sh.code = OFF_SHADER
		_off_mat = ShaderMaterial.new()
		_off_mat.shader = sh
		_off_mat.set_shader_parameter("desaturate", OFF_DESATURATE)
		_off_mat.set_shader_parameter("tint", Vector3(OFF_TINT.r, OFF_TINT.g, OFF_TINT.b))
	return _off_mat
