extends SceneTree

func _initialize() -> void:
	call_deferred("_verify_all")

func _verify_all() -> void:
	var checks := [
		{"path":"res://scenes/asset_trials/kenney_frostspine_tower_trial.tscn", "expected":7, "label":"TrialLabel"},
		{"path":"res://scenes/asset_trials/kenney_blackpine_foliage_trial.tscn", "expected":10, "label":"TrailName"}
	]
	for check in checks:
		var packed := load(str(check.path)) as PackedScene
		assert(packed != null, "Could not import trial scene: %s" % check.path)
		var scene := packed.instantiate()
		root.add_child(scene)
		await process_frame
		var count := 0
		for child in scene.get_children():
			if child is Node3D and bool(child.get_meta("asset_trial_prop", false)):
				count += 1
		assert(count == int(check.expected), "Unexpected prop count in %s: %d" % [check.path, count])
		assert(scene.get_node_or_null(str(check.label)) != null, "Missing trial region label in %s" % check.path)
		assert(scene.get_node_or_null("TrialCamera") != null, "Missing trial camera in %s" % check.path)
		print("PASS %s; %d props, camera and label loaded." % [check.path.get_file(), count])
		scene.queue_free()
	await process_frame
	quit(0)
