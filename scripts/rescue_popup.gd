class_name RescuePopup
extends Node2D
## "+1" / "+2" text that floats up and fades, with a burst of sparkles.
## Spawned by Main at a rescue position; frees itself when done.
## Doesn't scroll with the world: it stays where the rescue happened.

const FONT := preload("res://assets/fonts/PublicPixel.ttf")
const RISE := 18.0
const LIFETIME := 0.7
const COLOR_1 := Color("9dff4a")  # +1: tractor-beam green
const COLOR_2 := Color("ffd23f")  # +2: taxi yellow (bigger rescue)

var points := 1


func _ready() -> void:
	var color := COLOR_2 if points >= 2 else COLOR_1

	var label := Label.new()
	label.text = "+%d" % points
	label.add_theme_font_override("font", FONT)
	label.add_theme_font_size_override("font_size", 16 if points >= 2 else 8)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color("120a1e"))
	label.add_theme_constant_override("outline_size", 4)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size = Vector2(48, 20)
	label.position = Vector2(-24, -30)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)

	var sparks := CPUParticles2D.new()
	sparks.one_shot = true
	sparks.explosiveness = 1.0
	sparks.amount = 10 + 6 * points
	sparks.lifetime = 0.5
	sparks.direction = Vector2.UP
	sparks.spread = 180.0
	sparks.initial_velocity_min = 50.0
	sparks.initial_velocity_max = 120.0
	sparks.gravity = Vector2(0, 220)
	sparks.scale_amount_min = 2.0
	sparks.scale_amount_max = 3.0
	var ramp := Gradient.new()
	ramp.set_color(0, Color.WHITE)
	ramp.set_color(1, Color(color, 0.0))
	sparks.color_ramp = ramp
	sparks.color = color
	add_child(sparks)
	sparks.emitting = true

	var tween := create_tween().set_parallel()
	tween.tween_property(label, "position:y", label.position.y - RISE, LIFETIME) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, LIFETIME * 0.5).set_delay(LIFETIME * 0.5)
	tween.chain().tween_callback(queue_free)
