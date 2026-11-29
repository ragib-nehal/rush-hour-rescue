class_name Zapper
extends Node2D
## A laser beam between two emitters. Scrolls left with the world and kills
## the hero on contact. The hitbox is thinner than the visible glow so
## near-misses that look like misses really are misses.

## Distance between the two emitter centers (px).
@export var length := 90.0
## Beam angle in degrees: 0 = horizontal, 90 = vertical, +/-45 = diagonal.
@export var angle_deg := 90.0
## Width of the deadly part of the beam (px).
@export var hit_thickness := 4.0
## Width of the visible glow (px). Wider than the hitbox on purpose.
@export var glow_thickness := 9.0
## Radius of the deadly area around each emitter (px).
@export var emitter_hit_radius := 6.0
@export var pulse_speed := 14.0

const CORE := Color("fff0fa")
const BEAM := Color("ff3fa8")
const GLOW := Color(1.0, 0.25, 0.65, 0.35)

## Extra distance past the left edge before the zapper frees itself.
const OFFSCREEN_MARGIN := 24.0

var _time := 0.0

@onready var emitter_a: Sprite2D = $EmitterA
@onready var emitter_b: Sprite2D = $EmitterB
@onready var hitbox: Area2D = $Hitbox


func _ready() -> void:
	rotation = deg_to_rad(angle_deg)
	# Emitter art is vertical; turn it so its long axis follows the beam.
	for e: Sprite2D in [emitter_a, emitter_b]:
		e.rotation = PI / 2
	emitter_a.position = Vector2(-length / 2.0, 0)
	emitter_b.position = Vector2(length / 2.0, 0)
	emitter_b.flip_v = true
	_build_hitbox()
	hitbox.body_entered.connect(_on_body_entered)


## Set shape before adding to the tree (used by spawners).
func configure(new_length: float, new_angle_deg: float) -> Zapper:
	length = new_length
	angle_deg = new_angle_deg
	return self


func _build_hitbox() -> void:
	var beam := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(length, hit_thickness)
	beam.shape = rect
	hitbox.add_child(beam)
	for x in [-length / 2.0, length / 2.0]:
		var end := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = emitter_hit_radius
		end.shape = circle
		end.position = Vector2(x, 0)
		hitbox.add_child(end)


## Half of the zapper's on-screen size along x and y (for placement/culling).
func half_extents() -> Vector2:
	var a := deg_to_rad(angle_deg)
	var half := length / 2.0 + 14.0  # include the emitter sprites
	return Vector2(absf(cos(a)) * half + 8.0, absf(sin(a)) * half + 8.0)


func _physics_process(delta: float) -> void:
	position.x -= GameManager.scroll_speed() * delta if GameManager.is_playing() else 0.0
	if position.x + half_extents().x < -OFFSCREEN_MARGIN:
		queue_free()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var half := length / 2.0
	# Pulsing outer glow (purely visual, wider than the hitbox).
	var pulse := 0.75 + 0.25 * sin(_time * pulse_speed)
	var glow := glow_thickness * pulse
	draw_rect(Rect2(-half, -glow / 2.0, length, glow), GLOW)
	# Solid beam and bright core.
	draw_rect(Rect2(-half, -2, length, 4), BEAM)
	draw_rect(Rect2(-half, -1, length, 2), CORE)


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		body.die()
