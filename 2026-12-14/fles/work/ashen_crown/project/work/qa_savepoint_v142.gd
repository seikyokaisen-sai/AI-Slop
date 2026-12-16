extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	assert(packed != null)
	var world := packed.instantiate()
	root.add_child(world)
	current_scene = world
	await process_frame
	var expansion := world.get_node("V40OpenWorldExpansion")
	for safehouse in ["Valdris Inn", "Tidewatch Inn", "Greyfen Archive", "Cinderwatch Smithy", "Southwatch Tavern", "Crownscar Warm Room"]:
		expansion.call("_make_interior_room", safehouse, "QA-only room construction")
		await process_frame
		var key: String = "ChroniclePoint_" + safehouse.replace(" ", "")
		var point := expansion.get_node_or_null("ActiveInterior/" + key) as Area3D
		assert(is_instance_valid(point), "missing save point in " + safehouse)
		assert(point.is_in_group("player_interaction_targets"), "save point is not targetable in " + safehouse)
		assert(str(point.get_meta("interactable", "")) == "save_point", "wrong interaction kind in " + safehouse)
		expansion.get_node("ActiveInterior").queue_free()
		await process_frame
	var previews: Array = world.call("get_save_slots")
	assert(previews.size() == 8, "UI/backend must expose eight slots")
	assert(world.get("retro_ui").has_method("open_save_slots"), "slot modal should be available to the save-point interaction")
	expansion.set("current_interior", "Valdris Inn")
	expansion.set("return_position", Vector3(27.5, 0.0, -19.5))
	var saved_position: Vector3 = world.call("_position_for_save")
	assert(saved_position == Vector3(27.5, 0.0, -19.5), "an interior safehouse save should restore outside the door")
	world.queue_free()
	await process_frame
	print("SAVEPOINT_V142_PASS: six authored safehouse points, interactable groups, eight slots, outside-door restore position")
	quit(0)
