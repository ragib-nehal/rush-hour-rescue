class_name Spawner
extends Node
## Places zappers and civilians ahead of the hero, spaced by DISTANCE
## travelled rather than time, so gaps stay fair as the world speeds up.
##
## Each pattern reserves a horizontal "slot" (its own width), and the next
## pattern only starts after that slot plus a gap has scrolled in. Patterns
## therefore never overlap each other.
##
## Pattern A: one zapper + a "risky" rescue target placed near the beam.
## Pattern B: a free arc of 2-4 people/animals.
## Pattern C: a burning taxi on the street (swoop down to grab it).
##
## Difficulty (GameManager.difficulty(), 0 -> 1 over the speed ramp) shrinks
## the gaps, lengthens zappers, makes zapper+risky-civilian patterns more
## common and puts the risky civilians closer to the beam. From
## BEAM_START_TIME on, alien beams fire across the screen; the spawner keeps
## the screen clear of zappers while a beam is warning/firing so the only
## thing to dodge is the beam itself.
##
## Every civilian is checked to be grabbable AND survivable: a sweep across
## the pattern tracks every height the hero could be at (limited by how fast
## it can climb or dive at the current speed), cuts out the beam, forces the
## path through the civilian, and keeps the spot only if a path survives to
## the far side. The next zapper's opening is then chosen to be reachable
## from wherever that path comes out.

const ZAPPER_SCENE := preload("res://scenes/zapper.tscn")
const CIVILIAN_SCENE := preload("res://scenes/civilian.tscn")
const ALIEN_BEAM_SCENE := preload("res://scenes/alien_beam.tscn")
## Hero hitbox center x on screen (player at x 110, hitbox offset +3).
const HERO_X := 113.0
## Run time (s) when alien beams unlock.
const BEAM_START_TIME := 25.0

## Playfield limits for anything we spawn (y, px).
const PLAY_TOP := 6.0
const PLAY_BOTTOM := 246.0
## Where taxi wheels touch the road (the street art spans y 203-270).
const ROAD_Y := 267.0
const SCREEN_W := 480.0
## Minimum open vertical gap a zapper must leave for the hero to fly through.
const MIN_PASSAGE := 56.0
## Range of y the hero's hitbox CENTER can occupy (ceiling clamp to street).
const HERO_Y_MIN := 16.0
const HERO_Y_MAX := 238.0
## Hero hitbox half-size (horizontal capsule, 32 x 12).
const HERO_HALF := Vector2(16, 6)
## Extra clearance kept from the beam on top of the hitboxes touching (px).
const SAFETY := 3.0
## Hero center-band -> open passage (and back): hero half-height + margin.
const PASSAGE_PAD := 8.0
## Sweep step for the reachability check (px of world travel).
const SWEEP_STEP := 4.0

## Node that spawned objects are added to (drawn behind the hero).
@export var world_path: NodePath
## The hero, so alien beams can aim at it (optional).
@export var player_path: NodePath
## Distance before the first pattern (~3 s at the starting speed).
@export var first_spawn_distance := 660.0
## Empty distance between the end of one pattern and the start of the next,
## at difficulty 0 (x..y) and at difficulty 1.
@export var gap_start := Vector2(280, 380)
@export var gap_end := Vector2(170, 250)
## Chance of pattern A (zapper + risky civilian) vs pattern B (civilian
## arc), at difficulty 0 and 1.
@export var zapper_pattern_chance := Vector2(0.5, 0.78)
## Chance of pattern C (taxi on the street), checked before A/B.
@export_range(0.0, 1.0) var taxi_chance := 0.12
## Pattern A: chance the risky target is an alien pod, and chance it is a
## dog or cat (otherwise a person).
@export_range(0.0, 1.0) var pod_chance := 0.15
@export_range(0.0, 1.0) var animal_chance := 0.2
## Pattern A: distance range from the beam to the risky civilian (px), at
## difficulty 0 and 1. Every spot is still path-checked.
@export var risky_distance_start := Vector2(70, 130)
@export var risky_distance_end := Vector2(55, 95)
## Reject risky spots the hero can't grab and survive. Only turned off by
## tests, to compare against the old behaviour.
@export var verify_paths := true
## Zapper length range (px) at difficulty 0 and 1.
@export var zapper_length_start := Vector2(60, 95)
@export var zapper_length_end := Vector2(90, 135)
## Alien beam: seconds between beams, warning and firing time, each at
## difficulty 0 (x..y or x) and 1.
@export var beam_interval_start := Vector2(9, 13)
@export var beam_interval_end := Vector2(4.5, 7)
@export var beam_warn := Vector2(1.4, 0.9)
@export var beam_fire := Vector2(0.5, 0.65)

## How fast the hero can reliably change height, used to make sure the next
## zapper's opening is reachable from the previous one (px/s). Lower than the
## hero's real max speeds to leave room for acceleration and human reaction.
const VERTICAL_REACH_SPEED := 170.0

const ANGLES := [0.0, 90.0, 45.0, -45.0]

var distance := 0.0      # world distance travelled this run (px)
var _next_spawn_at := 0.0
var _world: Node2D
## Open vertical ranges (y) the previous zapper left for the hero, and the
## world x of its right edge. Used to keep consecutive zappers passable.
var _prev_passages: Array[Vector2] = []
var _prev_right_world := -INF
## World x of the right edge of the last thing spawned (any pattern).
var _last_right_world := -INF
var _player: Node2D
var _next_beam_time := BEAM_START_TIME
## While > -INF: a beam is planned to appear once `distance` reaches this.
var _beam_at := -INF
var _beam_plan := {}


func _ready() -> void:
	_world = get_node(world_path) if world_path else get_parent()
	_player = get_node_or_null(player_path) if player_path else null
	GameManager.run_started.connect(reset)
	reset()


func reset() -> void:
	distance = 0.0
	_next_spawn_at = first_spawn_distance
	_prev_passages.clear()
	_prev_right_world = -INF
	_last_right_world = -INF
	_next_beam_time = BEAM_START_TIME
	_beam_at = -INF


func _physics_process(delta: float) -> void:
	if not GameManager.is_playing():
		return
	distance += GameManager.scroll_speed() * delta
	if _beam_at == -INF and GameManager.elapsed >= _next_beam_time:
		_plan_beam()
	if _beam_at != -INF and distance >= _beam_at:
		_fire_beam()
	if distance >= _next_spawn_at:
		# Spawn slightly further right by however far we overshot this frame,
		# so spacing stays exact regardless of frame rate.
		var overshoot := distance - _next_spawn_at
		var left := SCREEN_W - overshoot
		var width := _spawn_pattern(left)
		_last_right_world = left + width + distance
		var gap := _ramp2(gap_start, gap_end)
		_next_spawn_at += width + randf_range(gap.x, gap.y)


## Lerp between a start and end value by the current difficulty.
func _ramp(a: float, b: float) -> float:
	return lerpf(a, b, GameManager.difficulty())


func _ramp2(a: Vector2, b: Vector2) -> Vector2:
	return a.lerp(b, GameManager.difficulty())


# --- Alien beam --------------------------------------------------------------

## Schedule a beam for once everything already spawned has passed the hero,
## and hold back new patterns until it has finished firing.
func _plan_beam() -> void:
	var speed := maxf(GameManager.scroll_speed(), GameManager.START_SPEED)
	var warn := _ramp(beam_warn.x, beam_warn.y)
	var fire := _ramp(beam_fire.x, beam_fire.y)
	# Starts when the last pattern's right edge is behind the hero.
	_beam_at = maxf(distance, _last_right_world - HERO_X + HERO_HALF.x + 8.0)
	# Speed keeps rising; overestimate distance covered while it runs, plus a
	# short breather before the next obstacle reaches the hero.
	var beam_end := _beam_at + speed * 1.15 * (warn + fire + 0.45)
	# A pattern spawned at the right edge reaches the hero after this much.
	var travel := SCREEN_W - (HERO_X + HERO_HALF.x + 10.0)
	_next_spawn_at = maxf(_next_spawn_at, beam_end - travel)
	_beam_plan = {"warn": warn, "fire": fire, "end": beam_end}


func _fire_beam() -> void:
	var y := HERO_Y_MIN + randf() * (HERO_Y_MAX - HERO_Y_MIN)
	if is_instance_valid(_player):
		y = _player.global_position.y + 1.0
	var beam: AlienBeam = ALIEN_BEAM_SCENE.instantiate()
	beam.configure(_player, y, _beam_plan.warn, _beam_plan.fire)
	_add(beam)
	# The beam aims at the hero, who only has to sidestep it: the next
	# zapper's opening must be reachable from near the beam line, starting
	# from where the hero is when the beam ends.
	_prev_passages = [Vector2(y - 40.0, y + 40.0)]
	_prev_right_world = _beam_plan.end + HERO_X
	var interval := _ramp2(beam_interval_start, beam_interval_end)
	_next_beam_time = GameManager.elapsed + _beam_plan.warn + _beam_plan.fire \
			+ randf_range(interval.x, interval.y)
	_beam_at = -INF


## Spawns one pattern starting at x = left (screen coords). Returns its width.
func _spawn_pattern(left: float) -> float:
	if randf() < taxi_chance:
		var w := _pattern_taxi(left)
		if w > 0.0:
			return w
	if randf() < _ramp(zapper_pattern_chance.x, zapper_pattern_chance.y):
		return _pattern_zapper(left)
	return _pattern_civilian_arc(left)


# --- Pattern A ---------------------------------------------------------------

func _pattern_zapper(left: float) -> float:
	var z: Zapper = ZAPPER_SCENE.instantiate()
	var angle: float = ANGLES.pick_random()
	var lengths := _ramp2(zapper_length_start, zapper_length_end)
	var length := randf_range(lengths.x, lengths.y)
	z.configure(length, angle)
	var half := z.half_extents()
	z.position = Vector2(left + half.x, _zapper_y(half.y, left))
	_add(z)

	var width := half.x * 2.0
	var k := _pick_risky_kind()
	var spot = _risky_spot(z, length, angle, k)
	if spot == null:
		_prev_passages = _passages(z.position.y, half.y)
		_prev_right_world = z.position.x + half.x + distance
		return width
	var c: Civilian = CIVILIAN_SCENE.instantiate()
	c.kind = k
	c.position = spot.pos
	_add(c)
	# The next zapper must be reachable from where the rescue path comes out.
	_prev_passages = _to_passages(spot.exit)
	_prev_right_world = spot.exit_x + distance
	width = maxf(width, spot.pos.x + c.half_extents().x - left)
	return width


func _pick_risky_kind() -> String:
	var r := randf()
	if r < pod_chance:
		return "pod"
	if r < pod_chance + animal_chance:
		return Civilian.ANIMALS.pick_random()
	return Civilian.PEOPLE.pick_random()


## Pick a zapper center y that stays on screen, leaves a passage, and whose
## passage the hero can reach in time from the previous zapper's passage.
func _zapper_y(half_y: float, left: float) -> float:
	var lo := PLAY_TOP + half_y
	var hi := PLAY_BOTTOM - half_y
	var reach := INF
	if not _prev_passages.is_empty():
		var gap_px := (left + distance) - _prev_right_world
		reach = gap_px / maxf(GameManager.scroll_speed(), 1.0) * VERTICAL_REACH_SPEED
	var fallback := lo
	for i in 16:
		var y := randf_range(lo, hi)
		var passages := _passages(y, half_y)
		if passages.is_empty():
			continue
		fallback = y
		if _reachable(passages, reach):
			return y
	# Fallback: a zapper hugging an edge leaves the biggest passage. Prefer the
	# edge whose passage is reachable.
	for y in [lo, hi]:
		if _reachable(_passages(y, half_y), reach):
			return y
	return fallback


## Open y-ranges above and below a zapper that are at least MIN_PASSAGE tall.
func _passages(y: float, half_y: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	if (y - half_y) - PLAY_TOP >= MIN_PASSAGE:
		out.append(Vector2(PLAY_TOP, y - half_y))
	if PLAY_BOTTOM - (y + half_y) >= MIN_PASSAGE:
		out.append(Vector2(y + half_y, PLAY_BOTTOM))
	return out


## True if some passage overlaps (by at least half a passage) a previous
## passage widened by `reach` in both directions.
func _reachable(passages: Array[Vector2], reach: float) -> bool:
	if _prev_passages.is_empty() or reach == INF:
		return not passages.is_empty()
	for p in passages:
		for q in _prev_passages:
			var lo := maxf(p.x, q.x - reach)
			var hi := minf(p.y, q.y + reach)
			if hi - lo >= MIN_PASSAGE * 0.5:
				return true
	return false


## A spot 60-120 px from the beam, on screen, not touching the zapper, that
## the hero can reach and then survive. Returns {pos, exit, exit_x} or null
## (the zapper then spawns alone). `exit` is the set of hero heights still
## possible after the pattern, at screen x `exit_x`.
func _risky_spot(z: Zapper, length: float, angle_deg: float, k: String):
	var a := deg_to_rad(angle_deg)
	var along := Vector2(cos(a), sin(a))
	var normal := Vector2(-along.y, along.x)
	var half_x := Civilian.sprite_half(k).x + 3.0
	var top := Civilian.top_extent(k)
	var bottom := Civilian.bottom_extent(k)
	var risky := _ramp2(risky_distance_start, risky_distance_end)
	for i in 20:
		var t := randf_range(-0.4, 0.4) * length
		var d := randf_range(risky.x, risky.y)
		var side := 1.0 if randf() < 0.5 else -1.0
		var p := z.position + along * t + normal * d * side
		# Keep the sprite, bubble and label on screen.
		if p.y - top < PLAY_TOP or p.y + bottom > PLAY_BOTTOM:
			continue
		if p.x - half_x < z.position.x - z.half_extents().x - 40.0:
			continue  # don't hang far out in front of the zapper
		if _distance_to_zapper(p, z, length, a) < risky.x - 1.0:
			continue
		var sweep := _sweep_through(z, length, a, p, Civilian.grab_half_height(k))
		if verify_paths and sweep.is_empty():
			continue  # can't grab it without hitting the beam
		if sweep.is_empty():
			return {"pos": p, "exit": [Vector2(PLAY_TOP, PLAY_BOTTOM)] as Array[Vector2], "exit_x": p.x}
		return {"pos": p, "exit": sweep.band, "exit_x": sweep.x}
	return null


## Sweeps hero heights from x0 to past the zapper. The path must pass through
## y = civ.y +/- grab at civ.x. Returns {band, x} for the surviving heights at
## the end, or {} if no path exists.
func _sweep_through(z: Zapper, length: float, a: float, civ: Vector2, grab: float) -> Dictionary:
	# A little faster than now: the world keeps speeding up during the pattern.
	var speed := maxf(GameManager.scroll_speed(), GameManager.START_SPEED) * 1.1
	var climb := SWEEP_STEP / speed * VERTICAL_REACH_SPEED
	var along := Vector2(cos(a), sin(a))
	var seg_a := z.position - along * length / 2.0
	var seg_b := z.position + along * length / 2.0
	var x := minf(z.position.x - z.half_extents().x, civ.x) - 2.0 * SWEEP_STEP
	var x_end := maxf(z.position.x + z.half_extents().x, civ.x) + HERO_HALF.x + SWEEP_STEP
	var band := _start_band(x)
	var grabbed := false
	while x <= x_end:
		band = _expand(band, climb)
		var blocked := _beam_band(seg_a, seg_b, x)
		if blocked.y >= blocked.x:
			band = _subtract(band, blocked)
		if not grabbed and x >= civ.x:
			band = _intersect(band, Vector2(civ.y - grab, civ.y + grab) + Vector2(2, -2))
			grabbed = true
		if band.is_empty():
			return {}
		x += SWEEP_STEP
	return {"band": band, "x": x}


## Heights the hero can be at when reaching screen x, given the previous
## zapper (or anywhere, if there was none or it's far enough back).
func _start_band(x: float) -> Array[Vector2]:
	var full: Array[Vector2] = [Vector2(HERO_Y_MIN, HERO_Y_MAX)]
	if _prev_passages.is_empty():
		return full
	var speed := maxf(GameManager.scroll_speed(), GameManager.START_SPEED) * 1.1
	var reach := maxf((x + distance) - _prev_right_world, 0.0) / speed * VERTICAL_REACH_SPEED
	var band: Array[Vector2] = []
	for p in _prev_passages:
		band.append(Vector2(p.x + PASSAGE_PAD, p.y - PASSAGE_PAD))
	return _expand(band, reach)


## Hero-center y range that would touch the beam if the hero were at x.
## Returns (1, 0) (empty) if the beam doesn't reach this x.
func _beam_band(seg_a: Vector2, seg_b: Vector2, x: float) -> Vector2:
	var reach_x := HERO_HALF.x + 6.0  # hero half-width + emitter radius
	var lo_x := x - reach_x
	var hi_x := x + reach_x
	var dx := seg_b.x - seg_a.x
	var t0 := 0.0
	var t1 := 1.0
	if absf(dx) < 0.001:
		if seg_a.x < lo_x or seg_a.x > hi_x:
			return Vector2(1, 0)
	else:
		var ta := (lo_x - seg_a.x) / dx
		var tb := (hi_x - seg_a.x) / dx
		t0 = maxf(0.0, minf(ta, tb))
		t1 = minf(1.0, maxf(ta, tb))
		if t0 > t1:
			return Vector2(1, 0)
	var y0 := lerpf(seg_a.y, seg_b.y, t0)
	var y1 := lerpf(seg_a.y, seg_b.y, t1)
	var pad := 6.0 + HERO_HALF.y + SAFETY  # emitter radius / beam + hero
	return Vector2(minf(y0, y1) - pad, maxf(y0, y1) + pad)


## Widen every range by `r` both ways, clip to the hero's limits, merge.
func _expand(band: Array[Vector2], r: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for v in band:
		var w := Vector2(maxf(v.x - r, HERO_Y_MIN), minf(v.y + r, HERO_Y_MAX))
		if w.y < w.x:
			continue
		if not out.is_empty() and w.x <= out[-1].y:
			out[-1].y = maxf(out[-1].y, w.y)
		else:
			out.append(w)
	return out


## Remove the range `cut` from every range. Slivers under 2 px are dropped.
func _subtract(band: Array[Vector2], cut: Vector2) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for v in band:
		if cut.x - v.x >= 2.0:
			out.append(Vector2(v.x, minf(v.y, cut.x)))
		if v.y - cut.y >= 2.0:
			out.append(Vector2(maxf(v.x, cut.y), v.y))
	return out


func _intersect(band: Array[Vector2], keep: Vector2) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for v in band:
		var w := Vector2(maxf(v.x, keep.x), minf(v.y, keep.y))
		if w.y - w.x >= 0.0:
			out.append(w)
	return out


## Hero-center ranges -> open passages (the format _reachable expects).
func _to_passages(band: Array[Vector2]) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for v in band:
		out.append(Vector2(v.x - PASSAGE_PAD, v.y + PASSAGE_PAD))
	return out


## Shortest distance from point p to the zapper's beam segment.
static func _distance_to_zapper(p: Vector2, z: Node2D, length: float, a: float) -> float:
	var along := Vector2(cos(a), sin(a))
	var start := z.position - along * length / 2.0
	var end := z.position + along * length / 2.0
	return p.distance_to(Geometry2D.get_closest_point_to_segment(p, start, end))


# --- Pattern B ---------------------------------------------------------------

func _pattern_civilian_arc(left: float) -> float:
	var count := randi_range(2, 4)
	var kinds: Array[String] = []
	var half_w := 0.0
	var top := 0.0
	var bottom := 0.0
	for i in count:
		var k: String = (Civilian.ANIMALS if randf() < 0.25 else Civilian.PEOPLE).pick_random()
		kinds.append(k)
		half_w = maxf(half_w, Civilian.sprite_half(k).x + 3.0)
		top = maxf(top, Civilian.top_extent(k))
		bottom = maxf(bottom, Civilian.bottom_extent(k))
	# Wide enough that neighbours' labels (~44 px) and bubbles never overlap.
	var spacing := maxf(48.0, half_w * 2.0 + 4.0)
	# Keep the arc's climb within what the hero can follow at this speed.
	var speed := maxf(GameManager.scroll_speed(), GameManager.START_SPEED) * 1.1
	var follow := spacing * (count - 1) / 2.0 / speed * VERTICAL_REACH_SPEED
	var amp := minf(randf_range(14.0, 36.0), follow) * (1.0 if randf() < 0.5 else -1.0)
	var lo := PLAY_TOP + top + maxf(-amp, 0.0)
	var hi := PLAY_BOTTOM - bottom - maxf(amp, 0.0)
	# The arc's ends sit at center_y: pick one the hero can reach.
	var center_y := randf_range(lo, hi)
	var band := _start_band(left)
	for i in 12:
		if not _intersect(band, Vector2(center_y - 10, center_y + 10)).is_empty():
			break
		center_y = randf_range(lo, hi)
	for i in count:
		# Parabolic arc: ends at center_y, middle bulges up (amp > 0) or down.
		var u := (i / float(count - 1)) * 2.0 - 1.0 if count > 1 else 0.0
		var c: Civilian = CIVILIAN_SCENE.instantiate()
		c.kind = kinds[i]
		c.position = Vector2(left + half_w + i * spacing, center_y - amp * (1.0 - u * u))
		_add(c)
	var width := half_w * 2.0 + (count - 1) * spacing
	# A hero that followed the arc ends near center_y: the next zapper's
	# opening must be reachable from there.
	_prev_passages = [Vector2(center_y - 28.0, center_y + 28.0)]
	_prev_right_world = left + width + distance
	return width


# --- Pattern C ---------------------------------------------------------------

## A burning taxi parked on the road. Returns 0 (spawns nothing) if the hero
## couldn't get down to it in time from the previous zapper's opening.
func _pattern_taxi(left: float) -> float:
	var h := Civilian.sprite_half("taxi")
	var pos := Vector2(left + h.x + 3.0, ROAD_Y - h.y)
	var grab := Civilian.grab_half_height("taxi")
	var mid := pos.y + Civilian.grab_offset_y("taxi")
	var reach_band := _intersect(_start_band(pos.x - h.x), Vector2(mid - grab + 2.0, mid + grab - 2.0))
	if reach_band.is_empty():
		return 0.0
	var c: Civilian = CIVILIAN_SCENE.instantiate()
	c.kind = "taxi"
	c.position = pos
	_add(c)
	# A hero who grabbed it is low over the street: the next zapper must
	# leave a reachable opening from down there.
	_prev_passages = _to_passages(reach_band)
	_prev_right_world = pos.x + h.x + distance
	return h.x * 2.0 + 6.0


func _add(node: Node2D) -> void:
	_world.add_child(node)
