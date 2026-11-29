extends Node2D
## Scrolling NYC backdrop. Each ScrollLayer child moves left at its own
## fraction of GameManager's world speed; the street layer moves at full
## speed so it matches obstacles and civilians.

## y of the sidewalk's top edge: the hero dies when touching it.
const STREET_Y := 250.0

## World speed used on the title screen / before the run starts (px/s).
@export var idle_speed := 40.0


func _process(delta: float) -> void:
	var dx := _world_speed() * delta
	for child in get_children():
		if child is ScrollLayer:
			child.scroll(dx)


func _world_speed() -> float:
	match GameManager.state:
		GameManager.State.PLAYING:
			return GameManager.scroll_speed()
		GameManager.State.MENU:
			return idle_speed
		_:
			return 0.0  # stop dead on game over
