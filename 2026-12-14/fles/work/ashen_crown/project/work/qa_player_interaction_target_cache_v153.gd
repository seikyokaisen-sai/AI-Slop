extends SceneTree

const PlayerScript := preload("res://scripts/player.gd")
const CACHE_REFRESH_MSEC := 250


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var player := PlayerScript.new() as CharacterBody3D
	root.add_child(player)
	var camera := Camera3D.new()
	camera.position = Vector3(0.0, 1.0, 0.0)
	player.add_child(camera)
	player.set("pivot", player)
	player.call("_refresh_camera_cache")
	assert(player.get("_cached_camera") == camera, "The camera should be cached after the pivot becomes available.")

	var initial_target := _add_target("InitialTarget")
	initial_target.set_meta("interactable", "gullwatch_signal_evidence")
	initial_target.set_meta("display_name", "Signal Evidence")
	assert(_target_from_view(player, camera) == initial_target, "The first fallback query should populate and use the initial roster.")
	assert(str(player.call("get_interaction_prompt")).begins_with("E  EXAMINE"), "Gullwatch signal evidence should use an examine prompt.")
	initial_target.set_meta("interactable", "gullwatch_signal_register")
	assert(str(player.call("get_interaction_prompt")).begins_with("E  INTERACT"), "The signal register should remain an interact prompt.")
	initial_target.set_meta("interactable", "gullwatch_signal_evidence")
	for _check in range(12):
		assert(_target_from_view(player, camera) == initial_target, "Repeated fallback checks should keep selecting the cached target.")

	initial_target.remove_from_group("player_interaction_targets")
	assert(_target_from_view(player, camera) == null, "A removed group member must stop being targetable before the next roster refresh.")
	initial_target.add_to_group("player_interaction_targets")
	initial_target.visible = false
	assert(_target_from_view(player, camera) == null, "A hidden cached target must never be selected.")
	initial_target.visible = true
	assert(_target_from_view(player, camera) == initial_target, "A visible cached target should become targetable again.")
	root.remove_child(initial_target)
	assert(_target_from_view(player, camera) == null, "A target removed from the scene tree must not be selected.")

	initial_target.remove_from_group("player_interaction_targets")
	assert(_target_from_view(player, camera) == null)
	player.set("_interaction_target_roster_refreshed_msec", Time.get_ticks_msec())
	var added_target := _add_target("AddedTarget")
	assert(_target_from_view(player, camera) == null, "A newly added target should wait for the bounded roster refresh.")
	await create_timer(float(CACHE_REFRESH_MSEC + 50) / 1000.0).timeout
	assert(_target_from_view(player, camera) == added_target, "A group addition should be available by the refresh deadline.")

	added_target.queue_free()
	await process_frame
	assert(_target_from_view(player, camera) == null, "A freed cached object must not produce a stale target.")
	print("PLAYER_INTERACTION_TARGET_CACHE_V153_PASS: initial target, repeated checks, additions, removals, visibility, freed target")
	player.queue_free()
	await process_frame
	quit(0)


func _add_target(target_name: String) -> Area3D:
	var target := Area3D.new()
	target.name = target_name
	target.position = Vector3(0.0, 0.0, -1.0)
	root.add_child(target)
	target.add_to_group("player_interaction_targets")
	return target


func _target_from_view(player: CharacterBody3D, camera: Camera3D) -> Area3D:
	return player.call("_interaction_target_from_view", camera) as Area3D
