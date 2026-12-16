extends SceneTree

const MAIN := preload("res://scenes/main.tscn")
const CAPTURE_PATH := "res://work/thatchmere_runtime_review.png"

func _initialize() -> void:
	call_deferred("_capture")

func _capture() -> void:
	DisplayServer.window_set_size(Vector2i(1280, 720))
	var world := MAIN.instantiate() as Node3D
	root.add_child(world)
	current_scene = world
	for _frame in range(12): await process_frame
	if is_instance_valid(world.get("retro_ui")):
		world.get("retro_ui").call("hide_title_screen")
	var player := world.get("player") as CharacterBody3D
	player.set_physics_process(false)
	var ground := float(world.call("_streamed_terrain_height", -1100.0, -300.0))
	player.global_position = Vector3(-1100.0, ground + 0.08, -345.0)
	player.global_rotation.y = 0.0
	player.set("yaw", 0.0)
	player.set("pitch", -0.08)
	player.velocity = Vector3.ZERO
	for _frame in range(24): await process_frame
	var image := root.get_viewport().get_texture().get_image()
	var error := image.save_png(CAPTURE_PATH)
	if error != OK:
		push_error("Could not save Thatchmere visual review image: %s" % error)
		quit(1)
		return
	print("THATCHMERE_RUNTIME_REVIEW_CAPTURE %s %dx%d" % [CAPTURE_PATH, image.get_width(), image.get_height()])
	world.queue_free()
	await process_frame
	quit(0)
