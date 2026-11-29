extends Node2D
## The alien mothership looming over the city, drawn in code at pixel scale.
## Purely decorative: it bobs slowly and its running lights blink.

@export var hull_width := 220
@export var hull_height := 26
@export var bob_height := 2.0
@export var bob_speed := 0.8
@export var blink_speed := 3.0

const HULL := Color("5b5470")       # metal, lighter than the night sky
const HULL_UNDER := Color("2e2840") # shadowed underside
const HULL_EDGE := Color("a49cbc")  # rim highlight
const DOME := Color("6b5a96")
const DOME_GLASS := Color("9ff0c8")
const LIGHT_ON := Color("ff4fd8")
const LIGHT_OFF := Color("5a2a5a")
const GLOW := Color(0.55, 1.0, 0.75, 0.10)

var _time := 0.0
var _base_y := 0.0


func _ready() -> void:
	_base_y = position.y


func _process(delta: float) -> void:
	_time += delta
	position.y = roundf(_base_y + sin(_time * bob_speed) * bob_height)
	queue_redraw()


func _draw() -> void:
	var w := hull_width
	var h := hull_height
	var half_w := w / 2

	# Faint tractor-beam glow under the ship.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-18, h / 2), Vector2(18, h / 2),
		Vector2(60, h / 2 + 70), Vector2(-60, h / 2 + 70)]), GLOW)

	# Dome on top, with a lit window band.
	_draw_pixel_ellipse(Vector2(0, -h / 2), w / 4, h / 2, DOME)
	draw_rect(Rect2(-w / 8, -h / 2 - 2, w / 4, 2), DOME_GLASS)

	# Hull: a flat ellipse, drawn as 1 px rows so the edge stays pixelated.
	_draw_pixel_ellipse(Vector2.ZERO, half_w, h / 2, HULL)
	# Darker lower half for some volume.
	for dy in range(2, h / 2 + 1):
		var t := float(dy) / float(h / 2)
		var half := int(round(half_w * sqrt(maxf(0.0, 1.0 - t * t))))
		if half > 0:
			draw_rect(Rect2(-half, dy, half * 2, 1), HULL_UNDER)
	# Rim highlight along the widest row.
	draw_rect(Rect2(-half_w + 4, 0, w - 8, 1), HULL_EDGE)

	# Running lights along the rim, blinking in a chase pattern.
	var count := 11
	for i in count:
		var x := -half_w + 14 + i * (w - 28) / (count - 1)
		var on := int(_time * blink_speed + i) % 3 == 0
		draw_rect(Rect2(x - 1, 3, 3, 2), LIGHT_ON if on else LIGHT_OFF)


func _draw_pixel_ellipse(center: Vector2, rx: int, ry: int, color: Color) -> void:
	for dy in range(-ry, ry + 1):
		var t := float(dy) / float(ry)
		var half := int(round(rx * sqrt(maxf(0.0, 1.0 - t * t))))
		if half > 0:
			draw_rect(Rect2(center.x - half, center.y + dy, half * 2, 1), color)
