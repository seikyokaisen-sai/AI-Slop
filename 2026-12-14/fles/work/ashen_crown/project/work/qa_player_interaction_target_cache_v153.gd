extends SceneTree

const PlayerScript := preload("res://scripts/player.gd")
const CACHE_REFRESH_MSEC := 250

var failures: PackedStringArray = []


func _initialize() -> void:
	call_deferred("_run")


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func _run() -> void:
	for action in ["look_left", "look_right", "look_up", "look_down"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	var player := PlayerScript.new() as CharacterBody3D
	root.add_child(player)
	var pivot := Node3D.new()
	pivot.name = "CameraPivot"
	player.add_child(pivot)
	var camera := Camera3D.new()
	camera.name = "Camera3D"
	camera.position = Vector3(0.0, 1.0, 0.0)
	pivot.add_child(camera)
	player.set("pivot", pivot)
	player.call("_refresh_camera_cache")
	if player.get("_cached_camera") != camera:
		_check(false, "The camera should be cached after the pivot becomes available.")
		player.queue_free()
		await process_frame
		_finish()
		return

	var initial_target := _add_target("InitialTarget")
	initial_target.set_meta("interactable", "gullwatch_signal_evidence")
	initial_target.set_meta("display_name", "Signal Evidence")
	_check(_target_from_view(player, camera) == initial_target, "The first fallback query should populate and use the initial roster.")
	_check(str(player.call("get_interaction_prompt")).begins_with("E  EXAMINE"), "Gullwatch signal evidence should use an examine prompt.")
	initial_target.set_meta("interactable", "gullwatch_signal_register")
	_check(str(player.call("get_interaction_prompt")).begins_with("E  INTERACT"), "The signal register should remain an interact prompt.")
	initial_target.set_meta("interactable", "gullwatch_signal_evidence")
	for _iteration in range(12):
		_check(_target_from_view(player, camera) == initial_target, "Repeated fallback checks should keep selecting the cached target.")

	initial_target.remove_from_group("player_interaction_targets")
	_check(_target_from_view(player, camera) == null, "A removed group member must stop being targetable before the next roster refresh.")
	initial_target.add_to_group("player_interaction_targets")
	initial_target.visible = false
	_check(_target_from_view(player, camera) == null, "A hidden cached target must never be selected.")
	initial_target.visible = true
	_check(_target_from_view(player, camera) == initial_target, "A visible cached target should become targetable again.")
	root.remove_child(initial_target)
	_check(_target_from_view(player, camera) == null, "A target removed from the scene tree must not be selected.")

	initial_target.remove_from_group("player_interaction_targets")
	_check(_target_from_view(player, camera) == null, "A detached group member should not be targetable.")
	player.set("_interaction_target_roster_refreshed_msec", Time.get_ticks_msec())
	var added_target := _add_target("AddedTarget")
	_check(_target_from_view(player, camera) == null, "A newly added target should wait for the bounded roster refresh.")
	while Time.get_ticks_msec() - int(player.get("_interaction_target_roster_refreshed_msec")) < CACHE_REFRESH_MSEC:
		await process_frame
	var refreshed_target := _target_from_view(player, camera)
	_check(refreshed_target == added_target, "A group addition should be available by the refresh deadline.")

	initial_target.queue_free()
	added_target.queue_free()
	await process_frame
	_check(_target_from_view(player, camera) == null, "A freed cached object must not produce a stale target.")
	player.queue_free()
	await process_frame
	_finish()


func _add_target(target_name: String) -> Area3D:
	var target := Area3D.new()
	target.name = target_name
	target.position = Vector3(0.0, 0.0, -1.0)
	root.add_child(target)
	target.add_to_group("player_interaction_targets")
	return target


func _target_from_view(player: CharacterBody3D, camera: Camera3D) -> Area3D:
	return player.call("_interaction_target_from_view", camera) as Area3D


func _finish() -> void:
	if failures.is_empty():
		print("PLAYER_INTERACTION_TARGET_CACHE_V153_PASS: initial target, repeated checks, additions, removals, visibility, freed target")
		quit(0)
		return
	for failure in failures:
		push_error("Player interaction target cache QA: " + failure)
	quit(1)
