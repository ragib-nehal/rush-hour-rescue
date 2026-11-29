class_name AlienBeam
extends Node2D
## A small alien saucer slides in at the right edge, shows a blinking warning
## line that follows the hero's height for a moment, locks, then fires a beam
## across the whole screen. Stays fixed on screen (it doesn't scroll).
##
## Phases: TRACK (warning follows the hero) -> LOCK (warning stays put, blinks
## faster) -> FIRE (deadly) -> FADE (harmless) -> freed.

enum Phase { TRACK, LOCK, FIRE, FADE }

## Total warning time before firing (s); the first `track_share` of it
## follows the hero.
@export var warn_time := 1.3
@export_range(0.0, 1.0) var track_share := 0.45
@export var fire_time := 0.55
@export var fade_time := 0.2
## How quickly the warning line follows the hero while tracking (1/s).
@export var track_speed := 6.0
## Deadly band thickness (px). The drawn beam is a bit thicker on purpose.
@export var hit_thickness := 8.0
@export var beam_thickness := 12.0

const SCREEN_W := 480.0
const SAUCER_X := 458.0  # resting x of the saucer (its nose fires the beam)
const Y_MIN := 18.0
const Y_MAX := 238.0
const WARN := Color("ff3b3b")
const BEAM_GLOW := Color(0.62, 1.0, 0.35, 0.35)
const BEAM := Color("9dff4a")
const CORE := Color("f4ffe0")
const HULL := Color("7a7290")
const HULL_DARK := Color("3a3350")
const DOME := Color("9ff0c8")
const OUTLINE := Color("120a1e")

var target: Node2D  # usually the hero; optional
var phase := Phase.TRACK
var _t := 0.0
var _saucer_x := SCREEN_W + 30.0

@onready var hitbox: Area2D = $Hitbox


## Set up before adding to the tree.
func configure(new_target: Node2D, y: float, new_warn: float, new_fire: float) -> AlienBeam:
	target = new_target
	position = Vector2(0, clampf(y, Y_MIN, Y_MAX))
	warn_time = new_warn
	fire_time = new_fire
	return self


func _ready() -> void:
	var rect := RectangleShape2D.new()
	rect.size = Vector2(SCREEN_W, hit_thickness)
	var shape := $Hitbox/CollisionShape2D as CollisionShape2D
	shape.shape = rect
	shape.position = Vector2(SCREEN_W / 2.0, 0)
	hitbox.monitoring = false
	hitbox.body_entered.connect(_kill)
	Sound.play("beam_charge", 0.0)


## Seconds until the beam fires (0 once it has). Used by tests/HUD.
func time_to_fire() -> float:
	return maxf(warn_time - _t, 0.0) if phase < Phase.FIRE else 0.0


func is_deadly() -> bool:
	return phase == Phase.FIRE


func _process(delta: float) -> void:
	_t += delta
	_saucer_x = lerpf(_saucer_x, SAUCER_X, clampf(delta * 10.0, 0.0, 1.0))
	match phase:
		Phase.TRACK:
			if is_instance_valid(target):
				var want := clampf(target.global_position.y + 1.0, Y_MIN, Y_MAX)
				position.y = lerpf(position.y, want, clampf(delta * track_speed, 0.0, 1.0))
			if _t >= warn_time * track_share:
				phase = Phase.LOCK
		Phase.LOCK:
			if _t >= warn_time:
				phase = Phase.FIRE
				hitbox.monitoring = true
				Sound.stop("beam_charge")
				Sound.play("beam_fire")
		Phase.FIRE:
			if _t >= warn_time + fire_time:
				phase = Phase.FADE
				hitbox.set_deferred("monitoring", false)
		Phase.FADE:
			if _t >= warn_time + fire_time + fade_time:
				queue_free()
	position.y = roundf(position.y)
	queue_redraw()


func _physics_process(_delta: float) -> void:
	# Also catch a hero who was already inside the band when it switched on.
	if phase == Phase.FIRE and hitbox.monitoring:
		for body in hitbox.get_overlapping_bodies():
			_kill(body)


func _kill(body: Node2D) -> void:
	if phase == Phase.FIRE and body is Player and body.is_alive:
		body.die()


func _draw() -> void:
	match phase:
		Phase.TRACK, Phase.LOCK:
			_draw_warning()
		Phase.FIRE:
			_draw_beam(1.0)
		Phase.FADE:
			var k := 1.0 - (_t - warn_time - fire_time) / fade_time
			_draw_beam(clampf(k, 0.0, 1.0))
	_draw_saucer()


func _draw_warning() -> void:
	# Dashed line, blinking faster once locked.
	# Always faintly visible so it can't be missed between blinks.
	var rate := 6.0 if phase == Phase.TRACK else 14.0
	var color := WARN if int(_t * rate) % 2 == 0 else Color(WARN, 0.4)
	var x := 0.0
	while x < _saucer_x - 10.0:
		draw_rect(Rect2(x, -1, 6, 2), color)
		x += 10.0
	# "!" sign in front of the saucer.
	var sx := _saucer_x - 22.0
	draw_rect(Rect2(sx - 5, -7, 10, 14), OUTLINE)
	draw_rect(Rect2(sx - 4, -6, 8, 12), WARN)
	draw_rect(Rect2(sx - 1, -4, 2, 5), Color.WHITE)
	draw_rect(Rect2(sx - 1, 2, 2, 2), Color.WHITE)


func _draw_beam(strength: float) -> void:
	var end := _saucer_x - 12.0
	var flicker := 1.0 if int(_t * 30.0) % 2 == 0 else 0.0
	var glow := beam_thickness + 6.0 + flicker * 2.0
	draw_rect(Rect2(0, -glow / 2.0, end, glow), Color(BEAM_GLOW, BEAM_GLOW.a * strength))
	var th := beam_thickness * strength
	draw_rect(Rect2(0, -th / 2.0, end, th), Color(BEAM, strength))
	draw_rect(Rect2(0, -th / 4.0, end, th / 2.0), Color(CORE, strength))


## Little code-drawn saucer, facing left (same style as the mothership).
func _draw_saucer() -> void:
	var x := roundf(_saucer_x)
	draw_rect(Rect2(x - 4, -9, 10, 5), DOME)
	draw_rect(Rect2(x - 14, -4, 30, 6), OUTLINE)
	draw_rect(Rect2(x - 13, -3, 28, 4), HULL)
	draw_rect(Rect2(x - 10, 1, 22, 3), HULL_DARK)
	var lit := WARN if int(_t * 8.0) % 2 == 0 else Color("5a2a5a")
	draw_rect(Rect2(x - 13, -1, 3, 2), lit)  # nose light where the beam fires
