extends Node3D

const ASSET_DIR := "res://world_assets/kenney_retro_trial/"

func _ready() -> void:
	_build_preview_stage()
	_place_asset("dock-side.glb", Vector3(-1.9, 0.0, 0.0), 2.0, 0.0, Color(0.67, 0.64, 0.59))
	_place_asset("dock-side.glb", Vector3(0.0, 0.0, 0.0), 2.0, 0.0, Color(0.67, 0.64, 0.59))
	_place_asset("dock-corner.glb", Vector3(1.9, 0.0, 0.0), 2.0, 0.0, Color(0.67, 0.64, 0.59))
	_place_asset("stairs-wood.glb", Vector3(-0.2, 0.02, 1.08), 2.0, PI, Color(0.63, 0.48, 0.34))
	_place_asset("ladder.glb", Vector3(2.1, 0.08, -0.74), 2.0, PI * 0.5, Color(0.63, 0.48, 0.34))
	_place_asset("pulley.glb", Vector3(-2.35, 0.04, -0.12), 2.0, PI * 0.5, Color(0.58, 0.48, 0.37))
	_place_asset("barrels.glb", Vector3(-2.35, 0.10, 1.28), 2.0, -0.18, Color(0.62, 0.43, 0.29))
	_place_asset("detail-crate-ropes.glb", Vector3(1.15, 0.12, 1.35), 2.0, 0.18, Color(0.60, 0.47, 0.34))
	_place_asset("pulley-crate.glb", Vector3(2.10, 0.08, -1.42), 1.6, -0.32, Color(0.61, 0.46, 0.31))
	_add_sign()

func _build_preview_stage() -> void:
	var ground := MeshInstance3D.new()
	ground.name = "PreviewGround"
	var ground_mesh := PlaneMesh.new()
	ground_mesh.size = Vector2(10.0, 8.0)
	ground.mesh = ground_mesh
	ground.position = Vector3(0.0, -0.10, 0.4)
	var ground_material := StandardMaterial3D.new()
	ground_material.albedo_color = Color(0.18, 0.19, 0.20)
	ground_material.roughness = 1.0
	ground.material_override = ground_material
	add_child(ground)

	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.055, 0.065, 0.078)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.45, 0.48, 0.53)
	environment.ambient_light_energy = 0.55
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.name = "SoftDuskKey"
	sun.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	sun.light_color = Color(1.0, 0.80, 0.61)
	sun.light_energy = 1.25
	add_child(sun)

	var fill := OmniLight3D.new()
	fill.name = "HarborLanternFill"
	fill.position = Vector3(1.4, 2.5, 0.3)
	fill.light_color = Color(1.0, 0.55, 0.27)
	fill.light_energy = 0.75
	fill.omni_range = 6.0
	add_child(fill)

	var camera := Camera3D.new()
	camera.name = "TrialCamera"
	camera.position = Vector3(7.0, 5.4, 8.8)
	camera.current = true
	add_child(camera)
	camera.look_at(Vector3(0.0, 0.65, 0.25), Vector3.UP)

func _place_asset(file_name: String, position: Vector3, uniform_scale: float, yaw: float, tint: Color) -> void:
	var packed := load(ASSET_DIR + file_name) as PackedScene
	if packed == null:
		push_error("Missing Kenney trial asset: " + file_name)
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
					adjusted.roughness = maxf(adjusted.roughness, 0.78)
					mesh_node.set_surface_override_material(surface_index, adjusted)
	for child in node.get_children():
		_apply_tint(child, tint)

func _add_sign() -> void:
	var sign := Label3D.new()
	sign.name = "DockNotice"
	sign.text = "WESTREACH • TIDE MANIFESTS"
	sign.position = Vector3(0.0, 2.1, 2.45)
	sign.rotation_degrees.x = -12.0
	sign.font_size = 56
	sign.pixel_size = 0.006
	sign.modulate = Color(0.83, 0.70, 0.46)
	sign.outline_size = 6
	sign.outline_modulate = Color(0.06, 0.055, 0.05)
	add_child(sign)
