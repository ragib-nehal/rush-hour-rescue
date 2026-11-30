extends Node
## Music, sound effects and the mute toggle. Autoloaded as `Sound`.
## Every file is CC0 (see docs/CREDITS.md, Audio).
##
## Gameplay sounds pause with the game; menu clicks and music keep going.

signal mute_changed(muted: bool)

const SFX := {
	"rescue": preload("res://assets/audio/sfx/rescue.wav"),
	"rescue_double": preload("res://assets/audio/sfx/rescue_double.wav"),
	"cat": preload("res://assets/audio/sfx/cat_rescue.wav"),
	"dog": preload("res://assets/audio/sfx/dog_rescue.wav"),
	"beam_charge": preload("res://assets/audio/sfx/beam_charge.wav"),
	"beam_fire": preload("res://assets/audio/sfx/beam_fire.wav"),
	"hit": preload("res://assets/audio/sfx/hero_hit.wav"),
	"click": preload("res://assets/audio/sfx/ui_click.wav"),
	"new_best": preload("res://assets/audio/sfx/new_best.wav"),
}
const MUSIC := {
	"title": preload("res://assets/audio/music/title.mp3"),
	"run": preload("res://assets/audio/music/run.mp3"),
}

## Mix levels (dB). Music sits under the effects; the thrust loop is quiet
## because it plays most of the time.
const MUSIC_DB := -11.0
const THRUST_DB := -17.0
const VOLUME := {
	"rescue": -3.0, "rescue_double": -2.0, "cat": -1.0, "dog": 2.0,
	"beam_charge": -5.0, "beam_fire": -3.0, "hit": -1.0, "click": -6.0,
	"new_best": -2.0,
}
const POOL_SIZE := 8

var _game_pool: Array[AudioStreamPlayer] = []
var _ui_pool: Array[AudioStreamPlayer] = []
var _music: AudioStreamPlayer
var _thrust: AudioStreamPlayer
var _music_name := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in POOL_SIZE:
		_game_pool.append(_make_player(Node.PROCESS_MODE_PAUSABLE))
		_ui_pool.append(_make_player(Node.PROCESS_MODE_ALWAYS))
	_music = _make_player(Node.PROCESS_MODE_ALWAYS)
	_music.volume_db = MUSIC_DB
	_thrust = _make_player(Node.PROCESS_MODE_PAUSABLE)
	# Looping is set in hero_thrust.wav's import settings (Loop Mode: Forward).
	_thrust.stream = preload("res://assets/audio/sfx/hero_thrust.wav")
	_thrust.volume_db = THRUST_DB
	_thrust.pitch_scale = 1.3  # lighter, more "jet" than "plane"
	for m in MUSIC.values():
		m.loop = true
	apply_mute()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("mute"):
		toggle_mute()


## Gameplay sound (pauses with the game). Slight pitch variation so
## repeats don't sound identical.
func play(sfx_name: String, pitch_jitter := 0.05) -> void:
	_play_on(_game_pool, sfx_name, pitch_jitter)


## Menu sound (plays while paused).
func play_ui(sfx_name: String) -> void:
	_play_on(_ui_pool, sfx_name, 0.0)


func stop(sfx_name: String) -> void:
	for p in _game_pool:
		if p.playing and p.stream == SFX[sfx_name]:
			p.stop()


## Rescue sounds: a chime, plus a meow or bark for pets.
## The bark is short and front-loaded, so it was masked by the chime when both
## started together (outside playtest 2026-11-30: "can't hear the dog"). It now
## waits for the chime's loud start to pass. The timer pauses with the game.
const BARK_DELAY := 0.15


func rescue(kind: String, points: int) -> void:
	play("rescue_double" if points >= 2 else "rescue")
	if kind == "cat":
		play("cat", 0.08)
	elif kind == "dog":
		await get_tree().create_timer(BARK_DELAY, false).timeout
		play("dog", 0.08)


func play_music(music_name: String) -> void:
	if music_name == _music_name and _music.playing:
		return
	_music_name = music_name
	_music.stream = MUSIC[music_name]
	_music.play()


func stop_music() -> void:
	_music_name = ""
	_music.stop()


## Silence everything gameplay-related (used when the main scene reloads,
## since this autoload survives the reload).
func stop_game_sounds() -> void:
	for p in _game_pool:
		p.stop()
	_thrust.stop()


func set_thrust(on: bool) -> void:
	if on and not _thrust.playing:
		_thrust.play()
	elif not on and _thrust.playing:
		_thrust.stop()


func toggle_mute() -> void:
	GameManager.muted = not GameManager.muted
	apply_mute()
	GameManager.save()
	mute_changed.emit(GameManager.muted)


func apply_mute() -> void:
	AudioServer.set_bus_mute(0, GameManager.muted)


func _play_on(pool: Array[AudioStreamPlayer], sfx_name: String, jitter: float) -> void:
	var player := pool[0]
	for p in pool:
		if not p.playing:
			player = p
			break
	pool.erase(player)  # round-robin: the reused player goes to the back
	pool.append(player)
	player.stream = SFX[sfx_name]
	player.volume_db = VOLUME.get(sfx_name, 0.0)
	player.pitch_scale = 1.0 + randf_range(-jitter, jitter)
	player.play()


func _make_player(mode: Node.ProcessMode) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.process_mode = mode
	add_child(p)
	return p
