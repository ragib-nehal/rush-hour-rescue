class_name Civilian
extends ScrollingObject
## A New Yorker caught in the mothership's tractor beam, floating, waving and
## shouting "HELP!". Touching them rescues them: +1 People Point.
##
## The person is a PLACEHOLDER drawn in code until the ChatGPT civilian
## sprites arrive. Set `sprite_frames` (with a "wave" animation) to use art
## instead; the placeholder is skipped automatically.

signal rescued

## Optional real art. Needs a looping "wave" animation.
@export var sprite_frames: SpriteFrames
## Rescue radius (px). Generous on purpose: grabbing people should feel easy,
## dodging lasers should feel tight.
@export var rescue_radius := 13.0
@export var bob_height := 3.0
@export var bob_speed := 2.2
@export var wave_speed := 4.0

const FONT := preload("res://assets/fonts/PublicPixel.ttf")
const SKIN := [Color("f2c29b"), Color("c98d62"), Color("8d5a3b"), Color("f6d7b8")]
const SHIRTS := [Color("e8c547"), Color("4fb3e8"), Color("e8604f"), Color("8fe85a")]
const HAIR := [Color("2b1d14"), Color("5a3a1c"), Color("111111"), Color("b8862f")]
const PANTS := Color("2f3a5c")
const OUTLINE := Color("120a1e")
const BUBBLE := Color(0.55, 1.0, 0.75, 0.18)
const BUBBLE_EDGE := Color(0.55, 1.0, 0.75, 0.55)

var variant := 0
var _time := 0.0
var _base_y := 0.0
var _rescued := false

@onready var body: Node2D = $Body
@onready var area: Area2D = $RescueArea
@onready var anim: AnimatedSprite2D = $Body/AnimatedSprite2D


func _ready() -> void:
	_base_y = position.y
	_time = randf() * TAU  # desync bobbing between civilians
	if variant < 0 or variant >= SHIRTS.size():
		variant = randi() % SHIRTS.size()
	var circle := CircleShape2D.new()
	circle.radius = rescue_radius
	($RescueArea/CollisionShape2D as CollisionShape2D).shape = circle
	area.body_entered.connect(_on_body_entered)
	if sprite_frames:
		anim.sprite_frames = sprite_frames
		anim.play("wave")
	else:
		anim.visible = false


func half_extents() -> Vector2:
	return Vector2(rescue_radius + 2.0, rescue_radius + 14.0)  # incl. HELP! bubble


func _process(delta: float) -> void:
	_time += delta
	body.position.y = roundf(sin(_time * bob_speed) * bob_height)
	queue_redraw()


func _draw() -> void:
	var y := body.position.y
	# Tractor-beam bubble.
	draw_circle(Vector2(0, y), rescue_radius, BUBBLE)
	draw_arc(Vector2(0, y), rescue_radius, 0, TAU, 24, BUBBLE_EDGE, 1.0)
	# "HELP!" speech bubble above the head.
	var text := "HELP!"
	var size := 8
	var w := FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var top := y - rescue_radius - 13
	var rect := Rect2(-w / 2.0 - 2, top, w + 4, 11)
	draw_rect(rect, Color.WHITE)
	draw_rect(rect, OUTLINE, false, 1.0)
	draw_rect(Rect2(-1, rect.end.y, 3, 2), Color.WHITE)  # little tail
	draw_string(FONT, Vector2(-w / 2.0, top + 9), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color("d0203a"))
	if sprite_frames == null:
		_draw_placeholder_person(y)


## 12x20 pixel person, centered, waving one arm.
func _draw_placeholder_person(y: float) -> void:
	var o := Vector2(-6, y - 10)  # top-left of the figure
	var waving_up := int(_time * wave_speed) % 2 == 0
	var skin: Color = SKIN[variant]
	var shirt: Color = SHIRTS[variant]
	var hair: Color = HAIR[variant]
	# Outline block behind everything for readability against the city.
	_px(o, 3, 0, 6, 7, OUTLINE)
	_px(o, 2, 7, 8, 13, OUTLINE)
	# Head + hair + eyes.
	_px(o, 4, 1, 4, 5, skin)
	_px(o, 4, 1, 4, 2, hair)
	_px(o, 5, 4, 1, 1, OUTLINE)
	_px(o, 7, 4, 1, 1, OUTLINE)
	# Shirt and pants.
	_px(o, 3, 7, 6, 6, shirt)
	_px(o, 3, 13, 6, 5, PANTS)
	_px(o, 5, 15, 2, 3, OUTLINE)  # gap between legs
	# Left arm hangs down.
	_px(o, 1, 8, 2, 5, shirt)
	_px(o, 1, 13, 2, 1, skin)
	# Right arm waves: straight up, then out to the side.
	if waving_up:
		_px(o, 9, 2, 2, 6, shirt)
		_px(o, 9, 0, 2, 2, skin)
	else:
		_px(o, 9, 5, 2, 3, shirt)
		_px(o, 11, 3, 2, 3, shirt)
		_px(o, 11, 1, 2, 2, skin)


func _px(o: Vector2, x: int, y: int, w: int, h: int, c: Color) -> void:
	draw_rect(Rect2(o.x + x, o.y + y, w, h), c)


func _on_body_entered(other: Node2D) -> void:
	if _rescued or not (other is Player) or not other.is_alive:
		return
	if not GameManager.is_playing():
		return
	_rescued = true
	GameManager.rescue()
	rescued.emit()
	queue_free()
