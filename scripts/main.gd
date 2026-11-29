extends Node2D
## The game's main scene: runs the whole loop.
##   Title -> (Play) -> Ready (hero hovers, start hint) -> first `fly` press
##   -> Playing -> death (shake + flash) -> Game Over -> Restart / Main Menu.
## Restart and Main Menu reload this scene, which clears every zapper,
## civilian and alien beam. GameManager.skip_title makes Restart go straight
## to Ready instead of the title screen.

enum Phase { TITLE, READY, PLAYING, DEAD }

## Time between the death hit and the Game Over screen (the hero falls).
const GAME_OVER_DELAY := 0.8
## Ignore `fly` this long after pressing Play, so the same press can't
## also start the run.
const READY_DELAY := 0.15
const SHAKE_STRENGTH := 4.0
const SHAKE_TIME := 0.35
const POPUP_SCENE_SCRIPT := preload("res://scripts/rescue_popup.gd")

var phase := Phase.TITLE
var _ready_lock := 0.0  # counts down; `fly` is ignored until 0
var _shake_left := 0.0
var _rng := RandomNumberGenerator.new()

@onready var player: Player = $Player
@onready var world: Node2D = $World
@onready var effects: Node2D = $Effects
@onready var camera: Camera2D = $Camera
@onready var ui: GameUI = $UI


func _ready() -> void:
	GameManager.go_to_menu()
	Sound.stop_game_sounds()
	player.died.connect(_on_player_died)
	world.child_entered_tree.connect(_on_world_child)
	ui.play_pressed.connect(_enter_ready)
	ui.restart_pressed.connect(_restart.bind(true))
	ui.menu_pressed.connect(_restart.bind(false))
	GameManager.run_ended.connect(_on_run_ended)
	if GameManager.skip_title:
		GameManager.skip_title = false
		_enter_ready()
	else:
		phase = Phase.TITLE
		ui.show_title()
	Sound.play_music("title")


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("fly"):
		return
	match phase:
		Phase.READY:
			if _ready_lock <= 0.0:
				_start_run()
		Phase.DEAD:
			# Space (or W / Up) restarts from Game Over once the lock is off.
			# Mouse users click the buttons instead.
			if event is InputEventKey and ui.game_over_ready():
				_restart(true)


func _process(delta: float) -> void:
	_ready_lock = maxf(_ready_lock - delta, 0.0)
	if _shake_left > 0.0:
		_shake_left = maxf(_shake_left - delta, 0.0)
		var k := _shake_left / SHAKE_TIME
		camera.offset = Vector2(
			_rng.randf_range(-1, 1), _rng.randf_range(-1, 1)).round() * SHAKE_STRENGTH * k
	else:
		camera.offset = Vector2.ZERO


func _enter_ready() -> void:
	phase = Phase.READY
	_ready_lock = READY_DELAY
	ui.show_ready()


func _start_run() -> void:
	phase = Phase.PLAYING
	GameManager.start_run()
	player.activate()
	Sound.play_music("run")
	ui.show_playing()


func _restart(skip_title: bool) -> void:
	GameManager.skip_title = skip_title
	GameManager.go_to_menu()  # also unpauses the tree
	get_tree().reload_current_scene()


func _on_player_died() -> void:
	phase = Phase.DEAD
	_shake_left = SHAKE_TIME
	ui.flash_screen()
	Sound.stop_music()
	GameManager.end_run()  # saves best / runs / total, emits run_ended


func _on_run_ended(score: int, is_new_best: bool) -> void:
	await get_tree().create_timer(GAME_OVER_DELAY).timeout
	if is_instance_valid(ui):
		ui.show_game_over(score, is_new_best)
		if is_new_best:
			Sound.play_ui("new_best")
		Sound.play_music("title")


func _on_world_child(node: Node) -> void:
	if node.has_signal("rescued") and not node.is_connected("rescued", _on_rescued):
		node.connect("rescued", _on_rescued)


func _on_rescued(points: int, at: Vector2) -> void:
	var popup: Node2D = POPUP_SCENE_SCRIPT.new()
	popup.points = points
	popup.position = at
	effects.add_child(popup)

