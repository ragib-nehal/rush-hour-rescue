extends SceneTree
## Prints the opaque column segments (frames) of each sprite sheet and their
## bounding boxes. Usage: godot --headless --script tools/art/measure_sheet.gd -- sheet.png [min_gap]

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var img := Image.load_from_file(args[0])
	var gap := int(args[1]) if args.size() > 1 else 30
	for seg in segments(img, gap):
		print(seg)
	quit()


static func segments(img: Image, gap: int) -> Array[Rect2i]:
	var w := img.get_width()
	var h := img.get_height()
	var cols: Array[bool] = []
	for x in w:
		var any := false
		for y in h:
			if img.get_pixel(x, y).a > 0.5:
				any = true
				break
		cols.append(any)
	var out: Array[Rect2i] = []
	var start := -1
	var last := -1000
	for x in w:
		if cols[x]:
			if start < 0:
				start = x
			elif x - last > gap:
				out.append(_bbox(img, start, last))
				start = x
			last = x
	if start >= 0:
		out.append(_bbox(img, start, last))
	return out


static func _bbox(img: Image, x0: int, x1: int) -> Rect2i:
	var top := img.get_height()
	var bottom := -1
	for x in range(x0, x1 + 1):
		for y in img.get_height():
			if img.get_pixel(x, y).a > 0.5:
				top = mini(top, y)
				bottom = maxi(bottom, y)
	return Rect2i(x0, top, x1 - x0 + 1, bottom - top + 1)
