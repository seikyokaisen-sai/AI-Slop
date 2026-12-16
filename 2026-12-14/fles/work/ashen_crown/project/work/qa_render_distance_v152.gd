extends SceneTree

const MAIN := preload("res://scenes/main.tscn")
const TEST_RECOVERY_PATH := "user://qa_render_distance_v152.cfg"

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var world := MAIN.instantiate() as Node3D
	world.set("recovery_save_path", TEST_RECOVERY_PATH)
	root.add_child(world)
	for _frame in range(18):
		await process_frame

	var player := world.get("player") as CharacterBody3D
	var camera := player.find_child("Camera3D", true, false) as Camera3D if player != null else null
	_expect(camera != null and is_equal_approx(camera.far, 768.0), "Gameplay camera uses the sector-scale draw distance")
	var streamer := world.get_node_or_null("WorldTerrainStreamer") as WorldTerrainStreamer
	_expect(streamer != null and streamer.active_sectors.size() <= 9, "Terrain generation remains bounded to the local 3x3 sector window")
	var terrain := world.get_node_or_null("TerrainSector_eld_mainland_w01_n01/TerrainMesh") as MeshInstance3D
	var material := terrain.material_override as StandardMaterial3D if terrain != null else null
	_expect(material != null and material.albedo_texture != null, "Current terrain retains its authored soil texture")
	var environment := world.get("world_environment") as WorldEnvironment
	_expect(environment != null and environment.environment.fog_enabled, "Distance fog softens the render horizon")

	world.queue_free()
	await process_frame
	if FileAccess.file_exists(TEST_RECOVERY_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_RECOVERY_PATH))
	if failures.is_empty():
		print("RENDER_DISTANCE_V152_PASS far=768m active_sectors<=9 textured_ground=yes distance_fog=yes")
		quit(0)
	else:
		push_error("RENDER_DISTANCE_V152_FAIL " + " | ".join(failures))
		quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error(message)
