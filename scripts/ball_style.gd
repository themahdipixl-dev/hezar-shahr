class_name BallStyle
extends RefCounted
## Ball colours and how a ball is drawn. When real ball art arrives, replace
## draw_ball() here and nothing else needs to change.
## Colour ids: 0..5 = palette, -1 = wild, -2 = bomb.

const R := 24.0

# Matte palette (no gloss).
static var palette: Array = [
	Color("E07A5F"), Color("E9C46A"), Color("6FA58F"),
	Color("5C84B1"), Color("9B7BA8"), Color("D98FA3"),
]


static func color_of(c: int) -> Color:
	if c >= 0:
		return palette[c]
	if c == -1:
		return Color("CFC6B4")
	return Color("E07A5F")


static func draw_ball(ci: CanvasItem, p: Vector2, c: int, sc: float = 1.0) -> void:
	var r := R * sc
	if c == -2:
		ci.draw_circle(p, r, Color("2E2A2B"))
		ci.draw_arc(p, r * 0.7, 0.0, TAU, 24, Color("E07A5F"), 4.0 * sc)
		ci.draw_circle(p + Vector2(0, -r * 0.15), r * 0.28, Color("E9C46A"))
		return
	if c == -1:
		ci.draw_circle(p, r, Color("CFC6B4"))
		for k in range(3):
			var a := TAU * k / 3.0 - PI / 2.0
			ci.draw_circle(p + Vector2(cos(a), sin(a)) * r * 0.5, r * 0.3, palette[k])
		return
	var col: Color = palette[c]
	ci.draw_circle(p, r, col.darkened(0.28))
	ci.draw_circle(p, r - 3.0 * sc, col)
	ci.draw_arc(p, r * 0.5, 0.0, TAU, 24, col.darkened(0.14), 3.0 * sc)
