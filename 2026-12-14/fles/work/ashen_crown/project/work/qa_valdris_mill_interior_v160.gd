extends SceneTree

const TestWorldScene := preload("res://scenes/main.tscn")
const TEST_RECOVERY_PATH := "user://qa_v160_valdris_mill.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var world := TestWorldScene.instantiate()
	root.add_child(world)
	current_scene = world
	for _frame in range(8):
		await process_frame
	world.set("recovery_save_path", TEST_RECOVERY_PATH)
	world.get_node("RetroUI").call("hide_title_screen")
	world.set("opening_cinematic_running", false)
	var player := world.get("player") as CharacterBody3D
	var expansion := world.get_node("V40OpenWorldExpansion")
	var door := world.get_node_or_null("Door_ValdrisMill") as Area3D
	assert(player != null and door != null, "Valdris needs a real mill entrance in the world.")
	player.set_physics_process(false)

	world.set("quest_stage", 1)
	player.global_position = Vector3(0, float(world.call("_terrain_height", 0.0, 28.0)) + 0.08, 28.0)
	player.set_physics_process(true)
	for _frame in range(6):
		await physics_frame
	assert(str(expansion.get("current_interior")).is_empty(), "Aldric's warning should keep the mill closed until the Hollowborn is defeated.")

	player.set_physics_process(false)
	player.global_position = Vector3(0, float(world.call("_terrain_height", 0.0, 24.0)) + 0.08, 24.0)
	await physics_frame
	world.set("quest_stage", 2)
	player.global_position = Vector3(0, float(world.call("_terrain_height", 0.0, 28.0)) + 0.08, 28.0)
	player.set_physics_process(true)
	for _frame in range(40):
		await physics_frame
	assert(str(expansion.get("current_interior")) == "Valdris Mill", "After the fight, walking through the real doorway should enter the mill.")
	assert(expansion.get_node_or_null("ActiveInterior") != null, "The mill entrance must build its own interior.")
	assert(player.global_position.y > -1000.5 and player.global_position.y < -999.0, "The player should land on the mill's collision-backed floor.")

	var room := expansion.get_node("ActiveInterior")
	var memory := room.get_node_or_null("RoomMemory_ValdrisMill") as Area3D
	assert(memory != null, "The mill should contain its own discoverable trace.")
	var memory_text := str(world.call("interact_with", memory))
	assert(memory_text.contains("waterwheel") and world.get("world_flags").has("interior_discovery_valdris_mill"), "Reading the mill trace should record its distinct world memory.")

	player.set_physics_process(false)
	player.global_position = Vector3(0, -999.95, -2.3)
	player.set_physics_process(true)
	for _frame in range(6):
		await physics_frame
	assert(bool(expansion.get("interior_exit_nearby")), "The marked mill door should offer a usable return.")
	await expansion.call("_leave_interior")
	assert(str(expansion.get("current_interior")).is_empty(), "Leaving should clear the active room state.")
	assert(expansion.get_node_or_null("ActiveInterior") == null, "Leaving should remove the temporary interior.")
	assert(absf(player.global_position.z - 26.0) < 0.1, "The player should return safely outside the mill doorway.")

	print("VALDRIS_MILL_INTERIOR_V160_PASS: gated entry, collision-backed room, discovery, and return")
	world.queue_free()
	await process_frame
	if FileAccess.file_exists(TEST_RECOVERY_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_RECOVERY_PATH))
	quit(0)
