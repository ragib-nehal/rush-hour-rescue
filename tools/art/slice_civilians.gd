extends SceneTree
## Slices the ChatGPT rescue-target sheets in docs/art/generated/ into
## native-resolution frames in assets/sprites/civilians/.
##
## Each frame is found as a run of opaque columns, downscaled by a per-sheet
## factor F (source px per game px) using the most common colour in each
## F x F block (keeps outlines crisp, no blur), and aligned with the other
## frames of the same character on its feet: bottom edge + the centre of its
## lower body, so a waving arm doesn't make the sprite jitter sideways.
##
## Run: godot --headless --script tools/art/slice_civilians.gd

const MeasureSheet := preload("res://tools/art/measure_sheet.gd")
const SRC := "res://docs/art/generated/"
const OUT := "res://assets/sprites/civilians/"

## sheet -> [factor, {name: [frame indices]}]
const SHEETS := {
	"new_yorkers.png": [9.5, {"office": [0, 1], "kid": [2, 3], "grandma": [4, 5], "vendor": [6, 7]}],
	"taxi_on_fire.png": [14.0, {"taxi": [0, 1]}],
	"alien_pod.png": [16.0, {"pod": [0, 1]}],
	"animals.png": [13.0, {"dog": [0, 1], "cat": [2, 3]}],
}


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for sheet: String in SHEETS:
		var img := Image.load_from_file(ProjectSettings.globalize_path(SRC + sheet))
		var f: float = SHEETS[sheet][0]
		var segs := MeasureSheet.segments(img, 30)
		var groups: Dictionary = SHEETS[sheet][1]
		for name: String in groups:
			var frames: Array[Image] = []
			var anchors: Array[Vector2i] = []
			for i: int in groups[name]:
				var small := downscale(img, segs[i], f)
				frames.append(small)
				anchors.append(anchor(small))
			var aligned := align(frames, anchors)
			for k in aligned.size():
				var path := "%s%s_%d.png" % [OUT, name, k + 1]
				aligned[k].save_png(ProjectSettings.globalize_path(path))
				print(path, " ", aligned[k].get_size())
	quit()


## Mode-of-block downscale. A block becomes transparent unless at least half
## of it is opaque; otherwise it takes the average of its most common colour.
static func downscale(img: Image, r: Rect2i, f: float) -> Image:
	var w := int(ceil(r.size.x / f))
	var h := int(ceil(r.size.y / f))
	var out := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for oy in h:
		for ox in w:
			var x0 := r.position.x + int(ox * f)
			var y0 := r.position.y + int(oy * f)
			var x1 := mini(r.position.x + int((ox + 1) * f), r.end.x)
			var y1 := mini(r.position.y + int((oy + 1) * f), r.end.y)
			var total := 0
			var opaque := 0
			var buckets := {}
			for y in range(y0, y1):
				for x in range(x0, x1):
					total += 1
					var c := img.get_pixel(x, y)
					if c.a <= 0.5:
						continue
					opaque += 1
					var key := (int(c.r * 15.0) << 8) | (int(c.g * 15.0) << 4) | int(c.b * 15.0)
					if not buckets.has(key):
						buckets[key] = [0, Vector3.ZERO]
					buckets[key][0] += 1
					buckets[key][1] += Vector3(c.r, c.g, c.b)
			if total == 0 or opaque * 2 < total:
				continue
			var best: Array = []
			for key in buckets:
				if best.is_empty() or buckets[key][0] > best[0]:
					best = buckets[key]
			var avg: Vector3 = best[1] / float(best[0])
			out.set_pixel(ox, oy, Color(avg.x, avg.y, avg.z, 1.0))
	return out


## (x, y) = centre of the lowest 40% of opaque pixels, bottom row.
static func anchor(img: Image) -> Vector2i:
	var bottom := 0
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.5:
				bottom = y
	var cut := bottom - int(img.get_height() * 0.4)
	var sum := 0.0
	var n := 0
	for y in range(maxi(cut, 0), bottom + 1):
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.5:
				sum += x
				n += 1
	return Vector2i(roundi(sum / maxf(n, 1)), bottom)


## Pads all frames onto one canvas so their anchors line up.
static func align(frames: Array[Image], anchors: Array[Vector2i]) -> Array[Image]:
	var left := 0
	var right := 0
	var up := 0
	var down := 0
	for i in frames.size():
		left = maxi(left, anchors[i].x)
		right = maxi(right, frames[i].get_width() - anchors[i].x)
		up = maxi(up, anchors[i].y)
		down = maxi(down, frames[i].get_height() - anchors[i].y)
	var out: Array[Image] = []
	for i in frames.size():
		var canvas := Image.create(left + right, up + down, false, Image.FORMAT_RGBA8)
		var dst := Vector2i(left - anchors[i].x, up - anchors[i].y)
		canvas.blit_rect(frames[i], Rect2i(Vector2i.ZERO, frames[i].get_size()), dst)
		out.append(canvas)
	return out
