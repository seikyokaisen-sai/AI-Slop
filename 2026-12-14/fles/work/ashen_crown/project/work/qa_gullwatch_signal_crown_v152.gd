extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const RECOVERY := "user://qa_v152_gullwatch_signal_crown.cfg"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game := MainScene.instantiate()
	game.set("recovery_save_path", RECOVERY)
	root.add_child(game)
	for _frame in range(5):
		await process_frame
	paused = false
	game.get_node("RetroUI").call("hide_title_screen")
	game.set("opening_cinematic_running", false)
	for _frame in range(8):
		await process_frame

	var city := game.get_node_or_null("V40OpenWorldExpansion/GullwatchCityDistrict") as Node3D
	assert(is_instance_valid(city), "Gullwatch must remain installed through the world expansion.")
	var tower := city.get_node_or_null("GullwatchNineLanternSignalTower") as Node3D
	assert(is_instance_valid(tower), "the Nine-Lantern signal station should build in Gullwatch.")

	var platform := tower.get_node_or_null("GullwatchNineLanternPlatform") as MeshInstance3D
	assert(is_instance_valid(platform), "the signal crown needs a visible upper work platform.")
	var platform_has_collision := false
	for body in tower.find_children("*", "StaticBody3D", true, false):
		if not body.global_position.is_equal_approx(platform.global_position):
			continue
		for child in body.get_children():
			if child is CollisionShape3D and child.shape is BoxShape3D:
				platform_has_collision = true
				break
		if platform_has_collision:
			break
	if not platform_has_collision:
		push_error("the upper signal platform must be collision-backed.")
		game.queue_free()
		await process_frame
		quit(1)
		return

	var lanterns := tower.find_children("SignalLantern*", "Node3D", true, false)
	assert(lanterns.size() == 9, "the harbor signal needs exactly nine shuttered lantern housings.")
	for lantern in lanterns:
		var lens := lantern.get_node_or_null("SignalLens") as MeshInstance3D
		var glass := lens.material_override as StandardMaterial3D if lens != null else null
		assert(glass != null and glass.emission_enabled, "each shutter needs a low-cost visible amber lens.")
	assert(tower.find_children("*", "OmniLight3D", true, false).is_empty(), "the station must not add dynamic lights.")
	assert(tower.find_children("*", "CollisionShape3D", true, false).size() >= 2, "the climb route and deck need collision shapes.")

	var climb := tower.get_node_or_null("GullwatchSignalCrownLadder") as Area3D
	var descend := tower.get_node_or_null("GullwatchSignalCrownLanding") as Area3D
	assert(is_instance_valid(climb) and is_instance_valid(descend), "the service ladder must be climbable and reversible.")
	var climb_start: Variant = climb.get_meta("traversal_start")
	var climb_end: Variant = climb.get_meta("traversal_destination")
	var descend_start: Variant = descend.get_meta("traversal_start")
	var descend_end: Variant = descend.get_meta("traversal_destination")
	assert(climb_start is Vector3 and climb_end is Vector3, "the climb needs authored endpoints.")
	assert(descend_start is Vector3 and descend_end is Vector3, "the descent needs authored endpoints.")
	assert(climb_start.distance_to(descend_end) < 0.01 and climb_end.distance_to(descend_start) < 0.01, "the descent must return to the physical ladder foot.")
	assert(climb_end.y - climb_start.y > 0.8 and climb_end.y - climb_start.y <= 7.0, "the authored rise must fit the player's climb limits.")
	assert(Vector2(climb_end.x - climb_start.x, climb_end.z - climb_start.z).length() <= 2.0, "the upper landing must remain within the ladder's authored reach.")
	assert(absf(climb_start.y - float(game.call("_terrain_height", climb_start.x, climb_start.z))) < 0.2, "the ladder foot must meet the real Gullwatch terrain.")
	var player := game.get("player") as CharacterBody3D
	player.global_position = climb_start
	player.velocity = Vector3.ZERO
	await physics_frame
	if not await _traverse_and_check(player, climb, climb_end):
		push_error("the player should physically complete the signal-station climb.")
		game.queue_free()
		await process_frame
		quit(1)
		return
	await physics_frame
	if not await _traverse_and_check(player, descend, descend_end):
		push_error("the player should physically return from the signal station.")
		game.queue_free()
		await process_frame
		quit(1)
		return

	var register := game.get_node_or_null("Nine-Lantern Shutter Register") as Area3D
	assert(is_instance_valid(register), "the shutter register must explain the station's working and story purpose.")
	assert(str(register.get_meta("description")).contains("passenger book changed"), "the register should connect the signal mechanism to the harbor record.")

	for existing_name in [
		"Harbor Queue Ledger",
		"Gullwatch Order Shutter",
		"Unclaimed Name Plate",
		"Ropewalk Shift Slate",
		"Net Loft Drying Rack",
		"Salt Ledger Tide Mark",
		"Widow's Tide Orrery"
	]:
		assert(game.get_node_or_null(NodePath(existing_name)) != null, "existing Gullwatch story interaction moved or disappeared: " + existing_name)
	assert(city.get_node_or_null("WidowTideOrreryLadder") != null, "the existing quay traversal route must remain intact.")
	assert(game.get_node_or_null("Door_GullwatchRopewalk") != null, "the existing Ropewalk interior must remain intact.")

	print("GULLWATCH_SIGNAL_CROWN_V152_PASS: integrated nine-lantern work platform, collision, reversible terrain-aligned climb, shutter register, and existing Gullwatch story/route contracts")
	game.queue_free()
	await process_frame
	var recovery_path := ProjectSettings.globalize_path(RECOVERY)
	if FileAccess.file_exists(recovery_path):
		DirAccess.remove_absolute(recovery_path)
	quit(0)


func _traverse_and_check(player: CharacterBody3D, anchor: Area3D, destination: Vector3) -> bool:
	player.call("_begin_authored_traversal", anchor)
	for _frame in range(120):
		await physics_frame
		if not bool(player.get("authored_traversal_active")):
			return player.global_position.distance_to(destination) < 0.2
	return false
