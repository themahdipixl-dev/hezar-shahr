class_name HomeDiorama
extends CenterContainer
## The painted city diorama in the middle of the home tab, with a soft ground shadow on the left (light comes from the right).
## The shadow comes from the base only (the lower part of the image), so towers and mountains do not throw shadows into the air.
## One image per city: `assets/ui/home/<city>_diorama.webp` (transparent, ~1024 px wide). A missing image hides it.
## Display only: no buttons, no game logic.

const ART_DIR := "res://assets/ui/home/"
const ART_SUFFIX := "_diorama.webp"
const HEIGHT := 320.0                        ## fixed height of the diorama (the width follows the image's aspect ratio)
const SHADOW_SHIFT := Vector2(0.10, 0.03)    ## how far the shadow moves, as a fraction of the image: x > 0 = to the left, y > 0 = down
const SHADOW_BLUR := 0.07                    ## softness of the shadow edge, as a fraction of the image
const SHADOW_COLOR := Color(0.03, 0.05, 0.2, 0.45)
const SHADOW_FROM := 0.38                    ## image height (0 top .. 1 bottom) where the base starts to cast a shadow
const SHADOW_FULL := 0.58                    ## image height from where the shadow is full strength (smooth fade between FROM and FULL)
const SHADOW_PAD := 0.3                      ## free room around the image for the shadow, as a fraction of the image
const SHADOW_SHADER := """
shader_type canvas_item;
uniform float ratio = 1.6;
uniform vec2 shift = vec2(0.1, 0.03);
uniform float blur = 0.07;
uniform float fade_from = 0.38;
uniform float fade_full = 0.58;
uniform vec4 tint : source_color = vec4(0.03, 0.05, 0.2, 0.45);
void fragment() {
	vec2 uv = (UV - 0.5) * ratio + 0.5 + shift;
	float a = 0.0;
	float w = 0.0;
	for (int k = 0; k < 81; k++) {
		vec2 o = vec2(0.0);
		float wt = 3.0;
		if (k > 0) {
			int j = k - 1;
			float ang = float(j % 16) * 0.3927;
			o = vec2(cos(ang), sin(ang)) * blur * float(j / 16 + 1) / 5.0;
			wt = 1.0;
		}
		vec2 p = uv + o;
		float inside = step(0.0, p.x) * step(p.x, 1.0) * step(0.0, p.y) * step(p.y, 1.0);
		float base = smoothstep(fade_from, fade_full, p.y);
		a += texture(TEXTURE, p).a * inside * base * wt;
		w += wt;
	}
	COLOR = vec4(tint.rgb, tint.a * a / w);
}
"""


func _init(city: String = "tehran") -> void:
	var path := art_path(city)
	if not ResourceLoader.exists(path):
		visible = false
		return
	var tex: Texture2D = load(path)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(0, HEIGHT)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var art_size := Vector2(HEIGHT * tex.get_width() / tex.get_height(), HEIGHT)
	var art := _make_image(tex, art_size)
	add_child(art)
	art.add_child(_make_shadow(tex, art_size))


## Image path of a city's diorama (`tehran` -> `res://assets/ui/home/tehran_diorama.webp`).
static func art_path(city: String) -> String:
	return ART_DIR + city + ART_SUFFIX


func _make_image(tex: Texture2D, art_size: Vector2) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.custom_minimum_size = art_size
	return r


## Blurred, shifted dark copy of the image's base drawn behind it. Its rect is SHADOW_PAD bigger on every side so the blur is not cut off.
func _make_shadow(tex: Texture2D, art_size: Vector2) -> TextureRect:
	var s := _make_image(tex, Vector2.ZERO)
	s.show_behind_parent = true
	s.set_anchors_preset(Control.PRESET_FULL_RECT)
	var pad := art_size * SHADOW_PAD
	s.offset_left = -pad.x
	s.offset_top = -pad.y
	s.offset_right = pad.x
	s.offset_bottom = pad.y
	var sh := Shader.new()
	sh.code = SHADOW_SHADER
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("ratio", 1.0 + 2.0 * SHADOW_PAD)
	m.set_shader_parameter("shift", SHADOW_SHIFT)
	m.set_shader_parameter("blur", SHADOW_BLUR)
	m.set_shader_parameter("fade_from", SHADOW_FROM)
	m.set_shader_parameter("fade_full", SHADOW_FULL)
	m.set_shader_parameter("tint", SHADOW_COLOR)
	s.material = m
	return s
