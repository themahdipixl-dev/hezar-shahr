class_name PillStyle
extends StyleBox
## Capsule background of the top bar: the SVG `pill_bg.svg` (stylized 3D: bevelled rim, glossy top, thick dark bottom edge, same look as `nav_bg.svg`), a rectangle with rounded corners (radius 9).
## Drawn in three slices: both ends (with the corners) keep their size, only the middle stretches in width (the height is always stretched to the box).
## Only draws a background: no content margins (UiTheme.pill() sets them), no text, no icons.

const ART := "pill_bg"      ## assets/ui/icons/pill_bg.svg
const PX_PER_UNIT := 2.0   ## the SVG is drawn at 2 texture pixels per design unit (it is 128 px wide for crispness)
const CAP_UNITS := 10.0    ## width of each end with the corner (design units), never stretched; must cover the whole corner (corner radius 9 in the SVG)

var _tex: Texture2D


func _init() -> void:
	_tex = UiIcons.tex(ART)


## False when the SVG is missing (UiTheme.pill() then falls back to a flat box).
func has_art() -> bool:
	return _tex != null


func _draw(to_canvas_item: RID, rect: Rect2) -> void:
	if _tex == null or rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return
	var rid := _tex.get_rid()
	var th := float(_tex.get_height())
	var tw := float(_tex.get_width())
	var cap_px := CAP_UNITS * PX_PER_UNIT
	var cap := minf(CAP_UNITS, rect.size.x * 0.5)
	var x := rect.position.x
	var y := rect.position.y
	var h := rect.size.y
	RenderingServer.canvas_item_add_texture_rect_region(to_canvas_item, Rect2(x, y, cap, h), rid, Rect2(0.0, 0.0, cap_px, th))
	var mid := rect.size.x - cap * 2.0
	if mid > 0.0:
		RenderingServer.canvas_item_add_texture_rect_region(to_canvas_item, Rect2(x + cap, y, mid, h), rid, Rect2(cap_px, 0.0, tw - cap_px * 2.0, th))
	RenderingServer.canvas_item_add_texture_rect_region(to_canvas_item, Rect2(x + rect.size.x - cap, y, cap, h), rid, Rect2(tw - cap_px, 0.0, cap_px, th))
