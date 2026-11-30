class_name Player
extends CharacterBody2D
## The hero. Hold `fly` to thrust up, release to fall.
## Stays at a fixed x; the world scrolls past instead.

signal died

## Upward acceleration while `fly` is held (px/s²).
## Lowered 2300 -> 1900 after an outside playtest (2026-11-30, phone + PC):
## "acceleration too quick", controls felt too sensitive to taps. 1700 was
## softer still but made late-game gaps unreachable when pulling out of a dive.
@export var thrust := 1900.0
## Thrust multiplier while still falling, so pulling out of a dive is quick
## (playtest 2026-11-29: recovering from a fall felt sluggish). Only applies
## until the hero starts rising, so normal climbing feels the same.
## Raised 2.0 -> 2.4 with the lower thrust (outside playtest 2026-11-30), so
## pulling out of a dive stays about as quick as before while taps from a
## hover are softer. 1.4 and 1.8 left late-game gaps unreachable.
@export var recovery_boost := 2.4
## Downward acceleration at all times (px/s²).
@export var gravity := 950.0
## Fastest the hero can rise (px/s).
@export var max_rise_speed := 250.0
## Fastest the hero can fall (px/s).
@export var max_fall_speed := 300.0
## Gap kept above the hitbox at the top of the screen, so the
## hero's hair/sprite stays visible (px).
@export var ceiling_margin := 10.0
## Lowest the hero's center can go before hitting the street (y, px).
@export var street_y := 250.0
## Rotation at full rise / full fall speed (degrees).
@export var max_tilt_deg := 18.0
## How quickly the tilt follows velocity (higher = snappier).
@export var tilt_smoothing := 10.0
## Idle hover bob before the run starts.
@export var idle_bob_height := 3.0
@export var idle_bob_speed := 3.0

var is_alive := true
var is_active := false  # false = hovering, waiting for the run to start

## Per-frame sprite offsets so the hero's body stays in the same place when
## frames swap (the generated frames have slightly different framing).
const FRAME_OFFSETS := {
	&"fly": [Vector2(0, 0), Vector2(2, -1)],
	&"fall": [Vector2(-1, -1)],
	&"hurt": [Vector2(0, 0)],
}

var _idle_time := 0.0
var _idle_y := 0.0
var _hit_top := 0.0     # hitbox top, relative to the hero's origin
var _hit_bottom := 0.0  # hitbox bottom, relative to the hero's origin

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var trail: CPUParticles2D = $Trail
@onready var hitbox: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	_idle_y = position.y
	_cache_hitbox_extents()
	trail.emitting = false
	sprite.frame_changed.connect(_apply_frame_offset)
	sprite.animation_changed.connect(_apply_frame_offset)
	sprite.play("fly")


## Begin player control (called when the run starts).
func activate() -> void:
	is_active = true
	velocity = Vector2.ZERO


func _physics_process(delta: float) -> void:
	if not is_alive:
		_fall_after_death(delta)
		return

	if not is_active:
		_idle_time += delta
		position.y = _idle_y + sin(_idle_time * idle_bob_speed) * idle_bob_height
		return

	var flying := Input.is_action_pressed("fly")

	velocity.y += gravity * delta
	if flying:
		var boost := recovery_boost if velocity.y > 0.0 else 1.0
		velocity.y -= thrust * boost * delta
	velocity.y = clampf(velocity.y, -max_rise_speed, max_fall_speed)
	velocity.x = 0.0
	Sound.set_thrust(flying)

	move_and_slide()

	# Ceiling: the hero can touch the top of the screen but not go above it.
	var top := ceiling_margin - _hit_top
	if position.y < top:
		position.y = top
		velocity.y = maxf(velocity.y, 0.0)

	# Street: touching it ends the run.
	if position.y + _hit_bottom >= street_y:
		position.y = street_y - _hit_bottom
		die()
		return

	_update_visuals(flying, delta)


## After a hit in mid-air, drop to the street instead of freezing in place.
func _fall_after_death(delta: float) -> void:
	if position.y + _hit_bottom >= street_y:
		return
	velocity.y = minf(velocity.y + gravity * delta, max_fall_speed * 1.5)
	position.y = minf(position.y + velocity.y * delta, street_y - _hit_bottom)


func _update_visuals(flying: bool, delta: float) -> void:
	# Tilt nose-up when rising, nose-down when falling. Only the visuals
	# rotate; the hitbox stays level so collisions stay predictable.
	var t := velocity.y / (max_fall_speed if velocity.y > 0.0 else max_rise_speed)
	var target := deg_to_rad(max_tilt_deg) * t
	sprite.rotation = lerp_angle(sprite.rotation, target, clampf(tilt_smoothing * delta, 0.0, 1.0))

	trail.emitting = flying
	var anim := "fly" if flying or velocity.y < 0.0 else "fall"
	if sprite.animation != anim:
		sprite.play(anim)


func die() -> void:
	if not is_alive:
		return
	is_alive = false
	Sound.set_thrust(false)
	Sound.play("hit", 0.0)
	velocity = Vector2(0, -60)  # small upward pop, then fall
	trail.emitting = false
	sprite.play("hurt")
	hitbox.set_deferred("disabled", true)
	died.emit()


func _apply_frame_offset() -> void:
	var offsets: Array = FRAME_OFFSETS.get(sprite.animation, [])
	sprite.offset = offsets[sprite.frame] if sprite.frame < offsets.size() else Vector2.ZERO


func _cache_hitbox_extents() -> void:
	var half := 0.0
	var shape := hitbox.shape
	if shape is CapsuleShape2D:
		# Rotated 90° (lying flat): the radius is the vertical half-extent.
		half = shape.radius if absf(hitbox.rotation) > 0.1 else shape.height * 0.5
	elif shape is RectangleShape2D:
		half = shape.size.y * 0.5
	_hit_top = hitbox.position.y - half
	_hit_bottom = hitbox.position.y + half
