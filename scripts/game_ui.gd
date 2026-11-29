class_name GameUI
extends CanvasLayer
## All menus and the HUD, built in code with one pixel-font theme:
## Title, How to Play, HUD, Pause and Game Over, plus the death flash.
## Main decides when each screen shows; this script only draws them and
## reports button presses through signals.

signal play_pressed
signal restart_pressed
signal menu_pressed

const FONT := preload("res://assets/fonts/PublicPixel.ttf")
const INK := Color("120a1e")
const PANEL := Color(0.07, 0.04, 0.12, 0.88)
const EDGE := Color("7a7290")
const GREEN := Color("9dff4a")
const YELLOW := Color("ffd23f")
const RED := Color("ff3b3b")
const WHITE := Color("f4f0ff")
const DIM := Color("b8b0d0")

## Game Over ignores input this long, so a held Space doesn't skip it.
const INPUT_LOCK := 0.5

var title: Control
var how_to: Control
var hud: Control
var pause_menu: Control
var game_over: Control
var flash: ColorRect

var _score_label: Label
var _best_label: Label
var _hint: Label
var _stat_values: Array[Label] = []  # best, runs, last run on the title
var _title_buttons: Array[Button] = []
var _go_score: Label
var _go_best: Label
var _go_new_best: Label
var _go_buttons: Array[Button] = []
var _pause_buttons: Array[Button] = []
var _time := 0.0
var _sound_buttons: Array[Button] = []
var _reset_button: Button
var _reset_armed := false
var _reset_token := 0  # so an old timer can't cancel a newer press
## Second press of RESET must come within this many seconds.
const RESET_CONFIRM_TIME := 3.0


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS  # menus work while paused
	var root := Control.new()
	root.name = "Root"
	root.theme = _make_theme()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	hud = _build_hud()
	title = _build_title()
	how_to = _build_how_to()
	pause_menu = _build_pause()
	game_over = _build_game_over()
	for screen in [hud, title, how_to, pause_menu, game_over]:
		root.add_child(screen)

	flash = ColorRect.new()
	flash.name = "Flash"
	flash.color = Color(1, 1, 1, 0)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(flash)

	GameManager.score_changed.connect(_on_score_changed)
	GameManager.state_changed.connect(_on_state_changed)
	Sound.mute_changed.connect(_refresh_sound_buttons)
	_refresh_sound_buttons(GameManager.muted)
	hide_all()


func _process(delta: float) -> void:
	_time += delta
	# Blink the start hint and the NEW BEST! banner.
	_hint.visible = _hint_wanted and int(_time * 2.5) % 2 == 0
	_go_new_best.modulate.a = 1.0 if int(_time * 4.0) % 2 == 0 else 0.35


# --- Screens ---------------------------------------------------------------

var _hint_wanted := false


func hide_all() -> void:
	for screen in [hud, title, how_to, pause_menu, game_over]:
		screen.hide()
	_hint_wanted = false


func show_title_stats() -> void:
	var stats := [GameManager.best_score, GameManager.runs_played, GameManager.last_score]
	for i in stats.size():
		_stat_values[i].text = str(stats[i])


func show_title() -> void:
	hide_all()
	show_title_stats()
	title.show()
	_title_buttons[0].grab_focus()


## The hero hovers and waits for the first `fly` press.
func show_ready() -> void:
	hide_all()
	_refresh_hud()
	hud.show()
	_hint_wanted = true


func show_playing() -> void:
	_hint_wanted = false
	pause_menu.hide()
	hud.show()


func show_game_over(score: int, is_new_best: bool) -> void:
	hide_all()
	_go_score.text = "PEOPLE SAVED: %d" % score
	_go_best.text = "BEST: %d" % GameManager.best_score
	_go_new_best.visible = is_new_best
	game_over.show()
	# Lock the buttons briefly so a held Space can't skip the screen.
	for b in _go_buttons:
		b.disabled = true
	await get_tree().create_timer(INPUT_LOCK).timeout
	if not is_instance_valid(self) or not game_over.visible:
		return
	for b in _go_buttons:
		b.disabled = false
	_go_buttons[0].grab_focus()


func game_over_ready() -> bool:
	return game_over.visible and not _go_buttons[0].disabled


func flash_screen(strength := 0.8, time := 0.35) -> void:
	flash.color.a = strength
	create_tween().tween_property(flash, "color:a", 0.0, time)


func _on_state_changed(state: GameManager.State) -> void:
	match state:
		GameManager.State.PAUSED:
			pause_menu.show()
			_pause_buttons[0].grab_focus()
		GameManager.State.PLAYING:
			show_playing()


func _on_score_changed(score: int) -> void:
	_score_label.text = "SAVED %d" % score
	if score > 0:
		# Pop: scale up and settle back.
		_score_label.pivot_offset = _score_label.size / 2.0
		_score_label.scale = Vector2(1.6, 1.6)
		_score_label.modulate = GREEN
		var tween := create_tween().set_parallel()
		tween.tween_property(_score_label, "scale", Vector2.ONE, 0.25) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(_score_label, "modulate", Color.WHITE, 0.4)


func _refresh_sound_buttons(muted: bool) -> void:
	for b in _sound_buttons:
		b.text = "SOUND: OFF" if muted else "SOUND: ON"


func _refresh_hud() -> void:
	_score_label.text = "SAVED %d" % GameManager.score
	_best_label.text = "BEST %d" % GameManager.best_score


# --- Builders --------------------------------------------------------------

func _build_hud() -> Control:
	var c := _screen("HUD", 0.0)
	_score_label = _label("SAVED 0", 16, WHITE)
	_score_label.position = Vector2(6, 6)
	_score_label.size = Vector2(160, 18)
	c.add_child(_score_label)
	_best_label = _label("BEST 0", 8, DIM)
	_best_label.position = Vector2(7, 26)
	c.add_child(_best_label)
	_hint = _label("HOLD SPACE OR CLICK TO FLY", 8, YELLOW)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.position = Vector2(0, 170)
	_hint.size = Vector2(480, 10)
	c.add_child(_hint)
	return c


func _build_title() -> Control:
	var c := _screen("Title", 0.35)
	var box := _column(c, 34, 6)
	box.add_child(_label("RUSH HOUR", 24, YELLOW, true))
	box.add_child(_label("RESCUE", 16, RED, true))
	box.add_child(_spacer(2))
	box.add_child(_label("Aliens are abducting New York.", 8, WHITE, true))
	box.add_child(_label("Fly in and save who you can!", 8, WHITE, true))
	box.add_child(_spacer(6))
	_title_buttons.append(_button(box, "PLAY", func(): play_pressed.emit()))
	_title_buttons.append(_button(box, "HOW TO PLAY", _open_how_to))
	# SOUND and RESET share a row of half-width buttons.
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(row)
	_sound_buttons.append(_button(row, "", Sound.toggle_mute, 72))
	_reset_button = _button(row, "RESET", _on_reset_pressed, 72)
	_reset_button.focus_exited.connect(_cancel_reset)
	var quit := _button(box, "QUIT", func(): get_tree().quit())
	quit.visible = not OS.has_feature("web")  # browsers can't close the tab
	if quit.visible:
		_title_buttons.append(quit)
	c.add_child(_build_stats_bar())
	return c


func _build_how_to() -> Control:
	var c := _screen("HowToPlay", 0.75)
	var box := _column(c, 24, 7)
	box.add_child(_label("HOW TO PLAY", 16, YELLOW, true))
	box.add_child(_spacer(4))
	for line in [
		["HOLD SPACE, W, UP or CLICK to fly.", WHITE],
		["Let go to drop.", WHITE],
		["Touch people, pets and pods to save them.", GREEN],
		["Burning taxis and alien pods: +2!", YELLOW],
		["Dodge lasers and alien beams.", RED],
		["A red line means a beam is coming: move!", RED],
		["Don't crash into the street.", RED],
		["ESC or P pauses.  M mutes sound.", DIM],
	]:
		box.add_child(_label(line[0], 8, line[1], true))
	box.add_child(_spacer(6))
	var back := _button(box, "BACK", _close_how_to)
	back.name = "Back"
	return c


func _build_pause() -> Control:
	var c := _screen("Pause", 0.6)
	var box := _column(c, 70, 6)
	box.add_child(_label("PAUSED", 24, YELLOW, true))
	box.add_child(_spacer(8))
	_pause_buttons.append(_button(box, "RESUME", func(): GameManager.set_paused(false)))
	_pause_buttons.append(_button(box, "RESTART", func(): restart_pressed.emit()))
	_pause_buttons.append(_button(box, "MAIN MENU", func(): menu_pressed.emit()))
	_sound_buttons.append(_button(box, "", Sound.toggle_mute))
	box.add_child(_spacer(4))
	box.add_child(_label("ESC TO RESUME", 8, DIM, true))
	return c


func _build_game_over() -> Control:
	var c := _screen("GameOver", 0.6)
	var box := _column(c, 46, 6)
	box.add_child(_label("GAME OVER", 24, RED, true))
	box.add_child(_spacer(4))
	_go_score = _label("", 16, WHITE, true)
	box.add_child(_go_score)
	_go_new_best = _label("NEW BEST!", 16, YELLOW, true)
	box.add_child(_go_new_best)
	_go_best = _label("", 8, DIM, true)
	box.add_child(_go_best)
	box.add_child(_spacer(6))
	_go_buttons.append(_button(box, "RESTART", func(): restart_pressed.emit()))
	_go_buttons.append(_button(box, "MAIN MENU", func(): menu_pressed.emit()))
	box.add_child(_spacer(2))
	box.add_child(_label("SPACE TO RESTART", 8, DIM, true))
	return c


## Lifetime stats on a dark bar over the street, so they stay readable
## (playtest 2026-11-29: the dim text over the road was hard to read).
func _build_stats_bar() -> Control:
	var center := CenterContainer.new()
	center.position = Vector2(0, 246)
	center.size = Vector2(480, 20)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(INK, 0.9)
	sb.border_color = EDGE
	sb.set_border_width_all(1)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 4
	sb.content_margin_bottom = 3
	panel.add_theme_stylebox_override("panel", sb)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in 3:
		if i > 0:
			row.add_child(_label("·", 8, EDGE))
		row.add_child(_label(["BEST", "RUNS", "LAST"][i], 8, WHITE))
		var value := _label("0", 8, YELLOW)
		_stat_values.append(value)
		row.add_child(value)
	panel.add_child(row)
	center.add_child(panel)
	return center


## RESET asks first: one press arms it ("SURE?"), a second press within
## RESET_CONFIRM_TIME wipes the saved stats.
func _on_reset_pressed() -> void:
	if not _reset_armed:
		_reset_armed = true
		_reset_token += 1
		var token := _reset_token
		_reset_button.text = "SURE?"
		_reset_button.add_theme_color_override("font_color", RED)
		_reset_button.add_theme_color_override("font_focus_color", RED)
		_reset_button.add_theme_color_override("font_hover_color", RED)
		await get_tree().create_timer(RESET_CONFIRM_TIME).timeout
		if token == _reset_token and _reset_armed:
			_cancel_reset()
		return
	GameManager.reset_stats()
	_reset_token += 1
	_cancel_reset()
	_reset_button.text = "DONE"
	show_title_stats()


func _cancel_reset() -> void:
	if not is_instance_valid(_reset_button):
		return
	_reset_armed = false
	_reset_button.text = "RESET"
	for c in ["font_color", "font_focus_color", "font_hover_color"]:
		_reset_button.remove_theme_color_override(c)


func _open_how_to() -> void:
	title.hide()
	how_to.show()
	(how_to.find_child("Back", true, false) as Button).grab_focus()


func _close_how_to() -> void:
	show_title()
	_title_buttons[1].grab_focus()


# --- Helpers ---------------------------------------------------------------

## Full-screen layer with an optional dark tint behind it.
func _screen(screen_name: String, dim: float) -> Control:
	var c := Control.new()
	c.name = screen_name
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if dim > 0.0:
		var tint := ColorRect.new()
		tint.color = Color(INK, dim)
		tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		c.add_child(tint)  # also blocks clicks from reaching the game
	else:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE  # HUD lets clicks through
	return c


## Centered vertical stack starting `top` px from the top.
func _column(parent: Control, top: float, gap: int) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", gap)
	box.alignment = BoxContainer.ALIGNMENT_BEGIN
	box.position = Vector2(40, top)
	box.size = Vector2(400, 0)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(box)
	return box


func _label(text: String, font_size: int, color: Color, centered := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if centered:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _spacer(h: int) -> Control:
	var s := Control.new()
	s.custom_minimum_size = Vector2(0, h)
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return s


func _button(parent: Control, text: String, on_press: Callable, width := 150) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, 20)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(Sound.play_ui.bind("click"))
	b.pressed.connect(on_press)
	parent.add_child(b)
	return b


func _make_theme() -> Theme:
	var t := Theme.new()
	t.default_font = FONT
	t.default_font_size = 8
	t.set_color("font_outline_color", "Label", INK)
	t.set_constant("outline_size", "Label", 4)
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("1e1433")
		sb.border_color = EDGE
		sb.set_border_width_all(2)
		sb.set_content_margin_all(4)
		match state:
			"hover":
				sb.border_color = GREEN
			"focus":  # drawn on top of the button, so border only
				sb.draw_center = false
				sb.border_color = GREEN
			"pressed":
				sb.bg_color = Color("2c1f4a")
				sb.border_color = GREEN
			"disabled":
				sb.bg_color = Color("150e24")
				sb.border_color = Color("4a4360")
		t.set_stylebox(state, "Button", sb)
	t.set_color("font_color", "Button", WHITE)
	t.set_color("font_hover_color", "Button", GREEN)
	t.set_color("font_focus_color", "Button", GREEN)
	t.set_color("font_pressed_color", "Button", GREEN)
	t.set_color("font_hover_pressed_color", "Button", GREEN)
	t.set_color("font_disabled_color", "Button", Color("6a6380"))
	return t
