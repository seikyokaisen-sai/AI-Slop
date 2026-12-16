extends SceneTree

const MAIN := preload("res://scenes/main.tscn")
var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var world := MAIN.instantiate() as Node3D
	root.add_child(world)
	paused = false
	await process_frame
	var player := world.get("player") as CharacterBody3D
	var streamer := world.get_node_or_null("WorldTerrainStreamer") as WorldTerrainStreamer
	_expect(is_instance_valid(player), "World builds the playable character")
	_expect(is_instance_valid(streamer), "World installs the terrain streamer")
	if not is_instance_valid(player) or not is_instance_valid(streamer):
		_finish(world)
		return
	# Let the initial radius fill one sector at a time, as it does in gameplay.
	for _frame in range(18):
		await process_frame
	_expect(streamer.active_sectors.size() <= 9, "Initial generated sector count stays within the 3x3 radius")
	_expect(WorldSectorCatalog.current_mainland_sector_ids().size() == 4, "Legacy authored terrain retains the original four sector IDs")
	var legacy_nodes := _legacy_terrain_nodes(world)
	var cached_legacy_bodies: Array = streamer.get("_legacy_collision_bodies")
	_expect(legacy_nodes.size() == 4, "All four current terrain sector nodes remain present")
	_expect(cached_legacy_bodies.size() == legacy_nodes.size(), "Legacy terrain collision bodies are cached once for stream visibility updates")
	var clipped_vertices := true
	for sector in streamer.active_sectors.values():
		var surface := (sector as Node3D).get_node_or_null("TerrainMesh") as MeshInstance3D
		if surface == null:
			continue
		var arrays := (surface.mesh as ArrayMesh).surface_get_arrays(0)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		for vertex in vertices:
			if vertex.x > -509.999 and vertex.x < 509.999 and vertex.z > -389.999 and vertex.z < 389.999:
				clipped_vertices = false
	_expect(clipped_vertices, "Streamed mesh vertices never intrude into the authored terrain envelope")
	var legacy_surface := world.get_node_or_null("TerrainSector_eld_mainland_w01_n01/TerrainMesh") as MeshInstance3D
	_expect(legacy_surface != null and legacy_surface.visible, "Legacy terrain render surface starts visible")
	if legacy_surface != null:
		var legacy_arrays := (legacy_surface.mesh as ArrayMesh).surface_get_arrays(0)
		var legacy_vertices: PackedVector3Array = legacy_arrays[Mesh.ARRAY_VERTEX]
		_expect(legacy_vertices.size() > 0, "Current terrain render geometry remains populated")
		var sampled_legacy := legacy_vertices[legacy_vertices.size() / 2]
		_expect(absf(sampled_legacy.y - float(world.call("_terrain_height", sampled_legacy.x, sampled_legacy.z))) < 0.00002, "Legacy terrain render sample stays byte-equivalent in height")
	for point in [Vector2(-1100.0, -300.0), Vector2(-980.0, -300.0), Vector2(-1024.0, -300.0), Vector2(-1536.0, -512.0)]:
		var height_a := float(world.call("_streamed_terrain_height", point.x, point.y))
		var height_b := float(world.call("_streamed_terrain_height", point.x, point.y))
		_expect(is_finite(height_a) and absf(height_a - height_b) < 0.00001, "Extension heights are finite and deterministic at %s" % [point])
	var endpoint_height := float(world.call("_streamed_terrain_height", -980.0, -300.0))
	var thatchmere_height := float(world.call("_streamed_terrain_height", -1100.0, -300.0))
	_expect(endpoint_height > 0.0 and thatchmere_height > 0.0, "Bridge endpoint and Thatchmere sample as continuous above-water land")
	_expect(WorldSectorCatalog.region_for_world_position(Vector3(-1100.0, 0.0, -300.0)) == "briar_march", "Thatchmere classifies as Briar March")
	_expect(WorldSectorCatalog.world_to_sector_id(Vector3(-1100.0, 0.0, -300.0), "eld_mainland") == "eld_mainland/w03_n01", "Thatchmere uses its planned stable sector ID")
	# Analytic normals and heights use identical world-space samples on either side
	# of each 512 m seam. This also covers the newly added Thatchmere tile.
	var max_seam_height := 0.0
	var max_seam_normal := 0.0
	for z in [-500.0, -300.0, -100.0, 0.0, 300.0]:
		var left_h := float(world.call("_streamed_terrain_height", -1024.001, z))
		var right_h := float(world.call("_streamed_terrain_height", -1023.999, z))
		max_seam_height = maxf(max_seam_height, absf(left_h - right_h))
		var left_n: Vector3 = world.call("_streamed_terrain_normal_at", -1024.001, z)
		var right_n: Vector3 = world.call("_streamed_terrain_normal_at", -1023.999, z)
		max_seam_normal = maxf(max_seam_normal, left_n.distance_to(right_n))
	_expect(max_seam_height < 0.001, "Sector edge heights remain continuous (max delta %.6f)" % max_seam_height)
	_expect(max_seam_normal < 0.002, "Sector edge normals remain continuous (max delta %.6f)" % max_seam_normal)
	# Load both planned tiles around Thatchmere before inspecting their surfaces.
	player.set_physics_process(false)
	player.global_position = Vector3(-1034.0, float(world.call("_streamed_terrain_height", -1034.0, -300.0)) + 2.0, -300.0)
	player.velocity = Vector3.ZERO
	for _frame in range(16):
		await process_frame
	_expect(streamer.active_sectors.has("-3:-1") and streamer.active_sectors.has("-2:-1"), "Adjacent planned sectors load together around the player")
	# At a streamed/streamed boundary, compare actual rendered edge vertices from
	# the two adjacent meshes, not just the shared sampler.
	var west_sector := streamer.active_sectors.get("-3:-1") as Node3D
	var east_sector := streamer.active_sectors.get("-2:-1") as Node3D
	var west_mesh := west_sector.get_node_or_null("TerrainMesh") as MeshInstance3D if west_sector != null else null
	var east_mesh := east_sector.get_node_or_null("TerrainMesh") as MeshInstance3D if east_sector != null else null
	var west_edges := _mesh_edge_samples(west_mesh, -1024.0) if west_mesh != null else {}
	var east_edges := _mesh_edge_samples(east_mesh, -1024.0) if east_mesh != null else {}
	var shared_edge_samples := 0
	var mesh_edge_delta := 0.0
	var mesh_normal_delta := 0.0
	for z_key in west_edges:
		if east_edges.has(z_key):
			shared_edge_samples += 1
			mesh_edge_delta = maxf(mesh_edge_delta, absf(float(west_edges[z_key][0]) - float(east_edges[z_key][0])))
			mesh_normal_delta = maxf(mesh_normal_delta, (west_edges[z_key][1] as Vector3).distance_to(east_edges[z_key][1] as Vector3))
	_expect(shared_edge_samples >= 120, "Adjacent streamed meshes share their full 512 m edge vertex chain")
	_expect(mesh_edge_delta < 0.00002, "Adjacent sector mesh-edge heights match (max delta %.7f)" % mesh_edge_delta)
	_expect(mesh_normal_delta < 0.00002, "Adjacent sector mesh-edge normals match (max delta %.7f)" % mesh_normal_delta)
	for z in [-500.0, -300.0, -100.0, -4.0]:
		for x in [-1024.01, -1023.99]:
			var sample_z: float = float(z) + 0.17
			var seam_y := float(world.call("_streamed_terrain_height", x, sample_z))
			var seam_hit := _ray_hit(world, Vector3(x, seam_y + 25.0, sample_z), Vector3(x, seam_y - 25.0, sample_z))
			_expect(not seam_hit.is_empty(), "Adjacent sector collision is queryable beside shared edge x=%.2f z=%.2f" % [x, sample_z])
			if not seam_hit.is_empty():
				_expect(absf(float((seam_hit.position as Vector3).y) - seam_y) < 0.25, "Adjacent collision heights agree beside shared edge x=%.2f z=%.2f" % [x, sample_z])
	# Walk from the legacy island edge toward the corridor using a collision body.
	# The authored bridge owns the water crossing; this checks its streamed endpoint.
	_expect(streamer.active_sectors.has("-3:-1"), "Thatchmere sector loads near the player")
	_expect(legacy_nodes.size() == 4 and not legacy_nodes[0].visible, "Legacy distant render sector is hidden while outside its stream range")
	for legacy_node in legacy_nodes:
		var body := legacy_node.get_node_or_null("TerrainCollision") as StaticBody3D
		if body != null:
			_expect(body.collision_layer == 0 and body.collision_mask == 0, "Legacy distant collision is disabled while out of range")
	var traversal_position := Vector2(-1101.0, -301.0)
	var traversal_height := float(world.call("_streamed_terrain_height", traversal_position.x, traversal_position.y))
	var ray := PhysicsRayQueryParameters3D.create(Vector3(traversal_position.x, traversal_height + 60.0, traversal_position.y), Vector3(traversal_position.x, traversal_height - 12.0, traversal_position.y))
	ray.collision_mask = 1
	await physics_frame
	var hit := world.get_world_3d().direct_space_state.intersect_ray(ray)
	var thatchmere_sector := streamer.active_sectors.get("-3:-1") as Node3D
	var collision_nodes := thatchmere_sector.find_children("TerrainCollision", "StaticBody3D", true, false) if thatchmere_sector != null else []
	var collision_body := collision_nodes[0] as StaticBody3D if not collision_nodes.is_empty() else null
	var collision_shape := collision_body.get_child(0) as CollisionShape3D if collision_body != null else null
	_expect(not hit.is_empty(), "Generated Thatchmere sector has collision for grounded traversal")
	if not hit.is_empty():
		_expect(absf(float((hit.position as Vector3).y) - thatchmere_height) < 0.25, "Streamed collision agrees with sampled Thatchmere height")
	# Cross multiple sector bounds and verify distant geometry is released.
	player.global_position = Vector3(-1850.0, 30.0, -300.0)
	for _frame in range(18):
		await process_frame
	_expect(streamer.active_sectors.size() <= 9, "Sector count remains bounded after crossing multiple boundaries")
	_expect(streamer.active_sectors.has("-4:-1"), "The western planned edge loads its nearby sector")
	_expect(not streamer.active_sectors.has("-2:-1"), "Distant collision/render sector unloads after crossing away")
	# Return through the tile edge, settle a real CharacterBody3D on the streamed
	# terrain and ensure it can translate while grounded.
	player.global_position = Vector3(traversal_position.x, traversal_height + 1.1, traversal_position.y)
	player.velocity = Vector3.ZERO
	player.set_physics_process(true)
	for _frame in range(75):
		await physics_frame
	var grounded := player.is_on_floor()
	var start_x := player.global_position.x
	var start_z := player.global_position.z
	Input.action_press("move_forward")
	for _frame in range(24):
		await physics_frame
	Input.action_release("move_forward")
	_expect(grounded or player.is_on_floor(), "Player settles on streamed terrain")
	_expect(player.global_position.x > -1120.0 and player.global_position.x < -1080.0, "Player remains inside the continuous Thatchmere land patch")
	_expect(absf(float(world.call("_streamed_terrain_height", player.global_position.x, player.global_position.z)) - thatchmere_height) < 3.0, "Grounded movement uses the same sampled terrain surface")
	_expect(absf(start_x - player.global_position.x) < 2.0 and absf(player.global_position.z - start_z) > 0.25, "Grounded player can move across streamed terrain")
	player.set_physics_process(false)
	player.global_position = Vector3(0.0, 3.0, 15.0)
	for _frame in range(18):
		await process_frame
	_expect(legacy_surface.visible, "Legacy terrain render visibility restores when the player returns")
	for legacy_node in legacy_nodes:
		var body := legacy_node.get_node_or_null("TerrainCollision") as StaticBody3D
		if body != null:
			_expect(body.collision_layer == 1 and body.collision_mask == 1, "Legacy collision restores when the player returns")
	# These central bounds are water on the authored island. Test after the nearby
	# streamed sectors load so the 4 m guard prevents an extension collision lip.
	for edge in [Vector2(-510.0, -300.0), Vector2(0.0, -390.0)]:
		var boundary_h := float(world.call("_streamed_terrain_height", edge.x, edge.y))
		var outside_h := float(world.call("_streamed_terrain_height", edge.x - (0.001 if edge.x < -500.0 else 0.0), edge.y - (0.001 if edge.y < -300.0 else 0.0)))
		_expect(absf(boundary_h - outside_h) < 0.01, "Legacy clip sampler stays continuous at (%s,%s)" % [edge.x, edge.y])
	for clip_ray in [
		[Vector3(-510.0, 100.0, -300.0), Vector3(-510.0, -20.0, -300.0)],
		[Vector3(0.0, 100.0, -390.0), Vector3(0.0, -20.0, -390.0)]
	]:
		var clip_hit := _ray_hit(world, clip_ray[0], clip_ray[1])
		_expect(not clip_hit.is_empty(), "Legacy clip ray still sees the original heightfield collision")
		if not clip_hit.is_empty():
			var clip_collider: Object = clip_hit.collider
			var belongs_to_legacy := false
			for legacy_node in legacy_nodes:
				if legacy_node.is_ancestor_of(clip_collider):
					belongs_to_legacy = true
			_expect(belongs_to_legacy, "Generated sector collision does not replace or overlap legacy clip collision")
		_expect(absf(float((clip_hit.position as Vector3).y) + 14.0) < 0.25, "Legacy ocean-edge collision keeps its authored -14 m sample")
	_expect(streamer.active_sectors.size() <= 9, "Streamed geometry remains bounded after return and release")
	print("TERRAIN_STREAM_V143_METRICS active=%d shared_mesh_edge_samples=%d mesh_edge_delta=%0.7f seam_height=%0.6f seam_normal=%0.6f endpoint_y=%0.3f thatchmere_y=%0.3f grounded=%s" % [streamer.active_sectors.size(), shared_edge_samples, mesh_edge_delta, max_seam_height, max_seam_normal, endpoint_height, thatchmere_height, str(player.is_on_floor())])
	_finish(world)


func _finish(world: Node) -> void:
	if is_instance_valid(world):
		world.queue_free()
	await process_frame
	if failures.is_empty():
		print("TERRAIN_STREAM_V143_PASS runtime-loading=bounded seams=continuous Thatchmere=collision-backed traversal=grounded")
		quit(0)
	else:
		push_error("TERRAIN_STREAM_V143_FAIL " + " | ".join(failures))
		quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error(message)


func _legacy_terrain_nodes(world: Node) -> Array[Node3D]:
	var result: Array[Node3D] = []
	for child in world.get_children():
		if child is Node3D and str(child.name).begins_with("TerrainSector_"):
			result.append(child as Node3D)
	return result


func _mesh_edge_samples(mesh_node: MeshInstance3D, edge_x: float) -> Dictionary:
	var result: Dictionary = {}
	var sector := mesh_node.get_parent() as Node3D
	for candidate in sector.find_children("*", "MeshInstance3D", true, false):
		var mesh := (candidate as MeshInstance3D).mesh as ArrayMesh
		if mesh == null:
			continue
		var arrays := mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		for index in range(vertices.size()):
			var vertex := vertices[index]
			if absf(vertex.x - edge_x) < 0.0001:
				result["%.3f" % vertex.z] = [vertex.y, normals[index]]
	return result


func _ray_hits(world: Node3D, from: Vector3, to: Vector3) -> bool:
	return not _ray_hit(world, from, to).is_empty()


func _ray_hit(world: Node3D, from: Vector3, to: Vector3) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collision_mask = 1
	return world.get_world_3d().direct_space_state.intersect_ray(query)

