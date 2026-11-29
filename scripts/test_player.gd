extends Node2D
## Step 2 movement test bed: hold `fly` to start, tune the Player's
## exported values in the Inspector (or the Remote tree while running).

const RESTART_DELAY := 0.5  # ignore input briefly so a held key doesn't skip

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


func _process(_delta: float) -> void:
	if not _started:
		info.text = "Hold SPACE / click to fly"
	elif player.is_alive:
		info.text = "vel %4d   t %5.1f s   speed %3d" % [
			player.velocity.y, GameManager.elapsed, GameManager.scroll_speed()]
	elif _can_restart:
		info.text = "Hit the street!  Press SPACE to retry"


func _on_player_died() -> void:
	GameManager.end_run()
	await get_tree().create_timer(RESTART_DELAY).timeout
	_can_restart = true
