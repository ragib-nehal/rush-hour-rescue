class_name Civilian
extends ScrollingObject
## Someone who needs rescuing: a New Yorker, dog or cat floating in the
## mothership's tractor beam, a captive in an alien pod, or a driver stuck in a
## burning taxi on the street. Touching them rescues them for People Points
## (+1, or +2 for the riskier taxi and pod).
##
## Set `kind` before adding to the tree (the Spawner does this). An empty
## kind picks a random person.

## Emitted on rescue with the points earned and where it happened (for popups).
signal rescued(points: int, at: Vector2)

## Every rescue-target type. `size` is the hit area: a circle of radius
## size.x when size.y == 0, otherwise a rectangle of that full size,
## shifted by `hit_offset`. Radii were raised by ~5 px after a playtest
## where near-touches didn't count (2026-11-29).
## `ground` targets sit on the street: no bobbing, no tractor bubble.
## Hit areas are generous on purpose: grabbing should feel easy, dodging
## lasers should feel tight.
const KINDS := {
	"office": {"label": "HELP!", "size": Vector2(20, 0)},
	"kid": {"label": "HELP!", "size": Vector2(19, 0)},
	"grandma": {"label": "HELP!", "size": Vector2(20, 0)},
	"vendor": {"label": "HELP!", "size": Vector2(20, 0)},
	"dog": {"label": "WOOF!", "size": Vector2(20, 0)},
	"cat": {"label": "MEW!", "size": Vector2(20, 0)},
	# The taxi's grab zone reaches 30 px above its roof, so the hero can
	# grab it by swooping low without touching the street.
	"taxi": {"label": "HELP!", "size": Vector2(62, 70), "hit_offset": Vector2(0, -15),
		"points": 2, "ground": true},
	"pod": {"label": "HELP!", "size": Vector2(25, 0), "points": 2},
}
const PEOPLE := ["office", "kid", "grandma", "vendor"]
const ANIMALS := ["dog", "cat"]

const FONT := preload("res://assets/fonts/PublicPixel.ttf")
const OUTLINE := Color("120a1e")
const BUBBLE := Color(0.55, 1.0, 0.75, 0.16)
const BUBBLE_EDGE := Color(0.55, 1.0, 0.75, 0.5)
const LABEL_COLOR := Color("d0203a")
const LABEL_H := 11.0
const LABEL_GAP := 2.0

@export var kind := ""
@export var bob_height := 3.0
@export var bob_speed := 2.2

## Built once per kind and shared by every civilian of that kind.
static var _frames_cache := {}

var _time := 0.0
var _rescued := false

@onready var body: Node2D = $Body
@onready var area: Area2D = $RescueArea
@onready var anim: AnimatedSprite2D = $Body/AnimatedSprite2D


func _init() -> void:
	if kind.is_empty():
		kind = PEOPLE.pick_random()


func _ready() -> void:
	_time = randf() * TAU  # desync bobbing between civilians
	anim.sprite_frames = frames_for(kind)
	anim.speed_scale = randf_range(0.85, 1.15)
	anim.play("wave")
	anim.frame = randi() % 2
	var size: Vector2 = KINDS[kind].size
	var shape: Shape2D
	if size.y == 0.0:
		shape = CircleShape2D.new()
		shape.radius = size.x
	else:
		shape = RectangleShape2D.new()
		shape.size = size
	var col := $RescueArea/CollisionShape2D as CollisionShape2D
	col.shape = shape
	col.position = KINDS[kind].get("hit_offset", Vector2.ZERO)
	area.body_entered.connect(_on_body_entered)


## SpriteFrames with a looping "wave" animation from
## assets/sprites/civilians/<kind>_1.png and _2.png.
static func frames_for(k: String) -> SpriteFrames:
	if _frames_cache.has(k):
		return _frames_cache[k]
	var sf := SpriteFrames.new()
	sf.add_animation("wave")
	sf.set_animation_loop("wave", true)
	sf.set_animation_speed("wave", 4.0)
	for i in [1, 2]:
		sf.add_frame("wave", load("res://assets/sprites/civilians/%s_%d.png" % [k, i]))
	sf.remove_animation("default")
	_frames_cache[k] = sf
	return sf


## Half of the sprite's size (without label or bubble).
static func sprite_half(k: String) -> Vector2:
	return frames_for(k).get_frame_texture("wave", 0).get_size() / 2.0


## Half-height of the band the hero's center must pass through to rescue.
static func grab_half_height(k: String) -> float:
	var size: Vector2 = KINDS[k].size
	return size.x if size.y == 0.0 else size.y / 2.0


## Vertical offset of the grab band's center from the civilian's position.
static func grab_offset_y(k: String) -> float:
	return KINDS[k].get("hit_offset", Vector2.ZERO).y


static func is_ground(k: String) -> bool:
	return KINDS[k].get("ground", false)


## Space above the center used by sprite + bob + label.
static func top_extent(k: String) -> float:
	return sprite_half(k).y + 3.0 + LABEL_GAP + LABEL_H + 2.0


## Space below the center used by sprite + bob.
static func bottom_extent(k: String) -> float:
	return sprite_half(k).y + 3.0


func half_extents() -> Vector2:
	var h := sprite_half(kind)
	return Vector2(h.x + 3.0, top_extent(kind))


func _process(delta: float) -> void:
	_time += delta
	if not is_ground(kind):
		body.position.y = roundf(sin(_time * bob_speed) * bob_height)
	queue_redraw()


func _draw() -> void:
	var y := body.position.y
	var h := sprite_half(kind)
	# Tractor-beam bubble behind floating targets (an ellipse for wide ones).
	if not is_ground(kind):
		var r := Vector2(h.x + 3.0, h.y + 3.0)
		draw_set_transform(Vector2(0, y), 0.0, Vector2(r.x / r.y, 1.0))
		draw_circle(Vector2.ZERO, r.y, BUBBLE)
		draw_arc(Vector2.ZERO, r.y, 0, TAU, 32, BUBBLE_EDGE, 1.0)
		draw_set_transform(Vector2.ZERO)
	# Speech bubble above the head.
	var text: String = KINDS[kind].label
	var size := 8
	var w := FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var top := y - h.y - LABEL_GAP - LABEL_H
	var rect := Rect2(-w / 2.0 - 2, top, w + 4, LABEL_H)
	draw_rect(rect, Color.WHITE)
	draw_rect(rect, OUTLINE, false, 1.0)
	draw_rect(Rect2(-1, rect.end.y, 3, 2), Color.WHITE)  # little tail
	draw_string(FONT, Vector2(-w / 2.0, top + 9), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, LABEL_COLOR)


func _on_body_entered(other: Node2D) -> void:
	if _rescued or not (other is Player) or not other.is_alive:
		return
	if not GameManager.is_playing():
		return
	_rescued = true
	var points: int = KINDS[kind].get("points", 1)
	GameManager.rescue(points)
	Sound.rescue(kind, points)
	rescued.emit(points, global_position + body.position)
	queue_free()
