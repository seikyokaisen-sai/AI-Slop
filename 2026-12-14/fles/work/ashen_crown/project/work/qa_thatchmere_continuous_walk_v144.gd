extends SceneTree

const MAIN := preload("res://scenes/main.tscn")
const TARGET_DISTANCE := 2.2
const MAX_PHYSICS_FRAMES := 10000
const TEST_TIME_SCALE := 1.0
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("THATCHMERE CONTINUOUS QA: " + message)

func _run() -> void:
	var world := MAIN.instantiate() as Node3D
	root.add_child(world)
	current_scene = world
	paused = false
	for _frame in range(20): await process_frame
	var player := world.get("player") as CharacterBody3D
	var corridor := world.get_node_or_null("ThatchmereCorridor") as Node3D
	var streamer := world.get_node_or_null("WorldTerrainStreamer") as WorldTerrainStreamer
	if not is_instance_valid(player) or not is_instance_valid(corridor) or not is_instance_valid(streamer):
		_expect(false, "main world installs player, corridor, and streamer")
		await _finish(world)
		return
	world.get_node("RetroUI").call("hide_title_screen")
	var decks: Array[Node] = corridor.find_children("CausewayDeck_*", "MeshInstance3D", true, false)
	decks.sort_custom(func(a: Node, b: Node) -> bool: return str(a.name) < str(b.name))
	_expect(decks.size() == 94, "the approximately 750 m crossing has all 94 sections")
	if decks.size() != 94:
		await _finish(world)
		return
	var start := (decks.front() as Node3D).global_position
	var finish := (decks.back() as Node3D).global_position
	for deck_index in range(mini(6,decks.size())):
		var sample_deck := decks[deck_index] as Node3D
		var plank_axis := sample_deck.global_transform.basis.x.normalized()
		print("THATCHMERE_RAMP_SAMPLE index=%d pos=%s axis=%s grade_deg=%.2f" % [deck_index, str(sample_deck.global_position), str(plank_axis), rad_to_deg(atan2(plank_axis.y, Vector2(plank_axis.x,plank_axis.z).length()))])
	var route_direction := (finish - start).normalized()
	route_direction.y = 0.0
	route_direction = route_direction.normalized()
	player.set_physics_process(true)
	player.velocity = Vector3.ZERO
	player.global_position = start + Vector3.UP * 1.1
	player.yaw = atan2(-route_direction.x, -route_direction.z)
	player.rotation.y = player.yaw
	for _frame in range(30): await physics_frame
	_expect(player.is_on_floor(), "player grounds at physical crossing start")
	_expect(player.global_position.distance_to(start + Vector3.UP * 1.1) < 2.0, "player remains on the start deck before walking")
	var start_position := player.global_position
	var previous_distance := start_position.distance_to(finish)
	var grounded_frames := 0
	var boundary_changes := 0
	var last_sector := WorldSectorCatalog.world_to_sector_id(player.global_position, "eld_mainland")
	Engine.time_scale = TEST_TIME_SCALE
	Input.action_press("move_forward")
	Input.action_press("sprint")
	var frames_used := 0
	for frame in range(MAX_PHYSICS_FRAMES):
		# Hold the normal sprint input while restoring its test stamina each frame;
		# this shortens the automated walk without changing collision or movement.
		player.set("stamina",100.0)
		await physics_frame
		frames_used = frame + 1
		if player.is_on_floor(): grounded_frames += 1
		var sector := WorldSectorCatalog.world_to_sector_id(player.global_position, "eld_mainland")
		if sector != last_sector:
			boundary_changes += 1
			last_sector = sector
		if frame % 120 == 0:
			if player.global_position.distance_to(finish) > previous_distance + 1.0:
				_expect(false, "player stays aligned with the causeway route")
				break
			previous_distance = player.global_position.distance_to(finish)
		if frame > 0 and frame % 1200 == 0:
			print("THATCHMERE_CONTINUOUS_PROGRESS frame=%d distance=%.1fm remaining=%.1fm grounded=%s sectors=%d" % [frame, player.global_position.distance_to(start_position), player.global_position.distance_to(finish), str(player.is_on_floor()), streamer.active_sectors.size()])
		if player.global_position.distance_to(finish) <= TARGET_DISTANCE:
			break
	Input.action_release("move_forward")
	Input.action_release("sprint")
	Engine.time_scale = 1.0
	for _frame in range(3): await physics_frame
	var distance_travelled := Vector2(player.global_position.x - start_position.x, player.global_position.z - start_position.z).length()
	if player.global_position.distance_to(finish) > TARGET_DISTANCE:
		var collision_name := "none"
		var collision_path := "none"
		var collision_point := Vector3.ZERO
		if player.get_slide_collision_count() > 0:
			var last_collision := player.get_last_slide_collision()
			var collider := last_collision.get_collider() as Node3D
			collision_name = str(collider.name)
			collision_path = str(collider.get_path())
			collision_point = last_collision.get_position()
		var near_bodies: Array[String] = []
		for body_node in world.find_children("*", "StaticBody3D", true, false):
			var body := body_node as StaticBody3D
			if body.global_position.distance_to(player.global_position) < 5.0:
				var shape := body.get_child(0) as CollisionShape3D if body.get_child_count() > 0 else null
				var dimensions := str(shape.shape) if shape != null else "no shape"
				near_bodies.append("%s@%s shape=%s" % [str(body.get_path()), str(body.global_position), dimensions])
		print("THATCHMERE_CONTINUOUS_DEBUG start=%s end=%s target=%s yaw=%.3f action=%s velocity=%s collision=%s path=%s hit=%s nearby=%s" % [str(start_position), str(player.global_position), str(finish), player.yaw, str(Input.is_action_pressed("move_forward")), str(player.velocity), collision_name, collision_path, str(collision_point), str(near_bodies)])
	_expect(player.global_position.distance_to(finish) <= TARGET_DISTANCE, "continuous player input reaches the Thatchmere end of the route")
	_expect(distance_travelled >= 720.0, "continuous traversal covers the long causeway (%.1f m)" % distance_travelled)
	_expect(grounded_frames >= int(frames_used * 0.95), "player remains grounded for at least 95%% of continuous route frames")
	_expect(boundary_changes >= 1, "continuous route traversal crosses at least one streamed sector boundary")
	_expect(streamer.active_sectors.size() <= 9, "terrain residency remains bounded throughout route traversal")
	print("THATCHMERE_CONTINUOUS_V144_METRICS distance=%.1fm frames=%d grounded_frames=%d sector_boundaries=%d active_sectors=%d" % [distance_travelled, frames_used, grounded_frames, boundary_changes, streamer.active_sectors.size()])
	await _finish(world)

func _finish(world: Node) -> void:
	Input.action_release("move_forward")
	Input.action_release("sprint")
	Engine.time_scale = 1.0
	if is_instance_valid(world): world.queue_free()
	await process_frame
	if failures.is_empty():
		print("THATCHMERE_CONTINUOUS_V144_PASS actual controller input traversed the causeway; grounded and streaming bounds checked")
		quit(0)
	else:
		push_error("THATCHMERE_CONTINUOUS_V144_FAIL count=%d" % failures.size())
		quit(1)
