extends SceneTree

const MAIN_SCENE := preload("res://scenes/main.tscn")
const MUSIC_PATH := "res://audio/music_briar_march.wav"
const AMBIENCE_PATH := "res://audio/ambience_briar_march.wav"
const SFX_PATH := "res://audio/sfx_briar_ferry_chain.wav"
const RECOVERY_PATH := "user://qa_v143_briar_region_audio.cfg"

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("BRIAR REGION AUDIO QA: " + message)

func _stream_path(player: AudioStreamPlayer) -> String:
	if not is_instance_valid(player) or player.stream == null:
		return ""
	return player.stream.resource_path

func _fail_before_routing(world: Node, reason: String) -> void:
	push_error("BRIAR REGION AUDIO QA BLOCKED: " + reason)
	push_error("Expected route: _set_region_music('briar_march') -> music_briar_march.wav and _set_region_ambience('briar_march') -> ambience_briar_march.wav.")
	world.queue_free()
	await process_frame
	if FileAccess.file_exists(RECOVERY_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RECOVERY_PATH))
	quit(1)

func _run() -> void:
	for asset_path in [MUSIC_PATH, AMBIENCE_PATH, SFX_PATH]:
		if not ResourceLoader.exists(asset_path):
			push_error("BRIAR REGION AUDIO QA BLOCKED: generated asset is missing/import unavailable: " + asset_path)
			quit(1)
			return

	var world := MAIN_SCENE.instantiate()
	world.set("recovery_save_path", RECOVERY_PATH)
	# Prevent the regular position-driven region tick from racing this focused test.
	world.set("opening_cinematic_running", true)
	root.add_child(world)
	current_scene = world
	for _frame in range(8):
		await process_frame
	world.get_node("RetroUI").call("hide_title_screen")
	world.call("set_audio_mix", 0.45, 0.50, 0.45)
	world.call("_set_region_music", "briar_march")
	world.call("_set_region_ambience", "briar_march")
	await process_frame
	var music := world.get("active_music_player") as AudioStreamPlayer
	var ambience := world.get("active_ambience_player") as AudioStreamPlayer
	if _stream_path(music) != MUSIC_PATH or _stream_path(ambience) != AMBIENCE_PATH:
		var missing := ""
		if _stream_path(music) != MUSIC_PATH:
			missing += "music currently resolves to '%s'; " % _stream_path(music)
		if _stream_path(ambience) != AMBIENCE_PATH:
			missing += "ambience currently resolves to '%s'" % _stream_path(ambience)
		await _fail_before_routing(world, missing)
		return
	_expect(music.playing, "Briar March score should start after the region request")
	_expect(ambience.playing, "Briar March ambience should start after the region request")
	_expect(music.stream is AudioStreamWAV and (music.stream as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD, "regional score should loop")
	_expect(ambience.stream is AudioStreamWAV and (ambience.stream as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD, "regional ambience should loop")
	if music.stream is AudioStreamWAV:
		var score_stream := music.stream as AudioStreamWAV
		_expect(score_stream.loop_end == roundi(score_stream.get_length() * score_stream.mix_rate), "score loop_end should cover the full imported stream in sample frames")
	if ambience.stream is AudioStreamWAV:
		var ambience_stream := ambience.stream as AudioStreamWAV
		_expect(ambience_stream.loop_end == roundi(ambience_stream.get_length() * ambience_stream.mix_rate), "ambience loop_end should cover the full imported stream in sample frames")

	# Exercise the independent ferry SFX and zero/nonzero effects slider handling.
	world.call("set_audio_mix", 0.45, 0.0, 0.45)
	world.call("play_world_sfx", "sfx_briar_ferry_chain")
	var chain_player: AudioStreamPlayer = null
	for candidate in world.get("world_sfx_players"):
		if candidate is AudioStreamPlayer and candidate.playing and _stream_path(candidate) == SFX_PATH:
			chain_player = candidate
			break
	_expect(is_instance_valid(chain_player), "ferry-chain one-shot should play through the world SFX pool")
	if is_instance_valid(chain_player):
		_expect(chain_player.volume_db <= -79.9, "effects mute should silence the chain cue without dropping its stream")
	world.call("set_audio_mix", 0.45, 0.45, 0.45)
	world.call("play_world_sfx", "sfx_briar_ferry_chain")
	await process_frame
	_expect(is_instance_valid(chain_player) and _stream_path(chain_player) == SFX_PATH and chain_player.volume_db > -20.0, "unmuting should restore the chain cue on the reusable SFX player")

	# Crossfade to Valdris, prove the outgoing player survives the start of the
	# fade, then return to Briar and prove the two-player route reuses it.
	var briar_music_player := music
	var briar_ambience_player := ambience
	world.call("_set_region_music", "valdris")
	world.call("_set_region_ambience", "valdris")
	await process_frame
	var valdris_music := world.get("active_music_player") as AudioStreamPlayer
	var valdris_ambience := world.get("active_ambience_player") as AudioStreamPlayer
	_expect(valdris_music != briar_music_player and _stream_path(valdris_music) == "res://audio/music_valdris.wav", "Valdris transition should load its score into the other player")
	_expect(valdris_ambience != briar_ambience_player and _stream_path(valdris_ambience) == "res://audio/ambience_valdris_ward.wav", "Valdris transition should load its ambience into the other player")
	_expect(briar_music_player.playing and briar_ambience_player.playing, "outgoing Briar players should remain alive during crossfade")
	await create_timer(4.2).timeout
	_expect(not briar_music_player.playing and not briar_ambience_player.playing, "outgoing Briar players should stop after the regional crossfade")
	world.call("_set_region_music", "briar_march")
	world.call("_set_region_ambience", "briar_march")
	await process_frame
	_expect(world.get("active_music_player") == briar_music_player and _stream_path(briar_music_player) == MUSIC_PATH, "return transition should reuse the former Briar music player")
	_expect(world.get("active_ambience_player") == briar_ambience_player and _stream_path(briar_ambience_player) == AMBIENCE_PATH, "return transition should reuse the former Briar ambience player")

	world.queue_free()
	await process_frame
	if FileAccess.file_exists(RECOVERY_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RECOVERY_PATH))
	if failures.is_empty():
		print("BRIAR_REGION_AUDIO_V143_PASS routes, loop players, chain SFX, mute/unmute, Valdris crossfade and player reuse")
		quit(0)
	else:
		push_error("BRIAR_REGION_AUDIO_V143_FAIL count=%d" % failures.size())
		quit(1)
