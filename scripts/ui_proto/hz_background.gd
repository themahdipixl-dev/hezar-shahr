class_name HzBackground
extends ColorRect
## `#app` background: radial gradient (120% x 60% ellipse from the top centre, #2f4bc0 -> lapis 45% ->
## lapis2) plus the faint diamond pattern (`#app::before`, 46px tiles, 7% white). One shader.
## Must not: know about content.

const TILE := 46.0
const CODE := """
shader_type canvas_item;
uniform vec2 box_size = vec2(430.0, 760.0);
const vec3 C0 = vec3(0.1843, 0.2941, 0.7529);
const vec3 C1 = vec3(0.1059, 0.1647, 0.4471);
const vec3 C2 = vec3(0.0627, 0.1020, 0.3020);
void fragment() {
	float d = length(vec2((UV.x - 0.5) / 1.2, UV.y / 0.6));
	vec3 c = d < 0.45 ? mix(C0, C1, d / 0.45) : mix(C1, C2, clamp((d - 0.45) / 0.55, 0.0, 1.0));
	vec2 p = fract(UV * box_size / 46.0) - 0.5;
	float a = degrees(atan(p.x, -p.y));
	float t = mod(a - 45.0 + 720.0, 90.0);
	c = mix(c, vec3(1.0), t < 45.0 ? 0.07 : 0.0);
	COLOR = vec4(c, 1.0);
}
"""

var _mat := ShaderMaterial.new()


func _init() -> void:
	var sh := Shader.new()
	sh.code = CODE
	_mat.shader = sh
	material = _mat
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(func() -> void: _mat.set_shader_parameter("box_size", size))
