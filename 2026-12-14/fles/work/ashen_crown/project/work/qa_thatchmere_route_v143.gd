extends SceneTree

const MAIN := preload("res://scenes/main.tscn")
const ROUTE_LENGTH := 749.67
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("THATCHMERE ROUTE QA: " + message)

func _run() -> void:
	var world := MAIN.instantiate() as Node3D
	root.add_child(world)
	current_scene = world
	paused = false
	for _frame in range(16): await process_frame
	var player := world.get("player") as CharacterBody3D
	var corridor := world.get_node_or_null("ThatchmereCorridor") as Node3D
	var streamer := world.get_node_or_null("WorldTerrainStreamer") as WorldTerrainStreamer
	_expect(is_instance_valid(player) and is_instance_valid(corridor) and is_instance_valid(streamer), "main world installs player, corridor, and terrain streamer")
	if not is_instance_valid(player) or not is_instance_valid(corridor) or not is_instance_valid(streamer):
		await _finish(world)
		return
	var decks: Array[Node] = corridor.find_children("CausewayDeck_*", "MeshInstance3D", true, false)
	decks.sort_custom(func(a: Node, b: Node) -> bool: return str(a.name) < str(b.name))
	_expect(decks.size() == 94, "all 94 physical causeway deck segments are installed")
	await physics_frame
	var route_rays := 0
	var max_deck_height_error := 0.0
	var max_route_grade := 0.0
	var min_route_height := INF
	var max_route_height := -INF
	var observed_route_regions: Array[String] = []
	for deck_node in decks:
		var deck := deck_node as MeshInstance3D
		var p := deck.global_position
		var route_axis := deck.global_transform.basis.x.normalized()
		var route_grade := absf(rad_to_deg(atan2(route_axis.y, Vector2(route_axis.x, route_axis.z).length())))
		max_route_grade = maxf(max_route_grade, route_grade)
		min_route_height = minf(min_route_height, p.y)
		max_route_height = maxf(max_route_height, p.y)
		var route_region := WorldSectorCatalog.region_for_world_position(p)
		if observed_route_regions.is_empty() or observed_route_regions.back() != route_region:
			observed_route_regions.append(route_region)
		var query := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 1.2, p - Vector3.UP * 1.2)
		query.collision_mask = 1
		var hit := world.get_world_3d().direct_space_state.intersect_ray(query)
		_expect(not hit.is_empty(), "%s has queryable deck collision" % deck.name)
		if hit.is_empty(): continue
		var collider: Object = hit.collider
		_expect(corridor.is_ancestor_of(collider), "%s ray hits the corridor's own collision" % deck.name)
		max_deck_height_error = maxf(max_deck_height_error, absf(float((hit.position as Vector3).y) - (p.y + 0.275)))
		route_rays += 1
	_expect(route_rays == 94, "full causeway collision ray chain has no missing sections")
	_expect(max_deck_height_error < 0.22, "ray hits align with plank tops (max height error %.3f m)" % max_deck_height_error)
	_expect(observed_route_regions == ["westreach", "briar_march"], "causeway crosses from Westreach directly into Briar March without a High Crown seam (observed %s)" % str(observed_route_regions))
	_expect(WorldSectorCatalog.region_for_world_position(Vector3(-512.0, 0.0, -224.0)) == "westreach", "the Westreach approach owns the Briar boundary")
	_expect(WorldSectorCatalog.region_for_world_position(Vector3(-513.0, 0.0, -224.0)) == "briar_march", "the Briar route owns the far side of its boundary")

	# This is a waypoint settle check, not a continuous human-equivalent walk.
	# The real CharacterBody3D drops onto widely spaced points along the causeway.
	player.set_physics_process(true)
	var waypoint_indices := [0, 15, 31, 47, 63, 79, 93]
	var grounded_count := 0
	var max_sector_count := 0
	for deck_index in waypoint_indices:
		if deck_index >= decks.size(): continue
		var deck := decks[deck_index] as MeshInstance3D
		var p := deck.global_position
		player.velocity = Vector3.ZERO
		player.global_position = p + Vector3.UP * 2.0
		for _frame in range(20): await process_frame
		for _frame in range(36): await physics_frame
		_expect(player.is_on_floor(), "real player body settles on causeway waypoint %d" % deck_index)
		if player.is_on_floor(): grounded_count += 1
		var player_delta := player.global_position.distance_to(p + Vector3.UP * 1.1)
		if player_delta >= 1.2:
			print("THATCHMERE_ROUTE_WAYPOINT_DEBUG index=%d deck=%s player=%s delta=%.3f floor=%s sectors=%s" % [deck_index, str(p), str(player.global_position), player_delta, str(player.is_on_floor()), str(streamer.active_sectors.keys())])
		_expect(player_delta < 1.2, "player remains on causeway deck at waypoint %d" % deck_index)
		var coords := WorldSectorCatalog.world_to_sector_coords(p, "eld_mainland")
		var key := "%d:%d" % [coords.x, coords.y]
		if not streamer.active_sectors.has(key):
			print("THATCHMERE_ROUTE_SECTOR_DEBUG index=%d point=%s coords=%s player=%s active=%s pending=%s" % [deck_index, str(p), str(coords), str(player.global_position), str(streamer.active_sectors.keys()), str(streamer.pending)])
		_expect(streamer.active_sectors.has(key), "terrain sector %s is active at waypoint %d" % [key, deck_index])
		max_sector_count = maxi(max_sector_count, streamer.active_sectors.size())
		_expect(streamer.active_sectors.size() <= 9, "streamer stays within nine active sectors at waypoint %d" % deck_index)
	_expect(grounded_count == waypoint_indices.size(), "player grounds at every route waypoint")
	_expect(max_sector_count <= 9, "causeway waypoint traversal keeps bounded terrain residency")
	print("THATCHMERE_ROUTE_V143_METRICS deck_rays=%d max_deck_height_error=%.4f grounded_waypoints=%d max_active_sectors=%d route_length=%dm grade_max=%.2f elevation=%.2f..%.2f regions=%s" % [route_rays, max_deck_height_error, grounded_count, max_sector_count, roundi(ROUTE_LENGTH), max_route_grade, min_route_height, max_route_height, str(observed_route_regions)])
	await _finish(world)

func _finish(world: Node) -> void:
	if is_instance_valid(world): world.queue_free()
	await process_frame
	if failures.is_empty():
		print("THATCHMERE_ROUTE_V143_PASS full collision ray chain and waypoint ground settles; no continuous-walk claim")
		quit(0)
	else:
		push_error("THATCHMERE_ROUTE_V143_FAIL count=%d" % failures.size())
		quit(1)
