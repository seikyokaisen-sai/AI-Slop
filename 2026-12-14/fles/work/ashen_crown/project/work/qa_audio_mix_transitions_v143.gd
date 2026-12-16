extends SceneTree

const MAIN_SCENE := preload("res://scenes/main.tscn")
const TEST_RECOVERY_PATH := "user://qa_v143_audio_mix.cfg"
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("AUDIO MIX CHECK FAILED: " + message)

func _run() -> void:
	var world := MAIN_SCENE.instantiate()
	world.set("recovery_save_path", TEST_RECOVERY_PATH)
	root.add_child(world)
	current_scene = world
	for _frame in range(8):
		await process_frame
	world.get_node("RetroUI").call("hide_title_screen")
	# Freeze position-driven switching so the test isolates crossfade behavior.
	world.set("opening_cinematic_running", true)
	world.call("_set_region_music", "greyfen")
	world.call("_set_region_ambience", "greyfen")
	await process_frame
	var active_music := world.get("active_music_player") as AudioStreamPlayer
	var active_ambience := world.get("active_ambience_player") as AudioStreamPlayer
	_expect(active_music != null and active_music.playing, "music crossfade starts before changing calibration")
	_expect(active_ambience != null and active_ambience.playing, "ambience crossfade starts before changing calibration")
	world.call("set_audio_mix", 0.0, 0.82, 0.0)
	await process_frame
	_expect(active_music.volume_db <= -79.9, "music slider at zero immediately silences active crossfade")
	_expect(active_ambience.volume_db <= -79.9, "ambience slider at zero immediately silences active crossfade")
	await create_timer(0.25).timeout
	_expect(active_music.volume_db <= -79.9, "old music tween cannot restore sound after the slider is muted")
	_expect(active_ambience.volume_db <= -79.9, "old ambience tween cannot restore sound after the slider is muted")
	world.call("set_audio_mix", 0.5, 0.82, 0.5)
	_expect(active_music.volume_db > -20.0, "raising music volume restores its active stream")
	_expect(active_ambience.volume_db > -35.0, "raising ambience volume restores its active stream")
	# Retarget an in-flight transition to a new nonzero level and verify it lands
	# on the latest setting, not the stale gain captured at transition start.
	world.call("_set_region_music", "blackpine")
	world.call("_set_region_ambience", "blackpine")
	await process_frame
	world.call("set_audio_mix", 0.25, 0.82, 0.25)
	active_music = world.get("active_music_player") as AudioStreamPlayer
	active_ambience = world.get("active_ambience_player") as AudioStreamPlayer
	await create_timer(4.2).timeout
	var expected_music_db: float = linear_to_db(0.25)
	_expect(absf(active_music.volume_db - expected_music_db) < 0.35, "music crossfade lands at the current 25% setting")
	var daylight: float = clampf(0.5 + 0.5 * sin((float(world.get("time_of_day")) - 0.22) * TAU), 0.10, 1.0)
	var expected_ambience_db: float = linear_to_db(0.25) + lerpf(-17.0, -23.0, daylight)
	_expect(absf(active_ambience.volume_db - expected_ambience_db) < 0.5, "ambience crossfade lands at the current 25% setting")
	# Silent settings stay silent during and after a rapid region change.
	world.call("_set_region_music", "valdris")
	world.call("_set_region_ambience", "valdris")
	await process_frame
	world.call("set_audio_mix", 0.0, 0.82, 0.0)
	await create_timer(0.25).timeout
	active_music = world.get("active_music_player") as AudioStreamPlayer
	active_ambience = world.get("active_ambience_player") as AudioStreamPlayer
	_expect(active_music.volume_db <= -79.9, "zero music remains silent after a rapid region change")
	_expect(active_ambience.volume_db <= -79.9, "zero ambience remains silent after a rapid region change")
	world.call("_set_region_music", "greyfen")
	world.call("_set_region_ambience", "greyfen")
	await process_frame
	active_music = world.get("active_music_player") as AudioStreamPlayer
	active_ambience = world.get("active_ambience_player") as AudioStreamPlayer
	_expect(active_music.volume_db <= -79.9, "a new music region starts silently when its slider is muted")
	_expect(active_ambience.volume_db <= -79.9, "a new ambience region starts silently when its slider is muted")
	world.queue_free()
	await process_frame
	if FileAccess.file_exists(TEST_RECOVERY_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_RECOVERY_PATH))
	if failures.is_empty():
		print("AUDIO_MIX_TRANSITIONS_V143_PASS")
		quit(0)
	else:
		push_error("AUDIO_MIX_TRANSITIONS_V143_FAIL count=%d" % failures.size())
		quit(1)


