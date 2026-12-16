extends SceneTree

const MAIN := preload("res://scenes/main.tscn")
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var world := MAIN.instantiate()
	world.call("_build_ground")
	var sectors: Array[Node3D] = []
	var max_height_error := 0.0
	var max_normal_error := 0.0
	var max_collision_error := 0.0
	var max_seam_height_error := 0.0
	var max_seam_normal_error := 0.0
	var collision_error_detail := "none"
	for child in world.get_children():
		if child is Node3D and str(child.get_meta("sector_id", "")).begins_with("eld_mainland/"):
			sectors.append(child)
	_expect(sectors.size() == 4, "Terrain remains divided into the same four authored sectors")
	var seam_normals: Dictionary = {}
	var sampled_vertices := 0
	for sector_index in range(sectors.size()):
		var sector := sectors[sector_index]
		var terrain := sector.get_node_or_null("TerrainMesh") as MeshInstance3D
		var mesh := terrain.mesh as ArrayMesh if terrain != null else null
		_expect(mesh != null and mesh.get_surface_count() == 1, "Each sector keeps its triangle terrain mesh")
		if mesh == null:
			continue
		var arrays := mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		_expect(vertices.size() == normals.size() and vertices.size() > 0, "Terrain vertices retain one normal each")
		for vertex_index in range(0, vertices.size(), 137):
			var vertex := vertices[vertex_index]
			var normal := normals[vertex_index]
			max_height_error = maxf(max_height_error, absf(vertex.y - float(world.call("_terrain_height", vertex.x, vertex.z))))
			var analytic_normal: Vector3 = world.call("_terrain_normal_at", vertex.x, vertex.z)
			max_normal_error = maxf(max_normal_error, normal.distance_to(analytic_normal))
			sampled_vertices += 1
		for vertex_index in range(vertices.size()):
			var vertex := vertices[vertex_index]
			if absf(vertex.x) > 0.0001 and absf(vertex.z) > 0.0001:
				continue
			var key := "%0.3f,%0.3f" % [vertex.x, vertex.z]
			if seam_normals.has(key):
				var previous: Array = seam_normals[key]
				max_seam_height_error = maxf(max_seam_height_error, absf(float(previous[0]) - vertex.y))
				max_seam_normal_error = maxf(max_seam_normal_error, (previous[1] as Vector3).distance_to(normals[vertex_index]))
			else:
				seam_normals[key] = [vertex.y, normals[vertex_index]]
		var body := sector.get_node_or_null("TerrainCollision") as StaticBody3D
		var collision := body.get_node_or_null("TerrainHeightfieldShape") as CollisionShape3D if body != null else null
		var shape := collision.shape as HeightMapShape3D if collision != null else null
		_expect(shape != null and shape.map_width == 129 and shape.map_depth == 97, "Heightfield dimensions remain sector-sized at the existing resolution")
		if shape != null:
			var collision_data := shape.map_data
			var sector_x := sector_index % 2
			var sector_z := floori(float(sector_index) / 2.0)
			for local_z in range(0, 97, 11):
				for local_x in range(0, 129, 13):
					var world_x := -510.0 + float(sector_x * 128 + local_x) * (1020.0 / 256.0)
					var world_z := -390.0 + float(sector_z * 96 + local_z) * (780.0 / 192.0)
					var expected_height := float(world.call("_terrain_height", world_x, world_z))
					if world.call("_island_edge_factor", world_x, world_z) > 1.0:
						expected_height = -14.0
					var found_height := collision_data[local_z * 129 + local_x]
					var collision_delta := absf(found_height - expected_height)
					if collision_delta > max_collision_error:
						max_collision_error = collision_delta
						collision_error_detail = "sector=%s grid=(%s,%s) world=(%s,%s) found=%s expected=%s" % [str(sector.get_meta("sector_id")), local_x, local_z, world_x, world_z, found_height, expected_height]
	print("TERRAIN_CACHE_METRICS vertex_samples=", sampled_vertices, " seams=", seam_normals.size(), " max_height_error=", max_height_error, " max_normal_error=", max_normal_error, " max_collision_error=", max_collision_error, " collision_detail=", collision_error_detail, " max_seam_height=", max_seam_height_error, " max_seam_normal=", max_seam_normal_error)
	_expect(max_height_error < 0.00002, "Cached terrain heights match the analytic surface")
	_expect(max_normal_error < 0.0002, "Cached normals match the original finite-difference normals")
	_expect(max_collision_error < 0.00002, "Collision heightfields remain aligned with cached render samples")
	_expect(max_seam_height_error < 0.00002, "Height is identical on both sides of a sector seam")
	_expect(max_seam_normal_error < 0.00002, "Normal is identical on both sides of a sector seam")
	_expect(sampled_vertices > 500, "Regression samples a broad set of visible terrain vertices")
	_expect(seam_normals.size() > 300, "Regression inspects the existing X/Z sector boundary vertices")
	if failures.is_empty():
		print("TERRAIN_CACHE_V142_PASS samples=", sampled_vertices, " seam_vertices=", seam_normals.size(), " four-sector-resolution-and-collision-preserved=true")
		world.free()
		quit(0)
	else:
		push_error("TERRAIN_CACHE_V142_FAIL  " + " | ".join(failures))
		world.free()
		quit(1)

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error(message)
