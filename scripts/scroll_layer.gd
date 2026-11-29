class_name ScrollLayer
extends Node2D
## One horizontally tiling background layer. Draws as many copies of
## `texture` as needed to fill the screen, offset by the scroll amount.
## Offsets snap to whole pixels so pixel art doesn't shimmer.

@export var texture: Texture2D
## Integer upscale for the texture (the city layers are 240x135 -> 2x).
@export var texture_scale := 1
## Fraction of the world speed this layer moves at (1.0 = street level).
@export var speed_factor := 1.0

var offset := 0.0  # how far the layer has scrolled, wrapped to one tile


func scroll(world_dx: float) -> void:
	if texture == null:
		return
	var tile_w := texture.get_width() * texture_scale
	offset = fposmod(offset + world_dx * speed_factor, tile_w)
	queue_redraw()


func _draw() -> void:
	if texture == null:
		return
	var tile_w := texture.get_width() * texture_scale
	var tile_h := texture.get_height() * texture_scale
	var screen_w := get_viewport_rect().size.x
	var copies := int(ceil(screen_w / tile_w)) + 1
	var start_x := -floorf(offset)
	for i in copies:
		draw_texture_rect(texture, Rect2(start_x + i * tile_w, 0, tile_w, tile_h), false)
