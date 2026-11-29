extends Node2D
## Step 2 movement test bed: hold `fly` to start, tune the Player's
## exported values in the Inspector (or the Remote tree while running).

const RESTART_DELAY := 0.5  # ignore input briefly so a held key doesn't skip

## TEMPORARY (Step 4 testing only): launch a random zapper every few seconds.
## The real distance-based spawner replaces this in Step 6.
const ZAPPER_SCENE := preload("res://scenes/zapper.tscn")
const TEST_ZAPPER_INTERVAL := 1.6
const ZAPPER_ANGLES := [0.0, 90.0, 45.0, -45.0]
var _zapper_timer := 1.5
const CIVILIAN_SCENE := preload("res://scenes/civilian.tscn")
const TEST_CIVILIAN_INTERVAL := 1.1
var _civilian_timer := 0.8

var _started := false
var _can_restart := false

@onready var player: Player = $Player
@onready var info: Label = $Info


func _ready() -> void:
	GameManager.go_to_menu()
	player.died.connect(_on_player_died)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("fly"):
		return
	if not _started:
		_started = true
		GameManager.start_run()
		player.activate()
	elif _can_restart:
		get_tree().reload_current_scene()


func _process(delta: float) -> void:
	if GameManager.is_playing():
		_zapper_timer -= delta
		if _zapper_timer <= 0.0:
			_zapper_timer = TEST_ZAPPER_INTERVAL
			_spawn_test_zapper()
		_civilian_timer -= delta
		if _civilian_timer <= 0.0:
			_civilian_timer = TEST_CIVILIAN_INTERVAL
			_spawn_test_civilian()
	if not _started:
		info.text = "Hold SPACE / click to fly"
	elif player.is_alive:
		info.text = "saved %d   t %5.1f s   speed %3d" % [
			GameManager.score, GameManager.elapsed, GameManager.scroll_speed()]
	elif _can_restart:
		info.text = "Saved %d (best %d)  Press SPACE to retry" % [
			GameManager.score, GameManager.best_score]


func _spawn_test_zapper() -> void:
	var z: Zapper = ZAPPER_SCENE.instantiate()
	z.configure(randf_range(60.0, 110.0), ZAPPER_ANGLES.pick_random())
	var half := z.half_extents()
	# Keep it fully between the ceiling and the sidewalk.
	z.position = Vector2(480.0 + half.x, randf_range(half.y + 4.0, 246.0 - half.y))
	add_child(z)
	move_child(z, player.get_index())  # draw zappers behind the hero


func _spawn_test_civilian() -> void:
	var c: Civilian = CIVILIAN_SCENE.instantiate()
	var half := c.half_extents()
	c.position = Vector2(480.0 + half.x, randf_range(half.y + 4.0, 240.0 - half.y + 14.0))
	add_child(c)
	move_child(c, player.get_index())


func _on_player_died() -> void:
	GameManager.end_run()
	await get_tree().create_timer(RESTART_DELAY).timeout
	_can_restart = true
