extends Node
## Global run state, score, difficulty clock, and save data.
## Autoloaded as `GameManager`.

signal run_started
signal run_ended(score: int, is_new_best: bool)
signal score_changed(score: int)
signal state_changed(state: State)

enum State { MENU, PLAYING, PAUSED, GAME_OVER }

const SAVE_PATH := "user://save.cfg"

## Scroll speed ramps from START to MAX over RAMP_TIME seconds of survival.
## Starts slow and climbs steadily the longer the hero survives (playtests
## 2026-11-28/29: the start felt too fast). SPEED_CURVE > 1 eases it in.
## 0 s 220 px/s, 30 s ~260, 60 s ~320, 90 s ~390, 120 s ~470, 180 s+ 650.
const START_SPEED := 220.0
const MAX_SPEED := 650.0
const RAMP_TIME := 180.0
const SPEED_CURVE := 1.3

var state: State = State.MENU
var score := 0
var elapsed := 0.0  # hidden survival timer, drives difficulty

## Set by Restart so the reloaded main scene skips the title screen.
var skip_title := false

var best_score := 0
var runs_played := 0
var total_rescued := 0
var last_score := 0  # score of the most recent finished run
var muted := false  # sound on/off, saved with the stats


func _ready() -> void:
	# Keep running while the tree is paused so pause/unpause input still works.
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_save()


func _process(delta: float) -> void:
	if state == State.PLAYING:
		elapsed += delta


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if state == State.PLAYING:
			set_paused(true)
		elif state == State.PAUSED:
			set_paused(false)


## 0.0 at run start, 1.0 once the ramp is complete.
func difficulty() -> float:
	return clampf(elapsed / RAMP_TIME, 0.0, 1.0)


func scroll_speed() -> float:
	if state != State.PLAYING and state != State.PAUSED:
		return 0.0
	return lerpf(START_SPEED, MAX_SPEED, pow(difficulty(), SPEED_CURVE))


func start_run() -> void:
	score = 0
	elapsed = 0.0
	get_tree().paused = false
	_set_state(State.PLAYING)
	score_changed.emit(score)
	run_started.emit()


## Adds People Points for one rescue (bigger, riskier rescues are worth more).
func rescue(points := 1) -> void:
	if state != State.PLAYING:
		return
	score += points
	score_changed.emit(score)


func end_run() -> void:
	if state != State.PLAYING:
		return
	var is_new_best := score > best_score
	runs_played += 1
	total_rescued += score
	last_score = score
	if is_new_best:
		best_score = score
	save()
	_set_state(State.GAME_OVER)
	run_ended.emit(score, is_new_best)


func set_paused(paused: bool) -> void:
	# Only a live run can be paused or resumed.
	if state != State.PLAYING and state != State.PAUSED:
		return
	get_tree().paused = paused
	_set_state(State.PAUSED if paused else State.PLAYING)


func go_to_menu() -> void:
	get_tree().paused = false
	_set_state(State.MENU)


func is_playing() -> bool:
	return state == State.PLAYING


func _set_state(new_state: State) -> void:
	if state == new_state:
		return
	state = new_state
	state_changed.emit(state)


## Wipes best score, runs, last score and total rescued (keeps the sound
## setting). Used by the title screen's RESET button.
func reset_stats() -> void:
	best_score = 0
	runs_played = 0
	total_rescued = 0
	last_score = 0
	save()


func load_save() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	best_score = int(cfg.get_value("stats", "best_score", 0))
	runs_played = int(cfg.get_value("stats", "runs_played", 0))
	total_rescued = int(cfg.get_value("stats", "total_rescued", 0))
	last_score = int(cfg.get_value("stats", "last_score", 0))
	muted = bool(cfg.get_value("settings", "muted", false))


func save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("stats", "best_score", best_score)
	cfg.set_value("stats", "runs_played", runs_played)
	cfg.set_value("stats", "total_rescued", total_rescued)
	cfg.set_value("stats", "last_score", last_score)
	cfg.set_value("settings", "muted", muted)
	var err := cfg.save(SAVE_PATH)
	if err != OK:
		push_warning("Could not save %s (error %d)" % [SAVE_PATH, err])
