extends Node3D

const ASSET_DIR := "res://world_assets/kenney_nature_trial/"

func _ready() -> void:
	_build_stage()
	# Blackpine palette: pine shadow, wet slate, muted lichen and small amber.
	_place_asset("tree_pineTallA_detailed.glb", Vector3(-2.5, 0.0, -1.9), 2.45, -0.10, Color(0.36, 0.48, 0.39))
	_place_asset("tree_pineTallB_detailed.glb", Vector3(2.35, 0.0, -2.4), 2.0, 0.24, Color(0.39, 0.49, 0.42))
	_place_asset("tree_pineTallA_detailed.glb", Vector3(0.25, 0.0, -3.1), 2.7, -0.17, Color(0.32, 0.44, 0.37))
	_place_asset("tree_oak_dark.glb", Vector3(3.1, 0.0, 1.65), 2.0, -0.36, Color(0.68, 0.65, 0.45))
	_place_asset("rock_largeA.glb", Vector3(-2.7, 0.0, 1.0), 2.0, -0.25, Color(0.52, 0.57, 0.62))
	_place_asset("rock_largeA.glb", Vector3(1.7, 0.0, 2.7), 1.65, 0.8, Color(0.47, 0.52, 0.58))
	_place_asset("rock_tallA.glb", Vector3(-0.2, 0.0, 1.6), 1.8, 0.1, Color(0.56, 0.60, 0.62))
	_place_asset("stone_smallFlatA.glb", Vector3(-1.6, 0.0, 2.45), 2.0, 0.4, Color(0.66, 0.70, 0.53))
	_place_asset("stone_smallFlatA.glb", Vector3(0.0, 0.0, 3.0), 2.8, -0.2, Color(0.60, 0.66, 0.50))
	_place_asset("stone_smallFlatA.glb", Vector3(2.8, 0.0, 2.95), 2.3, 0.1, Color(0.63, 0.68, 0.52))
	_add_trail_and_markers()

func _build_stage() -> void:
	var ground := MeshInstance3D.new()
	ground.name = "PreviewGround"
	var ground_mesh := PlaneMesh.new()
	ground_mesh.size = Vector2(12.0, 11.0)
	ground.mesh = ground_mesh
	ground.position = Vector3(0.0, -0.1, 0.1)
	var ground_material := StandardMaterial3D.new()
	ground_material.albedo_color = Color(0.15, 0.18, 0.17)
	ground_material.roughness = 1.0
	ground.material_override = ground_material
	add_child(ground)

	var environment_node := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.04, 0.055, 0.052)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.51, 0.56, 0.52)
	environment.ambient_light_energy = 0.58
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.12, 0.16, 0.15)
	environment.fog_density = 0.012
	environment_node.environment = environment
	add_child(environment_node)

	var sun := DirectionalLight3D.new()
	sun.name = "OvercastForestKey"
	sun.rotation_degrees = Vector3(-42.0, 28.0, 0.0)
	sun.light_color = Color(0.77, 0.84, 0.79)
	sun.light_energy = 0.95
	add_child(sun)

	var warm_fill := OmniLight3D.new()
	warm_fill.name = "LostSignalGlow"
	warm_fill.position = Vector3(0.2, 0.65, 2.1)
	warm_fill.light_color = Color(0.88, 0.58, 0.29)
	warm_fill.light_energy = 0.34
	warm_fill.omni_range = 3.0
	add_child(warm_fill)

	var camera := Camera3D.new()
	camera.name = "TrialCamera"
	camera.position = Vector3(7.8, 6.0, 9.3)
	camera.current = true
	add_child(camera)
	camera.look_at(Vector3(0.0, 0.95, 0.0), Vector3.UP)

func _place_asset(file_name: String, position: Vector3, uniform_scale: float, yaw: float, tint: Color) -> void:
	var packed := load(ASSET_DIR + file_name) as PackedScene
	if packed == null:
		push_error("Missing nature trial asset: " + file_name)
		return
	var instance := packed.instantiate() as Node3D
	instance.name = file_name.trim_suffix(".glb").replace("-", "_")
	instance.position = position
	instance.rotation.y = yaw
	instance.scale = Vector3.ONE * uniform_scale
	instance.set_meta("asset_trial_prop", true)
	_apply_tint(instance, tint)
	add_child(instance)

func _apply_tint(node: Node, tint: Color) -> void:
	if node is MeshInstance3D:
		var mesh_node := node as MeshInstance3D
		if mesh_node.mesh != null:
			for surface_index in range(mesh_node.mesh.get_surface_count()):
				var original := mesh_node.mesh.surface_get_material(surface_index)
				if original is StandardMaterial3D:
					var adjusted := (original as StandardMaterial3D).duplicate() as StandardMaterial3D
					adjusted.albedo_color = adjusted.albedo_color * tint
					adjusted.roughness = maxf(adjusted.roughness, 0.90)
					mesh_node.set_surface_override_material(surface_index, adjusted)
		for child in node.get_children():
			_apply_tint(child, tint)

func _add_trail_and_markers() -> void:
	var trail := MeshInstance3D.new()
	trail.name = "WetTrail"
	var trail_mesh := PlaneMesh.new()
	trail_mesh.size = Vector2(2.1, 7.2)
	trail.mesh = trail_mesh
	trail.position = Vector3(0.0, -0.035, 3.1)
	var trail_material := StandardMaterial3D.new()
	trail_material.albedo_color = Color(0.23, 0.25, 0.21)
	trail_material.roughness = 1.0
	trail.material_override = trail_material
	add_child(trail)
	var marker := Label3D.new()
	marker.name = "TrailName"
	marker.text = "BLACKPINE • THE LAST WATCH"
	marker.position = Vector3(0.0, 2.1, 4.0)
	marker.font_size = 54
	marker.pixel_size = 0.006
	marker.modulate = Color(0.81, 0.70, 0.49)
	marker.outline_size = 6
	marker.outline_modulate = Color(0.04, 0.055, 0.045)
	add_child(marker)
