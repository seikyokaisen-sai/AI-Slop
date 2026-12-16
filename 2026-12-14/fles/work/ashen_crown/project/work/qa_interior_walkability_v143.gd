extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const DOOR_NAMES := [
	"Valdris Inn", "Tidewatch Inn", "Greyfen Archive", "Cinderwatch Smithy",
	"Gullwatch Barracks", "Sunmere Granary", "Southwatch Tavern"
]

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("INTERIOR WALKABILITY CHECK FAILED: " + message)

func _ground_hit(space: PhysicsDirectSpaceState3D, player: CharacterBody3D) -> Dictionary:
	var origin := player.global_position
	var query := PhysicsRayQueryParameters3D.create(origin + Vector3.UP * 0.45, origin - Vector3.UP * 0.30)
	query.collision_mask = 1
	query.exclude = [player.get_rid()]
	return space.intersect_ray(query)

func _run() -> void:
	var world := MainScene.instantiate()
	root.add_child(world)
	current_scene = world
	for _frame in range(8):
		await physics_frame
	var retro_ui := world.get_node("RetroUI")
	retro_ui.call("hide_title_screen")
	paused = false
	var expansion := world.get_node("V40OpenWorldExpansion")
	var player := world.get("player") as CharacterBody3D
	_expect(is_instance_valid(player), "live scene creates a player body")
	if not is_instance_valid(player):
		world.queue_free()
		await process_frame
		quit(1)
		return
	var space: PhysicsDirectSpaceState3D = world.get_world_3d().direct_space_state
	var door_count := 0
	for door_variant in world.find_children("Door_*", "Area3D", true, false):
		var door := door_variant as Area3D
		var building := str(door.get_meta("building_name", ""))
		if not DOOR_NAMES.has(building):
			continue
		door_count += 1
		var center := door.global_position
		var approach_from := center + Vector3(0.0, 0.92, 6.0)
		var approach_to := center + Vector3(0.0, 0.92, 0.35)
		var approach_query := PhysicsRayQueryParameters3D.create(approach_from, approach_to)
		approach_query.collision_mask = 1
		approach_query.exclude = [player.get_rid()]
		var approach_hit := space.intersect_ray(approach_query)
		_expect(approach_hit.is_empty(), building + ": exterior approach line is clear to the entry trigger")
		# Place within the trigger after the physical clearance sweep and let the
		# real Area3D signal start the same interior route used by gameplay.
		player.global_position = center + Vector3(0.0, 0.06, 0.0)
		player.velocity = Vector3.ZERO
		for _frame in range(5):
			await physics_frame
		_expect(str(expansion.get("current_interior")) == building, building + ": door trigger enters the authored room")
		if str(expansion.get("current_interior")) != building:
			continue
		for _frame in range(5):
			await physics_frame
		var floor_hit := _ground_hit(space, player)
		_expect(not floor_hit.is_empty(), building + ": interior spawn has a solid floor directly beneath the player")
		_expect(player.is_on_floor(), building + ": player settles grounded after entering")
		if not floor_hit.is_empty():
			_expect(absf(float(floor_hit.position.y) - float(player.global_position.y)) <= 0.13, building + ": floor contact is within player-foot tolerance")
		var blocked_inside := false
		for _step in range(24):
			var walking_transform := player.global_transform
			if player.test_move(walking_transform, Vector3(0.0, 0.0, 0.25)):
				blocked_inside = true
				break
			player.global_position += Vector3(0.0, 0.0, 0.25)
			await physics_frame
		_expect(not blocked_inside, building + ": collision permits a continuous interior walk to the exit")
		for _frame in range(4):
			await physics_frame
		floor_hit = _ground_hit(space, player)
		_expect(not floor_hit.is_empty() and player.is_on_floor(), building + ": player remains grounded along the interior route")
		_expect(bool(expansion.get("interior_exit_nearby")), building + ": marked exit trigger is reached from the room spawn")
		var expected_return: Vector3 = expansion.get("return_position")
		expansion.call("_leave_interior")
		for _frame in range(14):
			await physics_frame
		_expect(str(expansion.get("current_interior")) == "", building + ": exit clears the interior state")
		_expect(player.global_position.distance_to(expected_return) <= 0.12, building + ": exit restores the saved exterior position")
		floor_hit = _ground_hit(space, player)
		_expect(not floor_hit.is_empty(), building + ": exterior return has terrain collision below the player")
		_expect(player.is_on_floor(), building + ": player settles grounded after returning outside")
		if not floor_hit.is_empty():
			_expect(absf(float(floor_hit.position.y) - float(player.global_position.y)) <= 0.15, building + ": returned feet align with terrain within tolerance")
		_expect(Vector2(player.global_position.x - center.x, player.global_position.z - center.z).length() > 2.3, building + ": return point is outside the door re-entry trigger")
		print("INTERIOR_WALKABILITY_OK ", building)
	_expect(door_count == DOOR_NAMES.size(), "all seven authored major doors are present")
	world.queue_free()
	await process_frame
	if failures.is_empty():
		print("INTERIOR_WALKABILITY_V143_PASS doors=7 approach_sweep=clear room_floor=solid grounded_exit=restored")
		quit(0)
	else:
		push_error("INTERIOR_WALKABILITY_V143_FAIL count=%d" % failures.size())
		quit(1)
