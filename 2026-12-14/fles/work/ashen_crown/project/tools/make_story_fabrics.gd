extends SceneTree

const SIZE := 128
const FABRICS := [
	{"file":"kael_burgundy_braid.png", "base":Color(0.25, 0.035, 0.055), "light":Color(0.54, 0.12, 0.14), "thread":Color(0.72, 0.46, 0.26), "seed":3, "motif":"diagonal"},
	{"file":"mira_reedweave.png", "base":Color(0.12, 0.22, 0.21), "light":Color(0.23, 0.37, 0.32), "thread":Color(0.55, 0.48, 0.32), "seed":11, "motif":"reed"},
	{"file":"aldric_ashuniform.png", "base":Color(0.10, 0.13, 0.17), "light":Color(0.20, 0.24, 0.28), "thread":Color(0.48, 0.38, 0.24), "seed":23, "motif":"cross"},
	{"file":"rook_archivecloth.png", "base":Color(0.08, 0.13, 0.20), "light":Color(0.16, 0.25, 0.34), "thread":Color(0.63, 0.49, 0.27), "seed":31, "motif":"ledger"},
	{"file":"marden_refugewool.png", "base":Color(0.19, 0.16, 0.12), "light":Color(0.31, 0.27, 0.19), "thread":Color(0.43, 0.43, 0.31), "seed":47, "motif":"mend"}
]

func _initialize() -> void:
	var output_dir := ProjectSettings.globalize_path("res://textures")
	for fabric in FABRICS:
		var image := _make_fabric(fabric)
		var path := output_dir.path_join(str(fabric["file"]))
		var error := image.save_png(path)
		if error != OK:
			push_error("Could not save story fabric: " + path)
		else:
			print("Created " + path)
	quit()

func _make_fabric(fabric: Dictionary) -> Image:
	var image := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	var base: Color = fabric["base"]
	var light: Color = fabric["light"]
	var thread: Color = fabric["thread"]
	var seed_value := int(fabric["seed"])
	var motif := str(fabric["motif"])
	for y in range(SIZE):
		for x in range(SIZE):
			var warp := posmod(x + int(round(sin(float(y + seed_value) * 0.16) * 1.5)), 8)
			var weft := posmod(y + int(round(cos(float(x - seed_value) * 0.13) * 1.2)), 8)
			var fiber := sin(float(x * 71 + y * 113 + seed_value * 19) * 0.071) * 0.018
			var color := base
			if warp <= 1 or weft <= 1:
				color = color.lerp(light, 0.30)
			if warp == 0 and weft == 0:
				color = color.lightened(0.11)
			color = Color(clampf(color.r + fiber, 0.0, 1.0), clampf(color.g + fiber, 0.0, 1.0), clampf(color.b + fiber, 0.0, 1.0), 1.0)
			if _is_motif_pixel(x, y, motif):
				color = color.lerp(thread, 0.62)
			image.set_pixel(x, y, color)
	return image

func _is_motif_pixel(x: int, y: int, motif: String) -> bool:
	match motif:
		"diagonal":
			return posmod(x - y, 48) < 2 and posmod(y, 16) < 2
		"reed":
			return posmod(x + int(3.0 * sin(float(y) * 0.10)), 40) < 2 and posmod(y, 32) < 2
		"cross":
			return (posmod(x + y, 64) < 2 or posmod(x - y, 64) < 2) and posmod(x + y, 16) < 2
		"ledger":
			return (posmod(x, 32) == 2 and posmod(y, 40) < 7) or (posmod(y, 40) == 3 and posmod(x, 32) < 13)
		"mend":
			return posmod(x + y, 48) < 2 and (posmod(x, 24) < 4 or posmod(y, 24) < 4)
	return false
