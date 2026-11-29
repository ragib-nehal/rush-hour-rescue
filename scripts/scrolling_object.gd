class_name ScrollingObject
extends Node2D
## Base for anything that lives in the world and scrolls past the hero
## (zappers, civilians, ...). Moves left at GameManager's world speed while a
## run is playing, freezes otherwise, and frees itself once fully offscreen.

## Extra distance past the left edge before the object frees itself.
const OFFSCREEN_MARGIN := 24.0


## Half of the object's on-screen size along x and y (for placement/culling).
## Subclasses override this.
func half_extents() -> Vector2:
	return Vector2(16, 16)


func _physics_process(delta: float) -> void:
	if GameManager.is_playing():
		position.x -= GameManager.scroll_speed() * delta
	if position.x + half_extents().x < -OFFSCREEN_MARGIN:
		queue_free()
