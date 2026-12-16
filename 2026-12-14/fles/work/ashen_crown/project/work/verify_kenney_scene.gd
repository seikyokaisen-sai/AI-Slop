extends SceneTree

func _initialize() -> void:
	call_deferred("_verify")

func _verify() -> void:
	var packed := load("res://scenes/asset_trials/kenney_valdris_dock_trial.tscn") as PackedScene
	assert(packed != null, "Trial scene did not import")
	var scene := packed.instantiate()
	root.add_child(scene)
	await process_frame
	var expected := ["dock_side", "dock_corner", "stairs_wood", "ladder", "pulley", "barrels", "detail_crate_ropes", "pulley_crate"]
	for asset_name in expected:
		assert(scene.find_child(asset_name, true, false) != null, "Missing trial instance: %s" % asset_name)
	var counted := 0
	for child in scene.get_children():
		if child is Node3D and bool(child.get_meta("asset_trial_prop", false)):
			counted += 1
	assert(counted == 9, "Unexpected trial instance count: %d" % counted)
	var sign := scene.get_node_or_null("DockNotice") as Label3D
	assert(sign != null and sign.text.contains("WESTREACH"), "Region sign missing")
	print("PASS: isolated dock cluster loaded %d prop instances, region sign present." % counted)
	quit(0)
