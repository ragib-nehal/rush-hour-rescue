extends Node2D
## Test bed for the core loop (the real game is scenes/main.tscn since Step 8;
## this one stays for headless tests):
## hold `fly` to start; the Spawner places zappers and civilians. Tune the
## Player's and Spawner's exported values in the Inspector / Remote tree.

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
		info.text = "saved %d   t %5.1f s   speed %3d" % [
			GameManager.score, GameManager.elapsed, GameManager.scroll_speed()]
	elif _can_restart:
		info.text = "Saved %d (best %d)  Press SPACE to retry" % [
			GameManager.score, GameManager.best_score]


func _on_player_died() -> void:
	GameManager.end_run()
	await get_tree().create_timer(RESTART_DELAY).timeout
	_can_restart = true
