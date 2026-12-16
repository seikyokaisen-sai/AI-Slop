extends SceneTree

const MAIN_SCENE := preload("res://scenes/main.tscn")
const TEST_RECOVERY_PATH := "user://qa_v142_region_audio.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var world := MAIN_SCENE.instantiate()
	world.set("recovery_save_path", TEST_RECOVERY_PATH)
	root.add_child(world)
	current_scene = world
	for _frame in range(6):
		await process_frame
	world.get_node("RetroUI").call("hide_title_screen")
	# Hold automatic position-based switching during the exhaustive mapping
	# checks; the later transition section re-enables the normal listener.
	world.set("opening_cinematic_running", true)
	var music_tracks := {
		"prologue": "music_prologue.wav", "opening_cinematic": "music_opening_cinematic.wav",
		"veyron_cellar": "music_veyron_cellar.wav", "valdris": "music_valdris.wav",
		"greyfen": "music_greyfen.wav", "cinderwatch": "music_cinderwatch.wav",
		"blackpine": "music_blackpine.wav", "highcrown": "music_highcrown.wav",
		"westreach": "music_westreach.wav", "sunmere": "music_sunmere.wav",
		"southwatch": "music_southwatch.wav", "heartfire": "music_vaelor_theme.wav",
		"crownscar": "music_crownscar.wav", "vesper": "music_vesper.wav"
	}
	for region in music_tracks:
		var path := "res://audio/" + str(music_tracks[region])
		assert(ResourceLoader.exists(path), "Music resource missing for %s: %s" % [region, path])
		world.call("_set_region_music", str(region))
		await process_frame
		var active_music := world.get("active_music_player") as AudioStreamPlayer
		assert(active_music != null and active_music.stream != null and active_music.playing, "Regional music did not start for %s" % region)
		assert(active_music.stream.resource_path == path, "Wrong music assigned for %s: %s" % [region, active_music.stream.resource_path])
		var expected_loop := AudioStreamWAV.LOOP_DISABLED if region == "opening_cinematic" else AudioStreamWAV.LOOP_FORWARD
		assert((active_music.stream as AudioStreamWAV).loop_mode == expected_loop, "Unexpected loop mode for %s" % region)
	print("AUDIO_MUSIC_REGIONS_PASS count=", music_tracks.size())
	var ambience_tracks := {
		"valdris": "ambience_valdris_ward.wav", "greyfen": "ambience_greyfen_peatwater.wav",
		"cinderwatch": "ambience_cinderwatch_forge.wav", "blackpine": "ambience_blackpine_canopy.wav",
		"highcrown": "ambience_highcrown.wav", "westreach": "ambience_westreach.wav",
		"sunmere": "ambience_sunmere.wav", "southwatch": "ambience_southwatch.wav",
		"crownscar": "ambience_crownscar_gate.wav", "vesper": "ambience_vesper_gate.wav",
		"interior": "ambience_interior.wav", "heartfire": "ambience_crownscar_gate.wav"
	}
	for region in ambience_tracks:
		var path := "res://audio/" + str(ambience_tracks[region])
		assert(ResourceLoader.exists(path), "Ambience resource missing for %s: %s" % [region, path])
		world.call("_set_region_ambience", str(region))
		await process_frame
		var active_ambience := world.get("active_ambience_player") as AudioStreamPlayer
		assert(active_ambience != null and active_ambience.stream != null and active_ambience.playing, "Ambience did not start for %s" % region)
		assert(active_ambience.stream.resource_path == path, "Wrong ambience assigned for %s: %s" % [region, active_ambience.stream.resource_path])
		assert((active_ambience.stream as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD, "Ambience must loop for %s" % region)
	print("AUDIO_AMBIENCE_REGIONS_PASS count=", ambience_tracks.size())
	# Rapid region changes must cancel the old stop callback before the reused
	# player becomes the new crossfade target.
	world.call("_set_region_music", "greyfen")
	world.call("_set_region_music", "blackpine")
	world.call("_set_region_ambience", "greyfen")
	world.call("_set_region_ambience", "blackpine")
	for _frame in range(4):
		await process_frame
	var active_music := world.get("active_music_player") as AudioStreamPlayer
	var active_ambience := world.get("active_ambience_player") as AudioStreamPlayer
	assert(active_music.playing and active_music.stream.resource_path.ends_with("music_blackpine.wav"), "Rapid music crossfade stopped or replaced its latest region stream.")
	assert(active_ambience.playing and active_ambience.stream.resource_path.ends_with("ambience_blackpine_canopy.wav"), "Rapid ambience crossfade stopped or replaced its latest region stream.")
	print("AUDIO_RAPID_CROSSFADE_PASS")
	# Entering any building switches ambience to the interior layer while music
	# retains the outside region theme; the Veyron cellar has its own score.
	var expansion := world.get_node("V40OpenWorldExpansion")
	var player := world.get("player") as CharacterBody3D
	var return_pos := Vector3(-105.0, 0.0, 0.0)
	var outside_region := str(world.call("_region_id_at", return_pos))
	world.set("opening_cinematic_running", false)
	expansion.set("return_position", return_pos)
	expansion.set("current_interior", "Greyfen Archive")
	world.call("_update_region_music")
	await process_frame
	assert(str(world.get("current_ambience_region")) == "interior", "Interior did not select interior ambience.")
	assert(str(world.get("current_music_region")) == outside_region, "Ordinary interior should retain its regional score context.")
	expansion.set("current_interior", "Veyron Cellar")
	world.call("_update_region_music")
	await process_frame
	active_music = world.get("active_music_player") as AudioStreamPlayer
	assert(active_music.stream.resource_path.ends_with("music_veyron_cellar.wav"), "Veyron Cellar should use its bespoke theme.")
	# A nearby hostile should layer combat music; removing it should let the
	# mix ease back down rather than strand the combat bed.
	expansion.set("current_interior", "")
	player.global_position = return_pos
	var test_hostile := Node3D.new()
	test_hostile.add_to_group("hostiles")
	world.add_child(test_hostile)
	test_hostile.global_position = return_pos + Vector3(2.0, 0.0, 0.0)
	for _frame in range(8):
		world.call("_update_region_music")
		await process_frame
	var combat_player := world.get("combat_music_player") as AudioStreamPlayer
	assert(float(world.get("combat_mix")) > 0.75 and combat_player.playing, "Nearby combat should bring in the combat theme.")
	test_hostile.remove_from_group("hostiles")
	for _frame in range(12):
		world.call("_update_region_music")
		await process_frame
	assert(float(world.get("combat_mix")) < 0.1 and not combat_player.playing, "Combat music should stop after threats leave range.")
	print("AUDIO_INTERIOR_COMBAT_TRANSITIONS_PASS outside=", outside_region)
	world.queue_free()
	await process_frame
	if FileAccess.file_exists(TEST_RECOVERY_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_RECOVERY_PATH))
	print("REGIONAL_AUDIO_V142_PASS")
	quit(0)
