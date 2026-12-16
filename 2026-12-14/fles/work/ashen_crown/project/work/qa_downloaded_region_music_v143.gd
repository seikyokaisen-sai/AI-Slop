extends SceneTree

const MAIN_SCENE := preload("res://scenes/main.tscn")
const SAVE_PATH := "user://qa_downloaded_region_music_v143.cfg"
const TRACKS := {
	"blackpine": "music_blackpine_download.wav",
	"cinderwatch": "music_cinderwatch_download.wav",
	"crownscar": "music_crownscar_download.wav",
	"greyfen": "music_greyfen_download.wav",
	"highcrown": "music_highcrown_download.wav",
	"southwatch": "music_southwatch_download.wav",
	"sunmere": "music_sunmere_download.wav",
	"vesper": "music_vesper_download.wav",
	"westreach": "music_westreach_download.wav",
}

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("DOWNLOADED REGION MUSIC QA: " + message)

func _run() -> void:
	var world := MAIN_SCENE.instantiate()
	world.set("save_path", SAVE_PATH)
	world.set("recovery_save_path", SAVE_PATH + ".recovery")
	world.set("opening_cinematic_running", true)
	root.add_child(world)
	current_scene = world
	for _frame in range(8): await process_frame
	world.get_node("RetroUI").call("hide_title_screen")
	world.call("set_audio_mix", 0.42, 0.35, 0.35)
	for region_id: String in TRACKS:
		world.call("_set_region_music", region_id)
		await process_frame
		var active := world.get("active_music_player") as AudioStreamPlayer
		var expected_path := "res://audio/" + str(TRACKS[region_id])
		_expect(is_instance_valid(active) and active.playing, "%s music starts" % region_id)
		_expect(is_instance_valid(active) and active.stream != null and active.stream.resource_path == expected_path, "%s resolves to its supplied WAV" % region_id)
		if is_instance_valid(active) and active.stream is AudioStreamWAV:
			var stream := active.stream as AudioStreamWAV
			var expected_end := roundi(stream.get_length() * float(stream.mix_rate))
			_expect(stream.loop_mode == AudioStreamWAV.LOOP_FORWARD, "%s is configured as a looping region cue" % region_id)
			_expect(stream.loop_begin == 0 and stream.loop_end == expected_end and expected_end > 0, "%s loops across the full imported stream (%d frames)" % [region_id, expected_end])
		else:
			_expect(false, "%s imports as AudioStreamWAV" % region_id)
		print("DOWNLOADED_REGION_MUSIC_ROUTE_OK region=%s path=%s" % [region_id, expected_path])
	world.queue_free()
	await process_frame
	if failures.is_empty():
		print("DOWNLOADED_REGION_MUSIC_V143_PASS nine supplied tracks routed and full-stream loops checked")
		quit(0)
	else:
		push_error("DOWNLOADED_REGION_MUSIC_V143_FAIL count=%d" % failures.size())
		quit(1)
