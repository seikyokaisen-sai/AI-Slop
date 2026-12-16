extends Node3D

const ASSET_DIR := "res://world_assets/kenney_castle_trial/"

func _ready() -> void:
	_build_stage()
	# Each modular piece keeps its source UVs and atlas. Color multipliers move
	# the clean kit toward Frostspine's soot-stained slate and old amber.
	_place_asset("tower-hexagon-base.glb", Vector3(0.0, 0.0, 0.0), 2.25, 0.0, Color(0.56, 0.60, 0.62))
	_place_asset("tower-hexagon-mid.glb", Vector3(0.0, 1.31 * 2.25, 0.0), 2.25, 0.0, Color(0.53, 0.57, 0.59))
	_place_asset("tower-hexagon-roof.glb", Vector3(0.0, (1.31 + 0.46) * 2.25, 0.0), 2.25, 0.0, Color(0.43, 0.48, 0.51))
	_place_asset("tower-hexagon-top.glb", Vector3(0.0, (1.31 + 0.46 + 0.83) * 2.25, 0.0), 2.25, 0.0, Color(0.58, 0.54, 0.43))
	_place_asset("wall-corner-half-tower.glb", Vector3(-2.5, 0.0, 0.45), 2.0, -0.20, Color(0.50, 0.54, 0.58))
	_place_asset("wall-corner.glb", Vector3(2.25, 0.0, 0.65), 2.0, PI, Color(0.47, 0.51, 0.55))
	_place_asset("wall-narrow-stairs.glb", Vector3(0.1, 0.0, 2.15), 1.9, PI, Color(0.56, 0.54, 0.47))
	_add_amber_sconce(Vector3(0.0, 2.75, 1.65))
	_add_title()

func _build_stage() -> void:
	var ground := MeshInstance3D.new()
	ground.name = "PreviewGround"
	var ground_mesh := PlaneMesh.new()
	ground_mesh.size = Vector2(12.0, 10.0)
	ground.mesh = ground_mesh
	ground.position = Vector3(0.0, -0.12, 0.45)
	var ground_material := StandardMaterial3D.new()
	ground_material.albedo_color = Color(0.13, 0.16, 0.18)
	ground_material.roughness = 1.0
	ground.material_override = ground_material
	add_child(ground)

	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.035, 0.046, 0.060)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.40, 0.45, 0.52)
	environment.ambient_light_energy = 0.55
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.14, 0.17, 0.21)
	environment.fog_density = 0.014
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.name = "ColdDuskKey"
	sun.rotation_degrees = Vector3(-48.0, -34.0, 0.0)
	sun.light_color = Color(0.72, 0.79, 0.90)
	sun.light_energy = 1.05
	add_child(sun)

	var camera := Camera3D.new()
	camera.name = "TrialCamera"
	camera.position = Vector3(8.7, 6.4, 10.8)
	camera.current = true
	add_child(camera)
	camera.look_at(Vector3(0.0, 2.2, 0.15), Vector3.UP)

func _place_asset(file_name: String, position: Vector3, uniform_scale: float, yaw: float, tint: Color) -> void:
	var packed := load(ASSET_DIR + file_name) as PackedScene
	if packed == null:
		push_error("Missing castle trial asset: " + file_name)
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
					adjusted.roughness = maxf(adjusted.roughness, 0.84)
					mesh_node.set_surface_override_material(surface_index, adjusted)
		for child in node.get_children():
			_apply_tint(child, tint)

func _add_amber_sconce(position: Vector3) -> void:
	var light := OmniLight3D.new()
	light.name = "SconceAmberLight"
	light.position = position
	light.light_color = Color(1.0, 0.57, 0.26)
	light.light_energy = 1.1
	light.omni_range = 4.6
	add_child(light)
	var ember := MeshInstance3D.new()
	ember.name = "SconceEmber"
	var sphere := SphereMesh.new()
	sphere.radius = 0.09
	sphere.height = 0.18
	ember.mesh = sphere
	ember.position = position
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.95, 0.45, 0.16)
	material.emission_enabled = true
	material.emission = Color(0.85, 0.19, 0.04)
	ember.material_override = material
	add_child(ember)

func _add_title() -> void:
	var title := Label3D.new()
	title.name = "TrialLabel"
	title.text = "FROSTSPINE • SIGNAL KEEP"
	title.position = Vector3(0.0, 5.4, 2.95)
	title.font_size = 60
	title.pixel_size = 0.006
	title.modulate = Color(0.81, 0.69, 0.49)
	title.outline_size = 6
	title.outline_modulate = Color(0.045, 0.05, 0.06)
	add_child(title)
