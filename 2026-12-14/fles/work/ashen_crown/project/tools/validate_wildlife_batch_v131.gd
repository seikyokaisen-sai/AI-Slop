extends SceneTree

const MODELS := [
	"valdris_millstream_otter.glb",
	"crownscar_soot_moth.glb",
	"blackpine_pine_marten.glb",
	"westreach_scree_skink.glb",
	"sunmere_harvest_badger.glb",
	"southwatch_keel_crab.glb",
	"highcrown_snow_grouse.glb",
	"valdris_ash_shouldered_crow.glb",
	"quaternius/sunmere_longhorn_bull.gltf",
	"quaternius/sunmere_dusk_wool_alpaca.gltf",
	"quaternius/highcrown_wickrunner_husky.gltf",
]
const NEW_IDS := [
	"valdris_millstream_otter", "crownscar_soot_moth", "blackpine_pine_marten", "westreach_scree_skink",
	"sunmere_harvest_badger", "southwatch_keel_crab", "highcrown_snow_grouse", "valdris_ash_shouldered_crow",
]
const QUATERNIUS_IDS := ["sunmere_longhorn", "sunmere_dusk_wool_alpaca", "highcrown_wickrunner_husky"]

func _initialize() -> void:
	call_deferred("_validate")

func _validate() -> void:
	var errors: Array[String] = []
	for filename in MODELS:
		var asset_path: String = "res://characters/" + str(filename)
		var packed := load(asset_path) as PackedScene
		if packed == null:
			errors.append("not imported as a PackedScene: " + filename)
			continue
		var model := packed.instantiate() as Node3D
		if model == null:
			errors.append("root is not Node3D: " + filename)
			continue
		root.add_child(model)
		await process_frame
		var skeletons := model.find_children("*", "Skeleton3D", true, false)
		var players := model.find_children("*", "AnimationPlayer", true, false)
		if skeletons.is_empty():
			errors.append("no Skeleton3D: " + filename)
		elif (skeletons[0] as Skeleton3D).get_bone_count() < 10:
			errors.append("fewer than 10 bones: " + filename)
		if players.is_empty():
			errors.append("no AnimationPlayer: " + filename)
		else:
			var animation_player := players[0] as AnimationPlayer
			for clip in ["idle", "walk", "run"]:
				if not animation_player.has_animation(clip):
					errors.append("missing %s: %s" % [clip, filename])
			if animation_player.has_animation("idle"):
				animation_player.play("idle")
				await process_frame
				if not animation_player.is_playing():
					errors.append("idle failed to play: " + filename)
		var found_texture := false
		var found_palette_material := false
		for mesh_node in model.find_children("*", "MeshInstance3D", true, false):
			var mesh_instance := mesh_node as MeshInstance3D
			if mesh_instance.mesh == null:
				continue
			for surface in range(mesh_instance.mesh.get_surface_count()):
				var material := mesh_instance.get_active_material(surface) as StandardMaterial3D
				if material == null:
					continue
				if material.albedo_texture is Texture2D:
					found_texture = true
				elif material.albedo_color.a > 0.9 and not material.albedo_color.is_equal_approx(Color.MAGENTA):
					found_palette_material = true
		var has_authored_surface := found_texture or (str(filename).begins_with("quaternius/") and found_palette_material)
		if not has_authored_surface:
			errors.append("no imported texture or usable authored color material: " + filename)
		print("MODEL PASS  %s  bones=%d  clips=idle/walk/run  texture=%s  color_material=%s" % [filename, (skeletons[0] as Skeleton3D).get_bone_count() if not skeletons.is_empty() else 0, found_texture, found_palette_material])
		model.queue_free()
		await process_frame
	var main_packed := load("res://scenes/main.tscn") as PackedScene
	if main_packed == null:
		errors.append("main scene did not load")
	else:
		var game := main_packed.instantiate() as Node3D
		root.add_child(game)
		await process_frame
		var catalog_value: Variant = game.get("fauna_catalog")
		if not catalog_value is Array:
			errors.append("runtime fauna catalog is not an Array")
		else:
			var catalog: Array = catalog_value
			if catalog.size() != 52:
				errors.append("expected 52 named fauna records; found %d" % catalog.size())
			var catalog_ids: Array[String] = []
			for entry in catalog:
				catalog_ids.append(str(entry.get("id", "")))
				if str(entry.get("asset", "")).is_empty() and (str(entry.get("id", "")) in NEW_IDS or str(entry.get("id", "")) in QUATERNIUS_IDS):
					errors.append("new wildlife catalog record lacks model mapping: " + str(entry.get("id", "")))
			for species_id in NEW_IDS:
				if not catalog_ids.has(str(species_id)):
					errors.append("missing catalog identity: " + str(species_id))
		var attached_ids: Array[String] = []
		for animal in game.get_tree().get_nodes_in_group("ambient_fauna"):
			if not is_instance_valid(animal):
				continue
			var fauna_id := str(animal.get_meta("fauna_id", ""))
			if fauna_id not in NEW_IDS:
				continue
			var authored := animal.get_node_or_null("AuthoredFaunaModel") as Node3D
			if authored == null or animal.find_child("FaunaAnimationPlayer", true, false) == null:
				errors.append("world actor missing authored model/animation: " + fauna_id)
			else:
				attached_ids.append(fauna_id)
		if attached_ids.size() != 8:
			errors.append("expected 8 integrated actors with authored models; found %d" % attached_ids.size())
		var quaternius_attached := 0
		for animal in game.get_tree().get_nodes_in_group("ambient_fauna"):
			if not is_instance_valid(animal) or str(animal.get_meta("fauna_id", "")) not in QUATERNIUS_IDS:
				continue
			var authored := animal.get_node_or_null("AuthoredFaunaModel") as Node3D
			if authored == null or animal.find_child("FaunaAnimationPlayer", true, false) == null:
				errors.append("Quaternius wildlife actor missing authored model/animation: " + str(animal.get_meta("fauna_id", "")))
			else:
				quaternius_attached += 1
		if quaternius_attached != 3:
			errors.append("expected 3 Quaternius-authored actors; found %d" % quaternius_attached)
		print("WORLD PASS  fauna=%d  v131 actors=%d / 8  Quaternius actors=%d / 3" % [catalog_value.size() if catalog_value is Array else 0, attached_ids.size(), quaternius_attached])
		game.queue_free()
		await process_frame
	if not errors.is_empty():
		for error in errors:
			push_error(error)
		quit(1)
	else:
		print("All v131 and v132 authored wildlife assets passed runtime checks.")
		quit(0)
