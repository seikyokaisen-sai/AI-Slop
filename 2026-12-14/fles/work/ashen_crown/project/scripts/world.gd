extends Node3D

var player: CharacterBody3D
var terrain_streamer: WorldTerrainStreamer
var thatchmere_corridor: Node3D
var streamed_terrain_material: Material
var message: Label
var health_bar: ProgressBar
var mana_bar: ProgressBar
var stamina_bar: ProgressBar
var provisions_bar: ProgressBar
var exposure_bar: ProgressBar
var hud_update_timer := 0.0
var enemy_ai_timer := 0.0
var objective_label: Label
var status_label: Label
var inventory_label: Label
var equipment_label: Label
var inventory_panel: PanelContainer
var equipment_panel: PanelContainer
var field_supply_panel: PanelContainer
var inventory_details: Label
var inventory_page := "CHARACTER"
var inventory_tabs: HBoxContainer
var inventory_tabs_secondary: HBoxContainer
var equipment_weapon_select: OptionButton
var equipment_armor_select: OptionButton
var equipment_weapon_button: Button
var equipment_armor_button: Button
var equipment_loadout_controls: VBoxContainer
var field_supply_actions: HBoxContainer
var field_supply_buttons: Dictionary = {}
var enemy_label: Label
var location_label: Label
var compass_label: Label
var navigation_label: Label
var navigation_plate: PanelContainer
var location_plate: PanelContainer
var achievement_toast_panel: PanelContainer
var hud_layout_pending := true
var interaction_prompt_panel: PanelContainer
var interaction_prompt_label: Label
var player_model: Node3D
var kael_art_animation: AnimationPlayer
var kael_imported_model: Node3D
var player_left_arm: Node3D
var player_right_arm: Node3D
var player_left_leg: Node3D
var player_right_leg: Node3D
var player_left_foot_pivot: Node3D
var player_right_foot_pivot: Node3D
var player_anim_clock := 0.0
var player_action_name := ""
var player_action_timer := 0.0
var objective = "Speak with Mira at the village well."
var quest_stage := 0
# v56: compact, save-safe chronicle of completed story beats.
var quest_history: Array[String] = []
# v57: discovered lore index and subtitle accessibility preferences.
var codex_entries: Array[String] = []
var subtitle_font_size := 18
var subtitle_background_alpha := 0.88
var time_of_day := 0.28
var enemy_attack_timers := {}
var enemy_windup_timers := {}
var collected_pickups: Array = []
var defeated_enemies: Array = []
var loot_spawned := false
var loot_position := Vector3.ZERO
var loot_type := "health_potion"
# Persistent world-state systems introduced in v19.
var side_quest_state := 0 # 0 unknown, 1 active, 2 complete
var memory_fragments := 0 # Legacy save key; now tracks distinct Uncounted evidence.
var world_flags: Array = []
var npc_home_positions := {}
var npc_wander_targets := {}
var npc_think_timers := {}
var npc_alert_timers := {}
var day_phase_name := "Dusk"
var sun_light: DirectionalLight3D
var world_environment: WorldEnvironment
var ambience_player: AudioStreamPlayer
var ambience_crossfade_player: AudioStreamPlayer
var active_ambience_player: AudioStreamPlayer
var weather_audio_player: AudioStreamPlayer
var bell_player: AudioStreamPlayer
var music_player: AudioStreamPlayer
var music_crossfade_player: AudioStreamPlayer
var active_music_player: AudioStreamPlayer
var combat_music_player: AudioStreamPlayer
var world_sfx_players: Array[AudioStreamPlayer] = []
var voice_echo_player: AudioStreamPlayer
var current_music_region := "valdris"
var current_ambience_region := "valdris"
var music_fade_timer := 0.0
var music_transition_tween: Tween
var ambience_transition_tween: Tween
var ambience_crossfade_remaining := 0.0
var combat_mix := 0.0
var audio_music_volume := 0.72
var audio_effects_volume := 0.82
var audio_ambience_volume := 0.72
var survival_pressure_mode := "standard"
var final_arena_active := false
var finale_boss_spawned := false
var crownscar_unlocked := false
var crownscar_gate_wall: StaticBody3D
var crownscar_gate_fog: MeshInstance3D
var current_encounter_region := ""
var encounter_spawn_timer := 0.0
var encounter_catalog: Array[Dictionary] = []
var fauna_catalog: Array[Dictionary] = []
const AMBIENT_FAUNA_ACTIVE_CAP := 12
const AMBIENT_FAUNA_REFRESH_INTERVAL := 0.25
const CHARACTER_ANIMATION_ACTIVE_CAP := 32
const CHARACTER_ANIMATION_RADIUS_SQUARED := 9216.0
const CHARACTER_ANIMATION_REFRESH_INTERVAL := 0.25
const CAMERA_FAR_DISTANCE := 768.0
var ambient_fauna_refresh_timer := 0.0
var ambient_fauna_sort_origin := Vector3.ZERO
var ambient_fauna_nodes: Array[Node3D] = []
var character_animation_refresh_timer := 0.0
var character_animation_sort_origin := Vector3.ZERO
var active_character_rigs: Array[Node3D] = []
var xp_bar: ProgressBar
var level_label: Label
var achievements: Array[Dictionary] = []
var achievement_toast: Label
var tutorial_panel: PanelContainer
var tutorial_title: Label
var tutorial_body: Label
var tutorial_timer := 0.0
var census_clue_count := 0
var opening_cinematic_running := false
var ending_cinematic_running := false
var opening_canvas: CanvasLayer
var opening_fade: ColorRect
var opening_caption: Label
var opening_caption_panel: PanelContainer
var opening_card: Label
var opening_skip_hint: Label
var opening_camera_focus := Vector3.ZERO
var opening_skip_requested := false
var opening_caption_tween: Tween
var lantern_lights: Array[OmniLight3D] = []
var lantern_flames: Array[MeshInstance3D] = []
var settlement_signs: Array[Node3D] = []
var settlement_wind_clock := 0.0
var v91_settlement_lights: Array[OmniLight3D] = []
var v91_guard_routes: Dictionary = {}
var v91_guard_route_indices: Dictionary = {}
var lantern_quest_state := 0 # 0 not offered, 1 active, 2 complete
var drowned_ledger_state := 0 # Greyfen: 0 unknown, 1 active, 2 complete
var ledger_pages := 0
var iron_debt_state := 0 # Cinderwatch: 0 unknown, 1 active, 2 complete
var iron_tallies := 0
var save_path := "user://ashen_crown_save.cfg"
const SAVE_SLOT_COUNT := 8
const SAVE_SLOT_STATE_PATH := "user://ashen_crown_slot_state.cfg"
const RECOVERY_SAVE_PATH := "user://ashen_crown_recovery.cfg"
const RECOVERY_LOAD_SENTINEL := -2
var recovery_save_path := RECOVERY_SAVE_PATH
var save_slot_prefix := "user://ashen_crown_slot_"
var save_slot_state_path := SAVE_SLOT_STATE_PATH
var active_save_slot := 0 # 0 means legacy/custom path or unsaved session.
var autosave_suspended := false # True only if a new journey cannot safely claim an occupied slot.
var creative_test_mode := false # Session-only dev cheats suspend every save path until restart.
# v47 living-world weather: lightweight regional atmosphere, independent of combat AI.
var weather_state := "Clear"
var weather_target_intensity := 0.0
var weather_intensity := 0.0
var weather_change_timer := 145.0
var weather_particles: GPUParticles3D
var weather_rng := RandomNumberGenerator.new()
var character_rigs: Array[Node3D] = []
var character_anim_clock := 0.0
var echo_shrine_refresh_timer := 0.0
var echo_shrine_visuals: Array[Node3D] = []
# v49: authored side-story state and persistent social memory.
var watch_quest_state := 0 # 0 unknown, 1 active, 2 complete
var watch_relics := 0
# v51: playable continuation of Chapter I — A Bell Without a Hand.
var buried_chime_state := 0 # 0 unavailable, 1 seek the dusk tone, 2 open the cellar, 3 complete
var cellar_puzzle_step := 0 # Persistent order: hearth, bell, blank name.
var npc_talk_counts: Dictionary = {}
var npc_dispositions: Dictionary = {}
var npc_routine_states: Dictionary = {}
var footstep_player: AudioStreamPlayer
var footstep_timer := 0.0
var retro_ui: CanvasLayer
# v58: consequential dialogue choices; choices are stored in world_flags for old-save compatibility.
var dialogue_choice_layer: CanvasLayer
var dialogue_choice_panel: PanelContainer
var dialogue_choice_line: Label
var dialogue_choice_active := false
var dialogue_choice_restore_tutorial := false
# v63: campaign beats are driven by the existing persistent guardian records.
var campaign_director: Node
# v66: region-aware distance haze; transitions are eased to avoid visible pops.
var regional_haze_density := 0.0018
var regional_haze_color := Color(0.40, 0.37, 0.32)
var regional_haze_timer := 0.0
var current_haze_region := "valdris"
const GREYFEN_TRAVEL_OFFSET := Vector3(-55.0, 0.0, 0.0)
const CINDERWATCH_TRAVEL_OFFSET := Vector3(55.0, 0.0, 0.0)
const BLACKPINE_TRAVEL_OFFSET := Vector3(0.0, 0.0, -20.0)
var frontier_spacing_applied := false
# v67: eight optional Echo Shrines preserve their discoveries in the legacy world_flags save array.
const ECHO_SITE_IDS: Array[String] = ["valdris", "greyfen", "cinderwatch", "blackpine", "high_crown", "westreach", "sunmere", "southwatch"]

func _ready():
	_build_environment()
	_build_ground()
	_build_village()
	_build_frontier_towns()
	_build_settlement_dressing()
	_build_v89_settlement_life()
	_build_v91_settlement_depth()
	_build_v90_biome_environment()
	_build_v73_regional_kits()
	_build_v74_interior_life()
	_build_player()
	_build_terrain_streamer()
	_build_hud()
	_build_dialogue_choice_ui()
	_build_campaign_director()
	_build_inventory_panel()
	_build_retro_ui()
	_build_v40_expansion()
	_build_gullwatch_signal_story()
	_build_v75_living_world()
	_build_v42_world_detail()
	_build_weather_system()
	_build_v49_story_content()
	_build_biome_dungeons()
	_build_v67_echo_sites()
	_build_v68_traversal_landmarks()
	_build_v87_world_navigation_landmarks()
	_build_v88_regional_ecology()
	_build_field_flora()
	_build_v96_story_content()
	_build_v96_crown_arena()
	_apply_frontier_spacing()
	_install_thatchmere_corridor()
	weather_rng.randomize()
	_initialize_save_slots()
	if is_instance_valid(retro_ui):
		retro_ui.call("show_title_screen", has_any_save())

func _exit_tree() -> void:
	# Explicitly release looping stream/playback references before the world is
	# torn down. The headless run can otherwise exit while the initial regional
	# ambience and music are still playing, leaving their WAV resources retained.
	for transition in [ambience_transition_tween, music_transition_tween]:
		if is_instance_valid(transition):
			transition.kill()
	var audio_players: Array[AudioStreamPlayer] = [
		ambience_player, ambience_crossfade_player, weather_audio_player,
		bell_player, music_player, music_crossfade_player,
		combat_music_player, voice_echo_player, footstep_player
	]
	for sfx_player in world_sfx_players:
		audio_players.append(sfx_player)
	for audio_player in audio_players:
		if is_instance_valid(audio_player):
			audio_player.stop()
			audio_player.stream = null

func start_new_journey() -> void:
	if opening_cinematic_running or ending_cinematic_running:
		return
	_prepare_new_journey_save_target()
	quest_stage = 0
	objective = "Speak with Mira at the village well."
	quest_history.clear()
	codex_entries.clear()
	world_flags.clear()
	_refresh_gullwatch_signal_markers()
	if is_instance_valid(thatchmere_corridor):
		thatchmere_corridor.call("restore_saved_state")
	_refresh_tomas_memory_marker()
	_clear_crown_ending_aftermath()
	defeated_enemies.clear()
	collected_pickups.clear()
	loot_spawned = false
	loot_position = Vector3.ZERO
	loot_type = "health_potion"
	npc_talk_counts.clear()
	npc_dispositions.clear()
	side_quest_state = 0
	memory_fragments = 0
	lantern_quest_state = 0
	_refresh_lantern_states()
	drowned_ledger_state = 0
	ledger_pages = 0
	iron_debt_state = 0
	iron_tallies = 0
	watch_quest_state = 0
	watch_relics = 0
	_reset_blackpine_watch_aftermath()
	buried_chime_state = 0
	cellar_puzzle_step = 0
	crownscar_unlocked = false
	census_clue_count = 0
	var journey_expansion := get_node_or_null("V40OpenWorldExpansion")
	if journey_expansion != null:
		var old_room := journey_expansion.get_node_or_null("ActiveInterior")
		if old_room != null:
			old_room.queue_free()
		journey_expansion.set("current_interior", "")
		journey_expansion.set("interior_exit_nearby", false)
		if journey_expansion.has_method("reset_tavin_story_state"):
			journey_expansion.call("reset_tavin_story_state")
	if is_instance_valid(player):
		player.call("reset_for_new_journey")
		player.global_position = Vector3(0, maxf(_terrain_height(0.0, 15.0), 0.0) + 0.035, 15.0)
		player.global_rotation = Vector3.ZERO
		player.set("yaw", 0.0)
		player.set("pitch", 0.0)
		player.velocity = Vector3.ZERO
	_restore_world_pickups()
	_restore_world_enemies()
	_update_hud()
	await play_opening_cinematic()

func _ensure_opening_overlay() -> void:
	if is_instance_valid(opening_canvas):
		return
	opening_canvas = CanvasLayer.new()
	opening_canvas.name = "OpeningCinematic"
	opening_canvas.layer = 45
	opening_canvas.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(opening_canvas)
	opening_fade = ColorRect.new()
	opening_fade.color = Color.BLACK
	opening_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	opening_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	opening_canvas.add_child(opening_fade)
	opening_card = Label.new()
	opening_card.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	opening_card.position = Vector2(-440, -90)
	opening_card.custom_minimum_size = Vector2(880, 180)
	opening_card.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	opening_card.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	opening_card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	opening_card.add_theme_color_override("font_color", Color(0.90, 0.80, 0.58))
	opening_card.add_theme_font_size_override("font_size", 27)
	if is_instance_valid(retro_ui):
		retro_ui.call("apply_display_font", opening_card, 27)
	opening_canvas.add_child(opening_card)
	opening_caption_panel = PanelContainer.new()
	opening_caption_panel.name = "OpeningCaptionPanel"
	opening_caption_panel.anchor_left = 0.5
	opening_caption_panel.anchor_right = 0.5
	opening_caption_panel.anchor_top = 1.0
	opening_caption_panel.anchor_bottom = 1.0
	opening_caption_panel.offset_left = -490
	opening_caption_panel.offset_right = 490
	opening_caption_panel.offset_top = -148
	opening_caption_panel.offset_bottom = -42
	opening_caption_panel.modulate.a = 0.0
	opening_caption_panel.custom_minimum_size = Vector2(980, 106)
	var caption_style := StyleBoxFlat.new()
	caption_style.bg_color = Color(0.018, 0.022, 0.027, 0.88)
	caption_style.border_color = Color(0.45, 0.34, 0.20, 0.86)
	caption_style.set_border_width_all(1)
	caption_style.set_corner_radius_all(0)
	caption_style.content_margin_left = 20
	caption_style.content_margin_right = 20
	caption_style.content_margin_top = 13
	caption_style.content_margin_bottom = 13
	opening_caption_panel.add_theme_stylebox_override("panel", caption_style)
	opening_canvas.add_child(opening_caption_panel)
	opening_caption = Label.new()
	opening_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	opening_caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	opening_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	opening_caption.add_theme_color_override("font_color", Color(0.93, 0.90, 0.82))
	opening_caption.add_theme_font_size_override("font_size", 19)
	if is_instance_valid(retro_ui):
		opening_caption.add_theme_font_override("font", retro_ui.get("body_font"))
	opening_caption_panel.add_child(opening_caption)
	opening_skip_hint = Label.new()
	opening_skip_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	opening_skip_hint.position = Vector2(-228, -40)
	opening_skip_hint.custom_minimum_size = Vector2(205, 24)
	opening_skip_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	opening_skip_hint.text = "ESC / SPACE  ·  SKIP"
	opening_skip_hint.add_theme_color_override("font_color", Color(0.82, 0.78, 0.68, 0.8))
	opening_skip_hint.add_theme_font_size_override("font_size", 13)
	if is_instance_valid(retro_ui):
		opening_skip_hint.add_theme_font_override("font", retro_ui.get("body_font"))
	opening_canvas.add_child(opening_skip_hint)

func _opening_caption(text: String) -> void:
	if is_instance_valid(opening_caption):
		if is_instance_valid(opening_caption_tween):
			opening_caption_tween.kill()
		opening_caption.text = text
		opening_caption.modulate.a = 0.0 if not text.is_empty() else 1.0
		if is_instance_valid(opening_caption_panel):
			opening_caption_panel.modulate.a = 0.0
		if not text.is_empty():
			opening_caption_tween = create_tween()
			opening_caption_tween.set_parallel(true)
			opening_caption_tween.tween_property(opening_caption, "modulate:a", 1.0, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			if is_instance_valid(opening_caption_panel):
				opening_caption_tween.tween_property(opening_caption_panel, "modulate:a", 1.0, 0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _opening_delay(duration: float) -> void:
	var remaining := duration
	while remaining > 0.0 and not opening_skip_requested:
		var step := minf(remaining, 0.08)
		await get_tree().create_timer(step).timeout
		remaining -= step

func _opening_actor_shot(camera: Camera3D, actor: Node3D, caption: String, duration: float, side_offset: float = 0.4, distance: float = 3.0) -> void:
	if not is_instance_valid(actor):
		await _opening_shot(camera, Vector3(4, 3, -3), Vector3(3, 1.3, -8), caption, duration)
		return
	trigger_actor_animation(actor, "talk", duration)
	# Frame the live actor rather than a hard-coded world point. NPCs face -Z,
	# so the camera approaches from their back-side (+Z) to keep their face visible.
	var facing_back := actor.global_transform.basis.z
	facing_back.y = 0.0
	facing_back = facing_back.normalized()
	if facing_back.length_squared() < 0.5:
		facing_back = Vector3.BACK
	var actor_right := actor.global_transform.basis.x
	actor_right.y = 0.0
	actor_right = actor_right.normalized()
	var camera_position := actor.global_position + facing_back * distance + actor_right * side_offset + Vector3(0, 1.88, 0)
	var face_focus := actor.global_position + Vector3(0, 1.68, 0)
	if opening_skip_requested:
		await _opening_shot(camera, camera_position, face_focus, caption, duration)
		return
	var lens_tween := create_tween()
	lens_tween.tween_property(camera, "fov", 43.0 if distance <= 3.1 else 47.0, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _opening_shot(camera, camera_position, face_focus, caption, duration)
	var return_lens := create_tween()
	return_lens.tween_property(camera, "fov", 55.0, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await return_lens.finished

func _opening_shot(camera: Camera3D, camera_position: Vector3, focus: Vector3, caption: String, duration: float) -> void:
	_opening_caption(caption)
	var from_position := camera.global_position
	var from_focus := opening_camera_focus
	var travel_time := minf(1.15, duration * 0.38)
	if opening_skip_requested:
		camera.global_position = camera_position
		camera.look_at(focus, Vector3.UP)
	else:
		var move := create_tween()
		move.set_parallel(true)
		move.tween_method(func(progress: float) -> void:
			camera.global_position = from_position.lerp(camera_position, progress)
			camera.look_at(from_focus.lerp(focus, progress), Vector3.UP)
		, 0.0, 1.0, travel_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await move.finished
		opening_camera_focus = focus
		await _opening_delay(maxf(0.0, duration - travel_time))
	opening_camera_focus = focus
	if opening_skip_requested:
		camera.global_position = camera_position
		camera.look_at(focus, Vector3.UP)

func _opening_finish_caption() -> void:
	_opening_caption("")

func play_opening_cinematic() -> void:
	if opening_cinematic_running or world_flags.has("opening_seen"):
		return
	opening_cinematic_running = true
	opening_skip_requested = false
	var gameplay_hud := get_node_or_null("HUD") as CanvasLayer
	if gameplay_hud != null:
		gameplay_hud.visible = false
	# The opening has its own authored arc. Stop any stale combat layer before
	# the first cinematic shot; the normal regional cue fades back in at control.
	combat_mix = 0.0
	if is_instance_valid(combat_music_player):
		combat_music_player.stop()
		combat_music_player.volume_db = -60.0
	_set_region_music("opening_cinematic")
	_ensure_opening_overlay()
	if is_instance_valid(player):
		player.set_physics_process(false)
		player.velocity = Vector3.ZERO
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var cinematic_camera := Camera3D.new()
	cinematic_camera.name = "OpeningCamera"
	cinematic_camera.fov = 55.0
	cinematic_camera.far = CAMERA_FAR_DISTANCE
	add_child(cinematic_camera)
	cinematic_camera.global_position = Vector3(42, 31, 58)
	opening_camera_focus = Vector3(0, 1, 2)
	cinematic_camera.look_at(opening_camera_focus, Vector3.UP)
	cinematic_camera.make_current()
	opening_caption.text = ""
	opening_card.text = "THE ASHEN CROWN\nA bell without a hand"
	opening_fade.color.a = 1.0
	var fade_in := create_tween()
	fade_in.tween_property(opening_fade, "color:a", 0.0, 1.8)
	await fade_in.finished
	await _opening_delay(1.4)
	opening_card.text = "The Crown did not fall in a war.\nIt was fed one name at a time."
	await _opening_delay(3.0)
	opening_card.text = ""
	await _opening_shot(cinematic_camera, Vector3(42, 31, 58), Vector3(0, 1, 2), "VALDRIS — THE ASHEN VALE", 3.4)
	await _opening_shot(cinematic_camera, Vector3(-18, 6, 27), Vector3(-23, 2.6, 18), "At dusk, the village bell rang. No hand touched its rope.", 3.0)
	var old_bell := get_node_or_null("Old Bell") as Area3D
	if old_bell != null:
		_swing_old_bell(old_bell)
	play_world_sfx("buried_bell")
	await _opening_delay(0.7)
	var nessa := get_node_or_null("Nessa")
	if nessa != null:
		trigger_actor_animation(nessa, "talk")
	await _opening_actor_shot(cinematic_camera, nessa as Node3D, "NESSA  ·  “My grandmother said one strike for every name the Crown took. She never told me what it meant when the bell called for someone still here.”", 3.8, 0.38, 3.1)
	var bram := get_node_or_null("Bram")
	if bram != null:
		trigger_actor_animation(bram, "interact")
	await _opening_actor_shot(cinematic_camera, bram as Node3D, "BRAM  ·  “The rope hasn't moved. Something's working the clapper from inside.”", 2.9, -0.36, 3.0)
	var elowen := get_node_or_null("Elowen")
	if elowen != null:
		trigger_actor_animation(elowen, "gesture")
	await _opening_actor_shot(cinematic_camera, elowen as Node3D, "ELOWEN  ·  “Listen under the note. It's coming up through the stone.”", 2.9, 0.34, 3.0)
	var aldric := get_node_or_null("Sir Aldric")
	if aldric != null:
		trigger_actor_animation(aldric, "gesture")
	await _opening_actor_shot(cinematic_camera, aldric as Node3D, "ALDRIC  ·  “No one enters the mill until we know what's speaking.”", 2.8, -0.30, 3.2)
	var mira := get_node_or_null("Mira")
	if mira != null:
		trigger_actor_animation(mira, "gesture")
	await _opening_actor_shot(cinematic_camera, mira as Node3D, "MIRA  ·  “It called my brother by name. He vanished three nights ago.”", 3.2, 0.42, 2.8)
	await _opening_actor_shot(cinematic_camera, aldric as Node3D, "ALDRIC  ·  “Then we bring him out.”", 2.5, 0.42, 3.1)
	await _opening_actor_shot(cinematic_camera, mira as Node3D, "MIRA  ·  “Kael. I checked the census twice. There is no record of you.”", 3.4, -0.42, 2.8)
	trigger_player_animation("talk")
	await _opening_shot(cinematic_camera, Vector3(1, 2.4, 20), Vector3(0, 1.25, 15), "KAEL  ·  “Then why does the bell know my name?”", 3.0)
	play_echo_voice("valdris")
	await _opening_shot(cinematic_camera, Vector3(-21, 3.4, 25), Vector3(-23, 2.2, 18), "A MEMORY CAUGHT IN THE BELL  ·  “The bell was still warm when I rang it. I thought my sister was coming home.”", 4.2)
	await _opening_actor_shot(cinematic_camera, mira as Node3D, "MIRA  ·  “It remembers what the book was ordered to forget.”", 4.2, -0.55, 3.25)
	_opening_finish_caption()
	opening_fade.color.a = 0.0
	var fade_out := create_tween()
	fade_out.tween_property(opening_fade, "color:a", 1.0, 0.25 if opening_skip_requested else 1.1)
	await fade_out.finished
	cinematic_camera.queue_free()
	if is_instance_valid(player):
		var player_camera := player.find_child("Camera3D", true, false) as Camera3D
		if player_camera != null:
			player_camera.make_current()
		player.set_physics_process(true)
	opening_card.text = "CHAPTER I\nNAMES IN THE ASH"
	if not opening_skip_requested:
		await get_tree().create_timer(1.6).timeout
	var fade_to_play := create_tween()
	fade_to_play.tween_property(opening_fade, "color:a", 0.0, 0.25 if opening_skip_requested else 1.0)
	await fade_to_play.finished
	opening_card.text = ""
	opening_canvas.queue_free()
	opening_canvas = null
	opening_fade = null
	opening_caption = null
	opening_caption_panel = null
	opening_card = null
	opening_skip_hint = null
	if gameplay_hud != null:
		gameplay_hud.visible = true
	world_flags.append("opening_seen")
	_record_quest_event("Opening: the bell rang without a hand, and the census failed to name Kael.")
	objective = "Speak with Mira at the village well."
	_update_hud()
	save_progress_silent()
	show_message("The bell's second tone fades beneath the village stones. Mira is waiting by the well.")
	_show_tutorial("first_steps", "THE FIRST ROAD", "Move with W A S D; look with the mouse. Shift runs and Space jumps. Approach Mira's marker and press E to speak. The pause menu's Help / Field Manual keeps every lesson for later.")
	opening_cinematic_running = false
	_set_region_music("valdris")
	if is_instance_valid(combat_music_player):
		combat_music_player.stop()
	opening_skip_requested = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED



func _build_campaign_director() -> void:
	var director_script = load("res://scripts/campaign_director.gd")
	if director_script == null:
		push_warning("Campaign director could not be loaded; core campaign remains available.")
		return
	campaign_director = Node.new()
	campaign_director.name = "CampaignDirector"
	campaign_director.set_script(director_script)
	add_child(campaign_director)
	campaign_director.call("initialize", self)

func _build_retro_ui() -> void:
	var ui_script = load("res://scripts/retro_ui.gd")
	if ui_script == null:
		push_error("Retro UI theme could not be loaded.")
		return
	retro_ui = CanvasLayer.new()
	retro_ui.name = "RetroUI"
	retro_ui.set_script(ui_script)
	add_child(retro_ui)
	retro_ui.call("initialize", self)
	_apply_game_typography()

func _apply_game_typography() -> void:
	if not is_instance_valid(retro_ui):
		return
	for control in [level_label, status_label, location_label, compass_label, navigation_label, objective_label]:
		if control is Control:
			retro_ui.call("apply_inscription_font", control)
	if is_instance_valid(tutorial_panel):
		var tutorial_foot := tutorial_panel.find_child("TutorialFoot", true, false) as Control
		if tutorial_foot != null:
			retro_ui.call("apply_inscription_font", tutorial_foot, 10)
	if is_instance_valid(inventory_panel):
		var compendium_title := inventory_panel.get_node_or_null("VBoxContainer/CompendiumTitle") as Control
		var compendium_subtitle := inventory_panel.get_node_or_null("VBoxContainer/CompendiumSubtitle") as Control
		var compendium_footer := inventory_panel.get_node_or_null("VBoxContainer/CompendiumFooter") as Control
		if compendium_title != null:
			retro_ui.call("apply_display_font", compendium_title)
		if compendium_subtitle != null:
			retro_ui.call("apply_inscription_font", compendium_subtitle)
		if compendium_footer != null:
			retro_ui.call("apply_inscription_font", compendium_footer, 11)
	for tabs in [inventory_tabs, inventory_tabs_secondary]:
		if tabs is HBoxContainer:
			for tab in tabs.get_children():
				if tab is Control:
					retro_ui.call("apply_inscription_font", tab, 11)

func show_loading_screen(caption: String) -> void:
	if is_instance_valid(retro_ui):
		await retro_ui.call("show_loading_screen", caption)

func hide_loading_screen() -> void:
	if is_instance_valid(retro_ui):
		await retro_ui.call("hide_loading_screen")

func _build_v40_expansion() -> void:
	var expansion_script = load("res://scripts/expansion_v40.gd")
	if expansion_script == null:
		push_error("v40 expansion script could not be loaded.")
		return
	var expansion := Node3D.new()
	expansion.name = "V40OpenWorldExpansion"
	expansion.set_script(expansion_script)
	add_child(expansion)
	expansion.call("initialize", self)

func _build_gullwatch_signal_story() -> void:
	var register := get_node_or_null("Nine-Lantern Shutter Register") as Area3D
	if register == null:
		push_warning("The Gullwatch signal register is unavailable; its optional story could not be installed.")
		return
	register.set_meta("interactable", "gullwatch_signal_register")
	var evidence: Array[Dictionary] = [
		{
			"id": "drum",
			"name": "Signal Crown Service Slate",
			"position": Vector3(-327.0, 0.0, 72.0),
			"description": "A grease-dark service slate preserves the keeper's hand-count: two slow pulls, a pause, then seven quick ones. The fixed lantern housings were not moved or lit individually; their shutters were worked from the counterweight drum to send a harbor code."
		},
		{
			"id": "tide",
			"name": "Western Tide Gauge",
			"position": Vector3(-344.0, 0.0, 67.0),
			"description": "A chalk line on the western gauge matches the night the passenger book was altered. At that tide, the low sea stairs were passable for one short interval—long enough for a small boat to land after the harbor bell."
		},
		{
			"id": "stub",
			"name": "Unfiled Ferry Dispatch",
			"position": Vector3(-325.0, 0.0, 56.0),
			"description": "A duplicate dispatch stub records a late crossing under the hand-count from the service slate. The passenger column is blank by choice; a note says the people aboard asked not to be entered under the Crown's roll."
		}
	]
	for clue in evidence:
		var clue_name := str(clue["name"])
		var clue_position: Vector3 = clue["position"]
		_make_interactable(clue_name, clue_position, "gullwatch_signal_evidence", str(clue["description"]))
		var clue_target := get_node_or_null(NodePath(clue_name)) as Area3D
		if clue_target != null:
			clue_target.set_meta("signal_evidence_id", str(clue["id"]))
			clue_target.add_to_group("gullwatch_signal_evidence_targets")
			var clue_marker := Label3D.new()
			clue_marker.name = "SignalEvidenceMarker"
			clue_marker.text = "SIGNAL TRACE"
			clue_marker.position = Vector3(0, 1.65, 0)
			clue_marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			clue_marker.font_size = 24
			clue_marker.outline_size = 6
			clue_marker.modulate = Color(0.98, 0.79, 0.40)
			clue_marker.visible = false
			clue_target.add_child(clue_marker)
	_refresh_gullwatch_signal_markers()

func _build_field_flora() -> void:
	# Three authored, region-specific gathering nodes establish a small but complete
	# fieldcraft loop. Scenery plants remain scenery; these are the marked exceptions.
	_make_flora_node("Ash-thyme of Valdris", "ash_thyme", "Valdris / Ashen Vale", Vector3(28, 0, 38), Color(0.56, 0.48, 0.29), "A sharp kitchen herb grows where ash-rich soil meets the mill road. Nessa uses it to keep broth from tasting of smoke.")
	_make_flora_node("Fen Saffron", "fen_saffron", "Greyfen / Reedwater", Vector3(-73, 0, 13), Color(0.78, 0.52, 0.20), "Three amber threads bloom above the flooded roots. Lysa says the old families planted it on the first dry patch after each flood.")
	_make_flora_node("Blackpine Winter Mint", "blackpine_wintermint", "Blackpine / Firshadow", Vector3(-16, 0, -69), Color(0.31, 0.54, 0.43), "A cold-scented mint grows beneath the fir line. Its leaves are gathered sparingly; the watch used it in tea on sleepless nights.")
	_make_interactable("Nessa's Hearth", Vector3(17, 0, 17), "field_hearth", "Nessa's low stone hearth is kept apart from the crowded cookfire. Its iron hook holds two handwritten recipes.")
	var hearth := get_node_or_null("Nessa's Hearth") as Area3D
	if hearth != null:
		hearth.set_meta("display_name", "Nessa's Hearth")
		var hearth_marker := hearth.get_node_or_null("MeshInstance3D") as MeshInstance3D
		if hearth_marker != null:
			hearth_marker.visible = false
		_box(hearth, Vector3(1.55, 0.52, 1.05), Vector3(0, 0.26, 0), _texture_mat("res://textures/dungeon_stone.png", Color(0.39, 0.35, 0.30), 1.0), false)
		_box(hearth, Vector3(0.74, 0.12, 0.46), Vector3(0, 0.59, 0), _mat(Color(0.10, 0.07, 0.05)), false)
		var coal_glow := _mat(Color(0.28, 0.11, 0.04))
		coal_glow.emission_enabled = true
		coal_glow.emission = Color(0.22, 0.045, 0.012)
		_box(hearth, Vector3(0.42, 0.08, 0.22), Vector3(0, 0.67, 0), coal_glow, false)

func _make_flora_node(display_name: String, item_id: String, region_name: String, ground_position: Vector3, tint: Color, field_note: String) -> void:
	var flora := Area3D.new()
	flora.name = "Flora_" + item_id
	flora.add_to_group("player_interaction_targets")
	flora.set_meta("flora_id", item_id)
	flora.set_meta("display_name", display_name)
	flora.set_meta("flora_region", region_name)
	flora.set_meta("flora_note", field_note)
	flora.position = Vector3(ground_position.x, _terrain_height(ground_position.x, ground_position.z), ground_position.z)
	add_child(flora)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 1.15
	collision.shape = shape
	collision.position.y = 0.48
	flora.add_child(collision)
	var leaves := Node3D.new()
	leaves.name = "HarvestableGrowth"
	flora.add_child(leaves)
	var leaf_mat := _mat(tint)
	var stem_mat := _mat(Color(0.28, 0.30, 0.20))
	# A compact, distinct silhouette built from crossed leaves and seed/flower heads.
	for index in range(5):
		var leaf := MeshInstance3D.new()
		var leaf_mesh := PrismMesh.new()
		leaf_mesh.size = Vector3(0.18, 0.56 if index % 2 == 0 else 0.42, 0.11)
		leaf.mesh = leaf_mesh
		leaf.position = Vector3(cos(float(index) * TAU / 5.0) * 0.18, 0.25 + float(index % 2) * 0.10, sin(float(index) * TAU / 5.0) * 0.18)
		leaf.rotation.z = -0.26 + float(index) * 0.11
		leaf.rotation.y = float(index) * TAU / 5.0
		leaf.material_override = leaf_mat
		leaves.add_child(leaf)
		var stem := MeshInstance3D.new()
		var stem_mesh := CylinderMesh.new()
		stem_mesh.top_radius = 0.025
		stem_mesh.bottom_radius = 0.04
		stem_mesh.height = 0.46
		stem.mesh = stem_mesh
		stem.position = Vector3.ZERO
		stem.material_override = stem_mat
		leaves.add_child(stem)
	var flower := MeshInstance3D.new()
	var flower_mesh := SphereMesh.new()
	flower_mesh.radius = 0.12
	flower_mesh.height = 0.18
	flower.mesh = flower_mesh
	flower.position.y = 0.55
	flower.material_override = _mat(Color(0.86, 0.68, 0.34) if item_id == "fen_saffron" else tint.lightened(0.25))
	leaves.add_child(flower)
	if world_flags.has("flora_harvested_" + item_id):
		leaves.visible = false

func _refresh_field_flora() -> void:
	for flora in get_tree().get_nodes_in_group("player_interaction_targets"):
		if not flora.has_meta("flora_id"):
			continue
		var leaves := flora.get_node_or_null("HarvestableGrowth") as Node3D
		if leaves != null:
			leaves.visible = not world_flags.has("flora_harvested_" + str(flora.get_meta("flora_id")))

func gather_flora(target: Area3D) -> String:
	if not is_instance_valid(target) or not target.has_meta("flora_id"):
		return "There is nothing here that can be gathered."
	var flora_id := str(target.get_meta("flora_id"))
	var harvest_flag := "flora_harvested_" + flora_id
	if world_flags.has(harvest_flag):
		return "This patch has already been gathered. The remaining stems need time to seed again."
	var flora_region := str(target.get_meta("flora_region", ""))
	var item_names := {"ash_thyme":"Ash-thyme", "fen_saffron":"Fen Saffron", "blackpine_wintermint":"Blackpine Winter Mint"}
	world_flags.append(harvest_flag)
	if is_instance_valid(player):
		player.call("grant_catalog_item", flora_id, 1, false)
		player.call("grant_experience", 8, "gathering " + str(item_names.get(flora_id, "field herbs")))
	_discover_codex_entry("FIELD FLORA — %s (%s): %s" % [str(item_names.get(flora_id, flora_id)), flora_region, str(target.get_meta("flora_note", "A useful plant recorded in the field journal."))])
	var leaves := target.get_node_or_null("HarvestableGrowth") as Node3D
	if leaves != null:
		leaves.visible = false
	if is_instance_valid(player):
		trigger_player_animation("gather")
	save_progress_silent()
	_update_hud()
	return "%s gathered (×1). %s is recorded in the Field Chronicle." % [str(item_names.get(flora_id, "Herb")), flora_region]

func _build_v96_story_content() -> void:
	_build_v96_encounter_catalog()
	_build_crownscar_reach()
	_build_vesper_strand()
	_build_achievement_registry()
	_make_npc("Sir Aldric", Vector3(15,0,-22), Color(0.29,0.34,0.38), "Aldric: I taught the Crown how to keep a line. I did not teach it what a line was for. When the order came to empty the villages, I carried it anyway.")
	_make_npc("Magistrate Ysabet Rook", Vector3(-294,0,51), Color(0.20,0.24,0.30), "Ysabet: I kept the census because a name in a book could be found. Then the Crown began using the books to decide which names could be spent.")
	_make_npc("Marden Vale", Vector3(458,0,-26), Color(0.34,0.24,0.20), "Marden: The warm room is not a prison. Nobody here is made to stay. I say that often enough that I nearly believe it.")
	_make_npc("Aster Vey", Vector3(477,0,-47), Color(0.27,0.31,0.43), "Aster: Every copy of the first census ends one line too early. The missing line is not a name. It is a refusal.")
	_make_npc("Brother Halden", Vector3(497,0,-20), Color(0.34,0.31,0.24), "Halden: I was paid to guard a door. When the people inside asked to leave, I kept the key. I have not called myself a good man since.")
	for resident_name in ["Marden Vale", "Aster Vey", "Brother Halden"]:
		var resident := get_node_or_null(NodePath(resident_name)) as Node3D
		if resident != null:
			resident.global_position.y = 1.38
			npc_home_positions[resident_name] = resident.global_position
			npc_wander_targets[resident_name] = resident.global_position
	_make_interactable("Harbor Queue Ledger", Vector3(-301,0,60), "blank_census_clue", "A public tally shows cargo totals altered after the ships returned. In the margin, someone wrote the word 'breath' beside the missing families.")
	_make_interactable("Gullwatch Order Shutter", Vector3(-277,0,63), "blank_census_clue", "A shutter hides a Crown order with Magistrate Rook's seal. The order is dated after the night she insists she resigned.")
	_make_interactable("Unclaimed Name Plate", Vector3(-320,0,21), "blank_census_clue", "A brass name plate is filed smooth on one side. On the other, a child's handwriting reads: 'Mother said the book would keep me safe.'")
	var queue_clue := get_node_or_null("Harbor Queue Ledger") as Area3D
	if queue_clue != null: queue_clue.set_meta("census_clue_id", "harbor")
	var order_clue := get_node_or_null("Gullwatch Order Shutter") as Area3D
	if order_clue != null: order_clue.set_meta("census_clue_id", "order")
	var plate_clue := get_node_or_null("Unclaimed Name Plate") as Area3D
	if plate_clue != null: plate_clue.set_meta("census_clue_id", "plate")
	_make_interactable("Warm Room Hearth", Vector3(454,0,-34), "warm_room_memory", "The hearthstones are polished by many hands. Beneath the lowest stone, a child's name is written in chalk, then carefully rubbed away.")
	_make_interactable("Warm Room Window", Vector3(462,0,-45), "warm_room_memory", "The window latch opens from the inside. Marden has repaired it many times, though nobody remembers it being broken.")
	_make_interactable("Warm Room Door", Vector3(451,0,-20), "warm_room_memory", "A key hangs outside the door. The lock is on the inside. The key has been kept polished for years.")
	for clue in ["Warm Room Hearth", "Warm Room Window", "Warm Room Door"]:
		var clue_area := get_node_or_null(NodePath(clue)) as Area3D
		if clue_area != null:
			clue_area.set_meta("warm_clue_id", clue.to_snake_case())
			clue_area.global_position.y = 1.38
	_make_interactable("The Ninth Line", Vector3(483,0,-69), "ninth_witness_clue", "A census page ends with an empty ruled line. Beside it, in a different hand: 'We were asked. We said no. That was the beginning.'")
	var ninth_line := get_node_or_null("The Ninth Line") as Area3D
	if ninth_line != null:
		ninth_line.global_position.y = 1.38
	var expansion := get_node_or_null("V40OpenWorldExpansion")
	if expansion != null:
		expansion.call("_create_interior_door", "Crownscar Warm Room", Vector3(458,0,-34), Vector3.ZERO, "A refuge room built around an old Crown counting house.")
	_ensure_regional_encounters("valdris")

func _build_vesper_strand() -> void:
	# A small outer coast, reached only after the First Door opens. It is a
	# refuge founded by people who left the Crown's census by choice, not a lost
	# founding household or a new explanation for the Heartfire.
	for segment in range(8):
		var z := -357.0 - float(segment) * 9.0
		var deck := _box(self, Vector3(12.0,0.7,9.2), Vector3(174.0,1.15,z), Color(0.24,0.29,0.30), true)
		deck.material_override = _texture_mat("res://textures/dungeon_stone.png", Color(0.70,0.76,0.74), 1.4)
		for side in [-1.0, 1.0]:
			_box(self, Vector3(0.38,0.8,8.8), Vector3(174.0,1.9,z + side * 4.5), Color(0.20,0.25,0.26), true)
	var island_body := StaticBody3D.new()
	island_body.name = "VesperStrandGround"
	island_body.position = Vector3(174.0,-0.45,-480.0)
	var island_collision := CollisionShape3D.new()
	var island_shape := BoxShape3D.new()
	island_shape.size = Vector3(124.0,1.0,132.0)
	island_collision.shape = island_shape
	island_body.add_child(island_collision)
	add_child(island_body)
	var island_surface := MeshInstance3D.new()
	var island_mesh := PlaneMesh.new()
	island_mesh.size = Vector2(124.0,132.0)
	island_surface.mesh = island_mesh
	island_surface.position = Vector3(174.0,0.06,-480.0)
	island_surface.material_override = _texture_mat("res://textures/earth_path.png", Color(0.63,0.69,0.65), 8.0)
	add_child(island_surface)
	# Collision-backed shore cliffs keep foot travel and mounts on the new land.
	for cliff in [
		{"s":Vector3(4,6,132),"p":Vector3(112,-1.5,-480)},
		{"s":Vector3(4,6,132),"p":Vector3(236,-1.5,-480)},
		{"s":Vector3(124,6,4),"p":Vector3(174,-1.5,-546)},
		{"s":Vector3(51,6,4),"p":Vector3(137.5,-1.5,-414)},
		{"s":Vector3(51,6,4),"p":Vector3(210.5,-1.5,-414)}
	]:
		var coast_wall := _box(self,cliff["s"],cliff["p"],Color(0.30,0.38,0.38),true)
		coast_wall.material_override = _texture_mat("res://textures/dungeon_stone.png",Color(0.55,0.64,0.63),2.2)
	# Salt-glass flats, wind-bent structures and warm-spring pools distinguish the coast.
	for shard in [Vector3(129,0.2,-455), Vector3(223,0.3,-457), Vector3(235,0.2,-496), Vector3(118,0.2,-513)]:
		var crystal := MeshInstance3D.new()
		var crystal_mesh := PrismMesh.new()
		crystal_mesh.size = Vector3(2.2,5.0,2.0)
		crystal.mesh = crystal_mesh
		crystal.position = shard
		crystal.rotation_degrees.z = -12.0
		crystal.material_override = _mat(Color(0.48,0.65,0.67),0.28)
		add_child(crystal)
	var pool := MeshInstance3D.new()
	var pool_mesh := CylinderMesh.new()
	pool_mesh.top_radius = 8.0
	pool_mesh.bottom_radius = 7.6
	pool_mesh.height = 0.18
	pool.mesh = pool_mesh
	pool.position = Vector3(215,0.19,-485)
	pool.material_override = _mat(Color(0.37,0.60,0.57),0.22)
	add_child(pool)
	for building in [
		{"p":Vector3(146,0,-468),"s":Vector3(13,5.8,10),"c":Color(0.38,0.34,0.28)},
		{"p":Vector3(195,0,-505),"s":Vector3(16,7,12),"c":Color(0.30,0.36,0.35)},
		{"p":Vector3(219,0,-457),"s":Vector3(10,4.8,9),"c":Color(0.42,0.35,0.25)}
	]:
		var p: Vector3 = building["p"]
		var s: Vector3 = building["s"]
		var shell := _box(self,s,p + Vector3(0,s.y * 0.5,0),building["c"],true)
		shell.material_override = _texture_mat("res://textures/plaster_ashen.png",building["c"].lightened(0.26),1.6)
		var roof_mesh := PrismMesh.new()
		roof_mesh.size = Vector3(s.x + 2.0,2.2,s.z + 1.5)
		var roof := MeshInstance3D.new()
		roof.mesh = roof_mesh
		roof.position = p + Vector3(0,s.y + 0.9,0)
		roof.material_override = _texture_mat("res://textures/roof_shingle.png",Color(0.28,0.37,0.37),1.4)
		add_child(roof)
	_make_npc("Ilyra Venn",Vector3(143,0,-468),Color(0.58,0.66,0.66),"Ilyra: The old Crown kept names so it could call people back. We keep only the names people ask us to carry. Two strangers left the same refrain here. I need to know whether it is a warning, or simply a song.")
	_make_npc("Noll Fen",Vector3(199,0,-505),Color(0.48,0.43,0.34),"Noll: A song changes when you force it into a record. My mother taught me that. I still wrote down the refrain. I wanted proof that she had been here.")
	_make_npc("Sella Marr",Vector3(219,0,-457),Color(0.38,0.51,0.49),"Sella: We have a spring, three roofs, and enough room to disagree without anyone being counted for it. That is a town, if you ask me.")
	for resident in ["Ilyra Venn","Noll Fen","Sella Marr"]:
		var actor := get_node_or_null(NodePath(resident)) as Node3D
		if actor != null:
			actor.global_position.y = 0.06
			npc_home_positions[resident] = actor.global_position
			npc_wander_targets[resident] = actor.global_position
	for marker_data in [{"npc":"Ilyra Venn","visible":false},{"npc":"Noll Fen","visible":false}]:
		var actor_model := get_node_or_null(NodePath(str(marker_data["npc"]) + "/CharacterModel")) as Node3D
		if actor_model == null:
			continue
		var marker := Label3D.new()
		marker.name = "VesperQuestMarker"
		marker.text = "!"
		marker.position = Vector3(0,2.85,0)
		marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		marker.no_depth_test = true
		marker.font_size = 58
		marker.pixel_size = 0.006
		marker.modulate = Color(0.46,0.83,0.83)
		marker.visible = marker_data["visible"]
		actor_model.add_child(marker)
	_make_interactable("Vesper Listening Chamber",Vector3(179,0,-482),"vesper_refrain", "A low tide chamber holds two wax cylinders. Both preserve the same refrain, sung by voices that never met.")
	_make_interactable("Vesper Saltglass Marker",Vector3(227,0,-519),"vesper_refrain", "The glass was melted by the warm spring, not forged. A child's hand has scratched one line into it: 'You may leave before we remember you.'")
	for clue in ["Vesper Listening Chamber","Vesper Saltglass Marker"]:
		var clue_node := get_node_or_null(NodePath(clue)) as Area3D
		if clue_node != null:
			clue_node.global_position.y = 0.06
	var expansion := get_node_or_null("V40OpenWorldExpansion")
	if expansion != null:
		expansion.call("_create_interior_door","Vesper Listening House",Vector3(146,0,-463),Vector3.ZERO,"A tide-worn room where residents leave the key on a public hook and choose which songs may be carried outside.")
		expansion.call("_create_interior_door","Vesper Spring House",Vector3(195,0,-499),Vector3.ZERO,"A low, warm common room where travelers can sleep without entering a ledger.")
	# A visible fog wall makes the story gate legible from both sides.
	var barrier := StaticBody3D.new()
	barrier.name = "VesperTideGate"
	barrier.position = Vector3(174,4.2,-396)
	var barrier_shape := CollisionShape3D.new()
	var barrier_box := BoxShape3D.new()
	barrier_box.size = Vector3(13,8,0.7)
	barrier_shape.shape = barrier_box
	barrier.add_child(barrier_shape)
	add_child(barrier)
	barrier.set_meta("story_gate",true)
	var fog := MeshInstance3D.new()
	fog.name = "VesperTideFog"
	var fog_mesh := QuadMesh.new()
	fog_mesh.size = Vector2(12,7.6)
	fog.mesh = fog_mesh
	fog.position = Vector3(174,4.2,-396)
	fog.material_override = _mat(Color(0.48,0.66,0.67,0.55),0.3)
	add_child(fog)
	barrier.add_to_group("vesper_gate")
	fog.add_to_group("vesper_gate_visual")

func _build_crownscar_reach() -> void:
	# A narrow basalt causeway leads to a small ninth island, withheld behind old Crown fog.
	var bridge_y := 1.05
	for segment in range(11):
		var x := 322.0 + float(segment) * 10.5
		var deck := _box(self, Vector3(11.0,0.62,10.5), Vector3(x,bridge_y,-55.0), Color(0.24,0.25,0.25), true)
		deck.material_override = _texture_mat("res://textures/dungeon_stone.png", Color(0.78,0.80,0.78), 1.6)
		for side in [-1.0,1.0]:
			_box(self, Vector3(0.55,1.1,10.2), Vector3(x,bridge_y + 0.82,-55.0 + side * 5.2), Color(0.18,0.21,0.22), true)
	var island_y := 1.38
	var island_body := StaticBody3D.new()
	island_body.name = "CrownscarIslandGround"
	island_body.position = Vector3(478,island_y - 0.45,-55)
	var island_collision := CollisionShape3D.new()
	var island_shape := BoxShape3D.new()
	island_shape.size = Vector3(142,0.9,152)
	island_collision.shape = island_shape
	island_body.add_child(island_collision)
	add_child(island_body)
	var island_surface := MeshInstance3D.new()
	var island_mesh := PlaneMesh.new()
	island_mesh.size = Vector2(142,152)
	island_surface.mesh = island_mesh
	island_surface.position = Vector3(478,island_y,-55)
	island_surface.material_override = _texture_mat("res://textures/dungeon_ashbrick.png", Color(0.48,0.49,0.47), 7.0)
	add_child(island_surface)
	# Bridgehouse, archive and refuge use the same timber, stone and slate language as the main island.
	for house in [
		{"p":Vector3(454,island_y,-28),"s":Vector3(14,6,11),"c":Color(0.30,0.25,0.21)},
		{"p":Vector3(480,island_y,-56),"s":Vector3(17,8,13),"c":Color(0.25,0.27,0.28)},
		{"p":Vector3(499,island_y,-22),"s":Vector3(13,5,10),"c":Color(0.31,0.25,0.18)}
	]:
		var position: Vector3 = house["p"]
		var size: Vector3 = house["s"]
		var wall_color: Color = house["c"]
		var shell := _box(self, size, position + Vector3(0,size.y * 0.5,0), wall_color, true)
		shell.material_override = _texture_mat("res://textures/plaster_ashen.png", wall_color.lightened(0.32), 1.7)
		var roof_mesh := PrismMesh.new()
		roof_mesh.size = Vector3(size.x + 2.0,2.8,size.z + 1.5)
		var roof := MeshInstance3D.new()
		roof.mesh = roof_mesh
		roof.position = position + Vector3(0,size.y + 1.05,0)
		roof.material_override = _texture_mat("res://textures/roof_shingle.png", Color(0.34,0.34,0.33), 1.5)
		add_child(roof)
		_box(self, Vector3(1.6,2.4,0.18), position + Vector3(0,1.2,-size.z * 0.5 - 0.1), Color(0.15,0.10,0.075), false)
	var cairn := MeshInstance3D.new()
	var cairn_mesh := TorusMesh.new()
	cairn_mesh.inner_radius = 3.0
	cairn_mesh.outer_radius = 3.6
	cairn.mesh = cairn_mesh
	cairn.position = Vector3(480,island_y + 0.16,-102)
	cairn.rotation_degrees.x = 90
	cairn.material_override = _mat(Color(0.61,0.56,0.45),0.78)
	add_child(cairn)
	_make_interactable("Crownscar Fog Seal", Vector3(412,0,-55), "crownscar_gate", "A wall of cold ash swallows the road. Seven old marks are cut into the lintel; four must answer before it will part.")
	crownscar_gate_wall = StaticBody3D.new()
	crownscar_gate_wall.name = "CrownscarFogBarrier"
	crownscar_gate_wall.position = Vector3(414,5.0,-55)
	var wall_shape := CollisionShape3D.new()
	var wall_box := BoxShape3D.new()
	wall_box.size = Vector3(0.8,10,13)
	wall_shape.shape = wall_box
	crownscar_gate_wall.add_child(wall_shape)
	add_child(crownscar_gate_wall)
	crownscar_gate_fog = MeshInstance3D.new()
	crownscar_gate_fog.name = "CrownscarLivingFog"
	var fog_quad := QuadMesh.new()
	fog_quad.size = Vector2(12.5,9.6)
	crownscar_gate_fog.mesh = fog_quad
	crownscar_gate_fog.position = Vector3(414,4.7,-55)
	crownscar_gate_fog.rotation_degrees.y = 90.0
	var fog_material := StandardMaterial3D.new()
	fog_material.albedo_color = Color(0.56,0.63,0.66,0.68)
	fog_material.emission_enabled = true
	fog_material.emission = Color(0.19,0.26,0.30)
	fog_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fog_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fog_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	crownscar_gate_fog.material_override = fog_material
	add_child(crownscar_gate_fog)
	var expansion := get_node_or_null("V40OpenWorldExpansion")
	if expansion != null:
		expansion.call("_create_interior_door", "Crownscar Archive", Vector3(480,0,-56), Vector3.ZERO, "The first census was copied here. The door was built to keep the ink dry, not the people out.")

func _build_v96_crown_arena() -> void:
	var center := Vector3(820,0.2,820)
	var floor := _box(self, Vector3(70,1.0,70), center, Color(0.15,0.16,0.17), true)
	floor.material_override = _texture_mat("res://textures/dungeon_ashbrick.png", Color(0.68,0.67,0.62), 5.0)
	var arena_root := Node3D.new()
	arena_root.name = "CrownHeartArena"
	arena_root.position = center + Vector3(0,0.72,0)
	add_child(arena_root)
	var ring_material := _mat(Color(0.30,0.25,0.20),0.5)
	for index in range(12):
		var angle := TAU * float(index) / 12.0
		var radius := 32.0
		var pillar := _box(arena_root, Vector3(2.2,13.0,2.2), Vector3(cos(angle) * radius,6.5,sin(angle) * radius), Color(0.20,0.20,0.20), true)
		pillar.material_override = ring_material
		var shard := MeshInstance3D.new()
		var shard_mesh := PrismMesh.new()
		shard_mesh.size = Vector3(1.2,4.0,1.2)
		shard.mesh = shard_mesh
		shard.position = Vector3(cos(angle) * radius,14.5,sin(angle) * radius)
		shard.material_override = _mat(Color(0.68,0.29,0.13),0.3)
		arena_root.add_child(shard)
	_make_interactable("Crown Heart Exit", center + Vector3(0,0,29), "crown_arena_exit", "The road back to Crownscar is open.")
	_make_interactable("Crown's First Door", Vector3(480,0,-102), "crown_first_door", "Seven preserved testimonies have turned the old lock. The door opens only when the witnesses are ready.")
	for side in [-1.0,1.0]:
		var jamb := _box(self, Vector3(1.5,7,1.8), Vector3(480 + side * 5.0,3.5,-102), Color(0.31,0.30,0.26), false)
		jamb.material_override = _mat(Color(0.40,0.35,0.26),0.38)
	_box(self, Vector3(12,1.2,2.0), Vector3(480,7.0,-102), Color(0.30,0.28,0.25), false)

func _build_achievement_registry() -> void:
	achievements = [
		{"id":"first_level","name":"A Name of Your Own","desc":"Reach level 2."},
		{"id":"chapter_one","name":"Names in the Ash","desc":"Finish the Valdris prologue."},
		{"id":"first_echo","name":"A Voice Kept","desc":"Recover a memory witness."},
		{"id":"eightfold_witness","name":"The Eightfold Witness","desc":"Hear every old regional witness."},
		{"id":"first_guardian","name":"The Seal Breaks","desc":"Defeat a regional guardian."},
		{"id":"seven_guardians","name":"Seven Fires Answer","desc":"Defeat all seven regional guardians."},
		{"id":"crownscar_open","name":"Beyond the Quiet","desc":"Open the fog road to Crownscar."},
		{"id":"vesper_route","name":"Where the Tide Turns","desc":"Reach the coast beyond the First Door."},
		{"id":"vesper_named","name":"A Name Returned Twice","desc":"Resolve the Vesper refrain without deciding for its singers."},
		{"id":"rook_heard","name":"The Clerk's Hand","desc":"Resolve the Westreach census case."},
		{"id":"marden_heard","name":"A Room Kept Warm","desc":"Reach a decision with Marden Vale."},
		{"id":"ninth_witness","name":"The Empty Signature","desc":"Discover the missing refusal in the old census."},
		{"id":"all_regions","name":"The Long Road","desc":"Visit every named region."},
		{"id":"all_interiors","name":"Every Door Has a Story","desc":"Enter six named interiors."},
		{"id":"armory_25","name":"A Working Armory","desc":"Record 25 distinct pieces of equipment."},
		{"id":"relic_pair","name":"Two Memories","desc":"Equip two memory relics at once."},
		{"id":"skill_tree_3","name":"Practice, Then Choice","desc":"Learn three class skills."},
		{"id":"census_exposed","name":"Read It Aloud","desc":"Publish the true Westreach census."},
		{"id":"census_sheltered","name":"Names Kept Safe","desc":"Protect the surviving families while preserving the census."},
		{"id":"ending_shared","name":"No One Is Spent","desc":"Finish the Heartfire story by shared consent."},
		{"id":"ending_extinguished","name":"The Quiet Season","desc":"Let the Heartfire go dark."},
		{"id":"ending_crowned","name":"The Burden Returned","desc":"Take the Crown's power into your keeping."},
		{"id":"first_hunt","name":"A Meal for the Road","desc":"Harvest a regional animal resource."},
		{"id":"wind_mount","name":"A Wind With No Reins","desc":"Earn the trust of a Galestrider in the Starless Vault."},
		{"id":"last_watch_signal","name":"The Names Beneath the Bell","desc":"Recover the sentries' names and choose how their warning is carried."},
		{"id":"blackpine_lookout","name":"The Watch Above","desc":"Climb the old beacon and find the cut from the platform."},
		{"id":"thatchmere_parish","name":"Keepers of the Road","desc":"Restore Thatchmere's crossing and decide who keeps its record."}
	]

func _build_v96_encounter_catalog() -> void:
	var rosters := [
		{"id":"valdris","title":"Valdris","center":Vector3(0,0,30),"tint":Color(0.35,0.28,0.22)},
		{"id":"greyfen","title":"Greyfen","center":Vector3(-145,0,12),"tint":Color(0.23,0.35,0.32)},
		{"id":"cinderwatch","title":"Cinderwatch","center":Vector3(145,0,16),"tint":Color(0.46,0.25,0.16)},
		{"id":"blackpine","title":"Blackpine","center":Vector3(-24,0,-89),"tint":Color(0.20,0.32,0.22)},
		{"id":"highcrown","title":"High Crown","center":Vector3(16,0,-250),"tint":Color(0.47,0.53,0.59)},
		{"id":"westreach","title":"Westreach","center":Vector3(-285,0,-38),"tint":Color(0.33,0.40,0.42)},
		{"id":"sunmere","title":"Sunmere","center":Vector3(280,0,-44),"tint":Color(0.47,0.37,0.22)},
		{"id":"southwatch","title":"Southwatch","center":Vector3(42,0,244),"tint":Color(0.37,0.38,0.37)},
		{"id":"crownscar","title":"Crownscar","center":Vector3(478,0,-55),"tint":Color(0.31,0.30,0.32)}
		,{"id":"vesper","title":"Vesper Strand","center":Vector3(174,0,-480),"tint":Color(0.36,0.55,0.57)}
	]
	var archetypes := [
		{"name":"Ashbound Stalker","profile":"quadruped","health":5,"damage":8},
		{"name":"Wailer of the Low Road","profile":"wraith","health":4,"damage":9},
		{"name":"Drowned Ferryman","profile":"aquatic","health":6,"damage":9},
		{"name":"Cinder Warden","profile":"armored_brute","health":8,"damage":11},
		{"name":"Root-Eater Envoy","profile":"quadruped","health":7,"damage":10},
		{"name":"Mourning Widow","profile":"wraith","health":5,"damage":9},
		{"name":"Saltbound Colossus","profile":"armored_brute","health":10,"damage":12},
		{"name":"Memory Hound","profile":"quadruped","health":5,"damage":8},
		{"name":"Pale Astronomer","profile":"wraith","health":7,"damage":10},
		{"name":"Kiln Warden","profile":"armored_brute","health":9,"damage":12},
		{"name":"Uncounted Bailiff","profile":"hostile_humanoid","health":6,"damage":9},
		{"name":"Tide-Lost Drifter","profile":"aquatic","health":6,"damage":10},
		{"name":"Hollowborn Choirling","profile":"wraith","health":4,"damage":7}
	]
	encounter_catalog.clear()
	for region in rosters:
		for index in range(archetypes.size()):
			var archetype: Dictionary = archetypes[index]
			var creature_name := str(region["title"]) + " " + str(archetype["name"])
			var material_index := (index * 3 + encounter_catalog.size()) % 28
			encounter_catalog.append({
				"id":str(region["id"]) + "_" + str(index + 1), "region":str(region["id"]), "name":creature_name,
				"profile":str(archetype["profile"]), "health":int(archetype["health"]) + index % 3,
				"damage":int(archetype["damage"]) + index % 2, "tint":region["tint"],
				"loot":"material_%02d" % material_index,
				"line":creature_name + ": The name was taken before the story was finished."
			})
	# Ten regions × 13 signatures = 130 encounter entries. Only four nearby roamers are active at once.

func _region_id_at(position: Vector3) -> String:
	return WorldSectorCatalog.region_for_world_position(position)

func _region_context_position() -> Vector3:
	if not is_instance_valid(player):
		return Vector3.ZERO
	var expansion := get_node_or_null("V40OpenWorldExpansion")
	if expansion != null and str(expansion.get("current_interior")) != "":
		return expansion.get("return_position")
	return player.global_position

func _region_display_name(region_id: String) -> String:
	var region_names := {
		"briar_march":"BRIAR MARCH  /  THATCHMERE CORRIDOR",
		"valdris":"VALDRIS  /  ASHEN VALE", "greyfen":"GREYFEN  /  DROWNED MARSH",
		"cinderwatch":"CINDERWATCH  /  IRON MARCH", "blackpine":"BLACKPINE  /  NORTHERN WILDS",
		"highcrown":"THE HIGH CROWN  /  FROSTSPINE", "westreach":"WESTREACH  /  BROKEN COAST",
		"sunmere":"SUNMERE  /  FARMLANDS", "southwatch":"SOUTHWATCH  /  SALT COAST",
		"crownscar":"CROWNSCAR  /  ASHEN REACH", "vesper":"VESPER STRAND  /  SALTGLASS COAST",
		"heartfire":"THE HEARTFIRE  /  CROWN'S CORE"
	}
	return str(region_names.get(region_id, "THE ASHEN VALE"))

func _build_terrain_streamer() -> void:
	terrain_streamer = WorldTerrainStreamer.new()
	terrain_streamer.name = "WorldTerrainStreamer"
	add_child(terrain_streamer)
	terrain_streamer.configure(self, streamed_terrain_material)

func _install_thatchmere_corridor() -> void:
	var packed := load("res://scenes/thatchmere_corridor.tscn") as PackedScene
	if packed == null:
		push_error("Thatchmere corridor scene is missing; Briar March remains unavailable.")
		return
	thatchmere_corridor = packed.instantiate() as Node3D
	if not is_instance_valid(thatchmere_corridor):
		push_error("Thatchmere corridor root could not be instantiated.")
		return
	thatchmere_corridor.call("attach_world", self)

func _streamed_terrain_height(x: float, z: float) -> float:
	if is_instance_valid(terrain_streamer):
		return terrain_streamer.height_at(x, z)
	return _terrain_height(x, z)

func _streamed_terrain_normal_at(x: float, z: float) -> Vector3:
	if is_instance_valid(terrain_streamer):
		return terrain_streamer.normal_at(x, z)
	return _terrain_normal_at(x, z)

func _region_short_name(region_id: String) -> String:
	return _region_display_name(region_id).split("  /")[0]

func _frontier_offset_for_point(point: Vector3) -> Vector3:
	var offset := Vector3.ZERO
	if absf(point.x) < 70.0 and point.z >= -115.0 and point.z < -35.0:
		offset = BLACKPINE_TRAVEL_OFFSET
	elif point.x >= -190.0 and point.x < -48.0 and point.z >= -55.0 and point.z <= 80.0:
		offset = GREYFEN_TRAVEL_OFFSET
	elif point.x > 48.0 and point.x <= 190.0 and point.z >= -55.0 and point.z <= 80.0:
		offset = CINDERWATCH_TRAVEL_OFFSET
	if offset == Vector3.ZERO:
		return offset
	var old_height := _terrain_height(point.x, point.z)
	var new_height := _terrain_height(point.x + offset.x, point.z + offset.z)
	offset.y = new_height - old_height
	return offset

func _apply_frontier_spacing() -> void:
	if frontier_spacing_applied:
		return
	frontier_spacing_applied = true
	var spacing_nodes: Array[Node] = []
	spacing_nodes.assign(get_children())
	var expansion_nodes := get_node_or_null("V40OpenWorldExpansion")
	if expansion_nodes != null:
		spacing_nodes.append_array(expansion_nodes.get_children())
	for node in spacing_nodes:
		if not node is Node3D or node == player or node.is_in_group("travel_roads") or node.is_in_group("frontier_spacing_exempt"):
			continue
		var spatial := node as Node3D
		var point := spatial.position
		var offset := _frontier_offset_for_point(point)
		if offset == Vector3.ZERO:
			continue
		spatial.position += offset
		for meta_key in spatial.get_meta_list():
			var meta_value: Variant = spatial.get_meta(meta_key)
			if meta_value is Vector3:
				var meta_point: Vector3 = meta_value
				var meta_offset := _frontier_offset_for_point(meta_point)
				if meta_offset != Vector3.ZERO:
					spatial.set_meta(meta_key, meta_point + meta_offset)
	for guard_name in v91_guard_routes.keys():
		var old_route: Array = v91_guard_routes[guard_name]
		var spaced_route: Array[Vector3] = []
		for route_point in old_route:
			var point: Vector3 = route_point
			spaced_route.append(point + _frontier_offset_for_point(point))
		v91_guard_routes[guard_name] = spaced_route
	if is_instance_valid(player):
		player.set("spawn_position", Vector3(0.0, _terrain_height(0.0, 15.0) + 0.035, 15.0))

func _ensure_regional_encounters(region_id: String) -> void:
	if not is_instance_valid(player) or region_id == "crownscar" and not crownscar_unlocked or region_id == "vesper" and not world_flags.has("vesper_route_open"):
		return
	if current_encounter_region != region_id:
		for old_enemy in get_tree().get_nodes_in_group("dynamic_hostiles"):
			if is_instance_valid(old_enemy):
				old_enemy.queue_free()
		current_encounter_region = region_id
	var active := 0
	for existing in get_tree().get_nodes_in_group("dynamic_hostiles"):
		if is_instance_valid(existing) and str(existing.get_meta("region_id", "")) == region_id and not bool(existing.get_meta("defeated", false)):
			active += 1
	if quest_stage < 1 and region_id == "valdris":
		return
	for entry in encounter_catalog:
		if str(entry["region"]) != region_id:
			continue
		if defeated_enemies.has(str(entry["name"])) or get_node_or_null(NodePath(str(entry["name"]))) != null:
			continue
		var center: Vector3 = Vector3.ZERO
		for summary in [
			["valdris",Vector3(0,0,30)], ["greyfen",Vector3(-100,0,12)], ["cinderwatch",Vector3(98,0,16)],
			["blackpine",Vector3(-24,0,-89)], ["highcrown",Vector3(16,0,-250)], ["westreach",Vector3(-285,0,-38)],
			["sunmere",Vector3(280,0,-44)], ["southwatch",Vector3(42,0,244)], ["crownscar",Vector3(478,0,-55)]
		,["vesper",Vector3(174,0,-480)]
		]:
			if str(summary[0]) == region_id:
				center = summary[1]
				break
		var slot := active
		var angle := float(slot) * 2.399963 + float(Time.get_ticks_msec() % 1000) * 0.001
		var radius := 27.0 + float(slot % 3) * 6.0
		var spawn := center + Vector3(cos(angle) * radius,0,sin(angle) * radius)
		if region_id == "crownscar":
			spawn.y = 1.5
		elif region_id == "vesper":
			spawn.y = 0.35
		else:
			spawn.y = _terrain_height(spawn.x,spawn.z)
		_make_npc(str(entry["name"]), spawn, entry["tint"], str(entry["line"]), true)
		var hostile := get_node_or_null(NodePath(str(entry["name"]))) as Area3D
		if hostile != null:
			hostile.add_to_group("dynamic_hostiles")
			hostile.set_meta("bestiary_id", str(entry["id"]))
			hostile.set_meta("region_id", region_id)
			hostile.set_meta("creature_profile", str(entry["profile"]))
			hostile.set_meta("rig_profile", str(entry["profile"]))
			hostile.set_meta("health", int(entry["health"]))
			hostile.set_meta("boss_damage", int(entry["damage"]))
			hostile.set_meta("loot_item_id", str(entry["loot"]))
			var bestiary_flag := "bestiary_seen_" + str(entry["id"])
			if not world_flags.has(bestiary_flag):
				world_flags.append(bestiary_flag)
		active += 1
		if active >= 4:
			break

func _update_regional_encounter_population(delta: float) -> void:
	encounter_spawn_timer -= delta
	if encounter_spawn_timer > 0.0 or not is_instance_valid(player):
		return
	encounter_spawn_timer = 4.0
	var region_id := _region_id_at(player.global_position)
	if region_id != current_encounter_region:
		if region_id == "crownscar" and not crownscar_unlocked:
			return
		_ensure_regional_encounters(region_id)
	else:
		var active := 0
		for existing in get_tree().get_nodes_in_group("dynamic_hostiles"):
			if is_instance_valid(existing) and str(existing.get_meta("region_id", "")) == region_id and not bool(existing.get_meta("defeated", false)):
				active += 1
		if active < 4:
			_ensure_regional_encounters(region_id)

func unlock_achievement(achievement_id: String) -> void:
	var flag := "achievement_" + achievement_id
	if world_flags.has(flag):
		return
	var achievement: Dictionary = {}
	for item in achievements:
		if str(item.get("id", "")) == achievement_id:
			achievement = item
			break
	if achievement.is_empty():
		return
	world_flags.append(flag)
	var title := str(achievement.get("name", "Milestone"))
	_record_quest_event("Achievement earned: " + title + ".")
	show_message("CHRONICLE MILESTONE — " + title)
	var expansion := get_node_or_null("V40OpenWorldExpansion")
	if expansion != null:
		expansion.call("award_coins", 25, "Chronicle milestone")
	if is_instance_valid(achievement_toast):
		achievement_toast.text = "✦  " + title + "\n" + str(achievement.get("desc", ""))
		achievement_toast.visible = true
		if is_instance_valid(achievement_toast_panel):
			achievement_toast_panel.visible = true
		if is_instance_valid(location_plate):
			location_plate.size.y = 250.0
		_hide_achievement_toast()
	save_progress_silent()

func _hide_achievement_toast() -> void:
	await get_tree().create_timer(5.0).timeout
	if is_instance_valid(achievement_toast):
		achievement_toast.visible = false
	if is_instance_valid(achievement_toast_panel):
		achievement_toast_panel.visible = false
	if is_instance_valid(location_plate):
		location_plate.size.y = 190.0

func _completed_testimony_count() -> int:
	var ids := ["greyfen_silt_cathedral","cinderwatch_underfurnace","blackpine_root_hollow","highcrown_starless_vault","westreach_gull_king_grave","sunmere_buried_granary","southwatch_salt_grotto"]
	var count := 0
	for id in ids:
		if world_flags.has("regional_testimony_shared_" + id): count += 1
	return count

func _count_world_flags_with_prefix(prefix: String) -> int:
	var count := 0
	for flag in world_flags:
		if str(flag).begins_with(prefix):
			count += 1
	return count

func _count_echo_witnesses() -> int:
	var count := 0
	for site_id in ECHO_SITE_IDS:
		if world_flags.has("echo_witness_" + site_id):
			count += 1
	return count

func _offer_ending_choices() -> void:
	var choices: Array[Dictionary] = [
		{"id":"ending_extinguished","label":"Put the Heartfire out. No one will ever be harvested again."},
		{"id":"ending_crowned","label":"Take its office, end the harvest, and let the witnesses hold you to it."}
	]
	if _count_echo_witnesses() >= ECHO_SITE_IDS.size() and world_flags.has("ninth_witness_found"):
		choices.append({"id":"ending_shared","label":"Offer the fire to every witness, with the right to refuse and withdraw."})
	begin_dialogue_choice("Vaelor no longer stands between you and the Heartfire. It can be ended, inherited, or—if every voice is present—offered back under shared consent.", choices)

func _enter_crown_heart() -> void:
	if final_arena_active or not world_flags.has("crown_door_open") or not world_flags.has("ninth_witness_found"):
		return
	final_arena_active = true
	finale_boss_spawned = true
	if is_instance_valid(player):
		player.global_position = Vector3(820, 1.0, 796)
		player.global_rotation.y = PI
		player.velocity = Vector3.ZERO
	_set_region_ambience("heartfire")
	_set_region_music("heartfire")
	play_world_sfx("crown_gate")
	if not defeated_enemies.has("Prince Vaelor") and get_node_or_null("Prince Vaelor") == null:
		_make_npc("Prince Vaelor", Vector3(820,1.0,820), Color(0.28,0.12,0.18), "Vaelor: I kept the Heartfire burning because I thought the cold would kill everyone. I never asked the people who paid for the warmth.", true)
		var vaelor := get_node_or_null("Prince Vaelor") as Area3D
		if vaelor != null:
			vaelor.global_position = Vector3(820,1.0,820)
			vaelor.set_meta("boss", true)
			vaelor.set_meta("health", 48)
			vaelor.set_meta("boss_damage", 18)
			vaelor.set_meta("boss_cooldown", 1.55)
			vaelor.set_meta("boss_phase_two", false)
			vaelor.set_meta("phase_message", "Vaelor breaks the last ward. The Heartfire begins to speak in the names it was fed.")
			vaelor.set_meta("npc_name", "Prince Vaelor")
			vaelor.set_meta("dungeon_id", "heartfire_arena")
			vaelor.set_meta("dungeon_floor_y", 1.0)
			vaelor.scale = Vector3.ONE * 1.17
			var vaelor_model := vaelor.get_node_or_null("CharacterModel") as Node3D
			if vaelor_model != null:
				# The authored model has a full human rig and replaces the shorter
				# modular fallback. Keep the existing boss collision scale, but size
				# the visible regalia to remain only modestly taller than Kael.
				var has_vaelor_asset := vaelor_model.has_meta("authored_boss_asset")
				vaelor_model.scale = Vector3.ONE * (0.78 if has_vaelor_asset else 1.17)
				if has_vaelor_asset:
					trigger_actor_animation(vaelor, "gesture")
	_record_quest_event("Kael entered the Heartfire chamber to confront Vaelor, the last keeper of the Crown's memory debt.")
	if is_instance_valid(campaign_director):
		var finale_text := "Vaelor believed the Heartfire would fail without stolen memory. The island's witnesses have come to prove there was another choice."
		if world_flags.has("vaelor_frostspine_accountability"):
			finale_text = "At Frostspine, Vaelor agreed to answer the witnesses himself. He has not asked them to forgive him."
		elif world_flags.has("vaelor_frostspine_readings"):
			finale_text = "The winter readings proved the ward was failing. They did not prove the Crown had the right to choose who would pay."
		var finale_sequence: Array[String] = ["THE LAST KEEPER", finale_text]
		campaign_director.call("play_sequence", finale_sequence)
	save_progress_silent()

func _finish_crown_ending(ending_id: String) -> void:
	if world_flags.has("ending_resolved"):
		show_message("The Heartfire's account is already settled. The island now lives with the choice you made.")
		return
	if ending_id not in ["shared", "extinguished", "crowned"]:
		push_warning("Rejected unknown Heartfire ending: " + ending_id)
		return
	if ending_id == "shared" and (_count_echo_witnesses() < ECHO_SITE_IDS.size() or not world_flags.has("ninth_witness_found")):
		show_message("The shared rite needs every regional voice and the first refusal. No one may speak for a witness who is absent.")
		return
	world_flags.append("ending_resolved")
	world_flags.append("ending_" + ending_id)
	match ending_id:
		"shared":
			unlock_achievement("ending_shared")
			player.call("unlock_spell", "spell_unlocked_thread_of_mercy")
			player.call("unlock_armor", "vaelors_shard_mantle", false)
			_discover_codex_entry("THE OPEN HAND — The Heartfire is kept by a council of living witnesses, each able to withdraw. The seasons remain uncertain. For the first time, their uncertainty is shared by the people who must live through them.")
			objective = "The Crown's account is closed. The island will decide what to remember."
			show_message("ENDING — NO ONE IS SPENT. The Heartfire answers to consent, not inheritance. Its winter ward dims, then returns in a softer light.")
		"extinguished":
			unlock_achievement("ending_extinguished")
			player.call("unlock_armor", "starless_archivist_coat", false)
			_discover_codex_entry("THE QUIET SEASON — The Heartfire goes dark. The Crown loses its power to claim memory; the old wards and guaranteed seasons end with it. The people must learn to prepare together.")
			objective = "The Heartfire is dark. The island faces its first unpromised winter."
			show_message("ENDING — THE QUIET SEASON. No more names are taken. No one can promise the next harvest.")
		"crowned":
			unlock_achievement("ending_crowned")
			player.call("unlock_armor", "vaelors_shard_mantle", true)
			player.call("grant_catalog_item", "weapon_crownless_greatblade_ashenwake", 1, false)
			_discover_codex_entry("THE BURDEN RETURNED — Kael takes the Crown's office and ends the harvest of unwilling memories. The Heartfire remains, but so does the temptation to decide for everyone. The door is left unbarred; the witnesses keep the key.")
			objective = "The Crown has no heir. Kael has accepted the burden under the witnesses' watch."
			show_message("ENDING — THE BURDEN RETURNED. You take the Crown's duty, not its right. The witnesses remain close enough to hold you to that promise.")
	_record_quest_event("The Heartfire ending was chosen: " + ending_id + ".")
	if not world_flags.has("ending_epilogue_started_" + ending_id):
		world_flags.append("ending_epilogue_started_" + ending_id)
	_apply_crown_ending_aftermath()
	save_progress_silent()
	_update_hud()
	if not world_flags.has("ending_epilogue_seen_" + ending_id):
		call_deferred("_play_crown_ending_epilogue", ending_id)

func _resolved_crown_ending_id() -> String:
	for ending_id in ["shared", "extinguished", "crowned"]:
		if world_flags.has("ending_" + ending_id):
			return ending_id
	return ""

func _crown_ending_aftermath_text(ending_id: String) -> String:
	match ending_id:
		"shared":
			return "Eight small lamps stand around one unguarded flame. The First Door is unbarred; every shore keeps its own record and may withdraw from the shared ward. A note in Mira's hand reads: 'Ask again each winter.'"
		"extinguished":
			return "The memorial lantern is dark. Beside it, Nessa has started a village winter rota: grain, blankets, and firewood are counted by household, never by the names the Heartfire once took."
		"crowned":
			return "An open ledger lies beneath a ring of witness keys. Aldric's village list is copied in his own hand, and Rook has left space beside every name for a public correction. The office has no private lock."
	return "The old stone has no new inscription."

func _apply_crown_ending_aftermath() -> void:
	if not world_flags.has("ending_resolved"):
		return
	var ending_id := _resolved_crown_ending_id()
	if ending_id.is_empty():
		return
	var memorial := get_node_or_null("Afterwinter Chronicle") as Area3D
	if memorial == null:
		_make_interactable("Afterwinter Chronicle", Vector3(-11.0, 0.0, -8.0), "ending_memorial", "The memorial records the island's answer to the Heartfire.")
		memorial = get_node_or_null("Afterwinter Chronicle") as Area3D
	if memorial == null:
		return
	memorial.set_meta("ending_id", ending_id)
	memorial.set_meta("description", _crown_ending_aftermath_text(ending_id))
	var marker := memorial.get_node_or_null("MeshInstance3D") as MeshInstance3D
	if marker != null:
		marker.visible = false
	for child_name in ["AfterwinterPlinth", "AfterwinterVisuals", "AfterwinterTitle"]:
		var old_child := memorial.get_node_or_null(NodePath(child_name))
		if old_child != null:
			old_child.free()
	var plinth := Node3D.new()
	plinth.name = "AfterwinterVisuals"
	memorial.add_child(plinth)
	_box(plinth, Vector3(2.4, 0.26, 2.0), Vector3(0, 0.20, 0), Color(0.18, 0.19, 0.20), false)
	_box(plinth, Vector3(1.95, 0.12, 1.65), Vector3(0, 0.39, 0), Color(0.34, 0.30, 0.24), false)
	var title := Label3D.new()
	title.name = "AfterwinterTitle"
	title.text = "THE QUIET SEASON" if ending_id == "extinguished" else ("THE OPEN HAND" if ending_id == "shared" else "THE BURDEN RETURNED")
	title.position = Vector3(0, 1.82, 0)
	title.font_size = 22
	title.outline_size = 4
	title.modulate = Color(0.89, 0.77, 0.52)
	memorial.add_child(title)
	if ending_id == "shared":
		for index in range(8):
			var angle := TAU * float(index) / 8.0
			var token_pos := Vector3(cos(angle) * 0.70, 0.72, sin(angle) * 0.54)
			_box(plinth, Vector3(0.20, 0.58, 0.20), token_pos, Color(0.44, 0.53, 0.56), false)
		var shared_lamp := OmniLight3D.new()
		shared_lamp.name = "SharedWitnessLight"
		shared_lamp.position = Vector3(0, 1.10, 0)
		shared_lamp.light_color = Color(0.74, 0.54, 0.31)
		shared_lamp.light_energy = 0.48
		shared_lamp.omni_range = 4.5
		plinth.add_child(shared_lamp)
	elif ending_id == "extinguished":
		_box(plinth, Vector3(0.40, 0.55, 0.40), Vector3(0, 0.72, 0), Color(0.12, 0.11, 0.10), false)
		_box(plinth, Vector3(0.74, 0.12, 0.74), Vector3(0, 1.04, 0), Color(0.23, 0.20, 0.17), false)
	else:
		_box(plinth, Vector3(1.05, 0.10, 0.68), Vector3(0, 0.72, 0), Color(0.39, 0.32, 0.23), false)
		_box(plinth, Vector3(0.17, 0.08, 1.08), Vector3(0, 0.80, 0), Color(0.62, 0.48, 0.26), false)

func _clear_crown_ending_aftermath() -> void:
	var memorial := get_node_or_null("Afterwinter Chronicle")
	if memorial != null:
		memorial.free()

func _crown_ending_epilogue(ending_id: String) -> Dictionary:
	match ending_id:
		"extinguished":
			return {
				"title":"THE QUIET SEASON",
				"lines":[
					{"actor":"Prince Vaelor", "text":"I kept the ward alive by making other lives the price. The cold is ours to face now. I will answer for the names I let it take."},
					{"actor":"Mira", "text":"The taking is finished. That is not the same as being safe. We will have to make winter ordinary work again."},
					{"actor":"Nessa", "text":"At the village bell, we have started a lantern rota. Grain, blankets, firewood. No one gives up a name to keep the count."},
					{"actor":"Elowen", "text":"The old ward is gone. Let its first silence teach us to keep one another warm without keeping one another."}
				]
			}
		"crowned":
			return {
				"title":"THE BURDEN RETURNED",
				"lines":[
					{"actor":"Prince Vaelor", "text":"I will answer for what I kept running, and for the fear I gave Aldric. Do not let the office turn that answer into pardon."},
					{"actor":"Sir Aldric", "text":"Before anyone stands behind your office, I will name every village I wrote into that order. My hand made the list."},
					{"actor":"Magistrate Ysabet Rook", "text":"The First Door stays unbarred. The witnesses keep the keys, and the public record keeps room for correction."},
					{"actor":"Mira", "text":"If they stop being heard, the office is only another crown. Keep the door open, Kael."}
				]
			}
		"shared":
			return {
				"title":"NO ONE IS SPENT",
				"lines":[
					{"actor":"Prince Vaelor", "text":"The fire will not obey a bloodline again. I will remain before the witnesses, and answer for the winter fear I made into law."},
					{"actor":"Mira", "text":"Eight voices, and room for a ninth refusal. We begin by asking, every winter, whether this is still what they want."},
					{"actor":"Magistrate Ysabet Rook", "text":"Each shore keeps its own record. No harbor copy can bind a household that withdraws its name."},
					{"actor":"Sister Elowen", "text":"The light holds for now. Its cost is no longer hidden from those who choose to bear it."}
				]
			}
	return {"title":"THE ASHEN CROWN", "lines":[]}

func _play_crown_ending_epilogue(ending_id: String) -> void:
	if ending_cinematic_running or not world_flags.has("ending_resolved") or _resolved_crown_ending_id() != ending_id:
		return
	if world_flags.has("ending_epilogue_started_" + ending_id) and world_flags.has("ending_epilogue_seen_" + ending_id):
		return
	if not world_flags.has("ending_epilogue_started_" + ending_id):
		world_flags.append("ending_epilogue_started_" + ending_id)
	_apply_crown_ending_aftermath()
	# Persist the chosen ending and its physical aftermath before the camera moves.
	# A crash or load during the scene will not replace the outcome or replay it.
	save_progress_silent()
	if is_instance_valid(campaign_director) and campaign_director.has_method("cancel_sequence"):
		campaign_director.call("cancel_sequence")
	ending_cinematic_running = true
	opening_skip_requested = false
	_ensure_opening_overlay()
	var gameplay_hud := get_node_or_null("HUD") as CanvasLayer
	var hud_was_visible := gameplay_hud != null and gameplay_hud.visible
	if gameplay_hud != null:
		gameplay_hud.visible = false
	var mouse_mode_before := Input.mouse_mode
	var player_transform := player.global_transform if is_instance_valid(player) else Transform3D.IDENTITY
	var player_physics_before := is_instance_valid(player) and player.is_physics_processing()
	var player_input_before := is_instance_valid(player) and player.is_processing_unhandled_input()
	if is_instance_valid(player):
		player.set_physics_process(false)
		player.set_process_unhandled_input(false)
		player.velocity = Vector3.ZERO
		player.global_position = Vector3(820.0, 1.0, 812.0)
		player.global_rotation.y = PI
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var saved_actors: Array[Dictionary] = []
	var actor_names: Array[String] = ["Prince Vaelor"]
	if ending_id == "extinguished":
		actor_names.append_array(["Mira", "Nessa", "Elowen"])
	elif ending_id == "crowned":
		actor_names.append_array(["Sir Aldric", "Magistrate Ysabet Rook", "Mira"])
	else:
		actor_names.append_array(["Mira", "Magistrate Ysabet Rook", "Elowen"])
	var stage_positions: Array[Vector3] = [
		Vector3(820.0, 1.0, 820.0), Vector3(817.0, 1.0, 823.2),
		Vector3(820.0, 1.0, 824.0), Vector3(823.0, 1.0, 823.2)
	]
	for index in range(actor_names.size()):
		var actor := get_node_or_null(NodePath(actor_names[index])) as Node3D
		if actor == null:
			continue
		saved_actors.append({"actor":actor, "transform":actor.global_transform, "had_motion_speed":actor.has_meta("motion_speed"), "motion_speed":actor.get_meta("motion_speed", 0.0)})
		actor.global_position = stage_positions[mini(index, stage_positions.size() - 1)]
		var stage_focus := Vector3(820.0, 1.9, 820.0)
		if Vector2(actor.global_position.x - stage_focus.x, actor.global_position.z - stage_focus.z).length_squared() > 0.001:
			actor.look_at(stage_focus, Vector3.UP)
		else:
			actor.global_rotation.y = PI
		if actor.has_method("set_meta"):
			actor.set_meta("motion_speed", 0.0)
	var vaelor := get_node_or_null("Prince Vaelor") as Node3D
	if vaelor == null:
		_make_npc("Prince Vaelor", Vector3(820.0, 1.0, 820.0), Color(0.28, 0.12, 0.18), "Vaelor: I will answer for the names taken by the Crown.", false)
		vaelor = get_node_or_null("Prince Vaelor") as Node3D
		if vaelor != null:
			saved_actors.append({"actor":vaelor, "transform":vaelor.global_transform, "had_motion_speed":vaelor.has_meta("motion_speed"), "motion_speed":vaelor.get_meta("motion_speed", 0.0)})
	var cinematic_camera := Camera3D.new()
	cinematic_camera.name = "EndingCamera"
	cinematic_camera.fov = 55.0
	cinematic_camera.far = CAMERA_FAR_DISTANCE
	add_child(cinematic_camera)
	cinematic_camera.make_current()
	_ensure_opening_overlay()
	opening_caption.add_theme_font_size_override("font_size", subtitle_font_size)
	opening_card.text = "THE ASHEN CROWN\n" + str(_crown_ending_epilogue(ending_id).get("title", "EPILOGUE"))
	opening_skip_hint.text = "ESC / SPACE / A / B  ·  SKIP EPILOGUE"
	opening_fade.color.a = 1.0
	var intro_fade := create_tween()
	intro_fade.tween_property(opening_fade, "color:a", 0.0, 0.55)
	await intro_fade.finished
	await _opening_delay(0.8)
	opening_card.text = ""
	var final_focus := Vector3(820.0, 2.0, 821.0)
	await _opening_shot(cinematic_camera, Vector3(827.5, 7.2, 830.5), final_focus, "The fire no longer answers to the Crown alone.", 2.6)
	var scene_data := _crown_ending_epilogue(ending_id)
	var lines: Array = scene_data.get("lines", [])
	for index in range(lines.size()):
		var line: Dictionary = lines[index]
		var speaker_name := str(line.get("actor", ""))
		var speaker := get_node_or_null(NodePath(speaker_name)) as Node3D
		var caption := speaker_name.to_upper() + "  ·  “" + str(line.get("text", "")) + "”"
		var side := -0.38 if index % 2 == 0 else 0.38
		if speaker != null:
			trigger_actor_animation(speaker, "talk", 3.2)
		await _opening_actor_shot(cinematic_camera, speaker, caption, 3.2, side, 3.6)
	var afterword := _crown_ending_aftermath_text(ending_id)
	await _opening_shot(cinematic_camera, Vector3(824.2, 5.2, 828.0), final_focus, afterword, 3.4)
	_opening_finish_caption()
	opening_fade.color.a = 0.0
	var out_fade := create_tween()
	out_fade.tween_property(opening_fade, "color:a", 1.0, 0.25 if opening_skip_requested else 0.8)
	await out_fade.finished
	if is_instance_valid(cinematic_camera):
		cinematic_camera.queue_free()
	for record in saved_actors:
		var actor := record.get("actor") as Node3D
		if is_instance_valid(actor):
			actor.global_transform = record.get("transform", actor.global_transform)
			if bool(record.get("had_motion_speed", false)):
				actor.set_meta("motion_speed", record.get("motion_speed", 0.0))
			trigger_actor_animation(actor, "idle")
	if is_instance_valid(player):
		player.global_transform = player_transform
		player.velocity = Vector3.ZERO
		player.set_physics_process(player_physics_before)
		player.set_process_unhandled_input(player_input_before)
		var player_camera := player.find_child("Camera3D", true, false) as Camera3D
		if player_camera != null:
			player_camera.make_current()
	if gameplay_hud != null:
		gameplay_hud.visible = hud_was_visible
	opening_canvas.queue_free()
	opening_canvas = null
	opening_fade = null
	opening_caption = null
	opening_caption_panel = null
	opening_card = null
	opening_skip_hint = null
	ending_cinematic_running = false
	opening_skip_requested = false
	opening_camera_focus = Vector3.ZERO
	opening_skip_hint = null
	Input.mouse_mode = mouse_mode_before
	if not world_flags.has("ending_epilogue_seen_" + ending_id):
		world_flags.append("ending_epilogue_seen_" + ending_id)
	save_progress_silent()
	_update_hud()
	_update_interaction_prompt()

func _refresh_crownscar_gate() -> void:
	_ensure_vaelor_pre_final_encounter()
	if not crownscar_unlocked and quest_stage >= 4 and world_flags.has("crown_witness_started") and _completed_testimony_count() >= 4:
		crownscar_unlocked = true
		if not world_flags.has("crownscar_unlocked"):
			world_flags.append("crownscar_unlocked")
		if is_instance_valid(crownscar_gate_wall): crownscar_gate_wall.queue_free()
		if is_instance_valid(crownscar_gate_fog):
			var gate_tween := create_tween()
			gate_tween.tween_property(crownscar_gate_fog, "transparency", 1.0, 2.0)
			gate_tween.tween_callback(crownscar_gate_fog.hide)
		unlock_achievement("crownscar_open")
		if is_instance_valid(player): player.call("unlock_archetype", "Oathkeeper", "The fourth regional testimony opened the old gate.")
		objective = "Cross the ash causeway into Crownscar Reach. The missing census line is kept there."
		show_message("CHAPTER III — THE EMPTY SIGNATURE. The Crownscar fog gate opens.")
		if is_instance_valid(campaign_director):
			var gate_sequence: Array[String] = ["CHAPTER III — THE EMPTY SIGNATURE", "The fog withdraws from the causeway. Beyond it, the Crown's first record house still has a light in the window."]
			campaign_director.call("play_sequence", gate_sequence)
		_ensure_regional_encounters("crownscar")
	if quest_stage >= 4 and world_flags.has("crown_witness_started") and _completed_testimony_count() >= 7 and not world_flags.has("crown_door_open"):
		world_flags.append("crown_door_open")
		objective = "Find the Crown's First Door at Crownscar's northern cairn."
		unlock_achievement("seven_guardians")
		_record_quest_event("All seven regional testimonies have been preserved. The First Door is unsealed.")
		show_message("THE FIRST DOOR IS OPEN — every region has answered.")
	if quest_stage >= 4 and world_flags.has("crown_door_open") and not world_flags.has("vesper_route_open"):
		world_flags.append("vesper_route_open")
		var ilyra_marker := get_node_or_null("Ilyra Venn/CharacterModel/VesperQuestMarker") as Label3D
		if ilyra_marker != null: ilyra_marker.visible = true
		for gate in get_tree().get_nodes_in_group("vesper_gate"):
			if is_instance_valid(gate): gate.queue_free()
		for veil in get_tree().get_nodes_in_group("vesper_gate_visual"):
			if is_instance_valid(veil): veil.queue_free()
		_record_quest_event("The First Door's opening changed the old tide signal. A route to Vesper Strand is now passable.")
		unlock_achievement("vesper_route")
		show_message("A NEW ROAD — the old tide signal answers from Vesper Strand, beyond the High Crown coast.")

func _ensure_vaelor_pre_final_encounter() -> void:
	if not is_instance_valid(player) or not world_flags.has("regional_testimony_shared_highcrown_starless_vault"):
		return
	if world_flags.has("vaelor_frostspine_choice_made") or is_instance_valid(get_node_or_null("Frostspine Vaelor")):
		return
	var highcrown_center := Vector2(12.0, -315.0)
	var player_region_distance := Vector2(player.global_position.x, player.global_position.z).distance_to(highcrown_center)
	if player_region_distance > 76.0:
		return
	var meeting_position := Vector3(28.0, _terrain_height(28.0, -292.0), -292.0)
	_make_npc("Frostspine Vaelor", meeting_position, Color(0.30, 0.18, 0.22), "Vaelor: I wanted the Crown to be remembered as a winter ward. The records say who paid for that story.", false)
	var vaelor := get_node_or_null("Frostspine Vaelor") as Area3D
	if vaelor == null:
		return
	vaelor.set_meta("npc_name", "Prince Vaelor")
	vaelor.set_meta("line", "Vaelor: I gave Aldric a reason. I knew what he would hear in it. I did not write the names, and I did not stop him.")
	vaelor.set_meta("pre_finale_encounter", true)
	var rig := vaelor.get_node_or_null("CharacterModel") as Node3D
	if rig != null:
		rig.scale = Vector3.ONE * 0.86
		if _attach_authored_boss_model(rig, "Prince Vaelor"):
			_cache_character_animation_parts(rig)
			trigger_actor_animation(vaelor, "gesture")
	if not world_flags.has("vaelor_frostspine_scene_seen"):
		world_flags.append("vaelor_frostspine_scene_seen")
		_record_quest_event("Vaelor appeared at Frostspine after the Starless Vault testimony. He admitted that he gave Aldric the excuse, then left the names unwritten.")
		show_message("A FIGURE AT FROSTSPINE — Vaelor has come to the observatory. He is not wearing the crown.")
	save_progress_silent()

func _build_v42_world_detail() -> void:
	# Small, readable street-level storytelling props. All use static meshes,
	# simple materials and no new physics bodies to protect low-end performance.
	_build_waypost(Vector3(-18, 0, 22), "GREYFEN  ←", "CINDERWATCH  →")
	_build_waypost(Vector3(-205, 0, -28), "WESTREACH", "GULLWATCH")
	_build_waypost(Vector3(210, 0, -36), "SUNMERE", "VALDRIS")
	_build_waypost(Vector3(28, 0, 188), "SOUTHWATCH", "SALT ROAD")
	_build_market_stall(Vector3(278, 0, -57), Color(0.48, 0.25, 0.16))
	_build_market_stall(Vector3(-88, 0, 8), Color(0.30, 0.38, 0.32))
	_build_market_stall(Vector3(86, 0, 7), Color(0.48, 0.30, 0.18))
	_build_roadside_shrine(Vector3(-18, 0, -132))
	_build_roadside_shrine(Vector3(154, 0, 120))
	# Landmark silhouettes on the approach roads help navigation at a distance.
	_build_broken_cart(Vector3(-168, 0, 38))
	_build_broken_cart(Vector3(164, 0, -8))

func _build_waypost(pos: Vector3, left_text: String, right_text: String) -> void:
	pos.y = _terrain_height(pos.x, pos.z)
	_box(self, Vector3(0.34, 3.4, 0.34), pos + Vector3(0, 1.7, 0), Color(0.19, 0.13, 0.08), false)
	_box(self, Vector3(2.3, 0.12, 0.18), pos + Vector3(0, 2.6, 0), Color(0.22, 0.15, 0.09), false)
	_box(self, Vector3(1.45, 0.42, 0.16), pos + Vector3(-0.52, 2.38, -0.03), Color(0.39, 0.31, 0.21), false)
	_box(self, Vector3(1.45, 0.42, 0.16), pos + Vector3(0.52, 1.82, -0.03), Color(0.39, 0.31, 0.21), false)
	var label := Label3D.new()
	label.text = left_text + "\\n" + right_text
	label.position = pos + Vector3(0, 3.05, -0.14)
	label.font_size = 26
	label.outline_size = 5
	label.modulate = Color(0.92, 0.78, 0.53)
	add_child(label)

func _build_market_stall(pos: Vector3, cloth: Color) -> void:
	pos.y = _terrain_height(pos.x, pos.z)
	for side in [-1.0, 1.0]:
		_box(self, Vector3(0.16, 2.8, 0.16), pos + Vector3(side * 2.0, 1.4, 0), Color(0.20, 0.13, 0.08), false)
	_box(self, Vector3(4.6, 0.18, 2.4), pos + Vector3(0, 1.75, 0), Color(0.29, 0.20, 0.13), false)
	_box(self, Vector3(4.8, 0.16, 2.7), pos + Vector3(0, 2.85, 0), cloth, false)
	_box(self, Vector3(4.6, 0.65, 0.18), pos + Vector3(0, 0.85, -1.0), Color(0.25, 0.18, 0.12), false)
	for i in range(3):
		var goods := MeshInstance3D.new()
		var sack := SphereMesh.new()
		sack.radius = 0.36
		sack.height = 0.55
		goods.mesh = sack
		goods.position = pos + Vector3(-1.1 + i * 1.1, 1.15, -0.35)
		goods.material_override = _mat([Color(0.52,0.38,0.22), Color(0.36,0.42,0.29), Color(0.48,0.31,0.22)][i])
		add_child(goods)

func _build_roadside_shrine(pos: Vector3) -> void:
	pos.y = _terrain_height(pos.x, pos.z)
	_box(self, Vector3(2.6, 0.45, 1.7), pos + Vector3(0, 0.23, 0), Color(0.30, 0.31, 0.29), false)
	_box(self, Vector3(0.34, 2.6, 0.34), pos + Vector3(0, 1.65, 0), Color(0.25, 0.24, 0.21), false)
	_box(self, Vector3(1.9, 0.28, 0.42), pos + Vector3(0, 2.8, 0), Color(0.27, 0.25, 0.21), false)
	var rune := MeshInstance3D.new()
	var rune_mesh := SphereMesh.new()
	rune_mesh.radius = 0.19
	rune.mesh = rune_mesh
	rune.position = pos + Vector3(0, 2.35, -0.23)
	var rune_mat := StandardMaterial3D.new()
	rune_mat.albedo_color = Color(0.20, 0.55, 0.62)
	rune_mat.emission_enabled = true
	rune_mat.emission = Color(0.08, 0.30, 0.38)
	rune.material_override = rune_mat
	add_child(rune)

func _build_broken_cart(pos: Vector3) -> void:
	pos.y = _terrain_height(pos.x, pos.z)
	_box(self, Vector3(2.8, 0.22, 1.5), pos + Vector3(0, 0.85, 0), Color(0.22, 0.15, 0.09), false)
	for side in [-1.0, 1.0]:
		var wheel := MeshInstance3D.new()
		var wheel_mesh := TorusMesh.new()
		wheel_mesh.inner_radius = 0.43
		wheel_mesh.outer_radius = 0.58
		wheel.mesh = wheel_mesh
		wheel.position = pos + Vector3(side * 1.0, 0.58, 0.78)
		wheel.rotation_degrees.x = 90
		wheel.material_override = _mat(Color(0.13, 0.10, 0.075))
		add_child(wheel)
	_box(self, Vector3(0.18, 1.9, 0.18), pos + Vector3(1.4, 0.95, -0.3), Color(0.18, 0.12, 0.08), false)

func _build_environment():
	world_environment = WorldEnvironment.new()
	var e = Environment.new()
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.045, 0.075, 0.13)
	sky_material.sky_horizon_color = Color(0.52, 0.39, 0.30)
	sky_material.ground_bottom_color = Color(0.055, 0.065, 0.075)
	sky_material.ground_horizon_color = Color(0.24, 0.22, 0.21)
	sky_material.sun_angle_max = 18.0
	sky_material.sun_curve = 0.12
	e.sky.sky_material = sky_material
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.54, 0.55, 0.62)
	e.ambient_light_energy = 0.82
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.glow_enabled = true
	e.glow_intensity = 0.24
	e.glow_strength = 0.58
	e.glow_bloom = 0.035
	world_environment.environment = e
	add_child(world_environment)
	sun_light = DirectionalLight3D.new()
	sun_light.rotation_degrees = Vector3(-48, -25, 0)
	sun_light.light_energy = 1.28
	sun_light.light_color = Color(1.0, 0.84, 0.68)
	sun_light.shadow_enabled = true
	sun_light.directional_shadow_max_distance = 112.0
	sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun_light.shadow_bias = 0.045
	sun_light.shadow_normal_bias = 1.2
	add_child(sun_light)
	e = world_environment.environment
	e.fog_enabled = true
	e.fog_light_color = Color(0.39, 0.37, 0.33)
	e.fog_density = 0.0018
	e.fog_sky_affect = 0.48
	e.fog_aerial_perspective = 0.12
	e.adjustment_enabled = true
	e.adjustment_contrast = 1.04
	e.adjustment_saturation = 0.88
	_build_atmosphere()
	ambience_player = AudioStreamPlayer.new()
	ambience_player.name = "RegionalAmbience"
	ambience_player.stream = _load_looping_audio("res://audio/ambience_valdris.wav", "res://audio/valdris_wind.wav")
	ambience_player.volume_db = -22.0
	add_child(ambience_player)
	if ambience_player.stream != null:
		ambience_player.play()
	active_ambience_player = ambience_player
	ambience_crossfade_player = AudioStreamPlayer.new()
	ambience_crossfade_player.name = "RegionalAmbienceCrossfade"
	ambience_crossfade_player.volume_db = -60.0
	add_child(ambience_crossfade_player)
	weather_audio_player = AudioStreamPlayer.new()
	weather_audio_player.name = "WeatherRain"
	weather_audio_player.stream = _load_looping_audio("res://audio/ambience_rain.wav")
	weather_audio_player.volume_db = -60.0
	add_child(weather_audio_player)
	bell_player = AudioStreamPlayer.new()
	bell_player.stream = load("res://audio/buried_bell.wav")
	bell_player.volume_db = -5.0
	add_child(bell_player)
	music_player = AudioStreamPlayer.new()
	music_player.name = "RegionalMusic"
	music_player.volume_db = -19.0
	add_child(music_player)
	music_crossfade_player = AudioStreamPlayer.new()
	music_crossfade_player.name = "RegionalMusicCrossfade"
	music_crossfade_player.volume_db = -60.0
	add_child(music_crossfade_player)
	active_music_player = music_player
	combat_music_player = AudioStreamPlayer.new()
	combat_music_player.name = "CombatMusic"
	combat_music_player.volume_db = -60.0
	var combat_stream := _load_looping_audio("res://audio/music_combat_orchestral.wav", "res://audio/music_combat.wav")
	combat_music_player.stream = combat_stream
	add_child(combat_music_player)
	voice_echo_player = AudioStreamPlayer.new()
	voice_echo_player.name = "MemoryVoices"
	voice_echo_player.volume_db = -8.0
	add_child(voice_echo_player)
	for index in range(4):
		var sfx := AudioStreamPlayer.new()
		sfx.name = "WorldSFX_%d" % index
		sfx.volume_db = -9.0
		add_child(sfx)
		world_sfx_players.append(sfx)
	_set_region_music("valdris")
	footstep_player = AudioStreamPlayer.new()
	footstep_player.name = "FootstepSFX"
	footstep_player.stream = load("res://audio/footstep_gravel.wav")
	footstep_player.volume_db = -11.0
	add_child(footstep_player)

func play_world_sfx(sound_id: String) -> void:
	var path := "res://audio/" + sound_id + ".wav"
	if not ResourceLoader.exists(path):
		return
	for candidate in world_sfx_players:
		if is_instance_valid(candidate) and not candidate.playing:
			candidate.stream = load(path) as AudioStream
			candidate.volume_db = _audio_level_db(audio_effects_volume) - 2.0
			candidate.play()
			return
	if not world_sfx_players.is_empty():
		var fallback := world_sfx_players[0]
		fallback.stop()
		fallback.stream = load(path) as AudioStream
		fallback.volume_db = _audio_level_db(audio_effects_volume) - 2.0
		fallback.play()

func _load_looping_audio(path: String, fallback_path: String = "") -> AudioStreamWAV:
	var stream_path := path if ResourceLoader.exists(path) else fallback_path
	if stream_path.is_empty() or not ResourceLoader.exists(stream_path):
		return null
	var stream := load(stream_path) as AudioStreamWAV
	if stream != null:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		var stream_length := stream.get_length()
		var sample_rate := stream.mix_rate
		if is_finite(stream_length) and stream_length > 0.0 and sample_rate > 0:
			stream.loop_end = maxi(1, roundi(stream_length * float(sample_rate)))
	return stream

func _set_region_ambience(region: String) -> void:
	current_ambience_region = region
	if not is_instance_valid(ambience_player) or not is_instance_valid(ambience_crossfade_player):
		return
	var tracks := {
		"valdris":"ambience_valdris_ward.wav", "greyfen":"ambience_greyfen_peatwater.wav", "cinderwatch":"ambience_cinderwatch_forge.wav",
		"blackpine":"ambience_blackpine_canopy.wav", "highcrown":"ambience_highcrown.wav", "westreach":"ambience_westreach.wav",
		"sunmere":"ambience_sunmere.wav", "southwatch":"ambience_southwatch.wav", "crownscar":"ambience_crownscar_gate.wav", "vesper":"ambience_vesper_gate.wav",
		"briar_march":"ambience_briar_march.wav",
		"interior":"ambience_interior.wav",
		"heartfire":"ambience_crownscar_gate.wav"
	}
	var track_path := "res://audio/" + str(tracks.get(region, "ambience_valdris.wav"))
	if is_instance_valid(active_ambience_player) and active_ambience_player.stream != null and active_ambience_player.stream.resource_path == track_path:
		return
	var track := _load_looping_audio(track_path, "res://audio/valdris_wind.wav")
	if track == null:
		return
	var outgoing := active_ambience_player
	var incoming := ambience_crossfade_player if outgoing == ambience_player else ambience_player
	# A second region change can happen before the 3.8-second crossfade ends.
	# Cancel the old stop callback before reusing either player, or it can stop
	# the freshly loaded ambience when a player crosses several region bands.
	if is_instance_valid(ambience_transition_tween):
		ambience_transition_tween.kill()
	incoming.stop()
	incoming.stream = track
	incoming.volume_db = -80.0 if audio_ambience_volume <= 0.0 else -60.0
	incoming.play()
	active_ambience_player = incoming
	ambience_crossfade_remaining = 3.8
	var ambience_db := _audio_level_db(audio_ambience_volume)
	ambience_transition_tween = create_tween()
	ambience_transition_tween.set_parallel(true)
	ambience_transition_tween.tween_property(incoming, "volume_db", ambience_db - 22.0, 3.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if is_instance_valid(outgoing) and outgoing.playing:
		ambience_transition_tween.tween_property(outgoing, "volume_db", -60.0, 3.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		ambience_transition_tween.chain().tween_callback(outgoing.stop)

func play_echo_voice(region_id: String) -> void:
	if not is_instance_valid(voice_echo_player):
		return
	var normalized := "high_crown" if region_id == "high_crown" else region_id
	var path := "res://audio/voice_echo_" + normalized + ".wav"
	if ResourceLoader.exists(path):
		voice_echo_player.stream = load(path) as AudioStream
		voice_echo_player.volume_db = _audio_level_db(audio_effects_volume) - 1.0
		voice_echo_player.play()

func _audio_level_db(level: float) -> float:
	# A zero slider value must be true silence. Clamping to 0.01 made the
	# accessibility mixer leave quiet but audible audio at its minimum setting.
	if level <= 0.0:
		return -80.0
	return linear_to_db(clampf(level, 0.001, 1.0))

func _retarget_music_crossfade_for_mix() -> void:
	if not is_instance_valid(active_music_player):
		return
	var outgoing := music_player if active_music_player == music_crossfade_player else music_crossfade_player
	if not is_instance_valid(outgoing) or not outgoing.playing:
		if active_music_player.playing:
			active_music_player.volume_db = _audio_level_db(audio_music_volume) - (5.0 * combat_mix)
		return
	var remaining := 0.4
	if is_instance_valid(music_transition_tween) and music_transition_tween.is_running():
		remaining = maxf(0.4, 2.8 - music_transition_tween.get_total_elapsed_time())
		music_transition_tween.kill()
	music_transition_tween = create_tween()
	music_transition_tween.set_parallel(true)
	var target_db := _audio_level_db(audio_music_volume) - (5.0 * combat_mix)
	music_transition_tween.tween_property(active_music_player, "volume_db", target_db, remaining).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	music_transition_tween.tween_property(outgoing, "volume_db", -80.0, remaining).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	music_transition_tween.chain().tween_callback(outgoing.stop)

func _retarget_ambience_crossfade_for_mix() -> void:
	if not is_instance_valid(active_ambience_player):
		return
	var outgoing := ambience_player if active_ambience_player == ambience_crossfade_player else ambience_crossfade_player
	if not is_instance_valid(outgoing) or not outgoing.playing:
		return
	var remaining := maxf(0.4, ambience_crossfade_remaining)
	if is_instance_valid(ambience_transition_tween) and ambience_transition_tween.is_running():
		ambience_transition_tween.kill()
	if audio_ambience_volume <= 0.0:
		active_ambience_player.volume_db = -80.0
		outgoing.volume_db = -80.0
		outgoing.stop()
		ambience_crossfade_remaining = 0.0
		return
	ambience_transition_tween = create_tween()
	ambience_transition_tween.set_parallel(true)
	ambience_transition_tween.tween_property(active_ambience_player, "volume_db", _audio_level_db(audio_ambience_volume) - 22.0, remaining).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	ambience_transition_tween.tween_property(outgoing, "volume_db", -80.0, remaining).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	ambience_transition_tween.chain().tween_callback(outgoing.stop)
	ambience_crossfade_remaining = remaining

func set_audio_mix(music_level: float, effects_level: float, ambience_level: float = 0.72) -> void:
	audio_music_volume = clampf(music_level, 0.0, 1.0)
	audio_effects_volume = clampf(effects_level, 0.0, 1.0)
	audio_ambience_volume = clampf(ambience_level, 0.0, 1.0)
	var effects_db := _audio_level_db(audio_effects_volume)
	for sfx in world_sfx_players:
		if is_instance_valid(sfx):
			sfx.volume_db = effects_db - 2.0
	if is_instance_valid(bell_player):
		bell_player.volume_db = effects_db - 5.0
	if is_instance_valid(voice_echo_player):
		voice_echo_player.volume_db = effects_db - 1.0
	if is_instance_valid(footstep_player):
		footstep_player.volume_db = effects_db - 11.0
	if is_instance_valid(player):
		var combat_sfx := player.get("sfx_player") as AudioStreamPlayer
		var parry_sfx := player.get("parry_sfx_player") as AudioStreamPlayer
		if is_instance_valid(combat_sfx):
			combat_sfx.volume_db = effects_db - 8.0
		if is_instance_valid(parry_sfx):
			parry_sfx.volume_db = effects_db - 5.0
	if audio_music_volume <= 0.0:
		if is_instance_valid(music_transition_tween) and music_transition_tween.is_running():
			music_transition_tween.kill()
		for music_track in [music_player, music_crossfade_player]:
			if is_instance_valid(music_track):
				music_track.volume_db = -80.0
				if music_track != active_music_player:
					music_track.stop()
	else:
		_retarget_music_crossfade_for_mix()
	if is_instance_valid(combat_music_player) and combat_mix > 0.2:
		combat_music_player.volume_db = _audio_level_db(audio_music_volume) - 2.0
	if audio_ambience_volume <= 0.0:
		if is_instance_valid(ambience_transition_tween) and ambience_transition_tween.is_running():
			ambience_transition_tween.kill()
		for ambience_track in [ambience_player, ambience_crossfade_player]:
			if is_instance_valid(ambience_track):
				ambience_track.volume_db = -80.0
				if ambience_track != active_ambience_player:
					ambience_track.stop()
		ambience_crossfade_remaining = 0.0
	elif ambience_crossfade_remaining > 0.0:
		_retarget_ambience_crossfade_for_mix()
	elif is_instance_valid(active_ambience_player) and active_ambience_player.playing:
		var daylight := clampf(0.5 + 0.5 * sin((time_of_day - 0.22) * TAU), 0.10, 1.0)
		active_ambience_player.volume_db = _audio_level_db(audio_ambience_volume) + lerpf(-17.0, -23.0, daylight)
	if is_instance_valid(weather_audio_player) and weather_audio_player.playing:
		weather_audio_player.volume_db = _audio_level_db(audio_ambience_volume) + lerpf(-27.0, -18.0, weather_intensity)

func set_survival_pressure(mode: String) -> void:
	survival_pressure_mode = "relaxed" if mode.to_lower() == "relaxed" else "standard"

func _build_atmosphere():
	# Sparse CPU particles keep the ashfall readable on integrated graphics.
	var ash := CPUParticles3D.new()
	ash.name = "Ashfall"
	ash.amount = 34
	ash.lifetime = 10.0
	ash.emitting = true
	ash.direction = Vector3(0.15, -1.0, 0.05)
	ash.spread = 18.0
	ash.gravity = Vector3(0.1, -0.05, 0.0)
	ash.initial_velocity_min = 0.15
	ash.initial_velocity_max = 0.45
	ash.scale_amount_min = 0.025
	ash.scale_amount_max = 0.055
	ash.color = Color(0.72, 0.69, 0.62, 0.42)
	ash.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	ash.emission_box_extents = Vector3(28, 8, 35)
	ash.position = Vector3(0, 7, 4)
	add_child(ash)

func _mat(color: Color, roughness := 0.9) -> StandardMaterial3D:
	var m = StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	return m

func _texture_mat(path: String, tint := Color.WHITE, repeat_scale := 2.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_texture = load(path) as Texture2D
	material.albedo_color = tint
	material.roughness = 0.94
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	material.uv1_scale = Vector3(repeat_scale, repeat_scale, 1.0)
	var normal_path := path.get_basename() + "_normal.png"
	if ResourceLoader.exists(normal_path):
		material.normal_enabled = true
		material.normal_texture = load(normal_path) as Texture2D
		material.normal_scale = 0.42
	return material

func _box(parent: Node3D, size: Vector3, pos: Vector3, material_or_color: Variant, collision := true) -> MeshInstance3D:
	var mesh = MeshInstance3D.new()
	var shape = BoxMesh.new()
	shape.size = size
	mesh.mesh = shape
	mesh.position = pos
	if material_or_color is Material:
		mesh.material_override = material_or_color
	elif material_or_color is Color:
		mesh.material_override = _mat(material_or_color)
	else:
		mesh.material_override = _mat(Color.MAGENTA)
	parent.add_child(mesh)
	if collision:
		var body = StaticBody3D.new()
		body.position = pos
		var col = CollisionShape3D.new()
		var bs = BoxShape3D.new()
		bs.size = size
		col.shape = bs
		body.add_child(col)
		parent.add_child(body)
	return mesh

func _island_edge_factor(x: float, z: float) -> float:
	# An irregular, lobed coastline: the value is 1 at the nominal shore.
	var angle := atan2(z / 330.0, x / 430.0)
	var coast := 0.86 + 0.075 * sin(angle * 3.0 + 0.6) + 0.045 * sin(angle * 7.0 - 0.9) + 0.025 * cos(angle * 11.0)
	return sqrt(pow(x / 430.0, 2.0) + pow(z / 330.0, 2.0)) / coast

func _terrain_height(x: float, z: float) -> float:
	# Broad elevation forms with deliberately flattened settlement bowls.
	var north_ridge := 8.0 * exp(-pow((z + 92.0) / 31.0, 2.0)) * (0.58 + 0.42 * sin(x * 0.035 + 0.8))
	var east_escarpment := 5.2 * exp(-pow((x - 135.0) / 34.0, 2.0)) * exp(-pow((z + 12.0) / 100.0, 2.0))
	var south_hills := 3.2 * exp(-pow((z - 88.0) / 35.0, 2.0)) * (0.6 + 0.4 * cos(x * 0.045))
	var marsh_basin := -1.35 * exp(-pow((x + 105.0) / 48.0, 2.0) - pow((z - 3.0) / 42.0, 2.0))
	var rolling := 0.55 * sin(x * 0.052 + z * 0.018) + 0.38 * cos(z * 0.061 - x * 0.027)
	var western_spine := 23.0 * exp(-pow((x + 285.0) / 82.0, 2.0)) * (0.72 + 0.28 * sin(z * 0.025))
	var far_north_peaks := 31.0 * exp(-pow((z + 255.0) / 78.0, 2.0)) * (0.55 + 0.45 * cos(x * 0.018))
	var eastern_downs := 8.0 * exp(-pow((x - 280.0) / 110.0, 2.0)) * (0.7 + 0.3 * sin(z * 0.02))
	var southern_coastal_ridge := 12.0 * exp(-pow((z - 245.0) / 60.0, 2.0)) * (0.65 + 0.35 * cos(x * 0.022))
	var ravine_cut := -5.0 * exp(-pow((x + 250.0) / 24.0, 2.0)) * exp(-pow((z + 30.0) / 190.0, 2.0))
	# v66: secondary ridgelines and cut valleys break up long sightlines.
	# These broad forms are deliberately smooth so the existing trimesh remains traversable.
	var ashenspire_ridge := 10.5 * exp(-pow((x - 72.0) / 34.0, 2.0)) * exp(-pow((z + 205.0) / 112.0, 2.0))
	var blackpine_highland := 7.0 * exp(-pow((x + 175.0) / 95.0, 2.0)) * exp(-pow((z + 175.0) / 58.0, 2.0))
	var sunmere_terraces := 2.8 * exp(-pow((x - 285.0) / 105.0, 2.0)) * exp(-pow((z + 25.0) / 105.0, 2.0)) * sin((z + 35.0) * 0.075)
	var south_ravine := -3.8 * exp(-pow((x - 105.0) / 28.0, 2.0)) * exp(-pow((z - 165.0) / 88.0, 2.0))
	var greyfen_mounds := 1.9 * sin(x * 0.11 + z * 0.035) * exp(-pow((x + 105.0) / 115.0, 2.0) - pow((z - 12.0) / 90.0, 2.0))
	var raw_height := north_ridge + east_escarpment + south_hills + marsh_basin + rolling + western_spine + far_north_peaks + eastern_downs + southern_coastal_ridge + ravine_cut + ashenspire_ridge + blackpine_highland + sunmere_terraces + south_ravine + greyfen_mounds
	# Flatten only the settlement cores, leaving the approaches and outskirts varied.
	var plateau := 0.0
	plateau = maxf(plateau, exp(-pow((x) / 48.0, 2.0) - pow((z - 2.0) / 42.0, 2.0)))
	plateau = maxf(plateau, exp(-pow((x + 82.0) / 22.0, 2.0) - pow((z - 3.0) / 20.0, 2.0)))
	plateau = maxf(plateau, exp(-pow((x - 82.0) / 24.0, 2.0) - pow((z - 5.0) / 20.0, 2.0)))
	return lerpf(raw_height, 0.0, clampf(plateau * 1.35, 0.0, 1.0))

func _terrain_normal_at(x: float, z: float) -> Vector3:
	# Use the same world-space derivative on each side of a sector boundary so
	# lighting does not form a visible seam when the terrain is split into meshes.
	const SAMPLE_OFFSET := 0.5
	var dx := (_terrain_height(x + SAMPLE_OFFSET, z) - _terrain_height(x - SAMPLE_OFFSET, z)) / (SAMPLE_OFFSET * 2.0)
	var dz := (_terrain_height(x, z + SAMPLE_OFFSET) - _terrain_height(x, z - SAMPLE_OFFSET)) / (SAMPLE_OFFSET * 2.0)
	return Vector3(-dx, 1.0, -dz).normalized()

func _terrain_surface_tint(x: float, z: float, height: float) -> Color:
	# Low-cost vertex tints make the existing landforms readable at a glance:
	# marsh ground cools, Sunmere warms, pine uplands darken, and exposed
	# high ridges shift toward pale stone without drawing extra terrain meshes.
	var tint := Color.WHITE
	if x < -55.0 and z > -65.0 and z < 85.0:
		tint = Color(0.82, 0.96, 0.88)
	elif x > 205.0 and z > -110.0 and z < 120.0:
		tint = Color(1.0, 0.91, 0.73)
	elif x < -105.0 and z < -90.0:
		tint = Color(0.82, 0.92, 0.80)
	elif z > 175.0:
		tint = Color(0.86, 0.94, 0.98)
	var exposed_rock := clampf((height - 12.0) / 19.0, 0.0, 0.62)
	tint = tint.lerp(Color(0.92, 0.95, 0.98), exposed_rock)
	if height < 0.5 and x < -55.0 and z > -65.0 and z < 85.0:
		tint = tint.lerp(Color(0.72, 0.86, 0.82), clampf((0.5 - height) * 0.32, 0.0, 0.38))
	return tint

func _build_ground():
	# The existing 4 m terrain grid is divided on exact 512 m world-sector
	# boundaries. All four sectors stay loaded for the current compact island;
	# this is sector ownership groundwork, not runtime streaming yet.
	var nx := 256
	var nz := 192
	var x_min := -510.0
	var x_max := 510.0
	var z_min := -390.0
	var z_max := 390.0
	var dx := (x_max - x_min) / float(nx)
	var dz := (z_max - z_min) / float(nz)
	# Mesh triangles duplicate their vertices, and each finite-difference normal
	# evaluates four expensive analytic heights. Cache the unchanged grid heights
	# and normals once so surface construction and collision share the same exact
	# samples. The off-grid 0.5 m normal derivative is intentionally unchanged.
	var terrain_grid_width := nx + 1
	var terrain_grid_depth := nz + 1
	var terrain_height_samples := PackedFloat32Array()
	terrain_height_samples.resize(terrain_grid_width * terrain_grid_depth)
	var terrain_normal_samples := PackedVector3Array()
	terrain_normal_samples.resize(terrain_grid_width * terrain_grid_depth)
	for sample_z in range(terrain_grid_depth):
		var sample_world_z := z_min + float(sample_z) * dz
		for sample_x in range(terrain_grid_width):
			var sample_world_x := x_min + float(sample_x) * dx
			var sample_index := sample_z * terrain_grid_width + sample_x
			terrain_height_samples[sample_index] = _terrain_height(sample_world_x, sample_world_z)
			terrain_normal_samples[sample_index] = _terrain_normal_at(sample_world_x, sample_world_z)
	# Broader, calmer tiling lets the low-poly terrain and biome vertex tints read
	# at gameplay distance instead of dissolving into a fine-grain noise field.
	var terrain_material := _texture_mat("res://textures/valdris_ashsoil.png", Color(1.14, 1.06, 0.92), 2.0)
	streamed_terrain_material = terrain_material
	terrain_material.vertex_color_use_as_albedo = true
	# Preserve the triangulated terrain from disappearing on renderer/driver
	# combinations that disagree with procedural mesh front-face winding.
	terrain_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var sector_cells_x := nx / 2
	var sector_cells_z := nz / 2
	for sector_z in range(2):
		for sector_x in range(2):
			var cell_start_x := sector_x * sector_cells_x
			var cell_start_z := sector_z * sector_cells_z
			var sector_id := WorldSectorCatalog.sector_id("eld_mainland", sector_x - 1, sector_z - 1)
			var sector := Node3D.new()
			sector.name = "TerrainSector_" + sector_id.replace("/", "_")
			sector.set_meta("sector_id", sector_id)
			sector.set_meta("region_owner", "eld_mainland")
			add_child(sector)

			var terrain_tool := SurfaceTool.new()
			terrain_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
			for iz in range(cell_start_z, cell_start_z + sector_cells_z):
				for ix in range(cell_start_x, cell_start_x + sector_cells_x):
					var x0 := x_min + float(ix) * dx
					var x1 := x_min + float(ix + 1) * dx
					var z0 := z_min + float(iz) * dz
					var z1 := z_min + float(iz + 1) * dz
					var a := Vector2(x0, z0)
					var b := Vector2(x1, z0)
					var c := Vector2(x1, z1)
					var d := Vector2(x0, z1)
					if _island_edge_factor(a.x, a.y) > 1.0 or _island_edge_factor(b.x, b.y) > 1.0 or _island_edge_factor(c.x, c.y) > 1.0 or _island_edge_factor(d.x, d.y) > 1.0:
						continue
					var index_a := iz * terrain_grid_width + ix
					var index_b := index_a + 1
					var index_c := (iz + 1) * terrain_grid_width + ix + 1
					var index_d := index_a + terrain_grid_width
					var va := Vector3(a.x, terrain_height_samples[index_a], a.y)
					var vb := Vector3(b.x, terrain_height_samples[index_b], b.y)
					var vc := Vector3(c.x, terrain_height_samples[index_c], c.y)
					var vd := Vector3(d.x, terrain_height_samples[index_d], d.y)
					var vertex_positions: Array[Vector3] = [va, vd, vb, vb, vd, vc]
					var vertex_indices: Array[int] = [index_a, index_d, index_b, index_b, index_d, index_c]
					for vertex_i in range(vertex_positions.size()):
						var point := vertex_positions[vertex_i]
						terrain_tool.set_color(_terrain_surface_tint(point.x, point.z, point.y))
						terrain_tool.set_uv(Vector2(point.x / 18.0, point.z / 18.0))
						terrain_tool.set_normal(terrain_normal_samples[vertex_indices[vertex_i]])
						terrain_tool.add_vertex(point)
			var terrain := MeshInstance3D.new()
			terrain.name = "TerrainMesh"
			terrain.mesh = terrain_tool.commit()
			terrain.material_override = terrain_material
			sector.add_child(terrain)

			# Sector-sized heightfields make future unload/reload local and bounded.
			var terrain_body := StaticBody3D.new()
			terrain_body.name = "TerrainCollision"
			terrain_body.collision_layer = 1
			terrain_body.collision_mask = 1
			var terrain_collision := CollisionShape3D.new()
			terrain_collision.name = "TerrainHeightfieldShape"
			var terrain_shape := HeightMapShape3D.new()
			terrain_shape.map_width = sector_cells_x + 1
			terrain_shape.map_depth = sector_cells_z + 1
			var terrain_heights := PackedFloat32Array()
			terrain_heights.resize((sector_cells_x + 1) * (sector_cells_z + 1))
			for local_z in range(sector_cells_z + 1):
				var sample_z := z_min + float(cell_start_z + local_z) * dz
				for local_x in range(sector_cells_x + 1):
					var sample_x := x_min + float(cell_start_x + local_x) * dx
					var sample_index := (cell_start_z + local_z) * terrain_grid_width + cell_start_x + local_x
					var sample_height := terrain_height_samples[sample_index]
					if _island_edge_factor(sample_x, sample_z) > 1.0:
						sample_height = -14.0
					terrain_heights[local_z * (sector_cells_x + 1) + local_x] = sample_height
			terrain_shape.map_data = terrain_heights
			terrain_collision.scale = Vector3(dx, 1.0, dz)
			terrain_collision.position = Vector3(
				x_min + (float(cell_start_x) + float(sector_cells_x) * 0.5) * dx,
				0.0,
				z_min + (float(cell_start_z) + float(sector_cells_z) * 0.5) * dz
			)
			terrain_collision.shape = terrain_shape
			terrain_body.add_child(terrain_collision)
			sector.add_child(terrain_body)

	# v80 safety floor: retain a simple, broad collision surface beneath the
	# island. The detailed concave terrain remains the primary walkable surface;
	# this catches players if a terrain triangle is missing or a collision mesh
	# fails to cook on a particular graphics/physics driver.
	var safety_floor := StaticBody3D.new()
	safety_floor.name = "WorldSafetyFloor"
	safety_floor.collision_layer = 1
	safety_floor.collision_mask = 1
	safety_floor.position = Vector3(0.0, -80.0, 0.0)
	var safety_collision := CollisionShape3D.new()
	var safety_shape := BoxShape3D.new()
	safety_shape.size = Vector3(1080.0, 1.0, 820.0)
	safety_collision.shape = safety_shape
	safety_floor.add_child(safety_collision)
	add_child(safety_floor)

	# A small authored starting apron guarantees an obvious, level first step
	# even if the terrain mesh is still importing/cooking on a slower machine.
	var start_apron := StaticBody3D.new()
	start_apron.name = "ValdrisStartingApron"
	start_apron.position = Vector3(0.0, -0.12, 15.0)
	var apron_collision := CollisionShape3D.new()
	var apron_shape := BoxShape3D.new()
	apron_shape.size = Vector3(34.0, 0.24, 30.0)
	apron_collision.shape = apron_shape
	start_apron.add_child(apron_collision)
	add_child(start_apron)
	var apron_visual := MeshInstance3D.new()
	apron_visual.name = "StartingApronVisual"
	var apron_tool := SurfaceTool.new()
	apron_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var apron_a := Vector3(-17.0, 0.012, 0.0)
	var apron_b := Vector3(17.0, 0.012, 0.0)
	var apron_c := Vector3(17.0, 0.012, 30.0)
	var apron_d := Vector3(-17.0, 0.012, 30.0)
	for point in [apron_a, apron_d, apron_b, apron_b, apron_d, apron_c]:
		apron_tool.set_uv(Vector2(point.x / 18.0, point.z / 18.0))
		apron_tool.add_vertex(point)
	apron_tool.generate_normals()
	apron_visual.mesh = apron_tool.commit()
	var apron_material := _texture_mat("res://textures/valdris_ashsoil.png", Color(1.12, 1.04, 0.90), 1.0)
	apron_material.uv1_scale = Vector3(2.0, 2.0, 1.0)
	apron_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	apron_visual.material_override = apron_material
	add_child(apron_visual)

	# Deep-water plane is intentionally much larger than the island.
	var ocean := MeshInstance3D.new()
	ocean.name = "SurroundingSea"
	var ocean_mesh := PlaneMesh.new()
	ocean_mesh.size = Vector2(1800.0, 1500.0)
	ocean.mesh = ocean_mesh
	ocean.position = Vector3(0.0, -3.2, 0.0)
	var ocean_mat := ShaderMaterial.new()
	var ocean_shader := Shader.new()
	ocean_shader.code = """
	shader_type spatial;
	render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
	uniform vec3 deep_tone : source_color = vec3(0.025, 0.075, 0.105);
	uniform vec3 reflected_sky : source_color = vec3(0.10, 0.18, 0.21);
	void fragment() {
		float swell = sin(UV.x * 48.0 + TIME * 0.28) * sin(UV.y * 39.0 - TIME * 0.21);
		float glint = smoothstep(0.91, 0.995, sin(UV.x * 137.0 + UV.y * 103.0 + TIME * 0.14));
		ALBEDO = mix(deep_tone, reflected_sky, 0.18 + swell * 0.035) + reflected_sky * glint * 0.035;
		ROUGHNESS = 0.28;
		METALLIC = 0.12;
		SPECULAR = 0.42;
	}
	"""
	ocean_mat.shader = ocean_shader
	ocean.material_override = ocean_mat
	add_child(ocean)

	# A broken, rocky littoral rim makes the coastline visible from ground level.
	var coast_rng := RandomNumberGenerator.new()
	coast_rng.seed = 32031
	for i in range(330):
		var angle := TAU * float(i) / 330.0
		# Keep each rim stone on the land side of the coast mask. The former
		# jitter extended some stones beyond the heightfield island, leaving them
		# visibly suspended above the sea plane.
		var radius_jitter := coast_rng.randf_range(0.965, 0.995)
		var coast_scale := 0.86 + 0.075 * sin(angle * 3.0 + 0.6) + 0.045 * sin(angle * 7.0 - 0.9) + 0.025 * cos(angle * 11.0)
		var px := cos(angle) * 430.0 * coast_scale * radius_jitter
		var pz := sin(angle) * 330.0 * coast_scale * radius_jitter
		var rock := MeshInstance3D.new()
		var rock_mesh := PrismMesh.new()
		rock_mesh.size = Vector3(coast_rng.randf_range(2.0, 5.0), coast_rng.randf_range(1.2, 3.8), coast_rng.randf_range(2.0, 5.0))
		rock.mesh = rock_mesh
		rock.position = Vector3(px, _terrain_height(px, pz) - 0.25, pz)
		rock.rotation.y = angle + coast_rng.randf_range(-0.5, 0.5)
		rock.material_override = _mat(Color(0.20, 0.23, 0.22))
		rock.add_to_group("terrain_coast_rocks")
		rock.set_meta("sampled_ground_y", _terrain_height(px, pz))
		add_child(rock)

func _build_village():
	var house_colors = [Color(0.42,0.30,0.22), Color(0.34,0.29,0.25), Color(0.48,0.38,0.27), Color(0.38,0.34,0.29)]
	var house_positions: Array[Vector3] = [
		Vector3(-24,0,-27), Vector3(23,0,-24), Vector3(-20,0,-16), Vector3(21,0,-13),
		Vector3(-23,0,-5), Vector3(24,0,1), Vector3(-21,0,9), Vector3(22,0,18)
	]
	var house_sizes: Array[Vector3] = [
		Vector3(8.5,4.8,7.2), Vector3(7.2,4.4,6.4), Vector3(8.0,5.2,7.8), Vector3(7.0,4.1,6.2),
		Vector3(8.8,4.5,7.0), Vector3(7.4,5.1,8.0), Vector3(7.8,4.2,6.5), Vector3(8.4,4.9,7.4)
	]
	var house_angles := [0.16, -0.11, -0.22, 0.08, 0.12, -0.19, -0.07, 0.23]
	for i in range(8):
		var x: float = house_positions[i].x
		var z: float = house_positions[i].z
		var house_size: Vector3 = house_sizes[i]
		var h = Node3D.new()
		h.position = Vector3(x,0,z)
		h.rotation.y = house_angles[i]
		add_child(h)
		var style_index := i % 4
		h.set_meta("architecture_style", style_index)
		var house_tint: Color = house_colors[i % house_colors.size()]
		var house_body = _box(h, Vector3(house_size.x,house_size.y,house_size.z), Vector3(0,house_size.y * 0.5,0), house_tint)
		house_body.material_override = _texture_mat("res://textures/plaster_ashen.png", house_tint.lightened(0.22), 2.0)
		var roof = MeshInstance3D.new()
		var prism := PrismMesh.new()
		prism.size = Vector3(house_size.x + 1.3, 2.5 if style_index != 1 else 3.3, house_size.z + 1.1)
		if style_index == 2:
			var flat_cap := BoxMesh.new()
			flat_cap.size = Vector3(house_size.x + 1.4, 0.72, house_size.z + 1.35)
			roof.mesh = flat_cap
			roof.position = Vector3(0,house_size.y + 0.48,0)
		else:
			if style_index == 3:
				prism.size = Vector3(house_size.z + 1.3,1.9,house_size.x + 1.4)
			roof.mesh = prism
			roof.position = Vector3(0,house_size.y + (1.1 if style_index != 1 else 1.4),0)
			roof.rotation.y = PI * 0.5 if style_index == 3 else 0.0
		roof.material_override = _texture_mat("res://textures/roof_shingle.png", [Color(0.37,0.28,0.23), Color(0.30,0.31,0.30), Color(0.43,0.34,0.25), Color(0.27,0.29,0.29)][style_index], 2.0)
		h.add_child(roof)
		var front_z: float = -house_size.z * 0.5 - 0.08
		var front_door = _box(h, Vector3(1.5,2.7,0.15), Vector3(0,1.35,front_z), Color(0.16,0.10,0.07), false)
		front_door.material_override = _texture_mat("res://textures/timber_dark.png", Color(0.78,0.66,0.54), 1.0)
		# Timber framing, shuttered windows and a chimney give each house a silhouette.
		for side in [-1.0, 1.0]:
			var timber = _box(h, Vector3(0.16,house_size.y - 0.2,0.18), Vector3(side * (house_size.x * 0.5 - 0.28),house_size.y * 0.5,front_z + 0.02), Color(0.19,0.12,0.08), false)
			timber.material_override = _texture_mat("res://textures/timber_dark.png", Color(0.9,0.84,0.74), 1.0)
		_box(h, Vector3(1.15,1.0,0.12), Vector3(-house_size.x * 0.27,house_size.y * 0.54,front_z - 0.03), Color(0.10,0.16,0.19), false)
		_box(h, Vector3(0.10,1.15,0.08), Vector3(-house_size.x * 0.27,house_size.y * 0.54,front_z - 0.11), Color(0.24,0.16,0.10), false)
		_box(h, Vector3(1.25,0.12,0.08), Vector3(-house_size.x * 0.27,house_size.y * 0.54,front_z - 0.11), Color(0.24,0.16,0.10), false)
		var chimney := _box(h, Vector3(0.9,2.0,0.9), Vector3(house_size.x * 0.30,house_size.y + 1.0,house_size.z * 0.24), Color(0.25,0.22,0.19), false)
		if style_index == 2:
			chimney.material_override = _texture_mat("res://textures/dungeon_stone.png", Color(0.74,0.69,0.61), 1.0)
		if style_index != 2:
			_v84_add_architectural_finish(h, house_size, front_z)
		else:
			_box(h, Vector3(house_size.x + 0.24,0.42,house_size.z + 0.24), Vector3(0,0.21,0), Color(0.30,0.28,0.25), false)
		_add_settlement_house_variant(h, house_size, style_index, house_tint)
		_v130_add_valdris_architecture(h, house_size, style_index, house_tint)
	# well landmark
	_box(self, Vector3(3,1.1,3), Vector3(0,0.55,-8), Color(0.35,0.36,0.34))
	_box(self, Vector3(0.3,4,0.3), Vector3(-1.4,2.5,-8), Color(0.22,0.15,0.10))
	_box(self, Vector3(0.3,4,0.3), Vector3(1.4,2.5,-8), Color(0.22,0.15,0.10))
	_box(self, Vector3(3.5,0.25,0.4), Vector3(0,4.5,-8), Color(0.18,0.12,0.09))
	_build_valdris_mill_road()
	_make_npc("Mira", Vector3(3,0,-8), Color(0.55,0.20,0.18), "Mira: You took your time. Something is calling from the old mill. The village has begun forgetting people while they are still alive.")
	_make_npc("Tomas", Vector3(-8,0,8), Color(0.20,0.35,0.55), "Tomas: Keep your sword close. The woods have gone quiet.")
	_make_npc("Elowen", Vector3(8,0,5), Color(0.42,0.58,0.40), "Sister Elowen: The Heartfire does not burn wood. It burns what we remember.")
	_make_npc("Bram", Vector3(-13,0,-13), Color(0.52,0.43,0.28), "Bram: I mend what the ash leaves behind. Most days, that is not much.")
	_make_npc("Nessa", Vector3(13,0,13), Color(0.48,0.32,0.52), "Nessa: My mother says the bell rang once for every name the Crown stole.")
	_make_interactable("Village Noticeboard", Vector3(-5,0,1), "noticeboard", "A weather-worn board. Someone has pinned a note beneath a strip of black cloth.")
	_make_interactable("Ashen Memorial", Vector3(7,0,-14), "memorial", "Names have been scratched from the memorial. One line remains: REMEMBER THE UNCOUNTED.")
	_make_interactable("Wayfarer Shrine", Vector3(22,0,-5), "shrine", "A small shrine to travelers. Its candle gutters, though there is no wind.")
	_make_interactable("Old Bell", Vector3(-23,0,18), "bell", "A cracked bronze bell hangs from a leaning frame.")
	_make_interactable("Cellar Hatch", Vector3(15,0,-25), "cellar", "A cellar hatch is sealed with a royal wax mark. The wax is cold to the touch.")
	_make_interactable("West Lantern", Vector3(-18,0,4), "lantern", "A dead lantern hangs over a name scratched into the post.")
	_make_interactable("Road Lantern", Vector3(24,0,27), "lantern", "A dead lantern leans toward the eastern road.")
	_make_interactable("Mill Lantern", Vector3(-10,0,32), "lantern", "A dead lantern stands beside the mill path.")
	_make_interactable("Broken Cart", Vector3(10,0,19), "inspect", "A cart wheel is split. The mud beneath it holds two sets of footprints: one set ends abruptly.")
	_make_interactable("Mourner's Grave", Vector3(-19,0,-13), "grave", "A small grave has no name, only a child's wooden horse left in the grass.")
	_make_interactable("Mill Shift Sliver", Vector3(-6,0,29), "tomas_memory_clue", "A split rota board has two columns: shift and call. The names have been planed away more carefully than the wood around them.")
	_make_interactable("Caller’s Clapper Shim", Vector3(6,0,39), "tomas_memory_clue", "A copper shim is worn smooth by a thumb. Two short grooves sit beside a half-erased mark that could be an I, or a toolmaker's notch.")
	_make_interactable("Two-Note Cup", Vector3(-9,0,41), "tomas_memory_clue", "A chipped cup has been mended with mill wire. Beneath the handle, someone scratched Iven? The question mark is older than the cut.")
	_make_interactable("Mill Caller Stone", Vector3(10,0,30), "tomas_memory_marker", "A small work-yard stone remembers the hands that kept the mill running.")	
	var mill_clue_record := get_node_or_null("Mill Shift Sliver") as Area3D
	var mill_clue_shim := get_node_or_null("Caller’s Clapper Shim") as Area3D
	var mill_clue_cup := get_node_or_null("Two-Note Cup") as Area3D
	if mill_clue_record != null: mill_clue_record.set_meta("tomas_clue_id", "rota")
	if mill_clue_shim != null: mill_clue_shim.set_meta("tomas_clue_id", "shim")
	if mill_clue_cup != null: mill_clue_cup.set_meta("tomas_clue_id", "cup")
	_make_lantern(Vector3(-18,2.4,4))
	_make_lantern(Vector3(24,2.4,27))
	_make_lantern(Vector3(-10,2.4,32))
	_refresh_lantern_states()
	_make_pickup("MemoryFragment_Well", Vector3(-4,0.2,-11), "memory_shard")
	_make_pickup("MemoryFragment_Road", Vector3(20,0.2,22), "memory_shard")
	_make_pickup("MemoryFragment_Mill", Vector3(-7,0.2,37), "memory_shard")
	_make_tree(Vector3(-10,0,-20))
	_make_tree(Vector3(12,0,-22))
	_make_tree(Vector3(-25,0,4))
	_make_tree(Vector3(26,0,15))
	_make_tree(Vector3(10,0,29))
	# Valdris mill: keep its doorway open to the enterable room behind the shell.
	var mill_wall_material := _texture_mat("res://textures/plaster_ashen.png", Color(0.66, 0.53, 0.37), 1.5)
	for side in [-1.0,1.0]:
		var mill_side := _box(self, Vector3(0.5,7,7), Vector3(side * 3.75,3.5,34), Color(0.28,0.24,0.19), true)
		mill_side.material_override = mill_wall_material
		var mill_front := _box(self, Vector3(3.1,7,0.5), Vector3(side * 2.45,3.5,30.75), Color(0.28,0.24,0.19), true)
		mill_front.material_override = mill_wall_material
	var mill_back := _box(self, Vector3(8,7,0.5), Vector3(0,3.5,37.5), Color(0.28,0.24,0.19), true)
	mill_back.material_override = mill_wall_material
	var mill_door_lintel := _box(self, Vector3(1.9,1.4,0.5), Vector3(0,6.3,30.75), Color(0.28,0.24,0.19), true)
	mill_door_lintel.material_override = mill_wall_material
	var mill_cap := _box(self, Vector3(9,0.5,8), Vector3(0,7.2,34), Color(0.17,0.12,0.10), true)
	mill_cap.material_override = _texture_mat("res://textures/timber_dark.png", Color(0.85, 0.73, 0.57), 1.0)
	var mill_roof := MeshInstance3D.new()
	var mill_gable := PrismMesh.new()
	mill_gable.size = Vector3(9.8, 3.0, 8.8)
	mill_roof.mesh = mill_gable
	mill_roof.position = Vector3(0, 8.45, 34)
	mill_roof.material_override = _texture_mat("res://textures/roof_shingle.png", Color(0.25, 0.18, 0.13), 1.4)
	add_child(mill_roof)
	for side in [-1.0, 1.0]:
		_box(self, Vector3(0.34,7.1,0.34), Vector3(side * 3.55,3.55,30.42), Color(0.20,0.13,0.08), false)
		_box(self, Vector3(0.34,7.1,0.34), Vector3(side * 3.55,3.55,37.58), Color(0.20,0.13,0.08), false)
		var mill_brace := _box(self, Vector3(4.2,0.22,0.18), Vector3(side * 1.65,5.1,30.30), Color(0.20,0.13,0.08), false)
		mill_brace.rotation.z = -side * 0.78
	var mill_wheel := Node3D.new()
	mill_wheel.name = "ValdrisMillWaterwheel"
	mill_wheel.position = Vector3(4.35,3.1,34)
	mill_wheel.rotation.y = PI * 0.5
	add_child(mill_wheel)
	var wheel_ring := MeshInstance3D.new()
	var wheel_mesh := TorusMesh.new()
	wheel_mesh.inner_radius = 2.05
	wheel_mesh.outer_radius = 2.30
	wheel_ring.mesh = wheel_mesh
	wheel_ring.material_override = _texture_mat("res://textures/timber_dark.png", Color(0.80,0.61,0.39), 1.0)
	mill_wheel.add_child(wheel_ring)
	for spoke in range(8):
		var angle := TAU * float(spoke) / 8.0
		var beam := _box(mill_wheel, Vector3(4.35,0.13,0.14), Vector3(cos(angle) * 1.02, sin(angle) * 1.02, 0), Color(0.23,0.15,0.09), false)
		beam.rotation.z = angle
	var wheel_hub := MeshInstance3D.new()
	var hub_mesh := CylinderMesh.new()
	hub_mesh.top_radius = 0.42
	hub_mesh.bottom_radius = 0.42
	hub_mesh.height = 0.72
	wheel_hub.mesh = hub_mesh
	wheel_hub.rotation_degrees.x = 90
	wheel_hub.material_override = _mat(Color(0.29,0.20,0.12))
	mill_wheel.add_child(wheel_hub)
	_make_npc("Hollowborn", Vector3(4,0,27), Color(0.25,0.58,0.63), "The Hollowborn whispers your name...", true)
	_make_npc("Memory Seal", Vector3(-3,0,27), Color(0.78,0.57,0.22), "A memory seal hangs in the mill. Its surface shows a crown beneath falling ash.")
	_make_pickup("HealthPotion_Well", Vector3(-3, 0.15, -5), "health_potion")
	_make_pickup("AetherVial_Tomas", Vector3(-7, 0.15, 10), "mana_vial")
	_make_pickup("Millwarden_Blade", Vector3(5, 0.2, 31), "iron_sword")
	_make_pickup("Ashguard_Mantle", Vector3(-5, 0.2, 31), "ashguard")
	_refresh_tomas_memory_marker()


func _build_valdris_mill_road() -> void:
	var road := Node3D.new()
	road.name = "ValdrisMillRoad"
	road.set_meta("route_id", "valdris_mill_road")
	add_child(road)
	var route_points: Array[Vector2] = [
		Vector2(0.0,-14.0), Vector2(0.0,-8.0), Vector2(0.0,-2.0),
		Vector2(0.0,5.0), Vector2(0.3,12.0), Vector2(0.65,19.0),
		Vector2(0.45,25.0), Vector2(0.0,30.0)
	]
	var centers: Array[Vector2] = []
	var route_distances: Array[float] = []
	var accumulated_distance := 0.0
	for segment_index in range(route_points.size() - 1):
		var start := route_points[segment_index]
		var finish := route_points[segment_index + 1]
		var segment_length := start.distance_to(finish)
		var subdivisions := maxi(1, ceili(segment_length / 2.0))
		for subdivision in range(subdivisions):
			var weight := float(subdivision) / float(subdivisions)
			centers.append(start.lerp(finish, weight))
			route_distances.append(accumulated_distance + segment_length * weight)
		accumulated_distance += segment_length
	centers.append(route_points.back())
	route_distances.append(accumulated_distance)

	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half_width := 1.8
	for index in range(centers.size() - 1):
		var before := centers[maxi(0, index - 1)]
		var after := centers[mini(centers.size() - 1, index + 1)]
		var forward := (after - before).normalized()
		var side := Vector2(-forward.y, forward.x).normalized()
		var left_a := centers[index] + side * half_width
		var right_a := centers[index] - side * half_width
		var left_b := centers[index + 1] + side * half_width
		var right_b := centers[index + 1] - side * half_width
		var a_left := Vector3(left_a.x, _terrain_height(left_a.x, left_a.y) + 0.045, left_a.y)
		var a_right := Vector3(right_a.x, _terrain_height(right_a.x, right_a.y) + 0.045, right_a.y)
		var b_left := Vector3(left_b.x, _terrain_height(left_b.x, left_b.y) + 0.045, left_b.y)
		var b_right := Vector3(right_b.x, _terrain_height(right_b.x, right_b.y) + 0.045, right_b.y)
		var uv_a := route_distances[index] / 3.0
		var uv_b := route_distances[index + 1] / 3.0
		_valdris_road_vertex(surface, a_left, Vector2(uv_a, 0.0))
		_valdris_road_vertex(surface, b_left, Vector2(uv_b, 0.0))
		_valdris_road_vertex(surface, a_right, Vector2(uv_a, 1.0))
		_valdris_road_vertex(surface, a_right, Vector2(uv_a, 1.0))
		_valdris_road_vertex(surface, b_left, Vector2(uv_b, 0.0))
		_valdris_road_vertex(surface, b_right, Vector2(uv_b, 1.0))
	var path_surface := MeshInstance3D.new()
	path_surface.name = "PathSurface"
	path_surface.mesh = surface.commit()
	path_surface.set_meta("route_id", "valdris_mill_road")
	var path_material := _texture_mat("res://textures/earth_path.png", Color(0.82,0.70,0.54), 1.0)
	path_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	path_surface.material_override = path_material
	road.add_child(path_surface)

	var marker_base := _box(self, Vector3(1.25,0.68,0.9), Vector3(-3.1,_terrain_height(-3.1,13.5) + 0.34,13.5), _texture_mat("res://textures/dungeon_stone.png", Color(0.64,0.57,0.43), 1.0), false)
	marker_base.name = "ValdrisMillRoadMarker"
	var marker_post := _box(self, Vector3(0.18,1.6,0.18), Vector3(-3.1,_terrain_height(-3.1,13.5) + 1.48,13.5), _texture_mat("res://textures/timber_dark.png", Color(0.77,0.64,0.45), 1.0), false)
	marker_post.name = "ValdrisMillRoadMarkerPost"
	var marker_board := _box(self, Vector3(1.9,0.62,0.14), Vector3(-3.1,_terrain_height(-3.1,13.5) + 2.02,13.5), _texture_mat("res://textures/timber_dark.png", Color(0.59,0.39,0.23), 1.0), false)
	marker_board.name = "ValdrisMillRoadMarkerBoard"
	var marker_text := Label3D.new()
	marker_text.name = "ValdrisMillRoadMarkerText"
	marker_text.text = "MILL ROAD"
	marker_text.position = Vector3(-3.1,_terrain_height(-3.1,13.5) + 2.04,13.40)
	marker_text.font_size = 18
	marker_text.outline_size = 5
	marker_text.modulate = Color(0.96,0.84,0.63)
	add_child(marker_text)

func _valdris_road_vertex(surface: SurfaceTool, position: Vector3, uv: Vector2) -> void:
	surface.set_normal(Vector3.UP)
	surface.set_uv(uv)
	surface.add_vertex(position)


func _v130_triangle_panel(parent: Node3D, width: float, bottom_y: float, peak_y: float, depth: float, tint: Color, side_axis := false) -> void:
	# Flat, double-sided gable infill. This is visual-only and shares the house
	# roof line so the small settlement silhouettes read clearly at street scale.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var low_left: Vector3
	var low_right: Vector3
	var peak: Vector3
	if side_axis:
		low_left = Vector3(depth, bottom_y, -width * 0.5)
		low_right = Vector3(depth, bottom_y, width * 0.5)
		peak = Vector3(depth, peak_y, 0)
	else:
		low_left = Vector3(-width * 0.5, bottom_y, depth)
		low_right = Vector3(width * 0.5, bottom_y, depth)
		peak = Vector3(0, peak_y, depth)
	for point in [low_left, peak, low_right]:
		surface.set_uv(Vector2(point.x, point.y))
		surface.add_vertex(point)
	surface.generate_normals()
	var panel := MeshInstance3D.new()
	panel.name = "GableInfill"
	panel.mesh = surface.commit()
	var material := _mat(tint)
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.roughness = 0.94
	panel.material_override = material
	parent.add_child(panel)


func _v130_add_valdris_architecture(house: Node3D, size: Vector3, style: int, wall_tint: Color) -> void:
	var timber := _texture_mat("res://textures/timber_dark.png", Color(0.82, 0.68, 0.49), 1.0)
	var stone := _texture_mat("res://textures/dungeon_stone.png", Color(0.72, 0.67, 0.57), 1.2)
	var front_z := -size.z * 0.5 - 0.15
	# A continuous ash-stone sill and a deep framed entrance anchor each cottage.
	_box(house, Vector3(size.x + 0.42, 0.34, size.z + 0.42), Vector3(0, 0.17, 0), stone, false)
	for side in [-1.0, 1.0]:
		_box(house, Vector3(0.22, 2.55, 0.24), Vector3(side * 0.94, 1.28, front_z - 0.10), timber, false)
	_box(house, Vector3(2.15, 0.23, 0.28), Vector3(0, 2.48, front_z - 0.10), timber, false)
	_box(house, Vector3(2.35, 0.14, 0.62), Vector3(0, 2.64, front_z - 0.38), timber, false)
	# Recessed blue-black glazing with amber crossbars gives the row a lived-in face.
	for side in [-1.0, 1.0]:
		var wx: float = float(side) * size.x * 0.29
		var reveal := _box(house, Vector3(1.34, 1.48, 0.15), Vector3(wx, size.y * 0.56, front_z - 0.06), Color(0.10, 0.13, 0.14), false)
		reveal.material_override = _mat(Color(0.10, 0.13, 0.14), 0.54)
		var pane_mat := StandardMaterial3D.new()
		pane_mat.albedo_color = Color(0.46, 0.29, 0.13)
		pane_mat.roughness = 0.34
		pane_mat.emission_enabled = true
		pane_mat.emission = Color(0.30, 0.13, 0.035)
		_box(house, Vector3(0.98, 1.14, 0.055), Vector3(wx, size.y * 0.56, front_z - 0.16), pane_mat, false)
		_box(house, Vector3(0.10, 1.22, 0.11), Vector3(wx, size.y * 0.56, front_z - 0.22), timber, false)
		_box(house, Vector3(1.1, 0.10, 0.11), Vector3(wx, size.y * 0.56, front_z - 0.22), timber, false)
		for shutter_side in [-1.0, 1.0]:
			var shutter := _box(house, Vector3(0.23, 1.18, 0.11), Vector3(wx + shutter_side * 0.72, size.y * 0.56, front_z - 0.16), Color(0.21, 0.14, 0.085), false)
			shutter.material_override = timber
	# Steeper cottages show a plastered triangular gable and visible carpentry.
	if style == 0 or style == 1:
		var peak_y := size.y + (2.78 if style == 1 else 2.16)
		var gable_depth := -size.z * 0.5 - 0.69
		_v130_triangle_panel(house, size.x + 0.86, size.y + 0.02, peak_y, gable_depth, wall_tint.lightened(0.20))
		var half_span := (size.x + 0.54) * 0.5
		var rise := peak_y - (size.y + 0.05)
		var brace_len := sqrt(half_span * half_span + rise * rise)
		var brace_angle := atan2(rise, half_span)
		for side in [-1.0, 1.0]:
			var verge := _box(house, Vector3(brace_len, 0.17, 0.14), Vector3(side * half_span * 0.5, size.y + rise * 0.5, gable_depth - 0.06), timber, false)
			verge.rotation.z = -side * brace_angle
			var gable_post := _box(house, Vector3(0.15, rise * 0.64, 0.15), Vector3(side * half_span * 0.38, size.y + rise * 0.34, gable_depth - 0.07), timber, false)
			gable_post.rotation.z = side * 0.52
		_box(house, Vector3(0.18, rise * 0.72, 0.16), Vector3(0, size.y + rise * 0.43, gable_depth - 0.08), timber, false)
		var attic := CylinderMesh.new()
		attic.top_radius = 0.24
		attic.bottom_radius = 0.24
		attic.height = 0.08
		var vent := MeshInstance3D.new()
		vent.name = "GableAtticVent"
		vent.mesh = attic
		vent.position = Vector3(0, size.y + rise * 0.72, gable_depth - 0.10)
		vent.rotation_degrees.x = 90
		vent.material_override = _mat(Color(0.12, 0.15, 0.14))
		house.add_child(vent)
	elif style == 3:
		# Cross-gable roofs turn the end walls toward the side lanes.
		for side in [-1.0, 1.0]:
			_v130_triangle_panel(house, size.z + 0.62, size.y + 0.02, size.y + 1.68, side * (size.x * 0.5 + 0.70), wall_tint.lightened(0.15), true)
	else:
		# Flat cap becomes a purposeful public-room parapet with corner finials.
		_box(house, Vector3(size.x + 0.48, 0.30, 0.18), Vector3(0, size.y + 0.36, front_z - 0.20), timber, false)
		for side in [-1.0, 1.0]:
			var finial := _box(house, Vector3(0.26, 0.58, 0.26), Vector3(side * (size.x * 0.5 - 0.15), size.y + 0.49, front_z - 0.20), Color(0.45, 0.32, 0.20), false)
			finial.rotation.z = side * -0.16
	# A small iron ring and visible hinge marks finish the door without blocking it.
	for side in [-1.0, 1.0]:
		_box(house, Vector3(0.08, 1.75, 0.06), Vector3(side * 0.47, 1.0, front_z - 0.22), Color(0.15, 0.12, 0.09), false)
	var ring := MeshInstance3D.new()
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 0.045
	ring_mesh.outer_radius = 0.065
	ring.mesh = ring_mesh
	ring.position = Vector3(0.24, 1.02, front_z - 0.24)
	ring.rotation_degrees.x = 90
	ring.material_override = _mat(Color(0.61, 0.43, 0.20), 0.42)
	house.add_child(ring)


func _v130_add_greyfen_house_architecture(house: Node3D, size: Vector3, wall_tint: Color, style: int) -> void:
	var reed := _mat(Color(0.49, 0.49, 0.32))
	reed.roughness = 1.0
	var dark_wood := _texture_mat("res://textures/timber_dark.png", Color(0.57, 0.58, 0.46), 1.1)
	var front_z := -size.z * 0.5 - 0.34
	# Four heavy feet lift the mossy sill visually above Greyfen's flood line.
	for x_side in [-1.0, 1.0]:
		for z_side in [-1.0, 1.0]:
			var pile := _box(house, Vector3(0.28, 1.02, 0.28), Vector3(x_side * (size.x * 0.5 - 0.30), 0.24, z_side * (size.z * 0.5 - 0.30)), Color(0.24, 0.20, 0.14), false)
			pile.material_override = dark_wood
		_box(house, Vector3(size.x + 0.40, 0.20, size.z + 0.40), Vector3(0, 0.50, 0), Color(0.31, 0.34, 0.28), false)
	# Reed roof-ribs run from ridge to the low eaves; the varied spacing reads as thatch.
	if style != 2:
		var roof_peak := size.y + (2.72 if style == 1 else (1.72 if style == 3 else 2.05))
		for side in [-1.0, 1.0]:
			for rib in range(4):
				var t := 0.25 + float(rib) * 0.17
				var x: float = float(side) * size.x * t
				var y: float = lerpf(roof_peak, size.y + 0.40, t)
				var thatch := _box(house, Vector3(0.095, 0.055, size.z + 1.0), Vector3(x, y, 0), Color(0.51 + 0.025 * float(rib % 2), 0.48 + 0.025 * float(rib % 2), 0.31), false)
				thatch.material_override = reed
				thatch.rotation.z = -float(side) * 0.025
		# Deep reed-bundle eaves and a ridge pole sharpen the marsh profile.
		for z_side in [-1.0, 1.0]:
			var eave := _box(house, Vector3(size.x + 1.15, 0.20, 0.25), Vector3(0, size.y + 0.16, z_side * (size.z * 0.5 + 0.43)), Color(0.35, 0.35, 0.22), false)
			eave.material_override = reed
		var ridge := _box(house, Vector3(0.30, 0.23, size.z + 1.1), Vector3(0, roof_peak + 0.06, 0), Color(0.40, 0.39, 0.25), false)
		ridge.material_override = reed
	# A dry landing and net hooks make each house feel built for the wet boardwalk.
	var landing := _box(house, Vector3(2.7, 0.20, 1.35), Vector3(0, 0.28, front_z - 0.78), Color(0.29, 0.24, 0.16), false)
	landing.material_override = dark_wood
	for side in [-1.0, 1.0]:
		_box(house, Vector3(0.18, 1.15, 0.18), Vector3(side * 1.10, 0.67, front_z - 0.84), dark_wood, false)
		var hook := _box(house, Vector3(0.62, 0.10, 0.10), Vector3(side * (size.x * 0.34), 2.35, front_z - 0.09), Color(0.18, 0.20, 0.18), false)
		hook.rotation.z = side * 0.22
	# The old pale/green surface is kept on the shell; local sill trim ties it to the wetland.
	_box(house, Vector3(size.x + 0.12, 0.18, 0.16), Vector3(0, 0.70, -size.z * 0.5 - 0.14), Color(0.35, 0.39, 0.31), false)
	if wall_tint.r > 0.38:
		_box(house, Vector3(0.34, 0.46, 0.26), Vector3(size.x * 0.5 + 0.22, 0.24, size.z * 0.2), Color(0.42, 0.38, 0.27), false)


func _v130_add_cinderwatch_house_architecture(house: Node3D, size: Vector3, wall_tint: Color, style: int) -> void:
	var iron := _texture_mat("res://textures/iron_aged.png", Color(0.82, 0.74, 0.63), 1.0)
	var ember := StandardMaterial3D.new()
	ember.albedo_color = Color(0.56, 0.20, 0.075)
	ember.roughness = 0.38
	ember.emission_enabled = true
	ember.emission = Color(0.20, 0.045, 0.01)
	var front_z := -size.z * 0.5 - 0.30
	# Broad iron straps and visible rivets make the mine settlement's frame read as repaired steel.
	for y in [0.68, size.y - 0.42]:
		var strap := _box(house, Vector3(size.x + 0.22, 0.18, 0.17), Vector3(0, y, front_z), Color(0.20, 0.19, 0.18), false)
		strap.material_override = iron
	for side in [-1.0, 1.0]:
		var post := _box(house, Vector3(0.18, size.y + 0.18, 0.18), Vector3(side * (size.x * 0.5 - 0.20), size.y * 0.5, front_z), Color(0.22, 0.19, 0.17), false)
		post.material_override = iron
		for rivet_y in [0.82, size.y - 0.56]:
			var rivet := MeshInstance3D.new()
			var rivet_mesh := SphereMesh.new()
			rivet_mesh.radius = 0.075
			rivet_mesh.height = 0.12
			rivet.mesh = rivet_mesh
			rivet.position = Vector3(side * (size.x * 0.5 - 0.20), rivet_y, front_z - 0.105)
			rivet.material_override = _mat(Color(0.67, 0.35, 0.17), 0.42)
			house.add_child(rivet)
	# Narrow furnace-glass panes and a flue cap break the flat shop fronts.
	for side in [-1.0, 1.0]:
		var wx: float = float(side) * size.x * 0.29
		var glow := _box(house, Vector3(0.54, 0.86, 0.055), Vector3(wx, size.y * 0.58, front_z - 0.10), ember, false)
		glow.material_override = ember
		for mullion in [-0.18, 0.18]:
			_box(house, Vector3(0.07, 0.92, 0.12), Vector3(wx + mullion, size.y * 0.58, front_z - 0.16), iron, false)
	var vent := CylinderMesh.new()
	vent.top_radius = 0.18
	vent.bottom_radius = 0.29
	vent.height = 1.45
	var vent_stack := MeshInstance3D.new()
	vent_stack.name = "CinderwatchRoofVent"
	vent_stack.mesh = vent
	vent_stack.position = Vector3(-size.x * 0.30, size.y + 1.82, size.z * 0.20)
	vent_stack.material_override = _texture_mat("res://textures/dungeon_iron.png", Color(0.70, 0.37, 0.24), 0.8)
	house.add_child(vent_stack)
	var cap := _box(house, Vector3(0.76, 0.13, 0.76), vent_stack.position + Vector3(0, 0.78, 0), Color(0.17, 0.16, 0.15), false)
	cap.material_override = iron
	if style == 1 or style == 3:
		# The taller gable styles receive a thin heat-vent mark in the attic face.
		_box(house, Vector3(0.62, 0.12, 0.16), Vector3(0, size.y + 1.52, front_z - 0.11), ember, false)
	if wall_tint.r < 0.36:
		_box(house, Vector3(size.x + 0.42, 0.22, size.z + 0.42), Vector3(0, 0.11, 0), Color(0.22, 0.21, 0.20), false)

func _build_frontier_towns():
	# Curved road ribbons follow the terrain and branch toward the distant regions.
	_build_road_route([Vector3(0,0,0), Vector3(-24,0,10), Vector3(-50,0,23), Vector3(-78,0,30), Vector3(-108,0,20), Vector3(-137,0,0)], 5.0)
	_build_road_route([Vector3(0,0,0), Vector3(28,0,-6), Vector3(54,0,-18), Vector3(82,0,-22), Vector3(110,0,-8), Vector3(137,0,3)], 5.0)
	_build_road_route([Vector3(0,0,-8), Vector3(5,0,-28), Vector3(13,0,-49), Vector3(22,0,-69), Vector3(8,0,-91), Vector3(-5,0,-116)], 3.6)
	_build_greyfen()
	_build_cinderwatch()
	_build_regional_terrain()
	_build_blackpine_wilds()
	_build_roadside_discoveries()
	_build_world_landmarks()
	_build_ground_details()

func _build_road_route(points: Array, width: float) -> void:
	var road_material := _texture_mat("res://textures/cobblestone.png", Color(0.82, 0.79, 0.72), 2.8)
	for i in range(points.size() - 1):
		var a: Vector3 = points[i]
		var b: Vector3 = points[i + 1]
		var delta := b - a
		var length := Vector2(delta.x, delta.z).length()
		var midpoint := (a + b) * 0.5
		midpoint.y = (_terrain_height(a.x, a.z) + _terrain_height(b.x, b.z)) * 0.5 + 0.035
		var segment := _box(self, Vector3(width, 0.11, length + 0.8), midpoint, Color(0.28, 0.25, 0.20), false)
		segment.add_to_group("travel_roads")
		segment.rotation.y = atan2(delta.x, delta.z)
		segment.material_override = road_material

func _grounded_box(size: Vector3, pos: Vector3, material_or_color: Variant) -> MeshInstance3D:
	# Decorative props authored against a flat y=0 floor floated above the
	# shaped terrain in Westreach, Sunmere, High Crown, and Southwatch. Keep the
	# hand-authored local height, then anchor the prop to the sampled surface.
	var grounded_position := pos
	grounded_position.y += _terrain_height(pos.x, pos.z)
	var mesh := _box(self, size, grounded_position, material_or_color, false)
	mesh.add_to_group("terrain_grounded_dressing")
	mesh.set_meta("sampled_ground_y", _terrain_height(pos.x, pos.z))
	return mesh

func _grounded_mesh(mesh: MeshInstance3D, pos: Vector3, material: Material) -> MeshInstance3D:
	var grounded_position := pos
	grounded_position.y += _terrain_height(pos.x, pos.z)
	mesh.position = grounded_position
	mesh.material_override = material
	mesh.add_to_group("terrain_grounded_dressing")
	mesh.set_meta("sampled_ground_y", _terrain_height(pos.x, pos.z))
	add_child(mesh)
	return mesh

func _grounded_tide_pool(center_x: float, center_z: float, radius_x: float, radius_z: float) -> MeshInstance3D:
	# Follow the coast's actual height profile and use an irregular outline so
	# shallow pools read as water pockets rather than raised rectangular slabs.
	const SEGMENTS := 16
	var pool_tool := SurfaceTool.new()
	pool_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var center := Vector3(center_x, _terrain_height(center_x, center_z) + 0.035, center_z)
	for i in range(SEGMENTS):
		var angle_a := TAU * float(i) / float(SEGMENTS)
		var angle_b := TAU * float(i + 1) / float(SEGMENTS)
		var radius_a := 0.86 + 0.14 * sin(float(i) * 4.13 + center_x)
		var radius_b := 0.86 + 0.14 * sin(float(i + 1) * 4.13 + center_x)
		var point_a := Vector3(center_x + cos(angle_a) * radius_x * radius_a, 0.0, center_z + sin(angle_a) * radius_z * radius_a)
		var point_b := Vector3(center_x + cos(angle_b) * radius_x * radius_b, 0.0, center_z + sin(angle_b) * radius_z * radius_b)
		point_a.y = _terrain_height(point_a.x, point_a.z) + 0.035
		point_b.y = _terrain_height(point_b.x, point_b.z) + 0.035
		# Reverse the perimeter order so the generated face normal points upward.
		pool_tool.add_vertex(center)
		pool_tool.add_vertex(point_b)
		pool_tool.add_vertex(point_a)
	pool_tool.generate_normals()
	var pool := MeshInstance3D.new()
	pool.name = "CoastalTidePool"
	pool.mesh = pool_tool.commit()
	var water_material := _mat(Color(0.12, 0.22, 0.25), 0.22)
	water_material.metallic = 0.12
	pool.material_override = water_material
	pool.add_to_group("terrain_grounded_dressing")
	pool.add_to_group("terrain_tide_pools")
	pool.set_meta("sampled_ground_y", _terrain_height(center_x, center_z))
	add_child(pool)
	return pool

func _build_settlement_dressing() -> void:
	# A deliberately curated pass of street furniture and trade clutter.
	# Props are non-colliding meshes; only the large landmarks keep physics shapes.
	var wood := _texture_mat("res://textures/timber_dark.png", Color(0.86,0.72,0.56), 1.2)
	var iron := _texture_mat("res://textures/iron_aged.png", Color(0.95,0.95,0.95), 1.0)
	var canvas := _mat(Color(0.48, 0.38, 0.25))
	var stone := _mat(Color(0.31, 0.30, 0.27))
	# Valdris: market stall, stacked crates, water trough and hitching rail.
	_grounded_box(Vector3(4.8,0.18,2.4), Vector3(-8,1.45,-1), wood)
	for x in [-2.0, 2.0]:
		_grounded_box(Vector3(0.16,2.8,0.16), Vector3(-8 + x,1.4,-1), wood)
	_grounded_box(Vector3(5.2,0.12,2.8), Vector3(-8,2.95,-1), canvas)
	for i in range(3):
		var crate := _grounded_box(Vector3(0.85,0.82,0.82), Vector3(11.0 + float(i % 2) * 0.95,0.42,7.0 + float(i) * 0.82), Color(0.29,0.20,0.12))
		crate.material_override = wood
		_box(self, Vector3(0.92,0.08,0.08), crate.position + Vector3(0,0.08,-0.43), Color(0.42,0.30,0.18), false)
	_grounded_box(Vector3(3.2,0.48,1.0), Vector3(5,0.24,17), stone)
	for x in [-1.25, 1.25]:
		_grounded_box(Vector3(0.14,1.1,0.14), Vector3(18 + x,0.55,10), wood)
	_grounded_box(Vector3(2.8,0.12,0.14), Vector3(18,0.95,10), wood)
	# Greyfen: mooring posts, drying poles and reed bundles.
	for i in range(6):
		var px := -106.0 + float(i) * 2.1
		_grounded_box(Vector3(0.22,1.4,0.22), Vector3(px,0.7,15), wood)
		if i < 5:
			_grounded_box(Vector3(0.12,0.10,2.8), Vector3(px + 1.05,1.2,15), wood)
	for i in range(4):
		var reed_bundle := MeshInstance3D.new()
		var reed_mesh := CylinderMesh.new()
		reed_mesh.top_radius = 0.20
		reed_mesh.bottom_radius = 0.32
		reed_mesh.height = 0.85
		reed_bundle.mesh = reed_mesh
		reed_bundle.position = Vector3(-66 + float(i) * 1.1,0.42,17)
		reed_bundle.position.y += _terrain_height(reed_bundle.position.x, reed_bundle.position.z)
		reed_bundle.rotation.z = 0.9
		reed_bundle.material_override = _mat(Color(0.43,0.42,0.25))
		reed_bundle.add_to_group("terrain_grounded_dressing")
		reed_bundle.set_meta("sampled_ground_y", _terrain_height(reed_bundle.position.x, reed_bundle.position.z))
		add_child(reed_bundle)
	# Cinderwatch: ore carts, railings and anvil/workbench cluster.
	_grounded_box(Vector3(3.8,0.28,1.7), Vector3(104,0.52,-8), wood)
	for x in [-1.5, 1.5]:
		var wheel := MeshInstance3D.new()
		var wheel_mesh := TorusMesh.new()
		wheel_mesh.inner_radius = 0.34
		wheel_mesh.outer_radius = 0.48
		wheel.mesh = wheel_mesh
		wheel.position = Vector3(104 + x,0.48,-8.9)
		wheel.position.y += _terrain_height(wheel.position.x, wheel.position.z)
		wheel.rotation_degrees.x = 90
		wheel.material_override = iron
		wheel.add_to_group("terrain_grounded_dressing")
		wheel.set_meta("sampled_ground_y", _terrain_height(wheel.position.x, wheel.position.z))
		add_child(wheel)
	_grounded_box(Vector3(1.3,0.9,0.9), Vector3(77,0.45,15), wood)
	_grounded_box(Vector3(1.5,0.16,1.0), Vector3(77,0.98,15), iron)
	for x in [73.0, 75.0, 77.0, 79.0]:
		_grounded_box(Vector3(0.12,1.1,0.12), Vector3(x,0.55,23), iron)
	_grounded_box(Vector3(7.0,0.12,0.12), Vector3(76,1.0,23), iron)
	# Hand-built signposts mark the trade route and settlement entrances.
	for entry in [{"p":Vector3(-48,0,0),"t":Color(0.40,0.48,0.40)}, {"p":Vector3(48,0,0),"t":Color(0.62,0.34,0.22)}]:
		var p: Vector3 = entry["p"]
		_grounded_box(Vector3(0.24,3.4,0.24), p + Vector3(0,1.7,0), wood)
		_grounded_box(Vector3(2.2,0.62,0.16), p + Vector3(0,2.65,-0.06), entry["t"])
		_grounded_box(Vector3(0.12,0.76,0.20), p + Vector3(0,2.65,-0.16), Color(0.18,0.13,0.09))



func _build_v73_regional_kits() -> void:
	# v73: low-cost regional prop language. Each cluster is deliberately sparse
	# near roads and denser at the edges, preserving sightlines and PS2-era scale.
	var bark := _mat(Color(0.20, 0.14, 0.10))
	var pine := _mat(Color(0.09, 0.17, 0.13))
	var frost := _mat(Color(0.55, 0.60, 0.64), 0.82)
	var salt := _mat(Color(0.63, 0.62, 0.54), 0.78)
	var ember := _mat(Color(0.42, 0.19, 0.11), 0.62)
	var reed_mat := _mat(Color(0.39, 0.43, 0.25))
	var wood := _texture_mat("res://textures/timber_dark.png", Color(0.86, 0.74, 0.58), 1.5)

	# Westreach coast: ship ribs, salt-worn bollards and tide pools.
	for i in range(5):
		var x := -322.0 + float(i) * 8.0
		var z := 8.0 + float(i % 2) * 5.0
		_grounded_box(Vector3(0.38, 2.1 + float(i % 3) * 0.35, 0.38), Vector3(x, 1.0, z), wood)
		_grounded_box(Vector3(2.8, 0.16, 0.18), Vector3(x + 1.2, 2.0, z), wood)
	for i in range(4):
		_grounded_tide_pool(-315.0 + float(i) * 7.0, 25.0 + float(i % 2) * 4.0, 2.5, 1.5)

	# Sunmere: harvest racks, scarecrows and dry-stone field markers.
	for i in range(4):
		var x := 300.0 + float(i) * 7.0
		_grounded_box(Vector3(0.18, 2.4, 0.18), Vector3(x, 1.2, -80.0), wood)
		_grounded_box(Vector3(1.35, 0.14, 0.14), Vector3(x, 1.95, -80.0), wood)
		_grounded_box(Vector3(0.10, 0.8, 0.10), Vector3(x, 2.15, -80.0), Color(0.49, 0.38, 0.24))
		_grounded_box(Vector3(1.5, 0.32, 0.5), Vector3(x, 0.18, -73.0), salt)

	# High Crown: wind-carved standing stones and snow caps along the pass.
	for i in range(7):
		var x := -32.0 + float(i) * 10.0
		var z := -286.0 - float(i % 3) * 5.0
		var stone := _grounded_box(Vector3(1.0 + float(i % 2) * 0.5, 3.4 + float(i % 3), 0.8), Vector3(x, 1.8, z), frost)
		stone.rotation.z = -0.08 if i % 2 == 0 else 0.06
		_grounded_box(Vector3(1.2, 0.24, 0.95), Vector3(x, 3.65 + float(i % 3) * 0.5, z), salt)

	# Southwatch: weather-beaten signal poles, rope coils and reef markers.
	for i in range(6):
		var x := 88.0 + float(i) * 5.0
		_grounded_box(Vector3(0.20, 3.0, 0.20), Vector3(x, 1.5, 282.0), wood)
		_grounded_box(Vector3(0.95, 0.12, 0.12), Vector3(x + 0.42, 2.65, 282.0), Color(0.42, 0.34, 0.23))
		var ring := MeshInstance3D.new()
		var ring_mesh := TorusMesh.new()
		ring_mesh.inner_radius = 0.28
		ring_mesh.outer_radius = 0.38
		ring.mesh = ring_mesh
		ring.position = Vector3(x, 0.38 + _terrain_height(x, 285.0), 285.0)
		ring.rotation_degrees.x = 90.0
		ring.material_override = wood
		ring.add_to_group("terrain_grounded_dressing")
		ring.set_meta("sampled_ground_y", _terrain_height(x, 285.0))
		add_child(ring)

	# Blackpine understory: fallen trunks and low boulder clusters off the trail.
	for i in range(8):
		var x := -58.0 + float((i * 19) % 112)
		var z := -68.0 - float((i * 7) % 17)
		var trunk := _grounded_box(Vector3(4.2 + float(i % 3), 0.42, 0.48), Vector3(x, 0.34, z), bark)
		trunk.rotation.z = 0.10 * float((i % 3) - 1)
		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = 1.25 + float(i % 2) * 0.45
		crown_mesh.height = 1.8
		crown.mesh = crown_mesh
		_grounded_mesh(crown, Vector3(x + 2.4, 0.75, z + 1.4), pine)

	# Cinderwatch: slag heaps, ore markers and abandoned quarry braces.
	for i in range(6):
		var x := 119.0 + float(i % 2) * 5.0
		var z := -48.0 + float(i) * 8.0
		var slag := MeshInstance3D.new()
		var slag_mesh := SphereMesh.new()
		slag_mesh.radius = 1.0
		slag_mesh.height = 1.0
		slag.mesh = slag_mesh
		slag.scale = Vector3(2.2, 0.65 + float(i % 2) * 0.25, 1.5)
		_grounded_mesh(slag, Vector3(x, 0.38, z), ember)
		_grounded_box(Vector3(0.18, 2.8, 0.18), Vector3(x + 2.2, 1.4, z), bark)
		_grounded_box(Vector3(2.6, 0.16, 0.16), Vector3(x + 2.2, 2.45, z), bark)

	# Greyfen: more varied reed islands and half-submerged boundary stakes.
	for i in range(28):
		var x := -124.0 + float((i * 13) % 62)
		var z := -34.0 + float((i * 17) % 70)
		var height := 1.0 + float(i % 4) * 0.42
		var reed := _grounded_box(Vector3(0.075, height, 0.075), Vector3(x, height * 0.5 - 0.12, z), reed_mat)
		reed.rotation.z = 0.07 * float((i % 3) - 1)
		if i % 7 == 0:
			_grounded_box(Vector3(0.22, 1.15, 0.22), Vector3(x + 1.1, 0.48, z + 0.6), bark)

	# Regional dressing also adds visual cues without introducing new save state.
	# These meshes intentionally have no collision; main paths and buildings retain it.
	_grounded_box(Vector3(2.8, 0.22, 1.5), Vector3(-292.0, 0.12, 22.0), salt)
	_grounded_box(Vector3(2.4, 0.18, 1.2), Vector3(314.0, 0.12, -92.0), salt)
	_grounded_box(Vector3(3.0, 0.20, 1.4), Vector3(25.0, 0.12, -292.0), frost)
	_v130_integrate_regional_mechanisms()


func _build_world_landmarks() -> void:
	# The King's Span: a high pass landmark that visually explains the northern ridge.
	var bridge_stone := _mat(Color(0.30, 0.29, 0.27))
	var bridge_wood := _texture_mat("res://textures/timber_dark.png", Color(0.78, 0.67, 0.53), 1.4)
	var bridge_y := _terrain_height(0.0, -83.0) + 2.0
	for side in [-1.0, 1.0]:
		_box(self, Vector3(1.8, 5.2, 2.0), Vector3(side * 5.0, bridge_y - 2.0, -83.0), Color(0.29, 0.28, 0.26), true).material_override = bridge_stone
		_box(self, Vector3(0.65, 2.5, 0.65), Vector3(side * 5.0, bridge_y + 1.7, -83.0), Color(0.20, 0.15, 0.10), true).material_override = bridge_wood
	for i in range(12):
		# The Span is an authored raised route, not set dressing: give every deck
		# section collision so the player and NPCs can cross it without falling
		# through to the lower terrain.
		var plank := _box(self, Vector3(9.4, 0.22, 1.05), Vector3(0.0, bridge_y + 0.45, -89.0 + float(i) * 1.05), Color(0.34, 0.25, 0.17), true)
		plank.material_override = bridge_wood
	_box(self, Vector3(10.2, 0.28, 0.28), Vector3(0.0, bridge_y + 1.05, -83.0), Color(0.20, 0.14, 0.09), true).material_override = bridge_wood
	_make_interactable("The King's Span", Vector3(0, bridge_y, -83), "inspect", "The old royal bridge crosses a cut in the northern ridge. Its stones bear the names of soldiers who were ordered to seal the valley. Every name has been crossed out from the youngest upward.")

	# Coastward chapel ruins and a remote traveller's camp create reasons to leave the road.
	var chapel_pos := Vector3(-137.0, _terrain_height(-137.0, -57.0), -57.0)
	_box(self, Vector3(9.0, 0.7, 7.0), chapel_pos + Vector3(0, 0.35, 0), Color(0.27, 0.27, 0.25), false)
	for side in [-1.0, 1.0]:
		_box(self, Vector3(0.8, 5.0, 0.8), chapel_pos + Vector3(side * 3.6, 2.8, -2.5), Color(0.31, 0.30, 0.27), false)
	_box(self, Vector3(8.0, 0.65, 0.8), chapel_pos + Vector3(0, 5.2, -2.5), Color(0.30, 0.29, 0.27), false)
	_make_interactable("Chapel of Unspoken Names", Vector3(-137,0,-57), "inspect", "The chapel has no altar, only a wall of shallow niches. Each niche is empty except one, which holds a child's tooth wrapped in a royal census ribbon.")

	var camp_pos := Vector3(137.0, _terrain_height(137.0, 70.0), 70.0)
	_box(self, Vector3(4.2, 0.15, 3.4), camp_pos + Vector3(0, 0.08, 0), Color(0.22, 0.16, 0.11), false)
	_box(self, Vector3(0.12, 2.0, 0.12), camp_pos + Vector3(-1.4, 1.0, -0.8), Color(0.18, 0.12, 0.08), false)
	_box(self, Vector3(0.12, 2.0, 0.12), camp_pos + Vector3(1.4, 1.0, -0.8), Color(0.18, 0.12, 0.08), false)
	_box(self, Vector3(3.0, 0.12, 2.0), camp_pos + Vector3(0, 1.8, -0.8), Color(0.35, 0.27, 0.18), false)
	_make_interactable("Far-Road Camp", Vector3(137,0,70), "inspect", "A traveler's camp has been abandoned in haste. The map pinned beneath a knife marks a road beyond the island's eastern cliffs, then ends in a black circle labelled THE CROWN'S FIRST DOOR.")

func _build_ground_details():
	# Batched low-poly ground cover: a few MultiMesh draws instead of hundreds
	# of individual nodes, keeping the richer landscape friendly to modest PCs.
	var regions: Array[Dictionary] = [
		{"center": Vector3(0.0, 0.0, 0.0), "span": Vector2(48.0, 52.0), "count": 150, "color": Color(0.25, 0.31, 0.20)},
		{"center": Vector3(-91.0, 0.0, 2.0), "span": Vector2(28.0, 30.0), "count": 105, "color": Color(0.28, 0.34, 0.25)},
		{"center": Vector3(82.0, 0.0, 2.0), "span": Vector2(27.0, 27.0), "count": 105, "color": Color(0.35, 0.29, 0.22)}
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = 28014
	for region: Dictionary in regions:
		var blade_mesh := BoxMesh.new()
		blade_mesh.size = Vector3(0.10, 0.48, 0.075)
		var material := StandardMaterial3D.new()
		material.albedo_color = region["color"]
		material.roughness = 1.0
		blade_mesh.material = material
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = blade_mesh
		var count: int = int(region["count"])
		multi.instance_count = count
		var center: Vector3 = region["center"]
		var span: Vector2 = region["span"]
		for i in range(count):
			var x := center.x + rng.randf_range(-span.x, span.x)
			var z := center.z + rng.randf_range(-span.y, span.y)
			var yaw_angle := rng.randf_range(0.0, TAU)
			var scale_factor := rng.randf_range(0.55, 1.35)
			var basis := Basis(Vector3.UP, yaw_angle).scaled(Vector3(scale_factor, scale_factor, scale_factor))
			multi.set_instance_transform(i, Transform3D(basis, Vector3(x, _terrain_height(x, z) + 0.23 * scale_factor, z)))
		var cover := MultiMeshInstance3D.new()
		cover.name = "GroundCover_" + str(regions.find(region))
		cover.multimesh = multi
		add_child(cover)

func _build_roadside_discoveries():
	# Lightweight landmarks and optional lore make the trade road feel lived-in.
	# Abandoned pilgrim camp.
	_box(self, Vector3(3.8,0.16,3.0), Vector3(-27,0.08,13), Color(0.24,0.18,0.12), false)
	_box(self, Vector3(0.14,2.1,0.14), Vector3(-28.2,1.0,12.4), Color(0.20,0.14,0.09), false)
	_box(self, Vector3(0.14,2.1,0.14), Vector3(-25.8,1.0,12.4), Color(0.20,0.14,0.09), false)
	_box(self, Vector3(3.0,0.12,2.3), Vector3(-27,1.0,12.4), Color(0.35,0.25,0.18), false)
	_make_interactable("Pilgrim's Last Fire", Vector3(-27,0,13), "inspect", "A cold ring of stones surrounds blackened prayer slips. One is folded around a child's wooden crown. Its final line reads: If the bells call, do not answer with your name.")

	# Ruined toll post, a reminder of the old Crown road tax.
	_box(self, Vector3(0.35,3.8,0.35), Vector3(31,1.9,-13), Color(0.20,0.15,0.10), false)
	_box(self, Vector3(7.5,0.3,0.35), Vector3(33,3.4,-13), Color(0.22,0.16,0.10), false)
	_box(self, Vector3(2.4,0.18,1.4), Vector3(35,-0.02,-13), Color(0.29,0.26,0.20), false)
	_make_interactable("Old Crown Toll", Vector3(33,0,-13), "inspect", "The toll post bears generations of knife marks. Beneath the royal seal someone carved: The road was free before the Crown learned to count us. A list of names has been scratched away.")

	# Cairn landmark with a small optional lore fragment.
	for i in range(4):
		var stone := MeshInstance3D.new()
		var stone_mesh := SphereMesh.new()
		stone_mesh.radius = 0.55 - float(i) * 0.07
		stone_mesh.height = 0.45
		stone.mesh = stone_mesh
		stone.position = Vector3(46.0, 0.22 + float(i) * 0.38, 15.0)
		stone.material_override = _mat(Color(0.30 + float(i) * 0.025, 0.31 + float(i) * 0.02, 0.29), 1.0)
		add_child(stone)
	_make_interactable("Roadside Cairn", Vector3(46,0,15), "inspect", "A cairn of river stones has been rebuilt many times. The newest stone carries a fresh mark: a crown split down the middle. Someone has left a copper button beneath it.")

func _build_blackpine_wilds():
	# Compact northern woodland, built from cheap primitive meshes.
	var pine_mat := _mat(Color(0.10, 0.18, 0.14))
	var bark_mat := _mat(Color(0.20, 0.14, 0.10))
	for i in range(18):
		var x := -42.0 + float((i * 17) % 83)
		var z := -43.0 - float((i * 11) % 23)
		var trunk := _box(self, Vector3(0.65, 5.0 + float(i % 3), 0.65), Vector3(x, 2.2, z), Color(0.20, 0.14, 0.10), false)
		trunk.material_override = bark_mat
		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = 2.5 + float(i % 3) * 0.35
		crown_mesh.height = 5.0 + float(i % 2)
		crown.mesh = crown_mesh
		crown.position = Vector3(x, 5.8, z)
		crown.material_override = pine_mat
		add_child(crown)
	# Landmark silhouettes make the northern edge worth exploring.
	_box(self, Vector3(4.8, 0.35, 4.8), Vector3(-28, 0.18, -54), Color(0.27,0.25,0.21), false)
	_box(self, Vector3(0.45, 5.8, 0.45), Vector3(-30, 2.9, -54), Color(0.19,0.13,0.09), false)
	_box(self, Vector3(3.6, 0.35, 0.35), Vector3(-28.4, 5.2, -54), Color(0.19,0.13,0.09), false)
	_box(self, Vector3(3.8, 0.25, 2.8), Vector3(25, 0.15, -48), Color(0.24,0.18,0.12), false)
	for i in range(4):
		_box(self, Vector3(0.22, 1.2, 0.22), Vector3(23.5 + float(i) * 0.9, 0.7, -49), Color(0.22,0.15,0.10), false)
	_make_npc("Sable the Tracker", Vector3(22,0,-44), Color(0.34,0.42,0.31), "Sable: Keep to the old boundary stones. The pines swallow sound, then give it back in a voice you know.")
	_make_npc("Brother Cael", Vector3(-34,0,-49), Color(0.48,0.45,0.36), "Cael: The watch-post was built to warn the valley. Now its bell rings only when nobody is near it.")
	_make_interactable("Blackpine Boundary Stone", Vector3(-8,0,-57), "inspect", "A boundary stone bears three shallow cuts. The lowest is filled with fresh black resin, though no tree nearby has been wounded.")
	_make_interactable("Abandoned Hunter Camp", Vector3(25,0,-48), "inspect", "A cold campfire is ringed by bootprints. One set approaches the fire; none leave it.")
	_make_pickup("Blackpine Memory Shard", Vector3(-28,0.3,-54), "memory_shard")
	_make_pickup("Tracker's Cache", Vector3(30,0.3,-44), "health_potion")
	# A small optional encounter and two quiet lore sites deepen the forest route.
	_make_npc("Ashbound Stalker", Vector3(-17,0,-47), Color(0.25,0.31,0.29), "Ashbound Stalker: The path remembers your footsteps.", true)
	_make_npc("Wailer", Vector3(38,0,-57), Color(0.34,0.43,0.48), "Wailer: Leave the names beneath the roots.", true)
	_make_interactable("Rootbound Shrine", Vector3(-42,0,-48), "shrine", "A shrine has been built around a living root. Three copper coins sit in its hollow. The oldest bears the Veyron crest, worn almost smooth.")
	_make_interactable("The Unmarked Grave", Vector3(7,0,-55), "grave", "No name is carved here. Someone has placed a fresh sprig of greyfen reed on the stone. The soil is warm despite the frost.")
	_make_interactable("Watchpost Signal Rope", Vector3(-28,0,-54), "inspect", "The signal rope has been cut cleanly from above. A strip of blue cloth is caught on the splintered beam; it matches the old royal watch uniform.")
	var watch_beacon := get_node_or_null("Watchpost Signal Rope") as Area3D
	if watch_beacon != null:
		var beacon_lens := MeshInstance3D.new()
		beacon_lens.name = "WatchBeaconLens"
		var lens_mesh := SphereMesh.new()
		lens_mesh.radius = 0.22
		lens_mesh.height = 0.44
		beacon_lens.mesh = lens_mesh
		beacon_lens.position = Vector3(0.0, 4.75, 0.0)
		var lens_material := StandardMaterial3D.new()
		lens_material.albedo_color = Color(0.24, 0.18, 0.10)
		lens_material.emission_enabled = true
		lens_material.emission = Color(0.48, 0.18, 0.06)
		lens_material.emission_energy_multiplier = 0.18
		beacon_lens.material_override = lens_material
		watch_beacon.add_child(beacon_lens)
		var beacon_light := OmniLight3D.new()
		beacon_light.name = "WatchBeaconLight"
		beacon_light.position = Vector3(0.0, 4.75, 0.0)
		beacon_light.light_color = Color(1.0, 0.38, 0.12)
		beacon_light.light_energy = 0.0
		beacon_light.omni_range = 18.0
		watch_beacon.add_child(beacon_light)
	# Three optional memory echoes form a small environmental scavenger story.
	# Their state is stored in world_flags, so existing save files remain compatible.
	_make_interactable("Echo Watchman", Vector3(-31,0,-59), "memory_echo", "A dented watchman's badge lies beneath the fallen post. The metal is warm. A voice says: 'I rang the bell. They told me to stop.'")
	_make_interactable("Echo Root Choir", Vector3(13,0,-61), "memory_echo", "The roots have grown around a child's wooden whistle. When the wind passes through it, three voices hum the same forgotten lullaby.")
	_make_interactable("Echo Bell Hollow", Vector3(42,0,-49), "memory_echo", "A bronze clapper rests in a hollow tree. It bears the same split-crown mark as the roadside cairn. Something beneath the soil answers it.")

func _build_regional_terrain():
	# Greyfen's drowned lowland: broad shallow pools, peat hummocks and reed islands.
	var marsh_mat := _mat(Color(0.16, 0.25, 0.20))
	var peat_mat := _mat(Color(0.24, 0.25, 0.18))
	for i in range(9):
		var hummock := MeshInstance3D.new()
		var mound := SphereMesh.new()
		mound.radius = 1.0
		mound.height = 1.0
		hummock.mesh = mound
		hummock.scale = Vector3(randf_range(3.0, 6.0), randf_range(0.6, 1.3), randf_range(3.0, 5.0))
		hummock.position = Vector3(-110.0 + float(i) * 7.0, -0.35, randf_range(-24.0, 25.0))
		hummock.material_override = peat_mat
		add_child(hummock)
	for i in range(24):
		var reed := _box(self, Vector3(0.07, randf_range(1.1, 2.4), 0.07), Vector3(-115.0 + randf_range(0.0, 55.0), 0.45, randf_range(-28.0, 28.0)), Color(0.39, 0.43, 0.25), false)
		reed.rotation.z = randf_range(-0.12, 0.12)
	# Cinderwatch's eastern escarpment: terraced quarry shelves and a ridge line.
	var cliff_mat := _mat(Color(0.28, 0.23, 0.20))
	for i in range(6):
		var shelf := _box(self, Vector3(15.0 + float(i % 2) * 5.0, 2.2 + float(i % 3) * 1.3, 11.0), Vector3(105.0 + float(i % 2) * 5.0, 1.0 + float(i % 3) * 1.3, -30.0 + float(i) * 11.0), Color(0.31, 0.25, 0.21), false)
		shelf.material_override = cliff_mat
	for i in range(7):
		var ridge := MeshInstance3D.new()
		var peak := PrismMesh.new()
		peak.size = Vector3(randf_range(12.0, 19.0), randf_range(10.0, 20.0), randf_range(13.0, 22.0))
		ridge.mesh = peak
		ridge.position = Vector3(115.0 + randf_range(-5.0, 12.0), peak.size.y * 0.30, -42.0 + float(i) * 14.0)
		ridge.material_override = cliff_mat
		add_child(ridge)
	# Valdris transition country: gentle grassy rises, wind-bent dead trees and stone outcrops.
	var hill_mat := _mat(Color(0.18, 0.25, 0.18))
	for i in range(8):
		var rise := MeshInstance3D.new()
		var shape := SphereMesh.new()
		shape.radius = 1.0
		shape.height = 1.0
		rise.mesh = shape
		rise.scale = Vector3(randf_range(8.0, 13.0), randf_range(2.0, 4.0), randf_range(7.0, 12.0))
		rise.position = Vector3(randf_range(-45.0, 45.0), -0.2, randf_range(-65.0, -43.0))
		rise.material_override = hill_mat
		add_child(rise)

func _build_town_house(center: Vector3, size: Vector3, wall_tint: Color, roof_tint: Color, rotation_y: float = 0.0, style_index: int = 0, regional_style: String = "") -> Node3D:
	# Settlement callers author x/z and leave y at zero; anchor each house to the
	# same sampled surface as the terrain instead of silently placing its floor
	# at world origin on a slope or in the marsh basin.
	center.y = _terrain_height(center.x, center.z)
	var house := Node3D.new()
	house.position = center
	house.rotation.y = rotation_y
	var architecture_style := posmod(style_index, 4)
	house.set_meta("regional_style", regional_style)
	var wall_texture := "plaster_ashen.png"
	if regional_style == "greyfen" or (regional_style.is_empty() and center.x < -48.0 and center.x > -190.0):
		wall_texture = "dungeon_mossstone.png"
	elif regional_style == "cinderwatch" or (regional_style.is_empty() and center.x > 48.0 and center.x < 180.0):
		wall_texture = "dungeon_iron.png"
	house.set_meta("architecture_style", architecture_style)
	house.set_meta("wall_texture", wall_texture)
	add_child(house)
	var body := _box(house, Vector3(size.x, size.y, size.z), Vector3(0,size.y * 0.5,0), wall_tint, true)
	body.material_override = _texture_mat("res://textures/" + wall_texture, wall_tint.lightened(0.18), 1.6)
	# v74: replace the old sealed solid block with a walk-in shell. The front
	# wall is split around a doorway; interior props are low-cost static meshes.
	body.visible = false
	for child in house.get_children():
		if child is StaticBody3D and child.position == Vector3(0, size.y * 0.5, 0):
			child.queue_free()
	var roof := MeshInstance3D.new()
	var roof_mesh: PrimitiveMesh = PrismMesh.new()
	match architecture_style:
		0:
			var gable := PrismMesh.new()
			gable.size = Vector3(size.x + 1.35, 2.5, size.z + 1.2)
			roof_mesh = gable
			roof.position.y = size.y + 1.1
		1:
			var steep_gable := PrismMesh.new()
			steep_gable.size = Vector3(size.x + 1.55, 3.25, size.z + 1.3)
			roof_mesh = steep_gable
			roof.position.y = size.y + 1.38
		2:
			var low_roof := BoxMesh.new()
			low_roof.size = Vector3(size.x + 1.4, 0.72, size.z + 1.35)
			roof_mesh = low_roof
			roof.position.y = size.y + 0.48
			roof.rotation_degrees.z = 2.0
		_:
			var cross_gable := PrismMesh.new()
			cross_gable.size = Vector3(size.z + 1.35, 1.9, size.x + 1.4)
			roof_mesh = cross_gable
			roof.position.y = size.y + 0.94
			roof.rotation.y = PI * 0.5
	roof.mesh = roof_mesh
	var regional_roof := "res://textures/roof_shingle.png"
	var regional_roof_tint := roof_tint
	if regional_style == "greyfen":
		regional_roof = "res://textures/dungeon_wood.png"
		regional_roof_tint = Color(0.68, 0.68, 0.48)
	elif regional_style == "cinderwatch":
		regional_roof_tint = Color(0.64, 0.38, 0.29)
	roof.material_override = _texture_mat(regional_roof, regional_roof_tint, 1.8)
	house.add_child(roof)
	var door_panel := _box(house, Vector3(1.2,2.1,0.12), Vector3(0,1.05,-size.z * 0.5 - 0.07), Color(0.16,0.10,0.07), false)
	door_panel.visible = false
	# This walkable wooden surface must have a collider: otherwise the shell
	# looks like a room while the player falls through to the island terrain.
	var interior_floor := _box(house, Vector3(size.x - 0.35, 0.16, size.z - 0.35), Vector3(0, 0.34, 0), Color(0.24, 0.18, 0.12), true)
	interior_floor.material_override = _texture_mat("res://textures/timber_dark.png", Color(0.74, 0.62, 0.48), 2.0)
	var interior_wall := _texture_mat("res://textures/" + wall_texture, wall_tint.lightened(0.12), 1.55)
	var wall_h := size.y - 0.35
	# Back and side walls; front wall leaves a 1.55m entrance gap.
	_box(house, Vector3(size.x, wall_h, 0.18), Vector3(0, size.y * 0.5, size.z * 0.5 - 0.09), interior_wall, true)
	_box(house, Vector3(0.18, wall_h, size.z), Vector3(-size.x * 0.5 + 0.09, size.y * 0.5, 0), interior_wall, true)
	_box(house, Vector3(0.18, wall_h, size.z), Vector3(size.x * 0.5 - 0.09, size.y * 0.5, 0), interior_wall, true)
	var front_width := (size.x - 1.65) * 0.5
	_box(house, Vector3(front_width, wall_h, 0.18), Vector3(-(1.65 + front_width) * 0.5, size.y * 0.5, -size.z * 0.5 + 0.09), interior_wall, true)
	_box(house, Vector3(front_width, wall_h, 0.18), Vector3((1.65 + front_width) * 0.5, size.y * 0.5, -size.z * 0.5 + 0.09), interior_wall, true)
	# Furnishings: hearth, table, benches, storage and warm practical light.
	_box(house, Vector3(1.25, 0.72, 0.72), Vector3(size.x * 0.27, 0.72, size.z * 0.25), Color(0.22, 0.19, 0.17), false)
	_box(house, Vector3(1.55, 0.14, 1.0), Vector3(-size.x * 0.22, 1.05, 0.10), Color(0.30, 0.20, 0.12), false)
	for bench_side in [-1.0, 1.0]:
		_box(house, Vector3(1.45, 0.42, 0.22), Vector3(-size.x * 0.22, 0.56, bench_side * 0.72), Color(0.22, 0.14, 0.08), false)
	_box(house, Vector3(0.85, 0.72, 0.65), Vector3(-size.x * 0.30, 0.70, size.z * 0.30), Color(0.25, 0.17, 0.11), false)
	for side in [-1.0,1.0]:
		_box(house, Vector3(0.14,size.y - 0.3,0.16), Vector3(side * (size.x * 0.5 - 0.22),size.y * 0.5,-size.z * 0.5 - 0.08), Color(0.20,0.13,0.08), false)
	# Framed windows, sills, eaves and a ridge beam give the simple mesh houses
	# a more deliberate medieval construction language.
	var front_z := -size.z * 0.5 - 0.105
	for side in [-1.0, 1.0]:
		var wx: float = float(side) * size.x * 0.29
		_box(house, Vector3(1.05,1.18,0.10), Vector3(wx,size.y * 0.57,front_z), Color(0.10,0.16,0.19), false)
		_box(house, Vector3(1.20,0.12,0.18), Vector3(wx,size.y * 0.57 - 0.64,front_z - 0.025), Color(0.22,0.15,0.09), false)
		_box(house, Vector3(0.12,1.28,0.12), Vector3(wx - 0.57,size.y * 0.57,front_z - 0.035), Color(0.20,0.13,0.08), false)
		_box(house, Vector3(0.12,1.28,0.12), Vector3(wx + 0.57,size.y * 0.57,front_z - 0.035), Color(0.20,0.13,0.08), false)
		_box(house, Vector3(1.18,0.10,0.12), Vector3(wx,size.y * 0.57,front_z - 0.04), Color(0.20,0.13,0.08), false)
		_box(house, Vector3(0.08,1.12,0.08), Vector3(wx,size.y * 0.57,front_z - 0.085), Color(0.31,0.22,0.14), false)
	_box(house, Vector3(size.x + 0.45,0.18,0.22), Vector3(0,size.y - 0.12,-size.z * 0.5 - 0.05), Color(0.18,0.12,0.08), false)
	_box(house, Vector3(size.x + 0.45,0.18,0.22), Vector3(0,size.y - 0.12,size.z * 0.5 + 0.05), Color(0.18,0.12,0.08), false)
	_box(house, Vector3(0.28,2.7,0.28), Vector3(size.x * 0.31,size.y + 2.1,size.z * 0.22), Color(0.25,0.22,0.19), false)
	_box(house, Vector3(1.55,0.20,0.42), Vector3(0,0.12,-size.z * 0.5 - 0.32), Color(0.30,0.27,0.23), false)
	# v48 settlement architecture pass: stone plinth, exposed timber frame,
	# roof trim, shuttered windows, door hardware and chimney cap.
	var foundation_tint := Color(0.22, 0.21, 0.19)
	_box(house, Vector3(size.x + 0.24, 0.46, size.z + 0.24), Vector3(0, 0.23, 0), foundation_tint, false)
	for x_side in [-1.0, 1.0]:
		_box(house, Vector3(0.20, size.y, 0.20), Vector3(x_side * (size.x * 0.5 - 0.14), size.y * 0.5, -size.z * 0.5 - 0.12), Color(0.18, 0.12, 0.075), false)
		_box(house, Vector3(0.18, size.y, 0.18), Vector3(x_side * (size.x * 0.5 - 0.14), size.y * 0.5, size.z * 0.5 + 0.12), Color(0.18, 0.12, 0.075), false)
		_box(house, Vector3(0.14, size.y - 0.5, 0.12), Vector3(x_side * (size.x * 0.22), size.y * 0.5, -size.z * 0.5 - 0.13), Color(0.22, 0.15, 0.09), false)
	_box(house, Vector3(size.x + 0.35, 0.18, 0.22), Vector3(0, size.y - 0.32, -size.z * 0.5 - 0.15), Color(0.17, 0.11, 0.07), false)
	# Door planks, iron straps and a visible ring handle.
	_box(house, Vector3(0.10, 1.85, 0.035), Vector3(-0.36, 1.02, -size.z * 0.5 - 0.16), Color(0.09, 0.065, 0.045), false)
	_box(house, Vector3(0.10, 1.85, 0.035), Vector3(0.36, 1.02, -size.z * 0.5 - 0.16), Color(0.09, 0.065, 0.045), false)
	_box(house, Vector3(0.72, 0.08, 0.04), Vector3(0, 1.42, -size.z * 0.5 - 0.18), Color(0.34, 0.27, 0.18), false)
	var handle := MeshInstance3D.new()
	var handle_mesh := TorusMesh.new()
	handle_mesh.inner_radius = 0.045
	handle_mesh.outer_radius = 0.065
	handle.mesh = handle_mesh
	handle.position = Vector3(0.22, 1.02, -size.z * 0.5 - 0.205)
	handle.rotation_degrees.x = 90
	handle.material_override = _mat(Color(0.58, 0.42, 0.20), 0.38)
	house.add_child(handle)
	# Shutters add depth to the windows instead of flat blue rectangles.
	for side in [-1.0, 1.0]:
		var wx: float = float(side) * size.x * 0.29
		for shutter_side in [-1.0, 1.0]:
			_box(house, Vector3(0.30, 0.92, 0.07), Vector3(wx + shutter_side * 0.69, size.y * 0.57, front_z - 0.08), Color(0.20, 0.13, 0.08), false)
			for slat in range(3):
				_box(house, Vector3(0.25, 0.045, 0.085), Vector3(wx + shutter_side * 0.69, size.y * 0.57 - 0.27 + slat * 0.25, front_z - 0.13), Color(0.34, 0.23, 0.13), false)
	# Chimney with a stone crown and dark flue.
	_box(house, Vector3(0.48, 2.35, 0.52), Vector3(size.x * 0.30, size.y + 1.85, size.z * 0.16), Color(0.25, 0.22, 0.19), false)
	_box(house, Vector3(0.62, 0.18, 0.66), Vector3(size.x * 0.30, size.y + 3.08, size.z * 0.16), Color(0.15, 0.14, 0.13), false)
	if architecture_style != 2:
		_v84_add_architectural_finish(house, size, -size.z * 0.5 - 0.105)
	else:
		_box(house, Vector3(size.x + 0.24,0.42,size.z + 0.24), Vector3(0,0.21,0), Color(0.30,0.28,0.25), false)
	_add_settlement_house_variant(house, size, architecture_style, wall_tint)
	if regional_style == "greyfen":
		_v130_add_greyfen_house_architecture(house, size, wall_tint, architecture_style)
	elif regional_style == "cinderwatch":
		_v130_add_cinderwatch_house_architecture(house, size, wall_tint, architecture_style)
	return house


func _add_settlement_house_variant(house: Node3D, size: Vector3, style_index: int, wall_tint: Color) -> void:
	# Four light-weight families keep the same regional craft language while
	# giving each home a distinct roofline, entrance, and history of use.
	var timber := _texture_mat("res://textures/timber_dark.png", wall_tint.darkened(0.48), 1.0)
	var front_z := -size.z * 0.5 - 0.30
	match posmod(style_index, 4):
		0:
			for side in [-1.0, 1.0]:
				_box(house, Vector3(0.18,2.55,0.18), Vector3(side * 1.65,1.27,front_z - 0.48), timber, false)
			var porch_roof := _box(house, Vector3(4.15,0.18,1.38), Vector3(0,2.72,front_z - 0.46), Color(0.36,0.27,0.18), false)
			porch_roof.material_override = _texture_mat("res://textures/roof_shingle.png", wall_tint.darkened(0.12), 1.2)
			_box(house, Vector3(3.9,0.16,0.18), Vector3(0,1.15,front_z - 0.94), timber, false)
		1:
			var gable_inset := _box(house, Vector3(0.74,0.52,0.08), Vector3(0,size.y + 1.08,front_z - 0.16), Color(0.12,0.15,0.16), false)
			gable_inset.material_override = _mat(Color(0.10,0.13,0.14),0.62)
			for side in [-1.0,1.0]:
				var brace := _box(house, Vector3(1.15,0.15,0.15), Vector3(side * 0.45,size.y + 0.82,front_z - 0.22), timber, false)
				brace.rotation.z = -side * 0.58
		2:
			for side in [-1.0,1.0]:
				_box(house, Vector3(0.14,2.3,0.14), Vector3(side * 1.72,1.16,front_z - 0.52), timber, false)
			var awning := _box(house, Vector3(4.55,0.14,1.35), Vector3(0,2.52,front_z - 0.58), Color(0.42,0.30,0.22), false)
			awning.material_override = _texture_mat("res://textures/timber_dark.png", wall_tint.lightened(0.08), 1.0)
			for stripe in range(5):
				_box(house, Vector3(0.045,0.03,1.20), Vector3(-1.72 + float(stripe) * 0.86,2.60,front_z - 0.59), Color(0.77,0.66,0.49), false)
			var sign_hanger := Node3D.new()
			sign_hanger.name = "ShopSignHanger"
			sign_hanger.position = Vector3(0,1.76,front_z - 1.12)
			sign_hanger.set_meta("wind_phase", fposmod(house.position.x * 0.17 + house.position.z * 0.11, TAU))
			house.add_child(sign_hanger)
			_box(sign_hanger, Vector3(1.18,0.14,0.14), Vector3(0,0.50,0), timber, false)
			_box(sign_hanger, Vector3(0.12,0.76,0.12), Vector3(0,0.12,0), timber, false)
			var sign_board := _box(sign_hanger, Vector3(0.92,0.70,0.12), Vector3(0,-0.37,-0.03), Color(0.27,0.18,0.11), false)
			sign_board.material_override = _texture_mat("res://textures/timber_dark.png", wall_tint.darkened(0.36), 0.9)
			_box(sign_hanger, Vector3(0.34,0.30,0.035), Vector3(0,-0.35,-0.105), Color(0.69,0.50,0.23), false)
			settlement_signs.append(sign_hanger)
		_:
			var annex_width := minf(2.8, size.x * 0.34)
			var annex_height := size.y * 0.53
			var annex_x := size.x * 0.5 + annex_width * 0.36
			var annex := _box(house, Vector3(annex_width,annex_height,size.z * 0.68), Vector3(annex_x,annex_height * 0.5,0.12), wall_tint.darkened(0.08), false)
			var wall_texture := str(house.get_meta("wall_texture", "plaster_ashen.png"))
			annex.material_override = _texture_mat("res://textures/" + wall_texture, wall_tint.darkened(0.06), 1.6)
			var lean_to := _box(house, Vector3(annex_width + 0.42,0.30,size.z * 0.74), Vector3(annex_x,annex_height + 0.16,0.12), Color(0.26,0.20,0.15), false)
			lean_to.material_override = _texture_mat("res://textures/roof_shingle.png", wall_tint.darkened(0.36), 1.4)
			lean_to.rotation.z = -0.10


func _animate_settlement_signs(delta: float) -> void:
	settlement_wind_clock += delta
	for sign_hanger in settlement_signs:
		if not is_instance_valid(sign_hanger):
			continue
		var phase := float(sign_hanger.get_meta("wind_phase", 0.0))
		sign_hanger.rotation.z = sin(settlement_wind_clock * 0.82 + phase) * 0.035
		sign_hanger.rotation.x = cos(settlement_wind_clock * 0.61 + phase) * 0.018


func _v84_add_architectural_finish(parent: Node3D, size: Vector3, front_z: float) -> void:
	# v84 visual-quality pass: layered carpentry, roof silhouette and material depth.
	# These are authored finishing pieces, not extra gameplay collision volumes.
	var timber := _texture_mat("res://textures/timber_dark.png", Color(0.82, 0.72, 0.60), 1.0)
	var stone := _texture_mat("res://textures/dungeon_stone.png", Color(0.72, 0.70, 0.64), 1.0)
	var iron := _mat(Color(0.16, 0.18, 0.19), 0.48)
	var eave_y := size.y + 0.10
	var ridge_y := size.y + 2.04
	# Deep eaves and a ridge cap break the single-piece roof silhouette.
	for z_side in [-1.0, 1.0]:
		var eave := _box(parent, Vector3(size.x + 0.82, 0.22, 0.28), Vector3(0, eave_y, z_side * (size.z * 0.5 + 0.08)), Color(0.20, 0.13, 0.085), false)
		eave.material_override = timber
	var ridge := _box(parent, Vector3(0.24, 0.22, size.z + 0.42), Vector3(0, ridge_y, 0), Color(0.19, 0.12, 0.075), false)
	ridge.material_override = timber
	# Exposed gable rafters are deliberately angled and thick enough to read at gameplay distance.
	var half_width := size.x * 0.5
	var rise := 1.95
	var beam_length := sqrt(half_width * half_width + rise * rise)
	var beam_angle := atan2(rise, half_width)
	for z_side in [-1.0, 1.0]:
		for x_side in [-1.0, 1.0]:
			var rafter := _box(parent, Vector3(beam_length, 0.18, 0.20), Vector3(x_side * half_width * 0.5, size.y + 1.08, z_side * (size.z * 0.5 + 0.12)), Color(0.19, 0.12, 0.075), false)
			rafter.rotation.z = -x_side * beam_angle
			rafter.material_override = timber
	# Stone corner blocks and a dressed threshold visually anchor the timber frame.
	for x_side in [-1.0, 1.0]:
		for y_step in range(2):
			var quoin := _box(parent, Vector3(0.34, 0.34, 0.22), Vector3(x_side * (half_width - 0.18), 0.42 + float(y_step) * 0.62, front_z - 0.055), Color(0.55, 0.53, 0.48), false)
			quoin.material_override = stone
	var lintel := _box(parent, Vector3(1.72, 0.18, 0.24), Vector3(0, 2.16, front_z - 0.10), Color(0.20, 0.13, 0.08), false)
	lintel.material_override = timber
	var threshold := _box(parent, Vector3(1.62, 0.16, 0.46), Vector3(0, 0.12, front_z - 0.18), Color(0.43, 0.41, 0.36), false)
	threshold.material_override = stone
	# Warm, recessed glazing gives occupied homes a lived-in focal point at dusk.
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.46, 0.30, 0.15, 1.0)
	glass.roughness = 0.32
	glass.metallic = 0.08
	glass.emission_enabled = true
	glass.emission = Color(0.34, 0.16, 0.055)
	for x_side in [-1.0, 1.0]:
		var wx: float = float(x_side) * size.x * 0.29
		var pane := _box(parent, Vector3(0.82, 0.90, 0.035), Vector3(wx, size.y * 0.57, front_z - 0.075), Color.WHITE, false)
		pane.material_override = glass
		# A cross-rail and shutter hinge create small-scale visual detail without noisy geometry.
		var crossrail := _box(parent, Vector3(0.88, 0.075, 0.07), Vector3(wx, size.y * 0.57, front_z - 0.13), Color(0.18, 0.12, 0.075), false)
		crossrail.material_override = timber
		var hinge := _box(parent, Vector3(0.055, 0.22, 0.045), Vector3(wx + 0.72, size.y * 0.57, front_z - 0.17), Color(0.18, 0.20, 0.21), false)
		hinge.material_override = iron


func _v75_prop(x: float, z: float, y_offset: float, size: Vector3, tint: Color, collision: bool = false) -> MeshInstance3D:
	var pos := Vector3(x, _terrain_height(x, z) + y_offset, z)
	return _box(self, size, pos, tint, collision)


func _build_v75_living_world() -> void:
	# v75: authored micro-locations make the island feel inhabited beyond its
	# settlement footprints. Props are lightweight; only route-critical pieces collide.
	var weathered_wood := Color(0.25, 0.17, 0.11)
	var pale_stone := Color(0.39, 0.39, 0.35)
	var rust := Color(0.35, 0.20, 0.13)
	var salt := Color(0.48, 0.47, 0.41)
	var pine := Color(0.16, 0.23, 0.18)
	var frost := Color(0.48, 0.53, 0.57)
	var ember := Color(0.32, 0.19, 0.14)

	# Westreach: a wreckers' cove with a beached hull, net racks and signal fire.
	_v75_prop(-318,-72,0.55,Vector3(9.0,0.9,2.2),weathered_wood)
	_v75_prop(-314,-72,1.05,Vector3(7.4,0.16,1.7),rust)
	for i in range(5):
		_v75_prop(-321 + float(i)*2.1,-78,0.8,Vector3(0.12,1.6,0.12),weathered_wood)
		_v75_prop(-321 + float(i)*2.1,-78,1.62,Vector3(1.7,0.08,0.08),weathered_wood)
	_v75_prop(-306,-65,0.35,Vector3(1.4,0.7,1.2),pale_stone)
	_make_interactable("Wreckers' Cove Manifest",Vector3(-315,0,-82),"inspect","A salt-stiff manifest lists ships that were never recorded as wrecked. One bears the royal seal.")

	# Sunmere: field boundaries, scarecrows, irrigation troughs and a windmill yard.
	for i in range(7):
		var x := 248.0 + float(i)*5.0
		_v75_prop(x,-112,0.8,Vector3(0.14,1.6,0.14),weathered_wood)
		if i < 6:
			_v75_prop(x+2.5,-112,0.72,Vector3(5.0,0.10,0.10),weathered_wood)
	_v75_prop(286,-108,0.8,Vector3(0.18,2.5,0.18),weathered_wood)
	_v75_prop(286,-108,2.0,Vector3(1.6,0.14,0.14),weathered_wood)
	_v75_prop(286,-108,2.0,Vector3(0.14,1.8,0.14),weathered_wood)
	_v75_prop(270,-124,0.28,Vector3(3.0,0.45,0.8),pale_stone)
	_make_interactable("Sunmere Irrigation Wheel",Vector3(270,0,-124),"inspect","The irrigation wheel has been deliberately jammed. The dry furrows beyond it do not match the river level.")

	# High Crown: a collapsed pilgrim shelter and wind-scoured cairn trail.
	for i in range(4):
		_v75_prop(-34 + float(i)*2.2,-292,1.15,Vector3(0.18,2.3,0.18),weathered_wood)
	_v75_prop(-31,-292,2.25,Vector3(7.0,0.16,0.18),weathered_wood)
	_v75_prop(-27,-288,0.55,Vector3(1.6,1.1,1.4),frost)
	for i in range(5):
		_v75_prop(34 + float(i)*2.5,-306,0.25,Vector3(0.8 + float(i%2)*0.3,0.5,0.7),pale_stone)
	_make_interactable("Pilgrim's Last Shelter",Vector3(-31,0,-292),"inspect","A broken shelter contains five sets of footprints leading uphill. Only four return.")

	# Southwatch: salt pans, fish-smoking frames and reef warning stakes.
	for i in range(4):
		_v75_prop(12 + float(i)*4.0,294,0.16,Vector3(3.2,0.12,2.2),salt)
		_v75_prop(12 + float(i)*4.0,294,0.32,Vector3(2.8,0.08,1.8),Color(0.24,0.29,0.28))
	for i in range(4):
		_v75_prop(78 + float(i)*2.0,300,1.1,Vector3(0.12,2.2,0.12),weathered_wood)
	_v75_prop(81,300,2.15,Vector3(6.2,0.12,0.12),weathered_wood)
	_make_interactable("Southwatch Salt Pan",Vector3(18,0,294),"inspect","The salt crust is grey rather than white. Tiny black flecks move beneath its surface.")

	# Blackpine: charcoal burners, a hunter's lean-to and marked tree blazes.
	_v75_prop(-42,-112,0.45,Vector3(2.2,0.8,1.8),Color(0.19,0.18,0.16))
	_v75_prop(-42,-112,0.9,Vector3(1.5,0.12,1.2),Color(0.10,0.10,0.09))
	for i in range(3):
		_v75_prop(-55 + float(i)*2.0,-126,1.0,Vector3(0.16,2.0,0.16),weathered_wood)
	_v75_prop(-53,-126,2.0,Vector3(5.0,0.12,0.16),weathered_wood)
	for i in range(4):
		_v75_prop(-70 + float(i)*2.5,-102,0.55,Vector3(1.0,0.65,0.9),pine)
	_make_interactable("Blackpine Charcoal Kiln",Vector3(-42,0,-112),"inspect","The kiln is cold, but the ash inside is warm. A fresh bootprint circles it twice.")

	# Greyfen outskirts: peat stacks, a half-sunk ferry landing and warning posts.
	for i in range(5):
		_v75_prop(-142 + float(i)*2.0,38,0.42,Vector3(1.6,0.75,0.9),weathered_wood)
	# Keep the ferry landing alongside its mooring posts and clear of the
	# Drowned Causeway, which previously passed through its solid deck.
	_v75_prop(-145.5,51.5,0.3,Vector3(5.5,0.35,2.6),weathered_wood,true)
	for i in range(4):
		_v75_prop(-150 + float(i)*3.0,51,0.8,Vector3(0.16,1.6,0.16),pale_stone)
	_make_interactable("Greyfen Ferry Chain",Vector3(-135,0,45),"inspect","The ferry chain is taut beneath the black water. Something on the far bank is pulling it at regular intervals.")

	# Cinderwatch outskirts: abandoned ore tram, slag markers and shift bell.
	_v75_prop(132,-4,0.45,Vector3(7.0,0.65,2.1),weathered_wood)
	for side in [-1.0,1.0]:
		_v75_prop(132 + side*2.3,-5,0.75,Vector3(0.16,1.5,0.16),rust)
	for i in range(5):
		_v75_prop(145 + float(i)*2.0,8,0.45,Vector3(1.1,0.8,0.9),ember)
	_v75_prop(151,1,1.8,Vector3(0.16,3.6,0.16),weathered_wood)
	_v75_prop(151,1,3.55,Vector3(1.2,0.12,0.12),weathered_wood)
	_make_interactable("Abandoned Ore Tram",Vector3(132,0,-4),"inspect","The tram's brake is locked from the inside. The last shift tally is scratched into the axle housing.")

	# Valdris hinterland: roadside hospice, grave markers and a broken milestone.
	_v75_prop(34,42,0.32,Vector3(5.0,0.55,3.8),pale_stone)
	_v75_prop(34,42,1.1,Vector3(0.18,2.2,0.18),weathered_wood)
	_v75_prop(31,47,0.6,Vector3(0.8,1.2,0.22),pale_stone)
	_v75_prop(37,47,0.6,Vector3(0.8,1.2,0.22),pale_stone)
	_v75_prop(43,42,0.42,Vector3(1.6,0.8,0.7),pale_stone)
	_make_interactable("Roadside Hospice Memorial",Vector3(34,0,42),"inspect","The memorial lists the names of travellers who died before reaching Valdris. A new name has been carved in fresh stone: Kael.")

	# Additional low-poly wildlife silhouettes at the margins of established routes.
	if has_node("V40OpenWorldExpansion"):
		var expansion := get_node("V40OpenWorldExpansion")
		expansion.call("_wildlife",Vector3(-340,0,8),Color(0.35,0.39,0.32),"Cliff Goat")
		expansion.call("_wildlife",Vector3(312,0,82),Color(0.42,0.34,0.25),"Sunmere Hare")
		expansion.call("_wildlife",Vector3(5,0,210),Color(0.30,0.36,0.34),"Salt Marsh Heron")
		expansion.call("_wildlife",Vector3(-112,0,-156),Color(0.22,0.27,0.22),"Blackpine Fox")



func _build_v74_interior_life() -> void:
	# v74 adds a few distinct interior-use props to the regional house shells.
	# These remain static meshes so interiors do not inflate the physics budget.
	var wood := _texture_mat("res://textures/timber_dark.png", Color(0.86, 0.74, 0.58), 1.4)
	var iron := _mat(Color(0.24, 0.22, 0.19), 0.52)
	for house in get_children():
		if not house is Node3D or not house.has_meta("interior_role"):
			continue
		var role := str(house.get_meta("interior_role"))
		if role == "inn":
			_box(house, Vector3(1.7, 0.16, 0.85), Vector3(0.0, 1.1, 1.0), wood, false)
			_box(house, Vector3(0.16, 0.9, 0.16), Vector3(-0.65, 0.5, 0.72), wood, false)
			_box(house, Vector3(0.16, 0.9, 0.16), Vector3(0.65, 0.5, 0.72), wood, false)
		elif role == "smith":
			_box(house, Vector3(1.4, 0.9, 0.9), Vector3(0.0, 0.8, 1.0), iron, false)
			_box(house, Vector3(0.8, 0.18, 0.5), Vector3(0.0, 1.35, 1.0), wood, false)

func _build_greyfen():
	# Greyfen: peat cutters and reed-weavers live on raised timber paths above
	# a drowned field. The pale bell tower is visible from the road.
	var center := Vector3(-82,0,0)
	var water_mat := _mat(Color(0.10,0.19,0.19),0.28)
	for i in range(5):
		var pool := _box(self, Vector3(12,0.07,7), Vector3(-96 + i * 7.0,-0.16,randf_range(-12,13)), Color(0.10,0.19,0.19), false)
		pool.material_override = water_mat
	var boardwalk := _box(self, Vector3(34,0.28,3.2), Vector3(-82,0.20,0), Color(0.27,0.19,0.12), true)
	boardwalk.material_override = _texture_mat("res://textures/timber_dark.png", Color(0.9,0.82,0.68), 3.0)
	for i in range(6):
		_box(self, Vector3(0.22,0.32,3.6), Vector3(-98 + i * 6.4,0.18,0), Color(0.18,0.12,0.08), false)
	_build_town_house(Vector3(-110,0,-21), Vector3(7.4,4.2,6.2), Color(0.34,0.38,0.34), Color(0.27,0.31,0.28), 0.22, 0, "greyfen")
	_build_town_house(Vector3(-61,0,-23), Vector3(8.5,4.8,7.4), Color(0.40,0.39,0.31), Color(0.23,0.27,0.27), -0.15, 2, "greyfen")
	_build_town_house(Vector3(-104,0,22), Vector3(7.1,4.0,6.8), Color(0.32,0.35,0.32), Color(0.29,0.25,0.22), 0.12, 3, "greyfen")
	_build_town_house(Vector3(-59,0,17), Vector3(8.1,4.5,7.0), Color(0.41,0.38,0.29), Color(0.31,0.28,0.23), -0.24, 1, "greyfen")
	# A distinct reed-weaver's drying rack and the drowned chapel marker.
	for i in range(5):
		_box(self, Vector3(0.10,2.8,0.10), Vector3(-105 + i * 0.55,1.4,7), Color(0.25,0.19,0.12), false)
	_box(self, Vector3(2.8,0.35,1.8), Vector3(-82,0.2,-19), Color(0.31,0.33,0.30), false)
	_box(self, Vector3(0.35,4.0,0.35), Vector3(-82,2.1,-19), Color(0.28,0.30,0.28), false)
	var bell_crossbeam := _box(self, Vector3(2.2,0.18,0.18), Vector3(-82,3.85,-19), Color(0.22,0.17,0.11), false)
	bell_crossbeam.material_override = _texture_mat("res://textures/timber_dark.png", Color(0.80,0.70,0.54), 1.0)
	var bell_roof := MeshInstance3D.new()
	var bell_cap := PrismMesh.new()
	bell_cap.size = Vector3(2.5,1.35,1.7)
	bell_roof.mesh = bell_cap
	bell_roof.position = Vector3(-82,4.55,-19)
	bell_roof.material_override = _texture_mat("res://textures/dungeon_wood.png", Color(0.68,0.68,0.52), 1.0)
	add_child(bell_roof)
	var bell := MeshInstance3D.new()
	var bell_mesh := CylinderMesh.new()
	bell_mesh.top_radius = 0.22
	bell_mesh.bottom_radius = 0.38
	bell_mesh.height = 0.50
	bell.mesh = bell_mesh
	bell.position = Vector3(-82,3.25,-19)
	bell.material_override = _texture_mat("res://textures/iron_aged.png", Color(0.80,0.62,0.35), 0.8)
	add_child(bell)
	_make_npc("Lysa", Vector3(-82,0,3), Color(0.42,0.54,0.49), "Lysa: The water has taken the lower archive. The names in that ledger belong to the living, not the Crown.")
	_make_npc("Old Fen", Vector3(-95,0,-6), Color(0.46,0.38,0.27), "Old Fen: Greyfen does not drown all at once. It takes one memory, one doorstep, one winter at a time.")
	_make_npc("Pella", Vector3(-70,0,7), Color(0.55,0.42,0.31), "Pella: If you hear someone calling from the reeds, make sure they cast a shadow.")
	_make_interactable("Greyfen Ledger Board", Vector3(-73,0,4), "greyfen_board", "A tide-stained notice asks for help recovering the drowned archive ledger.")
	_make_interactable("Drowned Chapel Stone", Vector3(-82,0,-19), "inspect", "The chapel's lowest inscription is below the waterline. The visible words read: WE KEPT EACH OTHER'S NAMES.")
	_make_quest_item("Ledger Page — Sluice", Vector3(-103,0.1,-3), "ledger_page_sluice", "A soaked ledger page is pinned beneath a sluice gate.")
	_make_quest_item("Ledger Page — Chapel", Vector3(-82,0.1,-23), "ledger_page_chapel", "A ledger page is caught in the chapel's broken stonework.")
	_make_quest_item("Ledger Page — Reedbed", Vector3(-62,0.1,4), "ledger_page_reedbed", "A waxed page lies inside a reed basket, carefully kept dry.")

func _build_cinderwatch():
	# Cinderwatch is a quarry settlement built around a cold smelter. Its
	# silhouette and rust-red pennants distinguish it from Valdris and Greyfen.
	_box(self, Vector3(36,0.10,30), Vector3(82,-0.03,0), Color(0.30,0.25,0.20), false).material_override = _texture_mat("res://textures/earth_path.png", Color(0.75,0.65,0.56), 3.0)
	_build_town_house(Vector3(62,0,-18), Vector3(7.7,4.6,6.8), Color(0.36,0.29,0.24), Color(0.22,0.18,0.16), 0.19, 1, "cinderwatch")
	_build_town_house(Vector3(103,0,-17), Vector3(8.8,5.3,7.6), Color(0.42,0.31,0.24), Color(0.20,0.16,0.14), -0.16, 3, "cinderwatch")
	_build_town_house(Vector3(58,0,8), Vector3(7.2,4.2,6.0), Color(0.34,0.28,0.24), Color(0.27,0.19,0.16), -0.12, 0, "cinderwatch")
	_build_town_house(Vector3(104,0,32), Vector3(9.0,4.8,7.2), Color(0.38,0.30,0.25), Color(0.25,0.18,0.15), 0.24, 2, "cinderwatch")
	# Furnace stack, ore bins and a quarry crane give the settlement a skyline.
	var smelter_shell := _box(self, Vector3(7,4,7), Vector3(82,2,20), Color(0.23,0.20,0.18), true)
	smelter_shell.material_override = _texture_mat("res://textures/dungeon_iron.png", Color(0.83,0.61,0.46), 1.8)
	var smelter_roof := MeshInstance3D.new()
	var smelter_gable := PrismMesh.new()
	smelter_gable.size = Vector3(8.4,2.1,8.2)
	smelter_roof.mesh = smelter_gable
	smelter_roof.position = Vector3(82,4.88,20)
	smelter_roof.material_override = _texture_mat("res://textures/roof_shingle.png", Color(0.36,0.22,0.17), 1.2)
	add_child(smelter_roof)
	# The visible furnace door and slotted ember grate explain the building's purpose.
	_box(self, Vector3(2.15,2.45,0.16), Vector3(82,1.72,16.36), Color(0.12,0.105,0.09), false).material_override = _texture_mat("res://textures/dungeon_iron.png", Color(0.69,0.42,0.29), 0.8)
	var furnace_glow := StandardMaterial3D.new()
	furnace_glow.albedo_color = Color(0.84,0.25,0.06)
	furnace_glow.roughness = 0.5
	furnace_glow.emission_enabled = true
	furnace_glow.emission = Color(0.48,0.075,0.015)
	_box(self, Vector3(1.26,1.38,0.08), Vector3(82,1.55,16.24), furnace_glow, false)
	for bar in [-0.42, -0.14, 0.14, 0.42]:
		_box(self, Vector3(0.08,1.52,0.13), Vector3(82 + bar,1.55,16.15), Color(0.16,0.13,0.11), false)
	_box(self, Vector3(2.5,0.18,0.25), Vector3(82,2.92,16.22), Color(0.16,0.13,0.11), false)
	_box(self, Vector3(2.2,8,2.2), Vector3(84,8,20), Color(0.19,0.17,0.16), true)
	for band_y in [4.45, 8.5, 11.65]:
		_box(self, Vector3(2.48,0.18,2.48), Vector3(84,band_y,20), _texture_mat("res://textures/iron_aged.png", Color(0.78,0.45,0.30), 1.0), false)
	_box(self, Vector3(2.75,0.24,2.75), Vector3(84,12.05,20), Color(0.14,0.13,0.12), false)
	_box(self, Vector3(0.35,9,0.35), Vector3(61,4.5,2), Color(0.18,0.13,0.09), false)
	_box(self, Vector3(8,0.3,0.35), Vector3(65,8.8,2), Color(0.18,0.13,0.09), false)
	for i in range(4):
		var ore := MeshInstance3D.new()
		var ore_mesh := SphereMesh.new()
		ore_mesh.radius = 0.8 + float(i % 2) * 0.25
		ore_mesh.height = 1.2
		ore.mesh = ore_mesh
		ore.position = Vector3(99 + float(i % 2) * 1.5,0.5 + float(i % 2) * 0.2,18 + float(i) * 1.2)
		ore.material_override = _mat(Color(0.29,0.25,0.23))
		add_child(ore)
	_make_npc("Orin", Vector3(82,0,3), Color(0.49,0.31,0.24), "Orin: The smelter is cold because the miners stopped bringing ore. Three tallies vanished with the last shift. Find them, and I can pay what I owe.")
	_make_npc("Hesta", Vector3(68,0,3), Color(0.45,0.43,0.35), "Hesta: The mountain remembers every blow. Lately, it has begun answering back.")
	_make_npc("Dain", Vector3(96,0,-2), Color(0.28,0.34,0.38), "Dain: Don't trust the old lift. It descends farther than the quarry maps admit.")
	_make_interactable("Cinderwatch Work Ledger", Vector3(90,0,4), "cinder_board", "A smelter work ledger lists three missing iron tallies from the final shift.")
	_make_interactable("Cold Smelter", Vector3(82,0,20), "smelter_secret", "The furnace is cold, but a dull red seam pulses deep inside the stone. Something below is still burning.")
	_make_quest_item("Iron Tally — Quarry", Vector3(105,0.1,4), "iron_tally_quarry", "A stamped iron tally is wedged between two quarry stones.")
	_make_quest_item("Iron Tally — Lift", Vector3(60,0.1,18), "iron_tally_lift", "A bent tally hangs from the abandoned lift chain.")
	_make_quest_item("Iron Tally — Smelter", Vector3(87,0.1,24), "iron_tally_smelter", "The final tally lies beside the cold smelter's ash channel.")

func _build_v49_story_content() -> void:
	# A complete, persistent optional quest with three physical world objects.
	_make_quest_item("Watch Sigil — Fallen Post", Vector3(-24, 0.12, -56), "watch_sigil_post", "A brass watch sigil lies beneath the collapsed signal beam. Its reverse is scratched with the words: I rang until they ordered silence. A single deep hammer scar marks its edge.")
	_make_quest_item("Watch Sigil — Root Hollow", Vector3(17, 0.12, -64), "watch_sigil_roots", "A watch sigil has grown into the roots. The metal is warm, and a child's humming seems to come from inside it. Two short hammer scars mark its edge.")
	_make_quest_item("Watch Sigil — Bell Tree", Vector3(46, 0.12, -46), "watch_sigil_bell", "A bronze sigil is lodged in a hollow tree. Three tiny hammer marks match the old watchman's signal code; its edge has one high, bright strike.")
	_make_interactable("Blackpine Watch Ledger", Vector3(-31, 0, -51), "inspect", "A damp watch ledger lists the names of sentries who refused to falsify the northern signal. Every name has been crossed out in the same red ink.")

func _build_biome_dungeons() -> void:
	# v61: seven authored, multi-room interiors. The shared kit keeps navigation,
	# collision and encounter pacing consistent while each region owns its puzzle.
	var lairs: Array[Dictionary] = [
		{"id":"greyfen_silt_cathedral", "name":"The Silt Cathedral", "pos":Vector3(-145,0,-24), "boss":"The Bell-Mire Bride", "color":Color(0.30,0.49,0.43), "desc":"A half-sunken chapel leans into the peat. Three drowned bells are marked: reed, stone, then bone. The bell below the water rings only when a name is forgotten.", "order":[0,1,2], "clue":"REED • STONE • BONE", "mechanic":"Bell resonance", "boss_line":"I kept their names beneath the water. The Crown ordered me to forget them."},
		{"id":"cinderwatch_underfurnace", "name":"The Underfurnace Gate", "pos":Vector3(145,0,-18), "boss":"The Kiln Warden", "color":Color(0.72,0.27,0.12), "desc":"A black iron arch exhales heat. The old shift marks read: ash, ember, flame. The quarry's oldest marks predate the mine itself.", "order":[2,1,0], "clue":"ASH • EMBER • FLAME", "mechanic":"Furnace valves", "boss_line":"They fed the furnace with the shift book. I heard every name burn."},
		{"id":"blackpine_root_hollow", "name":"Root Choir Hollow", "pos":Vector3(-35,0,-96), "boss":"The Root-Eater", "color":Color(0.34,0.48,0.29), "desc":"Pine roots have swallowed a watch shrine. The root-song descends from the tallest note to the lowest: high, middle, low.", "order":[2,1,0], "clue":"HIGH • MIDDLE • LOW", "mechanic":"Root-song sequence", "boss_line":"The watch sang their names into the roots so the Crown could not count them twice."},
		{"id":"highcrown_starless_vault", "name":"The Starless Vault", "pos":Vector3(12,0,-315), "boss":"The Pale Astronomer", "color":Color(0.55,0.67,0.78), "desc":"The observatory stairs descend beneath a sky with one star cut away. Align the eastern star first, then the northern, then the fallen star.", "order":[1,0,2], "clue":"EAST • NORTH • FALLEN", "mechanic":"Star alignment", "boss_line":"The missing star marks the night the Heartfire learned to eat memory."},
		{"id":"westreach_gull_king_grave", "name":"Gull King's Grave", "pos":Vector3(-350,0,55), "boss":"The Drowned Admiral", "color":Color(0.40,0.57,0.62), "desc":"A sea-cave tomb is built from ship ribs. The tide marks show the sequence: ebb, slack, flood.", "order":[0,2,1], "clue":"EBB • SLACK • FLOOD", "mechanic":"Tide wheel", "boss_line":"I carried the ledgers east. No crew returned with their names."},
		{"id":"sunmere_buried_granary", "name":"The Buried Granary", "pos":Vector3(350,0,-95), "boss":"The Harvest King", "color":Color(0.68,0.53,0.25), "desc":"A stone granary lies beneath the wheat. The old tally is counted from the smallest store to the largest: seed, sheaf, harvest.", "order":[0,1,2], "clue":"SEED • SHEAF • HARVEST", "mechanic":"Granary counterweights", "boss_line":"The harvest was never grain. It was the names of every village that fed the flame."},
		{"id":"southwatch_salt_grotto", "name":"The Salt Mother's Grotto", "pos":Vector3(100,0,330), "boss":"The Saltbound Colossus", "color":Color(0.56,0.62,0.65), "desc":"A tide cave opens around a salt-encrusted figure. The old sluice inscription reads: brine, rain, spring.", "order":[2,0,1], "clue":"BRINE • RAIN • SPRING", "mechanic":"Salt sluice", "boss_line":"Salt remembers what water takes. I was made to preserve the witnesses."}
	]
	for index in range(lairs.size()):
		var lair: Dictionary = lairs[index]
		var pos: Vector3 = lair["pos"]
		var ground := _terrain_height(pos.x, pos.z)
		var tint: Color = lair["color"]
		# Above-ground entrance landmark; dungeon interior is reached through interaction.
		_box(self, Vector3(1.5,5.8,1.4), Vector3(pos.x - 2.6,ground + 2.9,pos.z), tint.darkened(0.38), true)
		_box(self, Vector3(1.5,5.8,1.4), Vector3(pos.x + 2.6,ground + 2.9,pos.z), tint.darkened(0.38), true)
		_box(self, Vector3(7.2,1.4,1.6), Vector3(pos.x,ground + 5.7,pos.z), tint.darkened(0.25), true)
		_box(self, Vector3(3.1,4.4,0.25), Vector3(pos.x,ground + 2.15,pos.z - 0.08), Color(0.035,0.045,0.05), false)
		var seal := MeshInstance3D.new()
		var seal_mesh := SphereMesh.new()
		seal_mesh.radius = 0.42
		seal_mesh.height = 0.84
		seal.mesh = seal_mesh
		seal.position = Vector3(pos.x,ground + 3.1,pos.z - 0.42)
		seal.material_override = _mat(tint,0.45)
		add_child(seal)
		var title := Label3D.new()
		title.text = str(lair["name"]).to_upper()
		title.position = Vector3(pos.x,ground + 7.2,pos.z)
		title.font_size = 34
		title.outline_size = 7
		title.modulate = Color(0.91,0.83,0.67)
		add_child(title)
		_make_interactable(str(lair["name"]), pos, "dungeon_gate", str(lair["desc"]))
		var gate := get_node_or_null(NodePath(str(lair["name"]))) as Area3D
		if gate != null:
			gate.set_meta("dungeon_id", str(lair["id"]))
			gate.set_meta("boss_name", str(lair["boss"]))
			gate.set_meta("boss_color", tint)
			gate.set_meta("boss_line", str(lair["boss_line"]))
			_build_regional_dungeon(lair, gate)

func _build_regional_dungeon(lair: Dictionary, gate: Area3D) -> void:
	var dungeon_id := str(lair["id"])
	var entrance: Vector3 = lair["pos"]
	var inward := Vector3(-entrance.x, 0.0, -entrance.z).normalized()
	if inward.length() < 0.1:
		inward = Vector3.FORWARD
	var root := Node3D.new()
	root.name = "Dungeon_" + dungeon_id
	# Interior is a compact sub-level beneath its landmark. This avoids collisions
	# with roads, settlements and other authored overworld content.
	root.position = Vector3(entrance.x, -24.0, entrance.z)
	root.rotation.y = atan2(inward.x, inward.z)
	add_child(root)
	var stone := Color(0.19,0.19,0.18).lerp(lair["color"], 0.22)
	var trim: Color = lair["color"].darkened(0.42)
	# v62 asset pass: small, tileable hand-authored material maps keep the
	# dungeon kit tactile without abandoning the PS2-era texture density.
	var dungeon_id_for_art := str(lair["id"])
	var stone_texture := "res://textures/dungeon_stone.png"
	if dungeon_id_for_art == "cinderwatch_underfurnace":
		stone_texture = "res://textures/dungeon_ashbrick.png"
	elif dungeon_id_for_art == "blackpine_root_hollow":
		stone_texture = "res://textures/dungeon_mossstone.png"
	elif dungeon_id_for_art == "southwatch_salt_grotto":
		stone_texture = "res://textures/dungeon_saltstone.png"
	var stone_material := _texture_mat(stone_texture, stone.lightened(0.22), 2.2)
	var trim_material := _texture_mat("res://textures/dungeon_iron.png", trim.lightened(0.28), 1.8)
	var floor_material := _texture_mat(stone_texture, stone.lightened(0.10), 1.65)
	var room_centres := [8.0, 24.0, 40.0]
	for room_index in range(3):
		var z: float = room_centres[room_index]
		var floor_mesh := _box(root, Vector3(16.0,0.7,16.0), Vector3(0,-0.35,z), stone, true)
		floor_mesh.material_override = floor_material
		# Open side doors from the middle chamber into optional discovery rooms.
		if room_index == 1:
			for side in [1.0]:
				var lower := _box(root, Vector3(0.8,7.4,5.0), Vector3(side * 8.0,3.35,z - 5.5), stone.darkened(0.16), true)
				var upper := _box(root, Vector3(0.8,7.4,5.0), Vector3(side * 8.0,3.35,z + 5.5), stone.darkened(0.16), true)
				lower.material_override = stone_material
				upper.material_override = stone_material
				var side_lintel := _box(root, Vector3(1.0,0.8,6.2), Vector3(side * 8.0,6.65,z), trim, true)
				side_lintel.material_override = trim_material
		else:
			var left_wall := _box(root, Vector3(0.8,7.4,16.0), Vector3(-8.0,3.35,z), stone.darkened(0.16), true)
			var right_wall := _box(root, Vector3(0.8,7.4,16.0), Vector3(8.0,3.35,z), stone.darkened(0.16), true)
			left_wall.material_override = stone_material
			right_wall.material_override = stone_material
		# Door openings connect the chambers; the final rear wall frames the boss seal.
		for wall_z in [z - 8.0, z + 8.0]:
			var is_outer_entry: bool = room_index == 0 and float(wall_z) < 0.0
			var is_final_wall: bool = room_index == 2 and float(wall_z) > 46.0
			if is_outer_entry:
				continue
			if is_final_wall:
				var end_wall := _box(root, Vector3(16.0,7.4,0.8), Vector3(0,3.35,wall_z), stone.darkened(0.12), true)
				end_wall.material_override = stone_material
			else:
				var left_door_wall := _box(root, Vector3(5.2,7.4,0.8), Vector3(-5.4,3.35,wall_z), stone.darkened(0.12), true)
				var right_door_wall := _box(root, Vector3(5.2,7.4,0.8), Vector3(5.4,3.35,wall_z), stone.darkened(0.12), true)
				left_door_wall.material_override = stone_material
				right_door_wall.material_override = stone_material
				var lintel := _box(root, Vector3(5.6,1.1,0.8), Vector3(0,6.5,wall_z), trim, true)
				lintel.material_override = trim_material
		# Repeated stone ribs and plinths create a deliberate, readable PS2-era kit.
		for side in [-1.0, 1.0]:
			var rib_a := _box(root, Vector3(1.0,6.9,1.0), Vector3(side * 6.4,3.1,z - 5.8), trim, true)
			var rib_b := _box(root, Vector3(1.0,6.9,1.0), Vector3(side * 6.4,3.1,z + 5.8), trim, true)
			rib_a.material_override = trim_material
			rib_b.material_override = trim_material
		var ceiling := _box(root, Vector3(16.0,0.45,16.0), Vector3(0,7.5,z), stone.darkened(0.28), false)
		ceiling.material_override = stone_material
		var ceiling_trim := _box(root, Vector3(16.0,0.45,0.65), Vector3(0,7.15,z), trim.darkened(0.12), false)
		ceiling_trim.material_override = trim_material
	# v92 optional side chambers add a discovery detour to every regional lair.
	_build_v92_secret_chamber(root, lair, stone, trim, stone_material, trim_material)
	# Region-specific silhouettes make the shared room kit feel authored rather
	# than copied. All dressing is static and uses the Compatibility renderer.
	_add_dungeon_biome_dressing(root, dungeon_id_for_art, lair["color"], trim)
	# Low-cost regional light and seal plinths; no real-time shadows.
	var chamber_light := OmniLight3D.new()
	chamber_light.position = Vector3(0,5.2,24.0)
	chamber_light.light_color = lair["color"]
	chamber_light.light_energy = 1.15
	chamber_light.omni_range = 24.0
	chamber_light.shadow_enabled = false
	root.add_child(chamber_light)
	for rune_index in range(3):
		var rune_x := -3.8 + float(rune_index) * 3.8
		_box(root, Vector3(2.0,0.65,2.0), Vector3(rune_x,0.05,24.0), trim, true)
		var rune_glow := MeshInstance3D.new()
		var rune_mesh := SphereMesh.new()
		rune_mesh.radius = 0.38
		rune_mesh.height = 0.5
		rune_glow.mesh = rune_mesh
		rune_glow.position = Vector3(rune_x,1.0,24.0)
		var rune_material := StandardMaterial3D.new()
		rune_material.albedo_color = lair["color"]
		rune_material.emission_enabled = true
		rune_material.emission = lair["color"].darkened(0.2)
		rune_material.roughness = 0.8
		rune_glow.material_override = rune_material
		root.add_child(rune_glow)
		var rune_name := "DungeonRune_%s_%d" % [dungeon_id, rune_index]
		var rune_world: Vector3 = root.to_global(Vector3(rune_x,0.0,24.0))
		var clue_words: PackedStringArray = str(lair["clue"]).split(" • ")
		var rune_label := Label3D.new()
		rune_label.text = str(clue_words[rune_index]).to_upper()
		rune_label.position = Vector3(rune_x,2.0,24.0)
		rune_label.font_size = 22
		rune_label.outline_size = 5
		rune_label.modulate = Color(0.91,0.83,0.67)
		root.add_child(rune_label)
		_make_interactable(rune_name, Vector3(rune_world.x,0.0,rune_world.z), "dungeon_rune", "The %s rune hums. Read the entrance inscription and activate the three marks in its order." % str(clue_words[rune_index]))
		var rune_area := get_node_or_null(NodePath(rune_name)) as Area3D
		if rune_area != null:
			rune_area.global_position.y = root.global_position.y
			var rune_collision := rune_area.get_node_or_null("CollisionShape3D") as CollisionShape3D
			if rune_collision != null and rune_collision.shape is SphereShape3D:
				var rune_shape := rune_collision.shape as SphereShape3D
				rune_shape.radius = 1.45
			rune_area.set_meta("dungeon_id", dungeon_id)
			rune_area.set_meta("rune_index", rune_index)
			rune_area.set_meta("rune_order", lair["order"])
			rune_area.set_meta("gate_name", gate.name)
	var cache_world: Vector3 = root.to_global(Vector3(-6.0,0.0,29.0))
	_box(root, Vector3(1.7,1.0,1.15), Vector3(-6.0,0.55,29.0), trim, true)
	_box(root, Vector3(1.8,0.28,1.25), Vector3(-6.0,1.18,29.0), stone.lightened(0.12), true)
	var cache_name := "DungeonCache_%s" % dungeon_id
	_make_interactable(cache_name, Vector3(cache_world.x,0.0,cache_world.z), "dungeon_cache", "A sealed regional reliquary. Its lock is tied to the chamber's three marks.")
	var cache := get_node_or_null(NodePath(cache_name)) as Area3D
	if cache != null:
		cache.global_position.y = root.global_position.y
		var cache_collision := cache.get_node_or_null("CollisionShape3D") as CollisionShape3D
		if cache_collision != null and cache_collision.shape is SphereShape3D:
			var cache_shape := cache_collision.shape as SphereShape3D
			cache_shape.radius = 1.8
		cache.set_meta("dungeon_id", dungeon_id)
		cache.set_meta("reward_name", str(lair["name"]) + " Reliquary")
	# The return arch and the final seal are visual landmarks, not extra systems.
	_box(root, Vector3(0.7,4.2,0.8), Vector3(-2.5,2.1,2.0), trim, true)
	_box(root, Vector3(0.7,4.2,0.8), Vector3(2.5,2.1,2.0), trim, true)
	_box(root, Vector3(5.7,0.8,1.0), Vector3(0,4.1,2.0), trim, true)
	var boss_seal := MeshInstance3D.new()
	var boss_seal_mesh := SphereMesh.new()
	boss_seal_mesh.radius = 1.1
	boss_seal_mesh.height = 2.2
	boss_seal.mesh = boss_seal_mesh
	boss_seal.position = Vector3(0,3.0,47.0)
	boss_seal.material_override = _mat(lair["color"],0.5)
	root.add_child(boss_seal)
	var exit_world: Vector3 = root.to_global(Vector3(0.0,0.0,2.0))
	var exit_name := "DungeonExit_%s" % dungeon_id
	_make_interactable(exit_name, Vector3(exit_world.x,0.0,exit_world.z), "dungeon_exit", "Return to the regional entrance.")
	var exit_area := get_node_or_null(NodePath(exit_name)) as Area3D
	if exit_area != null:
		exit_area.global_position.y = root.global_position.y
		var exit_collision := exit_area.get_node_or_null("CollisionShape3D") as CollisionShape3D
		if exit_collision != null and exit_collision.shape is SphereShape3D:
			var exit_shape := exit_collision.shape as SphereShape3D
			exit_shape.radius = 2.0
		var outside := gate.global_position + inward * -4.5
		exit_area.set_meta("return_position", outside)
		exit_area.set_meta("return_rotation_y", root.global_rotation.y)
	gate.set_meta("dungeon_root", root.name)
	gate.set_meta("entry_position", root.to_global(Vector3(0.0,0.2,5.0)))
	gate.set_meta("boss_position", root.to_global(Vector3(0.0,0.0,40.0)))
	gate.set_meta("dungeon_floor_y", root.global_position.y)
	gate.set_meta("dungeon_rotation_y", root.global_rotation.y + PI)
	gate.set_meta("return_rotation_y", root.global_rotation.y)


func _build_v92_secret_chamber(root: Node3D, lair: Dictionary, stone: Color, trim: Color, stone_material: Material, trim_material: Material) -> void:
	# A compact optional room branches from the middle chamber without blocking the boss route.
	var side := 1.0
	var chamber := Node3D.new()
	chamber.name = "SecretChamber_" + str(lair["id"])
	chamber.position = Vector3(side * 15.0, 0.0, 24.0)
	root.add_child(chamber)
	var floor := _box(chamber, Vector3(14.0,0.7,9.0), Vector3(0,-0.35,0), stone, true)
	floor.material_override = stone_material
	var back := _box(chamber, Vector3(0.7,5.8,9.0), Vector3(side * 7.0,2.55,0), stone.darkened(0.18), true)
	back.material_override = stone_material
	for z_offset in [-4.5,4.5]:
		var end_wall := _box(chamber, Vector3(14.0,5.8,0.7), Vector3(0,2.55,z_offset), stone.darkened(0.18), true)
		end_wall.material_override = stone_material
	var roof := _box(chamber, Vector3(14.0,0.4,9.0), Vector3(0,5.5,0), stone.darkened(0.25), false)
	roof.material_override = stone_material
	for z_offset in [-3.2,3.2]:
		var rib := _box(chamber, Vector3(0.55,5.2,0.55), Vector3(side * 5.8,2.5,z_offset), trim, true)
		rib.material_override = trim_material
	var memorial := _box(chamber, Vector3(2.2,1.3,0.55), Vector3(0,0.65,0), trim, true)
	memorial.material_override = trim_material
	var relic := MeshInstance3D.new()
	var relic_mesh := SphereMesh.new()
	relic_mesh.radius = 0.48
	relic_mesh.height = 0.96
	relic.mesh = relic_mesh
	relic.position = Vector3(0,1.75,0)
	var relic_material := StandardMaterial3D.new()
	relic_material.albedo_color = lair["color"].lightened(0.22)
	relic_material.emission_enabled = true
	relic_material.emission = lair["color"].darkened(0.1)
	relic_material.roughness = 0.72
	relic.material_override = relic_material
	chamber.add_child(relic)
	var testimonies := {
		"greyfen_silt_cathedral": "A chapel keeper recorded the families taken by the royal census. The final bell was silenced by a living hand.",
		"cinderwatch_underfurnace": "An apprentice wrote that the furnace began as a way to destroy miners' debt contracts before it was turned against their names.",
		"blackpine_root_hollow": "A watch captain's final song lists the missing sentries by their childhood names, beyond the reach of the Crown's ledgers.",
		"highcrown_starless_vault": "A private chart shows the Heartfire was brought beneath the mountain under royal guard, not discovered there.",
		"westreach_gull_king_grave": "The admiral's private log says the ships hid witnesses in their holds and altered the manifests to save them.",
		"sunmere_buried_granary": "A steward hid the names of villages that refused the levy. Seed merchants carried the list south.",
		"southwatch_salt_grotto": "The grotto sheltered witnesses to the first Heartfire experiment. Their descendants still live along the southern coast."
	}
	var secret_name := "DungeonSecret_" + str(lair["id"])
	var secret_world: Vector3 = root.to_global(Vector3(side * 15.0,0.0,24.0))
	_make_interactable(secret_name, secret_world, "dungeon_secret", "A concealed regional testimony rests in this side chamber.")
	var secret_area := get_node_or_null(NodePath(secret_name)) as Area3D
	if secret_area != null:
		secret_area.global_position.y = root.global_position.y
		secret_area.set_meta("dungeon_id", str(lair["id"]))
		secret_area.set_meta("secret_text", str(testimonies.get(str(lair["id"]), "A witness's account survives in the stone.")))
		secret_area.set_meta("reward_name", str(lair["name"]) + " Hidden Testimony")


func _discover_dungeon_secret(target: Area3D) -> String:
	var dungeon_id := str(target.get_meta("dungeon_id", ""))
	if dungeon_id.is_empty():
		return "The chamber is silent."
	var flag := "dungeon_secret_discovered_" + dungeon_id
	if world_flags.has(flag):
		return "You have already preserved this testimony in the chronicle."
	world_flags.append(flag)
	var entry := str(target.get_meta("reward_name", "Hidden Testimony")) + ": " + str(target.get_meta("secret_text", "A witness's account survives in the stone."))
	_discover_codex_entry(entry)
	_apply_regional_testimony_consequence(dungeon_id)
	save_progress_silent()
	return "You uncover a hidden testimony. Its words are preserved in the chronicle. The people of this region may have something to say about it."


func _add_dungeon_biome_dressing(root: Node3D, dungeon_id: String, tint: Color, trim: Color) -> void:
	# Decorative set pieces are deliberately low-poly and non-interactive.
	# Their scale and placement reinforce each region's story without changing
	# collision routes or puzzle reachability.
	match dungeon_id:
		"greyfen_silt_cathedral":
			for side in [-1.0, 1.0]:
				var channel := _box(root, Vector3(0.42,0.055,13.0), Vector3(side * 7.15,0.035,24.0), Color(0.12,0.31,0.34), false)
				var water_mat := _mat(Color(0.12,0.31,0.34),0.24)
				water_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				water_mat.albedo_color = Color(0.12,0.31,0.34,0.72)
				channel.material_override = water_mat
			for z in [12.0, 36.0]:
				_box(root, Vector3(0.22,3.8,0.22), Vector3(-6.8,1.9,z), Color(0.18,0.22,0.20), false)
				_box(root, Vector3(0.22,3.8,0.22), Vector3(6.8,1.9,z), Color(0.18,0.22,0.20), false)
		"cinderwatch_underfurnace":
			for z in [13.0, 22.0, 31.0]:
				var fissure := _box(root, Vector3(8.0,0.045,0.16), Vector3(0,0.045,z), Color(0.54,0.16,0.055), false)
				var ember_mat := _mat(Color(0.75,0.20,0.045),0.48)
				ember_mat.emission_enabled = true
				ember_mat.emission = Color(0.62,0.09,0.015)
				fissure.material_override = ember_mat
			for side in [-1.0,1.0]:
				_box(root, Vector3(0.45,4.8,0.45), Vector3(side * 6.8,2.4,24.0), Color(0.16,0.12,0.11), false)
		"blackpine_root_hollow":
			for side in [-1.0,1.0]:
				for z in [12.0, 24.0, 36.0]:
					var root_mesh := MeshInstance3D.new()
					var root_shape := CylinderMesh.new()
					root_shape.top_radius = 0.12
					root_shape.bottom_radius = 0.30
					root_shape.height = 4.8
					root_mesh.mesh = root_shape
					root_mesh.position = Vector3(side * 7.25,2.3,z)
					root_mesh.rotation_degrees.z = side * 18.0
					root_mesh.material_override = _mat(Color(0.19,0.22,0.15))
					root.add_child(root_mesh)
		"highcrown_starless_vault":
			for i in range(9):
				var star := MeshInstance3D.new()
				var star_shape := SphereMesh.new()
				star_shape.radius = 0.17 if i % 3 == 0 else 0.11
				star_shape.height = star_shape.radius * 2.0
				star.mesh = star_shape
				star.position = Vector3(-5.0 + float(i) * 1.25,6.75,18.0 + sin(float(i) * 0.8) * 2.8)
				star.material_override = _mat(Color(0.72,0.78,0.88))
				root.add_child(star)
		"westreach_gull_king_grave":
			for side in [-1.0,1.0]:
				for z in [13.0, 24.0, 35.0]:
					var rib := MeshInstance3D.new()
					var rib_shape := CylinderMesh.new()
					rib_shape.top_radius = 0.16
					rib_shape.bottom_radius = 0.24
					rib_shape.height = 5.4
					rib.mesh = rib_shape
					rib.position = Vector3(side * 6.7,2.5,z)
					rib.rotation_degrees.z = side * 28.0
					rib.material_override = _texture_mat("res://textures/dungeon_wood.png", Color(0.72,0.66,0.56), 1.6)
					root.add_child(rib)
		"sunmere_buried_granary":
			for side in [-1.0,1.0]:
				for z in [13.0, 19.0, 29.0, 35.0]:
					var sack := MeshInstance3D.new()
					var sack_shape := SphereMesh.new()
					sack_shape.radius = 0.62
					sack_shape.height = 1.05
					sack.mesh = sack_shape
					sack.position = Vector3(side * 6.35,0.65,z)
					sack.scale = Vector3(1.0,0.85,0.8)
					sack.material_override = _mat(Color(0.43,0.34,0.20))
					root.add_child(sack)
		"southwatch_salt_grotto":
			for i in range(10):
				var crystal := MeshInstance3D.new()
				var crystal_shape := CylinderMesh.new()
				crystal_shape.top_radius = 0.025
				crystal_shape.bottom_radius = 0.28 + float(i % 3) * 0.08
				crystal_shape.height = 1.3 + float(i % 4) * 0.55
				crystal.mesh = crystal_shape
				crystal.position = Vector3(-6.6 + float(i % 5) * 3.3,0.75,12.0 + (float(i) / 5.0) * 21.0)
				crystal.rotation_degrees.z = float((i % 3) - 1) * 9.0
				crystal.material_override = _mat(Color(0.66,0.69,0.67),0.48)
				root.add_child(crystal)

func _enter_biome_dungeon(target: Area3D) -> String:
	var dungeon_id := str(target.get_meta("dungeon_id", ""))
	var boss_name := str(target.get_meta("boss_name", "Guardian"))
	var open_flag := "dungeon_open_" + dungeon_id
	if not world_flags.has(open_flag):
		world_flags.append(open_flag)
		_discover_codex_entry(str(target.name) + " — " + str(target.get_meta("description", "")))
	var entry: Vector3 = target.get_meta("entry_position", target.global_position + Vector3(0,0,5))
	if is_instance_valid(player):
		player.global_position = entry
		player.global_rotation.y = float(target.get_meta("dungeon_rotation_y", player.global_rotation.y))
		player.velocity = Vector3.ZERO
	var puzzle_flag := "dungeon_puzzle_" + dungeon_id
	if world_flags.has(puzzle_flag):
		var sentinel_name := "SealSentinel_" + dungeon_id
		if not defeated_enemies.has(boss_name):
			if not defeated_enemies.has(sentinel_name):
				_spawn_dungeon_sentinel(target)
			else:
				_spawn_biome_boss(target)
		save_progress_silent()
		_update_hud()
		var encounter_text := "The final chamber is silent." if defeated_enemies.has(boss_name) else ("The seal sentinel waits ahead." if not defeated_enemies.has(sentinel_name) else "The guardian waits beyond the broken seal.")
		return "You descend into %s. The three-mark seal is already solved. %s" % [str(target.name), encounter_text]
	save_progress_silent()
	_update_hud()
	return str(target.get_meta("description", "The seal opens.")) + " The entrance chamber is quiet. Find the three marked runes and follow the inscription."

func _spawn_dungeon_sentinel(target: Area3D) -> void:
	var dungeon_id := str(target.get_meta("dungeon_id", ""))
	var sentinel_name := "SealSentinel_" + dungeon_id
	if defeated_enemies.has(sentinel_name) or get_node_or_null(NodePath(sentinel_name)) != null:
		return
	var root := get_node_or_null(NodePath(str(target.get_meta("dungeon_root", "")))) as Node3D
	if root == null:
		return
	var spawn_pos: Vector3 = root.to_global(Vector3(0.0,0.0,34.0))
	var tint: Color = target.get_meta("boss_color", Color(0.45,0.42,0.38))
	_make_npc(sentinel_name, spawn_pos, tint.darkened(0.18), "The seal sentinel stirs. It was made to keep the witness below unheard.", true)
	var sentinel := get_node_or_null(NodePath(sentinel_name)) as Area3D
	if sentinel != null:
		sentinel.set_meta("health", 7)
		sentinel.set_meta("boss", true)
		sentinel.set_meta("boss_damage", 12)
		sentinel.set_meta("phase_message", "The sentinel's runes flare. Its final ward is breaking!")
		sentinel.set_meta("boss_cooldown", 1.35)
		sentinel.set_meta("dungeon_id", dungeon_id)
		sentinel.set_meta("dungeon_floor_y", float(target.get_meta("dungeon_floor_y", -24.0)))
		sentinel.global_position.y = float(target.get_meta("dungeon_floor_y", -24.0))
		var model := sentinel.get_node_or_null("CharacterModel") as Node3D
		if model != null:
			model.scale = Vector3(1.12,1.12,1.12)
			var title := Label3D.new()
			title.name = "SentinelTitle"
			title.text = "◆ SEAL SENTINEL ◆"
			title.position = Vector3(0,3.0,0)
			title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			title.no_depth_test = true
			title.font_size = 25
			title.modulate = Color(0.78,0.72,0.60)
			model.add_child(title)

func _spawn_biome_boss(target: Area3D) -> void:
	var boss_name := str(target.get_meta("boss_name", "Guardian"))
	if defeated_enemies.has(boss_name) or get_node_or_null(NodePath(boss_name)) != null:
		return
	var spawn_pos: Vector3 = target.get_meta("boss_position", target.position + Vector3(0,0,44))
	var tint: Color = target.get_meta("boss_color", Color(0.5,0.4,0.3))
	_make_npc(boss_name, spawn_pos, tint, str(target.get_meta("boss_line", boss_name + ": The old names will not leave this place.")), true)
	var boss := get_node_or_null(NodePath(boss_name)) as Area3D
	if boss != null:
		boss.set_meta("health", 10)
		boss.set_meta("boss", true)
		boss.set_meta("boss_damage", 18)
		boss.set_meta("boss_cooldown", 1.05)
		boss.set_meta("dungeon_id", str(target.get_meta("dungeon_id", "")))
		boss.set_meta("dungeon_floor_y", float(target.get_meta("dungeon_floor_y", -24.0)))
		boss.global_position.y = float(target.get_meta("dungeon_floor_y", -24.0))
		var model := boss.get_node_or_null("CharacterModel") as Node3D
		if model != null:
			model.scale = Vector3(1.35,1.35,1.35)
			var crown := Label3D.new()
			crown.name = "BossTitle"
			crown.text = "◆ REGIONAL GUARDIAN ◆"
			crown.position = Vector3(0,3.35,0)
			crown.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			crown.no_depth_test = true
			crown.font_size = 30
			crown.modulate = Color(0.91,0.70,0.42)
			model.add_child(crown)

func _activate_dungeon_rune(target: Area3D) -> String:
	var dungeon_id := str(target.get_meta("dungeon_id", ""))
	var rune_index := int(target.get_meta("rune_index", -1))
	var order: Array = target.get_meta("rune_order", [0,1,2])
	var progress_flag := "dungeon_rune_progress_" + dungeon_id + "_"
	var current := 0
	# Progress must be contiguous. This repairs malformed/partial legacy flags
	# instead of allowing a later rune to count as an earlier missing step.
	for step in range(1, 4):
		if world_flags.has(progress_flag + str(step)):
			if step == current + 1:
				current = step
			else:
				for stale_step in range(step, 4):
					world_flags.erase(progress_flag + str(stale_step))
				break
		else:
			for stale_step in range(step + 1, 4):
				world_flags.erase(progress_flag + str(stale_step))
			break
	if current >= 3:
		return "The rune sequence is already complete. The final seal has opened."
	if rune_index != int(order[current]):
		for step in range(1,4):
			world_flags.erase(progress_flag + str(step))
		save_progress_silent()
		return "The mark answers with a dull pulse. The sequence resets; study the inscription and begin again."
	current += 1
	world_flags.append(progress_flag + str(current))
	if current < 3:
		save_progress_silent()
		return "The rune answers. %d of 3 marks aligned." % current
	var puzzle_flag := "dungeon_puzzle_" + dungeon_id
	if not world_flags.has(puzzle_flag):
		world_flags.append(puzzle_flag)
	var gate_name := str(target.get_meta("gate_name", ""))
	var gate := get_node_or_null(NodePath(gate_name)) as Area3D
	if gate != null:
		_spawn_dungeon_sentinel(gate)
	save_progress_silent()
	_update_hud()
	return "The three marks align. A deep mechanism turns behind the wall. A seal sentinel steps into the final chamber."

func _open_dungeon_cache(target: Area3D) -> String:
	var dungeon_id := str(target.get_meta("dungeon_id", ""))
	if not world_flags.has("dungeon_puzzle_" + dungeon_id):
		return "The reliquary is locked. The three chamber runes must be aligned first."
	var reward_flag := "dungeon_cache_claimed_" + dungeon_id
	if world_flags.has(reward_flag):
		return "The reliquary is empty. Its contents have already been claimed."
	world_flags.append(reward_flag)
	var expansion := get_node_or_null("V40OpenWorldExpansion")
	if expansion != null:
		expansion.call("award_coins", 45, "Regional dungeon reliquary")
	var testimonies := {
		"greyfen_silt_cathedral":"The drowned census lists families removed from the royal roll. A clerk's final note says the names were sent to the Heartfire, not lost to the flood.",
		"cinderwatch_underfurnace":"The missing miners were ordered to feed the furnace with the wage ledger. Their names were the fuel that kept the royal wards burning.",
		"blackpine_root_hollow":"The northern watch hid its roll of the dead inside the root choir. The Crown's collectors could take memories from people, but not from a song shared by the living.",
		"highcrown_starless_vault":"The observatory recorded a recurring absence in the sky: each time the Heartfire was fed, one star vanished from the royal charts. The missing star marks the first mass taking.",
		"westreach_gull_king_grave":"The admiral's sealed manifest proves that ships carried memory ledgers between the island and the capital. The crews were struck from the record before they sailed.",
		"sunmere_buried_granary":"The granary's double books count grain in one column and stolen names in the other. Entire villages were harvested to keep the capital's winter stores full.",
		"southwatch_salt_grotto":"The salt tablets preserve witness names that the tide could not wash away. The royal order demanded the tablets be ground down after the last transport departed."
	}
	var testimony := str(testimonies.get(dungeon_id, "A preserved account of the people erased from this region's record."))
	_discover_codex_entry(str(target.get_meta("reward_name", "Regional Reliquary")) + ": " + testimony)
	_apply_regional_testimony_consequence(dungeon_id)
	save_progress_silent()
	return "The reliquary opens. You recover 45 crowns and a preserved testimony linking this region to the Crown's memory harvest. The testimony will change how its survivors speak to you."

# v95: testimony is a world event, not just a collectible. These flags deliberately
# live in the legacy world_flags array so v1-v16 saves remain readable.
func _apply_regional_testimony_consequence(dungeon_id: String) -> void:
	var event_flag := "regional_testimony_shared_" + dungeon_id
	if world_flags.has(event_flag):
		return
	world_flags.append(event_flag)
	var regional_contacts := {
		"greyfen_silt_cathedral": ["Lysa", "Greyfen families"],
		"cinderwatch_underfurnace": ["Orin", "Cinderwatch miners"],
		"blackpine_root_hollow": ["Brother Cael", "Blackpine watch"],
		"highcrown_starless_vault": ["Elowen", "High Crown scholars"],
		"westreach_gull_king_grave": ["Dain", "Westreach sailors"],
		"sunmere_buried_granary": ["Nessa", "Sunmere growers"],
		"southwatch_salt_grotto": ["Sable the Tracker", "Southwatch keepers"]
	}
	var contact: Array = regional_contacts.get(dungeon_id, [])
	if not contact.is_empty():
		var contact_name := str(contact[0])
		world_flags.append("regional_testimony_contact_" + contact_name.to_lower().replace(" ", "_"))
		npc_dispositions[contact_name] = "trusting"
		var resident := get_node_or_null(NodePath(contact_name))
		if resident != null:
			resident.set_meta("disposition", "trusting")
	_record_quest_event("Regional testimony preserved: " + dungeon_id.replace("_", " ") + ". Survivors can now respond to the evidence.")

func _regional_testimony_reaction(npc_name: String) -> String:
	var reactions := {
		"Lysa": ["greyfen_silt_cathedral", "Lysa: The names in that testimony match the gaps in our family book. I will read them aloud at the chapel. No one here will be crossed out quietly again."],
		"Orin": ["cinderwatch_underfurnace", "Orin: The wage ledger was never lost. They burned the miners' names to keep the furnace alive. I'll put every recovered name on the guild wall."],
		"Brother Cael": ["blackpine_root_hollow", "Brother Cael: The root choir kept what the Crown tried to erase. I will add those voices to the watch bell. The dead deserve witnesses, not silence."],
		"Elowen": ["highcrown_starless_vault", "Elowen: The missing stars were not an omen. They were a record. I will preserve the observatory account so the truth can outlive the Crown."],
		"Dain": ["westreach_gull_king_grave", "Dain: Those manifests prove the ships carried more than cargo. I'll tell the harbor crews. The sea kept their passage; we can keep their names."],
		"Nessa": ["sunmere_buried_granary", "Nessa: A second ledger for stolen names... then even the harvest was made to serve the Crown. I'll share the true accounts with every farmstead."],
		"Sable the Tracker": ["southwatch_salt_grotto", "Sable: The salt tablets survived because someone hid them where the tide could not reach. I'll carry the names along the watch road." ]
	}
	if not reactions.has(npc_name):
		return ""
	var reaction: Array = reactions[npc_name]
	if not world_flags.has("regional_testimony_shared_" + str(reaction[0])):
		return ""
	var spoken_flag := "regional_reaction_heard_" + npc_name.to_lower().replace(" ", "_")
	if world_flags.has(spoken_flag):
		return ""
	world_flags.append(spoken_flag)
	_record_quest_event("A survivor responded to the regional testimony: " + npc_name + ".")
	save_progress_silent()
	return str(reaction[1])

func _make_quest_item(item_name: String, pos: Vector3, item_id: String, description: String) -> void:
	_make_interactable(item_name, pos, "quest_item", description)
	var item := get_node_or_null(NodePath(item_name)) as Area3D
	if item != null:
		item.set_meta("quest_item_id", item_id)


func _build_v67_echo_sites() -> void:
	# Optional exploration chain: one memory shrine in each major region.
	# All positions are snapped to the same terrain function used by collision.
	var sites: Array[Dictionary] = [
		{"id": "valdris", "name": "The First Witness", "pos": Vector3(43, 0, 72), "tint": Color(0.68, 0.52, 0.30), "line": "A farmer's name is carved beneath the royal seal. The first witness remembers the Crown before it learned to erase."},
		{"id": "greyfen", "name": "The Silt Witness", "pos": Vector3(-128, 0, 48), "tint": Color(0.36, 0.65, 0.60), "line": "A marsh-born voice speaks through the stone. The drowned were counted as cargo, not people."},
		{"id": "cinderwatch", "name": "The Ember Witness", "pos": Vector3(132, 0, 48), "tint": Color(0.82, 0.37, 0.20), "line": "A miner's last breath lingers in the warm rock. The furnaces were fed with more than coal."},
		{"id": "blackpine", "name": "The Root Witness", "pos": Vector3(-54, 0, -137), "tint": Color(0.43, 0.66, 0.39), "line": "The roots remember every body buried without a name. The forest has never accepted the Crown's silence."},
		{"id": "high_crown", "name": "The Star Witness", "pos": Vector3(50, 0, -240), "tint": Color(0.55, 0.67, 0.86), "line": "A star is reflected in the dark stone though the sky is clouded. The royal line was chosen, not ordained."},
		{"id": "westreach", "name": "The Tide Witness", "pos": Vector3(-320, 0, 0), "tint": Color(0.39, 0.66, 0.76), "line": "Salt has preserved a sailor's testimony. The western ships carried prisoners beneath their manifests."},
		{"id": "sunmere", "name": "The Harvest Witness", "pos": Vector3(300, 0, -55), "tint": Color(0.82, 0.68, 0.36), "line": "A field ledger names the families who vanished between harvests. The empty granaries were never empty."},
		{"id": "southwatch", "name": "The Salt Witness", "pos": Vector3(145, 0, 220), "tint": Color(0.65, 0.73, 0.77), "line": "The sea returns one final name. The island's seven accounts were never separate crimes."}
	]
	for site in sites:
		var site_id := str(site["id"])
		var site_name := str(site["name"])
		var site_pos: Vector3 = site["pos"]
		var site_tint: Color = site["tint"]
		_make_interactable(site_name, site_pos, "echo_shrine", str(site["line"]))
		var shrine := get_node_or_null(NodePath(site_name)) as Area3D
		if shrine == null:
			continue
		shrine.set_meta("echo_id", site_id)
		# A compact, unmistakable silhouette: weathered plinth, split uprights,
		# and a suspended memory-stone with a restrained emissive glow.
		var plinth := _box(shrine, Vector3(2.5, 0.48, 2.1), Vector3(0, 0.24, 0), Color(0.25, 0.26, 0.24), false)
		plinth.material_override = _mat(Color(0.25, 0.26, 0.24))
		_box(shrine, Vector3(0.28, 2.15, 0.28), Vector3(-0.78, 1.48, 0), Color(0.31, 0.30, 0.26), false)
		_box(shrine, Vector3(0.28, 2.15, 0.28), Vector3(0.78, 1.48, 0), Color(0.31, 0.30, 0.26), false)
		_box(shrine, Vector3(1.95, 0.24, 0.34), Vector3(0, 2.58, 0), Color(0.31, 0.30, 0.26), false)
		var memory_stone := MeshInstance3D.new()
		memory_stone.name = "MemoryStone"
		var stone_mesh := SphereMesh.new()
		stone_mesh.radius = 0.38
		stone_mesh.height = 0.82
		memory_stone.mesh = stone_mesh
		memory_stone.position = Vector3(0, 1.63, -0.08)
		var stone_material := StandardMaterial3D.new()
		stone_material.albedo_color = site_tint.darkened(0.28)
		stone_material.emission_enabled = true
		stone_material.emission = site_tint * 0.42
		stone_material.roughness = 0.38
		memory_stone.material_override = stone_material
		memory_stone.add_to_group("echo_shrine_visuals")
		shrine.add_child(memory_stone)


func _build_v68_traversal_landmarks() -> void:
	# Three short, authored routes use the same height field as the island mesh.
	# Their stepping slabs provide readable footing without flattening the terrain.
	var routes: Array[Dictionary] = [
		{
			"id": "ashenspire_switchback", "name": "The Ashenspire Switchback",
			"points": [Vector2(28, -174), Vector2(44, -190), Vector2(35, -207), Vector2(58, -222), Vector2(77, -239)],
			"line": "The old watch road climbs in deliberate turns. From this ledge, the northern peaks hide the Crown's road beyond the island. The sentries built for retreat, not conquest."
		},
		{
			"id": "greyfen_causeway", "name": "The Drowned Causeway",
			"points": [Vector2(-174, 18), Vector2(-158, 29), Vector2(-143, 43), Vector2(-126, 50), Vector2(-109, 63)],
			"line": "Flat stones cross the drowned ground where no road should remain. Each bears a family mark. The Crown's surveyors counted the causeway as empty land."
		},
		{
			"id": "sunmere_overlook", "name": "The Sunmere High Path",
			"points": [Vector2(246, -119), Vector2(266, -105), Vector2(280, -83), Vector2(301, -67), Vector2(322, -46)],
			"line": "The terrace path ends above the golden fields. The old granary towers align with the western ridge; this was a signal route, used to warn villages before the royal collectors arrived."
		}
	]
	for route in routes:
		var route_points: Array = route["points"]
		for leg in range(route_points.size() - 1):
			var start: Vector2 = route_points[leg]
			var finish: Vector2 = route_points[leg + 1]
			for step in range(8):
				var t := float(step) / 8.0
				var sample: Vector2 = start.lerp(finish, t)
				# These are embedded route markers over already-collidable ground;
				# leaving them visual-only avoids artificial lips along the trail.
				var slab := _box(self, Vector3(3.8, 0.12, 2.65), Vector3(sample.x, _terrain_height(sample.x, sample.y) + 0.04, sample.y), Color(0.30, 0.31, 0.29), false)
				slab.material_override = _mat(Color(0.30, 0.31, 0.29))
		var end_point: Vector2 = route_points[route_points.size() - 1]
		var end_height := _terrain_height(end_point.x, end_point.y)
		var marker := Node3D.new()
		marker.name = str(route["id"]) + "_marker"
		marker.position = Vector3(end_point.x, end_height, end_point.y)
		add_child(marker)
		_box(marker, Vector3(0.42, 2.4, 0.42), Vector3(-1.0, 1.2, 0), Color(0.25, 0.23, 0.20), false)
		_box(marker, Vector3(0.42, 2.4, 0.42), Vector3(1.0, 1.2, 0), Color(0.25, 0.23, 0.20), false)
		_box(marker, Vector3(2.8, 0.3, 0.42), Vector3(0, 2.35, 0), Color(0.34, 0.31, 0.25), false)
		var discovery_name := str(route["name"])
		_make_interactable(discovery_name, Vector3(end_point.x, 0, end_point.y), "v68_landmark", str(route["line"]))
		var discovery := get_node_or_null(NodePath(discovery_name)) as Area3D
		if discovery != null:
			discovery.set_meta("landmark_id", str(route["id"]))





func _build_v87_world_navigation_landmarks() -> void:
	# v87: make long-distance travel legible through authored, diegetic landmarks.
	# All decoration is static and deliberately low-poly for the Compatibility renderer.
	var old_stone := _mat(Color(0.29, 0.30, 0.29))
	var worn_stone := _mat(Color(0.39, 0.37, 0.31))
	var dark_wood := _mat(Color(0.19, 0.13, 0.085))
	var iron := _mat(Color(0.20, 0.22, 0.21))

	# The Greyfen crossing becomes a visible, continuous causeway rather than
	# a set of isolated stepping stones. Each deck segment follows the heightfield.
	var causeway_points: Array[Vector2] = [
		Vector2(-174, 18), Vector2(-164, 25), Vector2(-153, 33),
		Vector2(-142, 41), Vector2(-131, 48), Vector2(-120, 56), Vector2(-109, 63)
	]
	for i in range(causeway_points.size() - 1):
		var a: Vector2 = causeway_points[i]
		var b: Vector2 = causeway_points[i + 1]
		var delta := b - a
		var length := delta.length()
		var midpoint := (a + b) * 0.5
		var h := (_terrain_height(a.x, a.y) + _terrain_height(b.x, b.y)) * 0.5
		# The stone ribbon sits over collidable ground. Keep its side faces out
		# of the movement path so entry stays smooth from either bank.
		var deck := _box(self, Vector3(4.6, 0.42, length + 0.45), Vector3(midpoint.x, h - 0.13, midpoint.y), Color(0.31, 0.32, 0.30), false)
		deck.material_override = old_stone
		deck.rotation.y = atan2(delta.x, delta.y)
		for side in [-1.0, 1.0]:
			var rail_pos: Vector3 = Vector3(midpoint.x, h + 0.95, midpoint.y) + Vector3(-delta.y, 0, delta.x).normalized() * float(side) * 2.05
			var post := _box(self, Vector3(0.22, 1.25, 0.22), rail_pos, Color(0.25, 0.20, 0.14), false)
			post.material_override = dark_wood

	# Junction stones are deliberately readable at a distance and carry no UI marker.
	_v87_make_route_marker(Vector3(-18, 0, 22), "THE DROWNED CAUSEWAY", "GREYFEN", old_stone, worn_stone, dark_wood)
	_v87_make_route_marker(Vector3(48, 0, 2), "CINDERWATCH ROAD", "THE EASTERN HOLDS", old_stone, worn_stone, dark_wood)
	_v87_make_route_marker(Vector3(28, 0, -174), "ASHENSPIRE", "THE NORTHERN WATCH", old_stone, worn_stone, dark_wood)
	_v87_make_route_marker(Vector3(246, 0, -119), "SUNMERE", "THE HIGH PATH", old_stone, worn_stone, dark_wood)

	# A distant beacon gives the northern ridge a recognizable navigation silhouette.
	var beacon_pos := Vector3(77, _terrain_height(77, -239), -239)
	var beacon := Node3D.new()
	beacon.name = "AshenspireBeacon"
	beacon.position = beacon_pos
	add_child(beacon)
	var beacon_base := _box(beacon, Vector3(3.8, 0.8, 3.8), Vector3(0, 0.4, 0), Color(0.28, 0.27, 0.24), true)
	beacon_base.material_override = old_stone
	var beacon_pillar := _box(beacon, Vector3(1.15, 6.2, 1.15), Vector3(0, 3.7, 0), Color(0.24, 0.20, 0.15), true)
	beacon_pillar.material_override = dark_wood
	var beacon_cap := _box(beacon, Vector3(2.4, 0.35, 2.4), Vector3(0, 6.55, 0), Color(0.30, 0.29, 0.25), false)
	beacon_cap.material_override = worn_stone
	var flame := MeshInstance3D.new()
	var flame_mesh := SphereMesh.new()
	flame_mesh.radius = 0.48
	flame_mesh.height = 1.0
	flame.mesh = flame_mesh
	flame.position = Vector3(0, 7.25, 0)
	var flame_mat := StandardMaterial3D.new()
	flame_mat.albedo_color = Color(0.78, 0.36, 0.12)
	flame_mat.emission_enabled = true
	flame_mat.emission = Color(0.38, 0.10, 0.025)
	flame.material_override = flame_mat
	beacon.add_child(flame)
	var beacon_label := Label3D.new()
	beacon_label.text = "ASHENSPIRE WATCH"
	beacon_label.position = Vector3(0, 8.4, 0)
	beacon_label.font_size = 30
	beacon_label.outline_size = 6
	beacon_label.modulate = Color(0.82, 0.72, 0.53)
	beacon.add_child(beacon_label)

func _v87_make_route_marker(pos: Vector3, destination_a: String, destination_b: String, stone: Material, trim: Material, wood: Material) -> void:
	pos.y = _terrain_height(pos.x, pos.z)
	var marker := Node3D.new()
	marker.name = "RouteMarker_" + str(int(pos.x)) + "_" + str(int(pos.z))
	marker.position = pos
	add_child(marker)
	var post := _box(marker, Vector3(0.42, 3.2, 0.42), Vector3(0, 1.6, 0), Color(0.2, 0.16, 0.11), false)
	post.material_override = wood
	var beam := _box(marker, Vector3(2.5, 0.18, 0.28), Vector3(0, 2.75, 0), Color(0.2, 0.16, 0.11), false)
	beam.material_override = wood
	var board := _box(marker, Vector3(2.15, 0.58, 0.16), Vector3(0, 2.38, -0.04), Color(0.38, 0.33, 0.25), false)
	board.material_override = stone
	var trim_line := _box(marker, Vector3(1.95, 0.08, 0.08), Vector3(0, 2.12, -0.14), Color(0.25, 0.23, 0.19), false)
	trim_line.material_override = trim
	var label := Label3D.new()
	label.text = destination_a + "\n" + destination_b
	label.position = Vector3(0, 3.15, -0.19)
	label.font_size = 22
	label.outline_size = 5
	label.modulate = Color(0.87, 0.77, 0.58)
	marker.add_child(label)


func _make_interactable(interactable_name: String, pos: Vector3, kind: String, description: String) -> void:
	var area := Area3D.new()
	area.name = interactable_name
	area.add_to_group("player_interaction_targets")
	if kind == "crown_arena_exit" or kind == "crown_first_door" or kind == "warm_room_memory" or kind == "ninth_witness_clue" or kind == "vesper_refrain":
		pos.y = 0.06 if kind == "vesper_refrain" else (1.38 if kind != "crown_arena_exit" else 0.8)
	else:
		pos.y = _terrain_height(pos.x, pos.z) + pos.y
	area.position = pos
	area.set_meta("interactable", kind)
	area.set_meta("npc_name", interactable_name)
	area.set_meta("description", description)
	var marker := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.8, 1.1, 0.25)
	marker.mesh = mesh
	marker.position.y = 0.8
	marker.material_override = _mat(Color(0.30, 0.23, 0.16))
	area.add_child(marker)
	# Give every point of interest its own readable silhouette instead of a generic marker.
	match kind:
		"noticeboard":
			marker.visible = false
			_box(area, Vector3(1.9,1.35,0.18), Vector3(0,1.25,0), Color(0.25,0.15,0.09), false)
			_box(area, Vector3(2.1,0.14,0.25), Vector3(0,2.0,0), Color(0.16,0.10,0.06), false)
			_box(area, Vector3(0.12,2.1,0.18), Vector3(-0.82,1.25,0), Color(0.18,0.12,0.08), false)
			_box(area, Vector3(0.12,2.1,0.18), Vector3(0.82,1.25,0), Color(0.18,0.12,0.08), false)
		"bell":
			marker.visible = false
			# The village bell is the prologue's visual anchor. Give it a stable,
			# timber-and-stone frame and a flared bronze body with a visible crack.
			var bell_wood := _texture_mat("res://textures/timber_dark.png", Color(0.78,0.62,0.43), 1.2)
			var bell_iron := _texture_mat("res://textures/iron_aged.png", Color(0.72,0.66,0.48), 1.0)
			for side in [-1.0, 1.0]:
				_box(area, Vector3(0.30,4.65,0.32), Vector3(side * 0.94,2.32,0), bell_wood, true)
				_box(area, Vector3(0.86,0.48,0.88), Vector3(side * 0.94,0.24,0), _texture_mat("res://textures/dungeon_stone.png", Color(0.72,0.68,0.58), 1.0), true)
				var brace := _box(area, Vector3(1.42,0.22,0.24), Vector3(side * 0.48,3.66,0), bell_wood, false)
				brace.rotation.z = -side * 0.58
			_box(area, Vector3(2.75,0.38,0.42), Vector3(0,4.58,0), bell_wood, true)
			_box(area, Vector3(2.55,0.10,0.54), Vector3(0,4.83,0), bell_iron, false)
			var bell_pivot := Node3D.new()
			bell_pivot.name = "BellPivot"
			bell_pivot.position = Vector3(0,4.34,0)
			area.add_child(bell_pivot)
			var bell_material := StandardMaterial3D.new()
			bell_material.albedo_color = Color(0.48,0.31,0.13)
			bell_material.metallic = 0.62
			bell_material.roughness = 0.42
			var bell_body := MeshInstance3D.new()
			bell_body.name = "BellBody"
			var bell_shape := CylinderMesh.new()
			bell_shape.top_radius = 0.23
			bell_shape.bottom_radius = 0.50
			bell_shape.height = 0.88
			bell_shape.radial_segments = 16
			bell_body.mesh = bell_shape
			bell_body.position.y = -0.58
			bell_body.material_override = bell_material
			bell_pivot.add_child(bell_body)
			var bell_rim := MeshInstance3D.new()
			var rim_mesh := TorusMesh.new()
			rim_mesh.inner_radius = 0.44
			rim_mesh.outer_radius = 0.51
			rim_mesh.rings = 16
			rim_mesh.ring_segments = 8
			bell_rim.mesh = rim_mesh
			bell_rim.position.y = -1.00
			bell_rim.material_override = bell_material
			bell_pivot.add_child(bell_rim)
			var crown_loop := MeshInstance3D.new()
			var loop_mesh := TorusMesh.new()
			loop_mesh.inner_radius = 0.12
			loop_mesh.outer_radius = 0.19
			loop_mesh.rings = 12
			loop_mesh.ring_segments = 8
			crown_loop.mesh = loop_mesh
			crown_loop.position.y = -0.08
			crown_loop.material_override = bell_iron
			bell_pivot.add_child(crown_loop)
			var clapper := MeshInstance3D.new()
			var clapper_mesh := CylinderMesh.new()
			clapper_mesh.top_radius = 0.035
			clapper_mesh.bottom_radius = 0.045
			clapper_mesh.height = 0.48
			clapper.mesh = clapper_mesh
			clapper.position.y = -1.16
			clapper.material_override = bell_iron
			bell_pivot.add_child(clapper)
			var clapper_end := MeshInstance3D.new()
			var clapper_ball := SphereMesh.new()
			clapper_ball.radius = 0.12
			clapper_ball.height = 0.20
			clapper_end.mesh = clapper_ball
			clapper_end.position.y = -1.43
			clapper_end.material_override = bell_iron
			bell_pivot.add_child(clapper_end)
			var crack := MeshInstance3D.new()
			var crack_mesh := BoxMesh.new()
			crack_mesh.size = Vector3(0.055,0.36,0.025)
			crack.mesh = crack_mesh
			crack.position = Vector3(0.04,-0.59,-0.47)
			crack.rotation.z = -0.16
			crack.material_override = _mat(Color(0.12,0.10,0.08),0.8)
			bell_pivot.add_child(crack)
		"grave":
			marker.visible = false
			_box(area, Vector3(1.35,0.35,0.85), Vector3(0,0.22,0), Color(0.31,0.32,0.31), false)
			_box(area, Vector3(0.78,1.1,0.20), Vector3(0,0.85,-0.15), Color(0.39,0.40,0.37), false)
			_box(area, Vector3(0.24,0.13,0.13), Vector3(0.38,0.4,0.35), Color(0.43,0.25,0.12), false)
		"tomas_memory_clue":
			marker.visible = false
			if interactable_name == "Mill Shift Sliver":
				var board_wood := _texture_mat("res://textures/timber_dark.png", Color(0.54,0.39,0.25), 1.1)
				var board_iron := _texture_mat("res://textures/iron_aged.png", Color(0.56,0.48,0.34), 1.0)
				for side in [-0.52, 0.52]:
					_box(area, Vector3(0.12,1.35,0.14), Vector3(side,0.68,0), board_wood, false)
				_box(area, Vector3(1.25,0.78,0.14), Vector3(0,1.08,0), board_wood, false)
				for index in range(4):
					_box(area, Vector3(0.04,0.34,0.035), Vector3(-0.40 + float(index) * 0.24,1.12,-0.09), board_iron, false)
			elif interactable_name == "Caller’s Clapper Shim":
				_box(area, Vector3(0.72,0.38,0.58), Vector3(0,0.22,0), _texture_mat("res://textures/dungeon_stone.png", Color(0.33,0.35,0.34), 1.0), false)
				var shim := _box(area, Vector3(0.58,0.07,0.22), Vector3(0,0.48,0), _texture_mat("res://textures/iron_aged.png", Color(0.58,0.37,0.17), 1.0), false)
				shim.rotation.y = -0.12
			else:
				var cup := MeshInstance3D.new()
				var cup_mesh := CylinderMesh.new()
				cup_mesh.top_radius = 0.28
				cup_mesh.bottom_radius = 0.21
				cup_mesh.height = 0.34
				cup_mesh.radial_segments = 12
				cup.mesh = cup_mesh
				cup.position = Vector3(0,0.24,0)
				cup.material_override = _mat(Color(0.48,0.39,0.30), 0.92)
				area.add_child(cup)
				var cup_rim := MeshInstance3D.new()
				var rim_mesh := TorusMesh.new()
				rim_mesh.inner_radius = 0.24
				rim_mesh.outer_radius = 0.29
				rim_mesh.rings = 10
				rim_mesh.ring_segments = 12
				cup_rim.mesh = rim_mesh
				cup_rim.position.y = 0.42
				cup_rim.material_override = _mat(Color(0.48,0.39,0.30), 0.92)
				area.add_child(cup_rim)
		"tomas_memory_marker":
			marker.visible = false
			_box(area, Vector3(1.2,0.38,0.72), Vector3(0,0.2,0), _texture_mat("res://textures/dungeon_stone.png", Color(0.38,0.39,0.36), 1.0), false)
			_box(area, Vector3(0.84,0.82,0.22), Vector3(0,0.78,-0.12), _texture_mat("res://textures/dungeon_stone.png", Color(0.45,0.43,0.38), 1.0), false)
			var inscription := Label3D.new()
			inscription.name = "TomasMemoryInscription"
			inscription.position = Vector3(0,0.82,-0.245)
			inscription.rotation_degrees.x = -8.0
			inscription.font_size = 26
			inscription.pixel_size = 0.006
			inscription.outline_size = 5
			inscription.modulate = Color(0.86,0.77,0.58)
			inscription.no_depth_test = true
			area.add_child(inscription)
		"inspect":
			marker.visible = false
			_box(area, Vector3(2.0,0.8,1.25), Vector3(0,1.0,0), Color(0.28,0.18,0.10), false)
			for side in [-1.0,1.0]:
				var wheel := MeshInstance3D.new()
				var wheel_mesh := CylinderMesh.new()
				wheel_mesh.top_radius = 0.48
				wheel_mesh.bottom_radius = 0.48
				wheel_mesh.height = 0.16
				wheel.mesh = wheel_mesh
				wheel.position = Vector3(side * 0.95,0.48,0.68)
				wheel.rotation_degrees.x = 90
				wheel.material_override = _mat(Color(0.13,0.10,0.07))
				area.add_child(wheel)
		"shrine":
			marker.visible = false
			_box(area, Vector3(1.2,0.65,0.9), Vector3(0,0.35,0), Color(0.35,0.35,0.32), false)
			_box(area, Vector3(0.18,0.7,0.18), Vector3(0,1.0,0), Color(0.24,0.20,0.16), false)
		"cellar":
			marker.visible = false
			_box(area, Vector3(2.2,0.16,1.7), Vector3(0,0.12,0), Color(0.20,0.13,0.08), false)
			_box(area, Vector3(0.12,0.24,1.75), Vector3(-1.0,0.22,0), Color(0.42,0.30,0.17), false)
			_box(area, Vector3(0.12,0.24,1.75), Vector3(1.0,0.22,0), Color(0.42,0.30,0.17), false)
		"echo_shrine":
			marker.visible = false
		"memorial":
			marker.visible = false
			_box(area, Vector3(1.4,1.6,0.3), Vector3(0,1.0,0), Color(0.37,0.38,0.36), false)
			_box(area, Vector3(1.8,0.18,0.45), Vector3(0,0.18,0), Color(0.27,0.28,0.27), false)
		"lantern":
			marker.visible = false
		"smelter_secret":
			marker.visible = false
			_box(area, Vector3(2.6,2.2,1.8), Vector3(0,1.1,0), Color(0.20,0.17,0.15), false)
			_box(area, Vector3(1.1,0.35,0.18), Vector3(0,0.8,-0.95), Color(0.42,0.17,0.08), false)
		"quest_item":
			marker.visible = true
			marker.scale = Vector3(0.48,0.42,0.32)
			marker.material_override = _mat(Color(0.72,0.57,0.30),0.55)
		"greyfen_board", "cinder_board":
			marker.visible = false
			_box(area, Vector3(1.7,1.25,0.16), Vector3(0,1.2,0), Color(0.24,0.16,0.10), false)
			_box(area, Vector3(1.9,0.12,0.2), Vector3(0,1.85,0), Color(0.16,0.10,0.06), false)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 3.8
	collision.shape = shape
	area.add_child(collision)
	add_child(area)


func _swing_old_bell(target: Area3D) -> void:
	var pivot := target.get_node_or_null("BellPivot") as Node3D
	if not is_instance_valid(pivot):
		return
	pivot.rotation.z = 0.0
	var swing := create_tween()
	swing.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	swing.tween_property(pivot, "rotation:z", deg_to_rad(9.0), 0.13)
	swing.tween_property(pivot, "rotation:z", deg_to_rad(-6.5), 0.19)
	swing.tween_property(pivot, "rotation:z", deg_to_rad(4.0), 0.22)
	swing.tween_property(pivot, "rotation:z", 0.0, 0.28).set_ease(Tween.EASE_IN)

func _tomas_memory_clue_count() -> int:
	return int(world_flags.has("tomas_clue_rota")) + int(world_flags.has("tomas_clue_shim")) + int(world_flags.has("tomas_clue_cup"))

func _refresh_tomas_memory_marker() -> void:
	var marker := get_node_or_null("Mill Caller Stone") as Area3D
	if marker == null:
		return
	var inscription := marker.get_node_or_null("TomasMemoryInscription") as Label3D
	if inscription == null:
		return
	var resolved := world_flags.has("tomas_memory_resolved")
	inscription.visible = resolved
	if world_flags.has("tomas_memory_public"):
		inscription.text = "IVEN?\nCORRECT US"
	elif world_flags.has("tomas_memory_private"):
		inscription.text = "A WORKER LIVED\nTHE NAME IS KEPT"
	else:
		inscription.text = ""
	marker.set_meta("tomas_memory_resolved", resolved)

func _use_nessa_hearth() -> String:
	var recipes := ["recipe_ash_thyme_broth", "recipe_wintermint_tonic"]
	var learned_any := false
	for recipe_flag in recipes:
		if not world_flags.has(recipe_flag):
			world_flags.append(recipe_flag)
			learned_any = true
	if learned_any:
		_discover_codex_entry("NESSA'S HEARTH RECIPES — Ash-thyme and Fen Saffron make Hearthside Broth. Blackpine Winter Mint steeped with a Sealed Spring Flask makes a restorative Wintermint Tonic. Gathered ingredients are optional travel supplies; neither recipe is required to finish a story route.")
		save_progress_silent()
		return "Nessa's recipe card: Ash-thyme + Fen Saffron → Hearthside Broth. Blackpine Winter Mint + Sealed Spring Flask → Wintermint Tonic (one health potion). Recipes are recorded in the Chronicle; ingredients are optional."
	if not is_instance_valid(player):
		return "The hearth is banked low."
	var stacks: Dictionary = player.get("item_stacks")
	if world_flags.has("recipe_ash_thyme_broth") and int(stacks.get("ash_thyme", 0)) > 0 and int(stacks.get("fen_saffron", 0)) > 0:
		stacks["ash_thyme"] = int(stacks["ash_thyme"]) - 1
		stacks["fen_saffron"] = int(stacks["fen_saffron"]) - 1
		for ingredient in ["ash_thyme", "fen_saffron"]:
			if int(stacks[ingredient]) <= 0: stacks.erase(ingredient)
		player.call("grant_catalog_item", "warming_broth", 1, false)
		player.set("item_stacks", stacks)
		save_progress_silent()
		_update_hud()
		return "Nessa folds the ash-thyme and saffron into a small pot. Hearthside Broth added to supplies; nothing was equipped."
	if world_flags.has("recipe_wintermint_tonic") and int(stacks.get("blackpine_wintermint", 0)) > 0 and int(stacks.get("clean_water_flask", 0)) > 0:
		if int(player.get("health_potions")) >= 9:
			return "Your potion pouch is full. Nessa keeps the winter mint and water on the table; nothing was spent."
		stacks["blackpine_wintermint"] = int(stacks["blackpine_wintermint"]) - 1
		stacks["clean_water_flask"] = int(stacks["clean_water_flask"]) - 1
		for ingredient in ["blackpine_wintermint", "clean_water_flask"]:
			if int(stacks[ingredient]) <= 0: stacks.erase(ingredient)
		player.set("health_potions", int(player.get("health_potions")) + 1)
		player.set("item_stacks", stacks)
		save_progress_silent()
		_update_hud()
		return "Nessa steeps the winter mint in clean spring water. A Wintermint Tonic is poured into your potion pouch; nothing was equipped."
	return "The hearth holds two recipes. Gather Ash-thyme and Fen Saffron for broth, or Blackpine Winter Mint with a Sealed Spring Flask for a restorative tonic. No recipe is needed for the main story."

func _uncounted_evidence_count() -> int:
	return mini(3, maxi(memory_fragments, _count_world_flags_with_prefix("uncounted_evidence_")))

func _record_uncounted_evidence(evidence_id: String, account: String) -> String:
	var evidence_flag := "uncounted_evidence_" + evidence_id
	if side_quest_state != 1:
		return ""
	if not world_flags.has(evidence_flag):
		world_flags.append(evidence_flag)
		memory_fragments = _uncounted_evidence_count()
		_discover_codex_entry("THE UNCOUNTED — " + account)
		_record_quest_event("The Uncounted: recorded a distinct local account (" + evidence_id + ").")
		save_progress_silent()
		_update_hud()
	var evidence_count := _uncounted_evidence_count()
	return "Evidence entered in the Chronicle: %d/3. The marks preserve a life, not a proven name." % evidence_count

func _gullwatch_signal_evidence_count() -> int:
	var count := 0
	for evidence_id in ["drum", "tide", "stub"]:
		if world_flags.has("gullwatch_signal_evidence_" + evidence_id):
			count += 1
	return count

func _repair_gullwatch_signal_save() -> bool:
	var has_gullwatch_progress := false
	for evidence_id in ["drum", "tide", "stub"]:
		has_gullwatch_progress = has_gullwatch_progress or world_flags.has("gullwatch_signal_evidence_" + evidence_id)
	var repaired := false
	if has_gullwatch_progress or world_flags.has("gullwatch_signal_resolved") or world_flags.has("gullwatch_signal_public") or world_flags.has("gullwatch_signal_sheltered") or world_flags.has("gullwatch_signal_reward_granted"):
		if not world_flags.has("gullwatch_signal_started"):
			world_flags.append("gullwatch_signal_started")
			repaired = true
	if world_flags.has("gullwatch_signal_public") or world_flags.has("gullwatch_signal_sheltered"):
		if not world_flags.has("gullwatch_signal_resolved"):
			world_flags.append("gullwatch_signal_resolved")
			repaired = true
	elif world_flags.has("gullwatch_signal_reward_granted") and not world_flags.has("gullwatch_signal_resolved"):
		world_flags.append("gullwatch_signal_resolved")
		repaired = true
	_refresh_gullwatch_signal_markers()
	return repaired

func _refresh_gullwatch_signal_markers() -> void:
	var started := world_flags.has("gullwatch_signal_started")
	var resolved := _gullwatch_signal_resolved()
	for clue in get_tree().get_nodes_in_group("gullwatch_signal_evidence_targets"):
		var evidence_id := str(clue.get_meta("signal_evidence_id", ""))
		var marker := clue.get_node_or_null("SignalEvidenceMarker") as Label3D
		if marker != null:
			marker.visible = started and not resolved and not world_flags.has("gullwatch_signal_evidence_" + evidence_id)

func _gullwatch_signal_resolved() -> bool:
	return world_flags.has("gullwatch_signal_resolved") or world_flags.has("gullwatch_signal_public") or world_flags.has("gullwatch_signal_sheltered")

func _gullwatch_signal_aftermath() -> String:
	if world_flags.has("gullwatch_signal_public"):
		return "The register now carries the corrected crossing in public ink. Rook read the evidence aloud in the harbor square: a keeper sent a late boat through the western stairs, and its passengers refused the Crown's roll. The empty column remains empty; the harbor can no longer claim no crossing happened."
	if world_flags.has("gullwatch_signal_sheltered"):
		return "The duplicate dispatch is sealed with the ferry guild, not the Crown archive. Corin keeps the signal pattern and the fact of the crossing; the passengers' blank column stays private. The false harbor tally is challenged, but no names or route are exposed."
	return "The register's corrected crossing is preserved in the Chronicle."

func interact_with(target: Area3D) -> Variant:
	if is_instance_valid(thatchmere_corridor) and bool(thatchmere_corridor.call("handles_interaction", target)):
		thatchmere_corridor.call("interact", target)
		return null # Corridor module already delivered its subtitle/dialogue response.
	var kind := str(target.get_meta("interactable", ""))
	if kind == "bell":
		_swing_old_bell(target)
	if kind == "inspect" and str(target.name) == "Far-Road Camp":
		var world_chart := get_node_or_null("WorldMap")
		if world_chart != null:
			world_chart.call("rumor_region", "crownscar")
			return "A traveler's map marks a road beyond the eastern cliffs, ending at the Crown's First Door. The atlas gains a rumor, not a route."
	match kind:
		"field_hearth":
			return _use_nessa_hearth()
		"save_point":
			var refuge_name := str(target.get_meta("save_point_name", target.name))
			if is_instance_valid(retro_ui) and retro_ui.has_method("open_save_slots"):
				retro_ui.call("open_save_slots", "save")
				return "%s is quiet for the moment. Choose a Chronicle to record this journey." % refuge_name
			return "%s is quiet for the moment, but the Chronicle archive is unavailable." % refuge_name
		"interior_discovery":
			var building_name := str(target.get_meta("building_name", "Unknown room"))
			var discovery_flag := "interior_discovery_" + building_name.to_snake_case()
			if world_flags.has(discovery_flag):
				return "You have already read the note left in %s. Its words are preserved in the Chronicle." % building_name
			var room_memories := {
				"Valdris Inn":"The inn ledger marks three rooms as occupied on the night the village census lost its first names. The innkeeper wrote only: They left before dawn, but their cups were still warm.",
				"Valdris Mill":"The mill's stone was turned by a shared waterwheel, but a small note beside the shaft records that the caller always waited for every worker to leave before locking up. The name has worn away; the care has not.",
				"Greyfen Archive":"A flood-stained index records that the archive's lower shelves were emptied before the flood. Someone moved the family names to higher ground, then sealed the room from outside.",
				"Cinderwatch Smithy":"A smith's note records a batch of nine iron name-tags. Eight were returned after the royal inspection. The ninth was hammered flat and buried beneath the anvil.",
				"Gullwatch Barracks":"A watch rota shows Magistrate Rook standing the harbor gate on the night she claimed to have resigned. Beside her name: She let the children pass.",
				"Sunmere Granary":"The old grain tally contains a second column measured in candles. One candle was crossed out every time a village name disappeared from the harvest map.",
				"Southwatch Tavern":"A sailor's note says the Crown's ships carried no grain east. They carried empty census boxes, and returned with them full of salt water.",
				"Crownscar Warm Room":"A resident's letter says the room was built as shelter before the Crown called it a holding house. Marden kept the key outside because he wanted the choice to belong to the people inside.",
				"Crownscar Archive":"The first census page was copied over an older prayer: No hearth may own the breath of another. The royal copy removed the prayer and left the ninth line blank.",
				"Vesper Listening House":"A maintenance card says the cylinders were not locked away. Residents kept a single key on the common hook, and anyone could return a recording without explaining why.",
				"Vesper Spring House":"The room's guest slate has no names, only the number of meals prepared. Someone crossed out the total and wrote: enough for whoever arrives."
			}
			world_flags.append(discovery_flag)
			var memory_text := str(room_memories.get(building_name, "A forgotten note links this building to the old census and the people who resisted it."))
			_discover_codex_entry("ROOM MEMORY — " + building_name + ": " + memory_text)
			if is_instance_valid(player):
				player.call("grant_experience", 65, "reading the " + building_name + " note")
			var discovered_rooms := _count_world_flags_with_prefix("interior_discovery_")
			if discovered_rooms >= 6:
				unlock_achievement("all_interiors")
			save_progress_silent()
			_update_hud()
			play_world_sfx("memory_echo")
			return memory_text + "\n\nThe note is copied into the Chronicle."
		"fauna_hunt":
			var fauna_name := str(target.get_meta("fauna_name", target.name))
			return "%s watches your approach. Its tracks and feeding ground are entered in the field notes; use a weapon if you mean to hunt it." % fauna_name
		"blank_census_clue":
			if not world_flags.has("census_started"):
				return "The record is incomplete. Magistrate Ysabet Rook in Gullwatch needs you to understand why the passenger tally was altered."
			var census_id := str(target.get_meta("census_clue_id", target.name.to_snake_case()))
			var census_flag := "census_clue_" + census_id
			if world_flags.has(census_flag):
				return str(target.get_meta("description", "The clue is already recorded.")) + "\n\nThis evidence is entered in the Chronicle."
			world_flags.append(census_flag)
			_discover_codex_entry("The Blank Census — " + str(target.name) + ": " + str(target.get_meta("description", "A contradiction in the record.")))
			_record_quest_event("Census evidence recorded: " + census_id + ".")
			if is_instance_valid(player):
				player.call("grant_experience", 45, "the blank census")
			var found := _count_world_flags_with_prefix("census_clue_")
			objective = "Return to Magistrate Rook and decide whether to publish or shelter the corrected census." if found >= 3 else "Trace the three contradictions in Rook's census. Evidence found: %d/3." % found
			save_progress_silent()
			_update_hud()
			return str(target.get_meta("description", "The record does not add up.")) + "\n\nEvidence entered: %d/3. The contradiction is personal, not clerical." % found
		"tomas_memory_clue":
			if not world_flags.has("tomas_memory_started"):
				return "The mill keeps the traces of a caller. Tomas has not asked you to make a record of them."
			if world_flags.has("tomas_memory_resolved"):
				return str(target.get_meta("description", "The mill remembers its caller.")) + "\n\nThis trace is already in the Chronicle."
			var clue_id := str(target.get_meta("tomas_clue_id", ""))
			if clue_id.is_empty():
				return "The old mark has worn beyond reading."
			var clue_flag := "tomas_clue_" + clue_id
			if world_flags.has(clue_flag):
				return str(target.get_meta("description", "The mill remembers its caller.")) + "\n\nThis trace is already in the Chronicle."
			world_flags.append(clue_flag)
			var clue_count := _tomas_memory_clue_count()
			_discover_codex_entry("THE CALLER AT THE MILL — " + str(target.name) + ": " + str(target.get_meta("description", "A trace of the old work call.")))
			_record_quest_event("Tomas's mill account: a physical trace was recorded (" + clue_id + ").")
			if is_instance_valid(player):
				player.call("grant_experience", 30, "Tomas's mill account")
			save_progress_silent()
			_update_hud()
			play_world_sfx("memory_echo")
			return str(target.get_meta("description", "The mill keeps a trace of its caller.")) + "\n\nRecorded in the Chronicle. Evidence: %d/3." % clue_count
		"tomas_memory_marker":
			if not world_flags.has("tomas_memory_resolved"):
				return str(target.get_meta("description", "A small stone waits beside the mill."))
			if world_flags.has("tomas_memory_public"):
				return "The stone reads IVEN? — CORRECT US. By morning, someone has added two notes beneath it and left them unsigned. The question is drawing answers without claiming certainty."
			return "The public stone reads A WORKER LIVED — THE NAME IS KEPT. Tomas's account remains with the mill workers. The choice preserves the evidence without making the uncertain name a beacon."
		"warm_room_memory":
			if not world_flags.has("warm_room_started"):
				return "Marden has never asked you to investigate the room. Talk to him first; the residents should decide what their refuge means."
			var warm_id := str(target.get_meta("warm_clue_id", target.name.to_snake_case()))
			var warm_flag := "warm_clue_" + warm_id
			if world_flags.has(warm_flag):
				return str(target.get_meta("description", "The room holds its quiet.")) + "\n\nYou have already recorded this detail."
			world_flags.append(warm_flag)
			_discover_codex_entry("A Room Kept Warm — " + str(target.name) + ": " + str(target.get_meta("description", "A detail in the old refuge.")))
			var warm_count := _count_world_flags_with_prefix("warm_clue_")
			objective = "Ask Marden what the residents should do with the key." if warm_count >= 3 else "Read the room's small signs of care and control. Clues: %d/3." % warm_count
			save_progress_silent()
			_update_hud()
			return str(target.get_meta("description", "The room preserves a memory.")) + "\n\nThe room was made safe. Someone also decided who was allowed to leave. Clues: %d/3." % warm_count
		"vesper_refrain":
			if not world_flags.has("vesper_route_open"):
				return "The high coast remains veiled. The First Door has not yet changed the old tide signal."
			if not world_flags.has("vesper_refrain_started"):
				return "Ilyra has not asked you to investigate the refrain. Speak with her first; the two singers decide what may be kept."
			var clue_id := "chamber" if str(target.name) == "Vesper Listening Chamber" else "saltglass"
			var clue_flag := "vesper_clue_" + clue_id
			if world_flags.has(clue_flag):
				return str(target.get_meta("description", "The refrain returns with the tide.")) + "\n\nThis account is already in your Chronicle."
			world_flags.append(clue_flag)
			var clue_text := str(target.get_meta("description", "A line of the refrain."))
			_discover_codex_entry("A Name Returned Twice — " + str(target.name) + ": " + clue_text)
			var refrain_count := int(world_flags.has("vesper_clue_chamber")) + int(world_flags.has("vesper_clue_saltglass"))
			if refrain_count >= 2:
				var noll_marker := get_node_or_null("Noll Fen/CharacterModel/VesperQuestMarker") as Label3D
				if noll_marker != null: noll_marker.visible = true
			objective = "Ask Noll what should happen to the refrain." if refrain_count >= 2 else "Listen to the Vesper recordings and read the saltglass: %d/2 accounts." % refrain_count
			_record_quest_event("Vesper refrain evidence recorded: " + clue_id + ".")
			player.call("grant_experience",55,"the Vesper refrain")
			save_progress_silent()
			_update_hud()
			return clue_text + "\n\nThe Chronicle preserves the evidence without assigning either singer a name. Accounts: %d/2." % refrain_count
		"ninth_witness_clue":
			if not crownscar_unlocked:
				return "The old causeway is hidden by Crown fog. The First Door has not yet acknowledged the regional witnesses."
			if world_flags.has("ninth_witness_found"):
				return "The final line remains empty by choice. The first recorded refusal is preserved in your Chronicle."
			world_flags.append("ninth_witness_found")
			_discover_codex_entry("THE NINTH WITNESS — The Crown's founding census asked nine households to surrender their memories. Eight agreed under threat. The last refused. The royal record erased the question and blamed the empty line on a missing name.")
			_record_quest_event("The Ninth Witness: the Crown began with a refusal, then buried the question.")
			unlock_achievement("ninth_witness")
			if is_instance_valid(player):
				player.call("unlock_spell", "spell_unlocked_eightfold_chorus")
				player.call("grant_experience", 250, "the Ninth Witness")
			if world_flags.has("crown_door_open"):
				objective = "Enter the Crown's First Door and confront the keeper of the Heartfire."
			save_progress_silent()
			_update_hud()
			play_echo_voice("valdris")
			return "The blank line is not a missing name. It records the first refusal. The Crown did not inherit the Heartfire; it took it after the last household said no."
		"crown_first_door":
			if not world_flags.has("crown_door_open"):
				return "The lock is not counting victories. It waits for the seven regions to finish their testimonies. Preserved: %d/7." % _completed_testimony_count()
			if not world_flags.has("ninth_witness_found"):
				return "A voice behind the door says: 'You know who was erased. Learn who refused before you ask what the fire is for.' Find the Ninth Line in the record house."
			if world_flags.has("finale_boss_defeated"):
				return "The First Door stands open. Beyond it, the Heartfire burns without a keeper. Your choice is already written in the Chronicle."
			_enter_crown_heart()
			return "The stone turns without scraping. The Crown's last keeper is waiting beyond it."
		"crown_arena_exit":
			if final_arena_active and is_instance_valid(player):
				player.global_position = Vector3(480, 1.7, -89)
				player.velocity = Vector3.ZERO
				final_arena_active = false
				_update_region_music()
				save_progress_silent()
			return "You step back through the threshold. Behind you, the Heartfire keeps its own counsel."
		"dungeon_gate":
			return _enter_biome_dungeon(target)
		"dungeon_rune":
			return _activate_dungeon_rune(target)
		"dungeon_cache":
			return _open_dungeon_cache(target)
		"dungeon_secret":
			return _discover_dungeon_secret(target)
		"dungeon_exit":
			var return_position: Vector3 = target.get_meta("return_position", Vector3.ZERO)
			if is_instance_valid(player):
				player.global_position = Vector3(return_position.x, _terrain_height(return_position.x, return_position.z) + 0.15, return_position.z)
				player.global_rotation.y = float(target.get_meta("return_rotation_y", player.global_rotation.y))
				player.velocity = Vector3.ZERO
			save_progress_silent()
			return "You emerge beneath the regional seal. The road and the open air return around you."
		"greyfen_board":
			if drowned_ledger_state == 0:
				drowned_ledger_state = 1
				objective = "Recover the ledger pages, then hear the families named in the record before deciding how Greyfen should keep it."
				save_progress_silent()
				_update_hud()
				return "GREYFEN — THE DROWNED LEDGER: Lysa asks you to recover three pages from the sluice, drowned chapel and reedbed. The names belong to living families. She will not decide what to do with them before those families are heard."
			if drowned_ledger_state == 1:
				if ledger_pages < 3:
					return "The ledger is still scattered. Recover the three pages, then ask the families what should happen to the names. Recovered: %d/3." % ledger_pages
				var family_count := int(world_flags.has("greyfen_heard_pella")) + int(world_flags.has("greyfen_heard_old_fen"))
				if family_count >= 2:
					return "The pages are safe, and both families have been heard. Lysa is waiting to decide how Greyfen should keep the record."
				return "The pages are safe. Lysa is waiting for the families to be heard before she chooses what to do with their names. Families heard: %d/2." % family_count
			if world_flags.has("greyfen_names_consented"):
				return "The ledger is kept above the floodline. At supper, each family chooses which names may be spoken. The children know the record belongs to the people still living with it."
			if world_flags.has("greyfen_names_public"):
				return "The true names stand beside the Crown's edited roll in the square. Some families came to read them; some have not returned to Greyfen. Lysa keeps watch over the public copy."
			if world_flags.has("greyfen_names_sheltered"):
				return "The names remain sealed with the families. Greyfen's public record now proves the Crown erased people, without making those people visible to it again."
			return "The recovered ledger is now kept above the floodline. Children are learning the names aloud."
		"cinder_board":
			if iron_debt_state == 0:
				iron_debt_state = 1
				objective = "Recover the missing shift tallies, then hear Hesta and Dain before deciding how Cinderwatch settles the miners' debt."
				save_progress_silent()
				_update_hud()
				return "CINDERWATCH — A DEBT IN IRON: Orin needs the shift tallies as proof of wages owed. The last shift never came home. Hesta and Dain remember different dangers from that night; Orin asks you to hear them before choosing what the settlement does with the debt."
			if iron_debt_state == 1:
				if iron_tallies < 3:
					return "Orin is waiting for the shift tallies. Recovered: %d/3. Their marks identify the workers who were owed." % iron_tallies
				var cinder_witness_count := int(world_flags.has("cinder_heard_hesta")) + int(world_flags.has("cinder_heard_dain"))
				if cinder_witness_count >= 2:
					return "The tallies and both accounts are ready. Orin is waiting to decide what Cinderwatch does with the debt fund."
				return "The tallies establish the debt. Hear from Hesta and Dain before you and Orin decide how to answer it. Witnesses heard: %d/2." % cinder_witness_count
			if world_flags.has("cinder_debt_paid_first"):
				return "The families received the back wages first. The lift remains closed until the guild can afford to make it safe. The miners' names are in Orin's book again."
			if world_flags.has("cinder_lift_first"):
				return "The miners' lift has been shored up before anyone goes below. The families will receive what is owed as the quarry earns again; not everyone agrees with the wait."
			if world_flags.has("cinder_guild_vote"):
				return "The guild divided the debt fund: wages, lift braces, and a reserve the workers control. It took longer, but no single foreman decided who had to wait."
			return "The work ledger has been balanced. Orin has begun paying the miners' families."
		"smelter_secret":
			if not world_flags.has("cinderwatch_debt_paid"):
				return "Three dull knocks answer from beneath the furnace. Hesta was right. The smelter is not empty; it is waiting."
			if time_of_day < 0.82 and time_of_day > 0.18:
				return "The furnace seam is dark. Hesta said the mountain answers after the last shift, when the lamps are low."
			if not world_flags.has("underfurnace_secret"):
				world_flags.append("underfurnace_secret")
				if is_instance_valid(player):
					player.call("unlock_spell", "spell_unlocked_cinderwake")
					player.call("unlock_armor", "underfurnace_plate", false)
					player.call("grant_experience", 90, "the Underfurnace's hidden lesson")
				if is_instance_valid(player):
					player.set("mana", 60)
					player.set("health", mini(100, int(player.get("health")) + 15))
				_discover_codex_entry("THE UNDERFURNACE — Hesta heard three knocks beneath the mountain long before the miners vanished. After the debt ledger was settled, the old furnace answered at night. Someone had been feeding names into a fire beneath the smelter.")
				_record_quest_event("The Underfurnace: found the hidden furnace by following Hesta's three-knock account.")
				save_progress_silent()
				_update_hud()
				return "The three knocks return as one deep note. A hidden draft rises through the ash channel. Beneath Cinderwatch, an older furnace still burns — and someone has been feeding it names. You learn Cinderwake from the answering heat and recover the Underfurnace Plate. (Secret discovered: The Underfurnace)"
			return "The ash channel breathes warm air. Far below, the hidden furnace continues to burn."
		"quest_item":
			var item_id := str(target.get_meta("quest_item_id", ""))
			if item_id.begins_with("watch_sigil_"):
				if watch_quest_state == 0:
					return "The sigil is cold. Brother Cael in Blackpine may recognize the old watch mark."
				if watch_quest_state == 2 or world_flags.has(item_id):
					return "The watch sigil has already been recorded in Cael's ledger."
				world_flags.append(item_id)
				watch_relics = mini(3, watch_relics + 1)
				save_progress_silent()
				_update_hud()
				return "You recover a watch sigil. Its worn face bears a sentry's name. Sigils recovered: %d/3." % watch_relics
			if item_id.begins_with("ledger_page_"):
				if drowned_ledger_state == 0:
					return "The page is waterlogged and brittle. Lysa in Greyfen may know why it was hidden."
				if drowned_ledger_state == 2 or world_flags.has(item_id):
					return "Only a damp outline remains where the page rested."
				world_flags.append(item_id)
				ledger_pages = mini(3, ledger_pages + 1)
				save_progress_silent()
				_update_hud()
				return "You carefully dry and fold the ledger page. Pages recovered: %d/3. A family name survives in the margin." % ledger_pages
			if item_id.begins_with("iron_tally_"):
				if iron_debt_state == 0:
					return "A stamped iron tally lies here. Orin in Cinderwatch may know who it belongs to."
				if iron_debt_state == 2 or world_flags.has(item_id):
					return "The tally has already been claimed."
				world_flags.append(item_id)
				iron_tallies = mini(3, iron_tallies + 1)
				save_progress_silent()
				_update_hud()
				return "You pocket the stamped tally. Recovered: %d/3. The back bears a miner's mark." % iron_tallies
		"noticeboard":
			if str(target.name) == "Gullwatch Ferry Manifest":
				var tavin_expansion := get_node_or_null("V40OpenWorldExpansion")
				if tavin_expansion != null and tavin_expansion.has_method("interact_with_tavin_ferry_manifest"):
					return str(tavin_expansion.call("interact_with_tavin_ferry_manifest"))
				return str(target.get_meta("description", "A harbor manifest with a scratched passenger column."))
			if side_quest_state == 0:
				side_quest_state = 1
				save_progress_silent()
				_update_hud()
				return "NOTICE — THE UNCOUNTED: The old roll leaves lives out. Compare the memorial's cut marks, the child's nameless grave, and the broken cart's tracks. Sister Elowen will help decide how the account should be kept. Reward: a blessing for the road."
			if side_quest_state == 1:
				return "The notice asks for three distinct accounts. Evidence entered: %d/3. Compare the memorial, child's grave, and broken cart, then speak with Sister Elowen." % _uncounted_evidence_count()
			if world_flags.has("uncounted_public_record"):
				return "The notice now reads THEY WERE PEOPLE. No name is claimed; the village has left room for someone to correct the record."
			if world_flags.has("uncounted_private_record"):
				return "The notice is folded into Elowen's care. The public board says only that the missing lives were people; no private account is displayed."
			return "The old notice is crossed out. Beneath it, someone has written: THEY WERE PEOPLE."
		"memorial":
			var evidence_note := ""
			if side_quest_state == 1:
				evidence_note = _record_uncounted_evidence("memorial", "The memorial's cut marks interrupt a copied roll. The empty rows match the names scraped away, but the stone cannot identify who was omitted.")
			elif world_flags.has("uncounted_public_record"):
				evidence_note = "The new line reads THEY WERE PEOPLE. No uncertain name has been carved."
			elif world_flags.has("uncounted_private_record"):
				evidence_note = "A small line records that the missing lives were people; their private accounts remain with those who choose to keep them."
			if not world_flags.has("memorial_prayer"):
				world_flags.append("memorial_prayer")
				if is_instance_valid(player):
					player.set("mana", mini(60, int(player.get("mana")) + 10))
				save_progress_silent()
				_update_hud()
				return "You speak the names you know. A quiet warmth settles in your chest. Aether restored." + ("\n\n" + evidence_note if not evidence_note.is_empty() else "")
			return evidence_note if not evidence_note.is_empty() else "The memorial is quiet. For a moment, the wind sounds like distant voices."
		"shrine":
			if not world_flags.has("shrine_blessing"):
				world_flags.append("shrine_blessing")
				if is_instance_valid(player):
					player.set("health", mini(100, int(player.get("health")) + 20))
					player.set("stamina", 100.0)
				save_progress_silent()
				_update_hud()
				return "You leave a coin at the shrine. The candle steadies. Vitality and stamina restored. The offering can only be made once."
			return "The candle burns steadily. The shrine has already accepted your offering."
		"lantern":
			if lantern_quest_state == 0:
				return "The wick is cold. Nessa may know why the village lanterns were allowed to go dark."
			var flag := "lit_" + str(target.name).to_lower().replace(" ", "_")
			if world_flags.has("lanterns_sheltered_way") and target.name != "West Lantern":
				return "Nessa keeps this wick banked. The west light marks a sheltered way for those who know it."
			if not world_flags.has(flag):
				world_flags.append(flag)
				var evidence := _lantern_evidence_note(str(target.name))
				_record_quest_event("Lanterns for the Lost evidence — " + evidence)
				_refresh_lantern_states()
				var lit_count := int(world_flags.has("lit_west_lantern")) + int(world_flags.has("lit_road_lantern")) + int(world_flags.has("lit_mill_lantern"))
				return "You shield the flame from the wind. %s\nEvidence considered: %d / 3." % [evidence, lit_count]
			return "The lantern burns steadily. Its light makes the ash look almost like snow."
		"v68_landmark":
			var landmark_id := str(target.get_meta("landmark_id", ""))
			var landmark_flag := "discovered_" + landmark_id
			if landmark_id.is_empty():
				return "The weathered marker has lost its inscription."
			if world_flags.has(landmark_flag):
				return str(target.get_meta("description", "The route has been recorded.")) + "\n\nThis route is already recorded in your Chronicle."
			world_flags.append(landmark_flag)
			_discover_codex_entry(str(target.name) + ": " + str(target.get_meta("description", "An old route preserved in stone.")))
			_record_quest_event("Landmark discovered: " + str(target.name))
			var expansion := get_node_or_null("V40OpenWorldExpansion")
			if expansion != null:
				expansion.call("award_coins", 25, "Hidden route discovered")
			save_progress_silent()
			_update_hud()
			return "LANDMARK DISCOVERED — " + str(target.name) + "\n" + str(target.get_meta("description", "The route has been recorded.")) + "\n\n25 crowns added."
		"echo_shrine":
			var echo_id := str(target.get_meta("echo_id", ""))
			var echo_flag := "echo_witness_" + echo_id
			if echo_id.is_empty() or not ECHO_SITE_IDS.has(echo_id):
				return "The stone is cold. Its inscription cannot be read."
			if world_flags.has(echo_flag):
				return "The witness has already spoken. Its memory remains in your field compendium."
			world_flags.append(echo_flag)
			var relic_by_site := {
				"valdris":"valdris_bell_thread", "greyfen":"greyfen_drowned_button", "cinderwatch":"cinderwatch_coal_eye",
				"blackpine":"blackpine_root_knot", "high_crown":"highcrown_glass_star", "westreach":"westreach_salt_coin",
				"sunmere":"sunmere_seed_spool", "southwatch":"southwatch_tide_knot"
			}
			if relic_by_site.has(echo_id) and is_instance_valid(player):
				player.call("grant_catalog_item", str(relic_by_site[echo_id]), 1, false)
			var witness_count := 0
			for site_id in ECHO_SITE_IDS:
				if world_flags.has("echo_witness_" + site_id):
					witness_count += 1
			var region_title := str(target.name).replace("The ", "")
			_discover_codex_entry(region_title + ": " + str(target.get_meta("description", "A memory preserved in stone.")))
			_record_quest_event("Echo witness recovered: " + str(target.name))
			var expansion := get_node_or_null("V40OpenWorldExpansion")
			if expansion != null:
				expansion.call("award_coins", 15, "Echo witness discovered")
			unlock_achievement("first_echo")
			play_echo_voice(echo_id)
			var result := "The memory-stone warms beneath your hand. " + str(target.get_meta("description", "A forgotten witness is remembered."))
			result += "\n\nECHO WITNESSES RECOVERED: %d / 8" % witness_count
			if witness_count == ECHO_SITE_IDS.size() and not world_flags.has("eightfold_witness_reward"):
				world_flags.append("eightfold_witness_reward")
				if is_instance_valid(player):
					player.set("health", mini(100, int(player.get("health")) + 30))
					player.set("mana", mini(60, int(player.get("mana")) + 30))
				if expansion != null:
					expansion.call("award_coins", 120, "The Eightfold Witness")
				unlock_achievement("eightfold_witness")
				if is_instance_valid(player):
					player.call("unlock_spell", "spell_unlocked_eightfold_chorus")
				_discover_codex_entry("THE EIGHTFOLD WITNESS: Eight voices, once scattered across the island, speak as one. The Crown's first crime was not conquest. It was the erasure of the people who made the Crown possible.")
				result += "\n\nTHE EIGHTFOLD WITNESS COMPLETE. The island's first testimony is whole."
			save_progress_silent()
			_update_hud()
			return result
		"watch_high_rope":
			if watch_quest_state == 0:
				return "From the platform you can see a clean cut through the upper splice. The blue ribbon is official sealing cloth, not a sentry's uniform. Brother Cael should hear this before anyone decides what the signal means."
			if watch_quest_state == 2:
				if world_flags.has("blackpine_watch_rung"):
					return "The rope is mended with plain hemp. The beacon's amber lens faces the valley road, away from the living forest."
				return "The cut rope remains above the silent lens. Cael left the final signal to Blackpine."
			if not world_flags.has("blackpine_rope_examined"):
				world_flags.append("blackpine_rope_examined")
				_discover_codex_entry("THE LAST WATCH — The Signal Rope: The rope was cut from the watch platform. Blue sealing cloth caught beneath the upper splice is a clerk's ribbon, not a sentry's uniform. Someone from the Crown's record office was at the beacon.")
				_record_quest_event("The Last Watch: climbed to the signal platform and found a Crown clerk's sealing ribbon in the cut splice.")
				var evidence_count := int(world_flags.has("blackpine_rope_examined")) + int(world_flags.has("blackpine_ledger_examined")) + int(world_flags.has("blackpine_sable_testimony"))
				objective = "Return to Brother Cael when the rope, ledger, and Sable's account are recorded." if evidence_count >= 3 else "Read the ledger and hear Sable's account. Then return to Cael. Evidence: %d/3." % evidence_count
				if is_instance_valid(player):
					player.call("grant_experience", 60, "The Last Watch — the high splice")
				unlock_achievement("blackpine_lookout")
				save_progress_silent()
				_update_hud()
				return "The cut runs cleanly through the upper splice. This could only have been reached from the watch platform. Blue cloth is caught under the knot: a Crown clerk's sealing ribbon, not a sentry's uniform. Someone wanted the sentries blamed and the record to look official. The finding joins the Chronicle."
			return "The upper splice is already recorded. The cut was made from the platform, and the blue scrap came from the Crown's records office."
		"gullwatch_signal_register":
			if _gullwatch_signal_resolved():
				return _gullwatch_signal_aftermath()
			if not world_flags.has("gullwatch_signal_started"):
				world_flags.append("gullwatch_signal_started")
				_record_quest_event("Gullwatch's Last Signal began: the Nine-Lantern register's warm counterweight points to an unrecorded harbor crossing.")
				_discover_codex_entry("GULLWATCH'S LAST SIGNAL — The nine lantern housings are fixed. A keeper worked their shutters by hand from the counterweight drum; the register's warm drum and extra west-facing code point to a late crossing missing from the public passenger book.")
				save_progress_silent()
				_update_hud()
				_refresh_gullwatch_signal_markers()
				return "The register's extra west-facing code was entered on the night the passenger book changed. The lantern housings are static; a keeper worked their shutters from the drum. Compare the service slate, western tide gauge, and unfiled dispatch, then return here. The main road is unchanged."
			var signal_evidence := _gullwatch_signal_evidence_count()
			if signal_evidence < 3:
				return "The register still needs three independent traces: the service slate, western tide gauge, and unfiled ferry dispatch. Recorded: %d/3." % signal_evidence
			begin_dialogue_choice("The evidence proves a keeper sent a late ferry through the western stairs, and its passengers refused the Crown's roll. How should Gullwatch preserve the crossing?", [
				{"id":"gullwatch_signal_public", "label":"Publish the corrected crossing and expose the altered harbor tally. Keep the passenger names blank."},
				{"id":"gullwatch_signal_sheltered", "label":"Seal the duplicate with the ferry guild. Challenge the lie without exposing the route or passengers."}
			])
			set_dialogue_choice_line("Archive Keeper Linnet: The record can make the harbor answer for its lie. It can also tell the Crown exactly where to look. The blank column belongs to the people who chose it.")
			return "Three independent traces agree. The register is ready for Gullwatch's answer."
		"gullwatch_signal_evidence":
			var evidence_id := str(target.get_meta("signal_evidence_id", ""))
			var evidence_flag := "gullwatch_signal_evidence_" + evidence_id
			var evidence_text := str(target.get_meta("description", "A trace of the late crossing."))
			if evidence_id.is_empty():
				return "The marks have weathered beyond reading."
			if not world_flags.has("gullwatch_signal_started"):
				return "This record belongs to the Nine-Lantern signal inquiry. Read the Shutter Register at the tower first."
			if world_flags.has(evidence_flag):
				return evidence_text + "\n\nThis evidence is already preserved in the Chronicle. Recorded: %d/3." % _gullwatch_signal_evidence_count()
			if _gullwatch_signal_resolved():
				return evidence_text + "\n\nThe crossing inquiry is complete; its evidence remains in the Chronicle."
			world_flags.append(evidence_flag)
			_discover_codex_entry("GULLWATCH'S LAST SIGNAL — " + str(target.name) + ": " + evidence_text)
			_record_quest_event("Gullwatch's Last Signal evidence recorded: " + evidence_id + ".")
			save_progress_silent()
			_update_hud()
			_refresh_gullwatch_signal_markers()
			return evidence_text + "\n\nRecorded in the Chronicle: %d/3 traces." % _gullwatch_signal_evidence_count()
		"inspect":
			if str(target.name) == "Broken Cart" and side_quest_state == 1:
				return "The mud holds two sets of prints; one trail ends where ash has drifted over it. It cannot say whether the traveler left or was taken. " + _record_uncounted_evidence("cart", "The broken cart's tracks end beneath ash. The interruption is physical evidence of a journey cut short, but proves neither a death nor a name.")
			if str(target.name) == "Watchpost Signal Rope":
				return "The rope disappears above the timber frame. A narrow ladder climbs to the upper splice; the break cannot be read safely from the ground."
				if world_flags.has("blackpine_watch_rung"):
					return "The rope is mended with a plain hemp splice. The beacon's amber lens is lit; its signal now faces the valley road, away from the living forest."
				if world_flags.has("blackpine_watch_silent"):
					return "The rope remains cut. Cael has wrapped the beacon lens in the sentries' names. The signal will not lead another patrol into the trees."
				return "The broken rope waits beneath the amber lens. The Crown's sealing ribbon is recorded in your Chronicle."
			if str(target.name) == "Blackpine Watch Ledger":
				if watch_quest_state == 0:
					return "The damp ledger is swollen shut. A name has been scratched into its cover: CAEL."
				if not world_flags.has("blackpine_ledger_examined"):
					world_flags.append("blackpine_ledger_examined")
					_discover_codex_entry("THE LAST WATCH — Names Beneath the Ink: A false all-clear drew Crown riders into the forest. Three sentries disobeyed Cael's silence order and turned the beacon toward the valley so its homes could prepare. The riders followed the warning back toward the living root hollows. The last line is in Cael's own hand: 'I gave them the order. I will not give them the lie.'")
					_record_quest_event("The Last Watch: read the names beneath the erased watch ledger.")
					save_progress_silent()
					_update_hud()
					return "The erased entries show a false all-clear drawing Crown riders into the forest. Three sentries disobeyed Cael's silence order and turned the beacon toward the valley so its homes could prepare. The riders followed the warning back toward the living root hollows. The last line is in Cael's own hand: 'I gave them the order. I will not give them the lie.' He signed before he understood what silence would cost."
				return "The ledger's water-stained pages hold three names and one surviving line in Cael's hand: 'I gave them the order. I will not give them the lie.'"
			if str(target.name) == "Drowned Chapel Stone":
				if world_flags.has("greyfen_names_consented"):
					return "The waterline inscription has been cleaned. Below it, families added names one at a time, each in a different hand. A few spaces are still empty by choice."
				if world_flags.has("greyfen_names_public"):
					return "The chapel's lowest inscription is below the waterline. Above it, a fresh copy of the recovered names has been fixed to the stone. Someone has crossed out two entries and written: NOT THEIRS TO PUBLISH."
				if world_flags.has("greyfen_names_sheltered"):
					return "The chapel's lowest inscription is below the waterline. A new line above it reads: WE KEPT THE PROOF; THE NAMES BELONG TO THE LIVING."
			return str(target.get_meta("description", "Nothing more to find."))
		"memory_echo":
			var echo_flag: String = "blackpine_echo_" + str(target.name).to_lower().replace(" ", "_")
			if world_flags.has(echo_flag):
				return "The echo has faded, but the memory remains with you."
			world_flags.append(echo_flag)
			var echo_count: int = 0
			for flag_name in ["blackpine_echo_watchman", "blackpine_echo_root_choir", "blackpine_echo_bell_hollow"]:
				if world_flags.has(flag_name):
					echo_count += 1
			if echo_count >= 3 and not world_flags.has("blackpine_echo_reward"):
				world_flags.append("blackpine_echo_reward")
				if is_instance_valid(player):
					player.set("mana", mini(60, int(player.get("mana")) + 20))
					player.set("health", mini(100, int(player.get("health")) + 15))
				save_progress_silent()
				_update_hud()
				return "Three lost voices speak together: the watchman, the roots, and the bell. Their names return to the wind. You gain a lasting memory and a small measure of vitality. (Blackpine secret completed)"
			save_progress_silent()
			return "A voice surfaces beneath the wind, then slips away. Blackpine echoes found: %d/3." % echo_count
		"grave":
			var grave_evidence := ""
			if str(target.name) == "Mourner's Grave" and side_quest_state == 1:
				grave_evidence = _record_uncounted_evidence("grave", "A child's wooden horse has been left at the nameless grave. Its worn handle shows care over time, but gives no name to the child.")
			if not world_flags.has("grave_token"):
				world_flags.append("grave_token")
				save_progress_silent()
				return "You kneel beside the nameless stone and clear the weeds from its base. Somewhere nearby, a child laughs once. (Keepsake remembered)" + ("\n\n" + grave_evidence if not grave_evidence.is_empty() else "")
			if world_flags.has("lanterns_restored") and not world_flags.has("child_memory"):
				world_flags.append("child_memory")
				if is_instance_valid(player):
					player.set("mana", mini(60, int(player.get("mana")) + 10))
				save_progress_silent()
				return "The three lanterns cast a path of warm light across the grave. A child's voice whispers: 'Papa found the way home.' You remember a name that was almost lost." + ("\n\n" + grave_evidence if not grave_evidence.is_empty() else "")
			return grave_evidence if not grave_evidence.is_empty() else "The little horse rests beside the nameless grave. In the lantern light, its carved wheels shine."
		"bell":
			if is_instance_valid(bell_player) and bell_player.stream != null:
				bell_player.play()
			if buried_chime_state == 1 and time_of_day >= 0.62 and time_of_day <= 0.88 and not world_flags.has("bell_secret"):
				world_flags.append("bell_secret")
				buried_chime_state = 2
				if is_instance_valid(player):
					player.set("mana", 60)
				objective = "Open the cellar hatch beneath the old village house."
				save_progress_silent()
				_update_hud()
				return "The bell answers with a second tone from beneath the earth. The sound travels under the village stones and stops beneath the sealed cellar. Nessa was right. Something has been waiting here."
			if buried_chime_state == 1:
				return "The bell gives only a dull clang. Nessa said the second tone comes as the light fails. Return at dusk."
			if world_flags.has("bell_secret"):
				if buried_chime_state == 0 and quest_stage >= 4:
					buried_chime_state = 2
					objective = "Open the cellar hatch beneath the old village house."
					_update_hud()
				return "The bell's second tone is gone, but the earth still hums beneath your feet."
			return "The bell gives only a dull clang. The old stories say it must be rung as the light fails."
		"cellar":
			if world_flags.has("bell_secret") and (buried_chime_state >= 2 or quest_stage < 4):
				if not world_flags.has("cellar_open"):
					world_flags.append("cellar_open")
					objective = "Descend beneath the old house and learn why the Veyron blade was hidden."
					_record_quest_event("A Bell Without a Hand: the dusk tone opened the sealed Veyron cellar beneath Valdris.")
					save_progress_silent()
					_update_hud()
					var expansion = get_node_or_null("V40OpenWorldExpansion")
					if expansion != null:
						expansion.call("enter_veyron_cellar")
					return "The royal wax splits with a sound like a held breath. Cold air rises from below. The stair has not been used in generations."
				var expansion = get_node_or_null("V40OpenWorldExpansion")
				if expansion != null:
					expansion.call("enter_veyron_cellar")
				return "The open hatch exhales a low, familiar note. The stair descends beneath the old house."
		"cellar_inscription", "cellar_hearth", "cellar_bell", "cellar_blank":
			return _interact_veyron_cellar(kind)
			return "The royal wax refuses to break. A faint vibration runs through the hatch. Perhaps the village bell has something to do with it."
	return str(target.get_meta("description", "There is nothing unusual here."))

func _interact_veyron_cellar(kind: String) -> String:
	if not world_flags.has("cellar_inscription_read"):
		if kind != "cellar_inscription":
			return "The keepsakes answer with a faint vibration, but you cannot yet hear their order. Read the slate above the hearth first."
		world_flags.append("cellar_inscription_read")
		_discover_codex_entry("VEYRON CELLAR — The slate reads: 'What we built. What we heard. What we refused.' The household hid its blade beneath Valdris after refusing the first Crown census.")
		if is_instance_valid(player):
			player.call("grant_experience", 90, "reading the Veyron household inscription")
		save_progress_silent()
		return "The inscription names an order: what the family built, what the village heard, what the household refused. The three keepsakes are not locks. They are witnesses."
	if world_flags.has("cellar_rite_complete"):
		if kind == "cellar_inscription":
			return "The inscription's order is clear now: hearth, bell, blank name. The sealed reliquary waits on the low table."
		return "The keepsake is quiet. The three witnesses have already answered in their proper order."
	var expected := ["cellar_hearth", "cellar_bell", "cellar_blank"]
	var names := ["hearth", "bell", "blank name"]
	var expected_kind := str(expected[cellar_puzzle_step])
	if kind != expected_kind:
		cellar_puzzle_step = 0
		save_progress_silent()
		return "The tone falters. The household's memory settles back into silence. Start again with the hearth, then the bell, then the blank name."
	cellar_puzzle_step += 1
	play_world_sfx("memory_echo")
	if cellar_puzzle_step < expected.size():
		save_progress_silent()
		return "The %s answers with a low note. One witness remembers; the next must follow." % names[cellar_puzzle_step - 1]
	world_flags.append("cellar_rite_complete")
	buried_chime_state = 2
	objective = "Take the Veyron Heirloom from the reliquary."
	_record_quest_event("A Bell Without a Hand: Kael restored the household rite—hearth, bell, blank name—and uncovered the Veyron blade.")
	var expansion := get_node_or_null("V40OpenWorldExpansion")
	if expansion != null:
		expansion.call("reveal_veyron_reliquary")
	if is_instance_valid(player):
		player.call("grant_experience", 180, "restoring the Veyron witness rite")
	save_progress_silent()
	_update_hud()
	return "The third tone joins the first two. The empty slate fills with a line of light, then goes blank again. Behind it, a family reliquary opens. The Crown called this refusal treason; the household called it a choice."


func _make_tree(pos: Vector3):
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.24
	trunk_mesh.bottom_radius = 0.48
	trunk_mesh.height = 4.8
	trunk.mesh = trunk_mesh
	trunk.position = pos + Vector3(0, 2.4, 0)
	trunk.rotation.z = randf_range(-0.08, 0.08)
	trunk.material_override = _mat(Color(0.19, 0.115, 0.075))
	add_child(trunk)
	# Three overlapping, irregular crowns create a fuller silhouette without
	# introducing expensive skeletal foliage or high-poly assets.
	for i in range(3):
		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = randf_range(1.8, 2.5)
		crown_mesh.height = crown_mesh.radius * 1.8
		crown.mesh = crown_mesh
		crown.scale = Vector3(randf_range(0.82, 1.12), randf_range(0.9, 1.25), randf_range(0.82, 1.12))
		crown.position = pos + Vector3(randf_range(-1.25, 1.25), randf_range(4.4, 5.8), randf_range(-1.1, 1.1))
		var foliage: Array[Color] = [Color(0.075, 0.16, 0.12), Color(0.10, 0.21, 0.15), Color(0.14, 0.22, 0.16)]
		crown.material_override = _mat(foliage[i])
		add_child(crown)
	for side in [-1.0, 1.0]:
		var root := MeshInstance3D.new()
		var root_mesh := BoxMesh.new()
		root_mesh.size = Vector3(0.22, 0.18, 1.4)
		root.mesh = root_mesh
		root.position = pos + Vector3(side * 0.35, 0.10, 0.0)
		root.rotation.y = side * 0.55
		root.material_override = _mat(Color(0.16, 0.095, 0.06))
		add_child(root)


func _build_v89_settlement_life() -> void:
	# v89: visible occupation spaces reinforce the existing NPC daily routines.
	# These are authored scene dressing, not decorative props scattered at random.
	var timber := Color(0.24, 0.15, 0.095)
	var dark_iron := Color(0.12, 0.13, 0.14)
	var linen := Color(0.48, 0.40, 0.29)
	var stone := Color(0.34, 0.34, 0.31)

	# Valdris market: two stalls with counters, canopy supports and cloth awnings.
	for stall_x in [-14.0, -7.0]:
		_v75_prop(stall_x, 7.0, 0.82, Vector3(3.2, 0.16, 1.25), timber)
		for side in [-1.0, 1.0]:
			_v75_prop(stall_x + side * 1.35, 7.0, 1.45, Vector3(0.12, 1.3, 0.12), timber)
		_v75_prop(stall_x, 7.0, 2.12, Vector3(3.3, 0.12, 1.45), linen)
		_v75_prop(stall_x, 7.0, 1.02, Vector3(2.8, 0.58, 0.78), stone)

	# Orin's smithy: anvil block, work surface and a cold quenching trough.
	_v75_prop(87.0, 17.0, 0.48, Vector3(0.95, 0.92, 0.72), stone)
	_v75_prop(87.0, 17.0, 1.02, Vector3(0.68, 0.18, 0.52), dark_iron)
	_v75_prop(91.0, 18.5, 0.34, Vector3(2.0, 0.42, 0.85), timber)
	_v75_prop(91.0, 18.5, 0.58, Vector3(1.65, 0.08, 0.58), dark_iron)

	# Greyfen fish-drying rack beside Old Fen's working shore.
	for rack_x in [-94.0, -90.0]:
		_v75_prop(rack_x, -13.0, 1.0, Vector3(0.12, 2.0, 0.12), timber)
	_v75_prop(-92.0, -13.0, 1.95, Vector3(4.2, 0.12, 0.12), timber)
	for fish_x in [-93.0, -92.0, -91.0]:
		_v75_prop(fish_x, -13.0, 1.52, Vector3(0.18, 0.08, 0.62), linen)

	# Cinderwatch: ore sorting bins and a shift tally board.
	for bin_x in [69.0, 72.0, 75.0]:
		_v75_prop(bin_x, 13.0, 0.42, Vector3(2.2, 0.72, 1.6), timber)
		_v75_prop(bin_x, 13.0, 0.82, Vector3(1.8, 0.12, 1.25), stone)
	_v75_prop(78.0, 12.0, 1.25, Vector3(1.5, 1.8, 0.16), timber)

	# Pella's herb-drying frame: a readable landmark for the healer's supply route.
	for frame_x in [13.0, 16.0]:
		_v75_prop(frame_x, 12.0, 1.0, Vector3(0.12, 2.0, 0.12), timber)
	_v75_prop(14.5, 12.0, 1.92, Vector3(3.2, 0.12, 0.12), timber)
	for herb_x in [13.6, 14.5, 15.4]:
		_v75_prop(herb_x, 12.0, 1.48, Vector3(0.16, 0.42, 0.16), Color(0.25, 0.34, 0.20))


func _build_v91_settlement_depth() -> void:
	# v91: two non-hostile watch residents give settlements a visible civic presence.
	# Their patrols are short, terrain-safe loops; they do not use NavigationServer.
	_make_npc("Valdris Guard", Vector3(18, 0, -2), Color(0.34, 0.39, 0.43), "Valdris Watch: Keep the market road clear. If the bell sounds, get the children indoors.")
	_make_npc("Cinderwatch Guard", Vector3(77, 0, -5), Color(0.39, 0.34, 0.29), "Cinderwatch Watch: The quarry is closed after dusk. Something moves below the old lift.")
	# Pella's Greyfen herb bench sits beside her home rather than reusing the Valdris healer's frame.
	_v75_prop(-68.0, 8.5, 0.42, Vector3(1.8, 0.72, 0.82), Color(0.28, 0.20, 0.13))
	_v75_prop(-68.0, 8.5, 0.82, Vector3(1.5, 0.08, 0.62), Color(0.37, 0.34, 0.25))
	for herb_index in range(3):
		_v75_prop(-68.55 + float(herb_index) * 0.55, 8.5, 1.08, Vector3(0.18, 0.42, 0.18), Color(0.25, 0.37, 0.21))
	v91_guard_routes["Valdris Guard"] = [Vector3(18, 0, -2), Vector3(23, 0, -1), Vector3(23, 0, 8), Vector3(15, 0, 8)]
	v91_guard_routes["Cinderwatch Guard"] = [Vector3(77, 0, -5), Vector3(88, 0, -5), Vector3(94, 0, 3), Vector3(82, 0, 7)]
	v91_guard_route_indices["Valdris Guard"] = 0
	v91_guard_route_indices["Cinderwatch Guard"] = 0

	# Warm settlement pools are switched by the existing daylight value in _process.
	# No shadows and modest range preserve the Compatibility renderer budget.
	var lamp_specs := [
		[Vector3(-4, 3.0, 4), Color(1.0, 0.61, 0.31)],
		[Vector3(17, 3.0, 5), Color(1.0, 0.68, 0.39)],
		[Vector3(-82, 3.0, -5), Color(0.72, 0.78, 0.67)],
		[Vector3(84, 3.0, 8), Color(1.0, 0.48, 0.25)]
	]
	for spec in lamp_specs:
		var lamp := OmniLight3D.new()
		var lamp_ground: float = _terrain_height(spec[0].x, spec[0].z)
		lamp.position = Vector3(spec[0].x, lamp_ground + 3.0, spec[0].z)
		lamp.light_color = spec[1]
		lamp.light_energy = 0.0
		lamp.omni_range = 8.0
		lamp.shadow_enabled = false
		add_child(lamp)
		v91_settlement_lights.append(lamp)


func _v91_guard_patrol_target(npc_name: String) -> Vector3:
	var route: Array = v91_guard_routes.get(npc_name, [])
	if route.is_empty():
		return npc_home_positions.get(npc_name, Vector3.ZERO)
	var route_index := int(v91_guard_route_indices.get(npc_name, 0)) % route.size()
	var target: Vector3 = route[route_index]
	var npc := get_node_or_null(NodePath(npc_name)) as Area3D
	if npc != null and npc.global_position.distance_to(Vector3(target.x, npc.global_position.y, target.z)) < 0.75:
		route_index = (route_index + 1) % route.size()
		v91_guard_route_indices[npc_name] = route_index
		target = route[route_index]
	target.y = _terrain_height(target.x, target.z)
	return target


func _build_v90_biome_environment() -> void:
	# v90: biome silhouettes and ground-level dressing. Keep clear of authored roads,
	# settlements and dungeon entrances; these are sparse framing clusters, not forests
	# generated indiscriminately over the playable routes.
	_v90_tree_cluster([Vector2(-232, -82), Vector2(-222, -91), Vector2(-242, -96), Vector2(-214, -106)], Color(0.12, 0.20, 0.16), 1.0)
	_v90_tree_cluster([Vector2(-194, -126), Vector2(-207, -139), Vector2(-183, -145)], Color(0.16, 0.23, 0.18), 1.12)
	_v90_deadwood_cluster([Vector2(-139, -6), Vector2(-126, 5), Vector2(-111, -12)], Color(0.27, 0.25, 0.18))
	_v90_tree_cluster([Vector2(133, -74), Vector2(149, -88), Vector2(164, -72)], Color(0.20, 0.27, 0.17), 0.82)
	_v90_rock_cluster([Vector2(119, -216), Vector2(137, -225), Vector2(153, -210)], Color(0.35, 0.37, 0.39))
	_v90_grass_patch([Vector2(202, 63), Vector2(215, 77), Vector2(230, 58), Vector2(245, 83)], Color(0.48, 0.43, 0.25))
	_v90_shore_driftwood([Vector2(-236, 112), Vector2(-220, 126), Vector2(-204, 116)], Color(0.29, 0.22, 0.15))


func _v90_tree_cluster(points: Array, foliage: Color, scale_factor: float) -> void:
	for point in points:
		var x: float = point.x
		var z: float = point.y
		var h := _terrain_height(x, z)
		var trunk_height := 4.2 * scale_factor
		_v75_prop(x, z, trunk_height * 0.5, Vector3(0.52 * scale_factor, trunk_height, 0.52 * scale_factor), Color(0.22, 0.15, 0.095))
		for layer in range(3):
			var crown := MeshInstance3D.new()
			var cone := CylinderMesh.new()
			cone.top_radius = 0.12 * scale_factor
			cone.bottom_radius = (2.0 - float(layer) * 0.34) * scale_factor
			cone.height = 2.65 * scale_factor
			crown.mesh = cone
			crown.position = Vector3(x, h + trunk_height + 0.65 * scale_factor + float(layer) * 1.45 * scale_factor, z)
			crown.material_override = _mat(foliage.darkened(float(layer) * 0.10))
			add_child(crown)


func _v90_deadwood_cluster(points: Array, bark: Color) -> void:
	for point in points:
		var x: float = point.x
		var z: float = point.y
		var h := _terrain_height(x, z)
		_v75_prop(x, z, 1.8, Vector3(0.34, 3.6, 0.34), bark)
		var branch := _box(self, Vector3(0.22, 2.1, 0.22), Vector3(x + 0.65, h + 3.0, z), bark, false)
		branch.rotation.z = -0.62
		var branch_two := _box(self, Vector3(0.18, 1.7, 0.18), Vector3(x - 0.62, h + 2.45, z + 0.08), bark, false)
		branch_two.rotation.z = 0.58


func _v90_rock_cluster(points: Array, rock: Color) -> void:
	for i in range(points.size()):
		var point: Vector2 = points[i]
		var mesh := MeshInstance3D.new()
		var shape := PrismMesh.new()
		shape.size = Vector3(3.0 + float(i) * 0.8, 2.5 + float(i % 2) * 1.2, 3.2)
		mesh.mesh = shape
		mesh.position = Vector3(point.x, _terrain_height(point.x, point.y) + shape.size.y * 0.30, point.y)
		mesh.rotation.y = float(i) * 0.7
		mesh.material_override = _mat(rock.darkened(float(i) * 0.06))
		add_child(mesh)


func _v90_grass_patch(points: Array, grass: Color) -> void:
	for point in points:
		for i in range(5):
			var blade := _box(self, Vector3(0.10, 0.72 + float(i % 3) * 0.16, 0.10), Vector3(point.x + float(i) * 0.8 - 1.6, _terrain_height(point.x, point.y) + 0.38, point.y + float(i % 2) * 0.7), grass, false)
			blade.rotation.z = -0.12 + float(i % 3) * 0.10


func _v90_shore_driftwood(points: Array, wood: Color) -> void:
	for point in points:
		var log := _box(self, Vector3(3.2, 0.28, 0.34), Vector3(point.x, _terrain_height(point.x, point.y) + 0.22, point.y), wood, false)
		log.rotation.y = 0.25

func _make_npc(npc_name: String, pos: Vector3, color: Color, line: String, hostile: bool = false) -> void:
	var npc = Area3D.new()
	npc.name = npc_name
	if not hostile:
		npc.add_to_group("player_interaction_targets")
	pos.y = _terrain_height(pos.x, pos.z)
	npc.position = pos
	npc.set_meta("line", line)
	npc.set_meta("hostile", hostile)
	npc.set_meta("npc_name", npc_name)
	if hostile:
		npc.add_to_group("hostiles")
	var starting_health := 2 if hostile else 1
	# The opening Hollowborn teaches the player to read and answer a threat; its
	# story encounter should survive more than one light sword hit.
	if npc_name == "Hollowborn":
		starting_health = 12
	npc.set_meta("health", starting_health)
	if not hostile and npc_name != "Memory Seal":
		npc_home_positions[npc_name] = pos
		npc_wander_targets[npc_name] = pos
		npc_think_timers[npc_name] = randf_range(0.4, 2.0)
	npc.set_meta("mood", "fearful" if hostile else ("guarded" if npc_name == "Mira" else "weary"))
	npc.set_meta("occupation", _npc_occupation(npc_name, hostile))
	npc.set_meta("enemy_archetype", npc_name if hostile else "")
	var creature_profile := _creature_profile_for(npc_name) if hostile else "resident_humanoid"
	npc.set_meta("creature_profile", creature_profile)
	npc.set_meta("rig_profile", creature_profile if hostile else "resident_humanoid")
	npc.set_meta("schedule_state", "emergency" if hostile else "idle")
	npc_dispositions[npc_name] = str(npc_dispositions.get(npc_name, "guarded" if npc_name == "Mira" else "neutral"))
	var rig := Node3D.new()
	rig.name = "CharacterModel"
	# Keep ordinary people proportionate to doorways and the player's collision
	# capsule. Large non-humanoid silhouettes retain their authored scale.
	if not hostile or creature_profile == "hostile_humanoid":
		rig.scale = Vector3.ONE * (_human_npc_visual_scale(npc_name) if not hostile else 0.82)
	npc.add_child(rig)
	_make_character_model(rig, color, hostile, npc_name)
	var authored_story_model := false
	if not hostile and npc_name in ["Mira", "Sir Aldric", "Elowen", "Magistrate Ysabet Rook", "Nessa", "Tavin"]:
		authored_story_model = _attach_authored_story_npc_model(rig, npc_name)
	if hostile and creature_profile != "hostile_humanoid":
		_build_creature_silhouette(rig, creature_profile, color, npc_name)
	elif hostile and npc_name == "Prince Vaelor":
		_add_vaelor_regalia(rig, color)
	if not authored_story_model:
		_build_legacy_rig_animations(rig)
	if hostile:
		_attach_authored_boss_model(rig, npc_name)
	if hostile:
		_ensure_hostile_attack_warning(rig)
	# Cache frequently used animation nodes once. Repeated recursive find_child()
	# calls for every resident and hostile on every render frame were needless
	# scene-tree work on the low-end machines this project targets.
	_cache_character_animation_parts(rig)
	character_rigs.append(rig)
	rig.set_meta("idle_seed", randf_range(0.0, TAU))
	if npc_name == "Mira" or npc_name == "Hollowborn" or npc_name == "Memory Seal":
		var quest_marker := Label3D.new()
		quest_marker.name = "QuestMarker"
		quest_marker.text = "!" if npc_name == "Mira" else ("◆" if npc_name == "Memory Seal" else "✦")
		quest_marker.position = Vector3(0, 2.75, 0)
		quest_marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		quest_marker.no_depth_test = true
		quest_marker.font_size = 64
		quest_marker.pixel_size = 0.006
		quest_marker.modulate = Color(1.0, 0.78, 0.32) if not hostile else Color(0.55, 0.86, 0.92)
		rig.add_child(quest_marker)
	var collision = CollisionShape3D.new()
	var cs = SphereShape3D.new()
	cs.radius = 1.8 if hostile else 3.8
	collision.shape = cs
	npc.add_child(collision)
	add_child(npc)


func _ensure_hostile_attack_warning(rig: Node3D) -> void:
	# Every hostile needs a visible wind-up cue. Some authored creature silhouettes
	# create their own warning ring; humanoid NPC rigs previously had no cue, so
	# their attack timer was hidden from the player.
	var existing_warning := rig.find_child("AttackWarning", true, false) as Node3D
	if existing_warning != null:
		# Enemy AI toggles this node by the stable CharacterModel/AttackWarning
		# path. Imported/legacy rigs can carry the same-named ring deeper in a
		# sub-rig, where the old exact lookup silently missed it.
		if existing_warning.get_parent() != rig:
			existing_warning.reparent(rig, false)
		existing_warning.position = Vector3(0.0, 0.055, 0.0)
		existing_warning.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		existing_warning.scale = Vector3.ONE
		existing_warning.visible = false
		return
	var warning := MeshInstance3D.new()
	warning.name = "AttackWarning"
	var warning_mesh := TorusMesh.new()
	warning_mesh.inner_radius = 0.48
	warning_mesh.outer_radius = 0.62
	warning_mesh.rings = 8
	warning_mesh.ring_segments = 20
	warning.mesh = warning_mesh
	warning.position.y = 0.055
	warning.rotation_degrees.x = 90.0
	var warning_material := StandardMaterial3D.new()
	warning_material.albedo_color = Color(0.95, 0.24, 0.12, 0.82)
	warning_material.emission_enabled = true
	warning_material.emission = Color(0.85, 0.08, 0.025)
	warning_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	warning_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	warning.material_override = warning_material
	warning.visible = false
	rig.add_child(warning)


func _cache_character_animation_parts(rig: Node3D) -> void:
	if not is_instance_valid(rig):
		return
	rig.set_meta("animation_parts", {
		"torso": rig.get_node_or_null("Torso"),
		"head": rig.find_child("Head", true, false),
		"arm_left": rig.find_child("ArmLeft", true, false),
		"arm_right": rig.find_child("ArmRight", true, false),
		"mira_braid_left": rig.get_node_or_null("MiraBraidLeft"),
		"mira_braid_right": rig.get_node_or_null("MiraBraidRight"),
		"mira_scarf_tail": rig.find_child("MiraScarfTail", true, false),
		"animation_player": rig.find_child("RigAnimationPlayer", true, false),
		"forearm_left": rig.find_child("ForearmPivot_Left", true, false),
		"forearm_right": rig.find_child("ForearmPivot_Right", true, false),
		"hand_left": rig.find_child("HandPivot_Left", true, false),
		"hand_right": rig.find_child("HandPivot_Right", true, false)
	})


func _human_npc_visual_scale(npc_name: String) -> float:
	match npc_name:
		"Tavin":
			return 0.92
		"Elowen":
			return 0.72
		"Magistrate Ysabet Rook":
			return 0.76
		"Nessa":
			return 0.69
	return 0.74


func _authored_story_npc_scene_path(npc_name: String) -> String:
	match npc_name:
		"Tavin":
			return "res://characters/tavin_route_runner.glb"
		"Mira":
			return "res://characters/mira_redthread.glb"
		"Sir Aldric":
			return "res://characters/aldric_roadwarden.glb"
		"Elowen":
			return "res://characters/sister_elowen.glb"
		"Magistrate Ysabet Rook":
			return "res://characters/ysabet_rook.glb"
		"Nessa":
			return "res://characters/nessa_bellkeeper.glb"
	return ""


func _attach_authored_story_npc_model(model: Node3D, npc_name: String) -> bool:
	var scene_path := _authored_story_npc_scene_path(npc_name)
	if scene_path.is_empty():
		return false
	var packed_scene := load(scene_path) as PackedScene
	if packed_scene == null:
		push_warning("Story NPC asset could not be loaded; keeping procedural fallback for %s." % npc_name)
		return false
	var authored := packed_scene.instantiate() as Node3D
	if authored == null:
		push_warning("Story NPC asset root is not Node3D; keeping procedural fallback for %s." % npc_name)
		return false
	var imported_skeletons := authored.find_children("*", "Skeleton3D", true, false)
	var imported_players := authored.find_children("*", "AnimationPlayer", true, false)
	if imported_skeletons.is_empty() or imported_players.is_empty():
		authored.free()
		push_warning("Story NPC asset is missing its rig or animations; keeping procedural fallback for %s." % npc_name)
		return false
	var imported_skeleton := imported_skeletons[0] as Skeleton3D
	var imported_player := imported_players[0] as AnimationPlayer
	if imported_skeleton == null or imported_skeleton.get_bone_count() < 20 or imported_player == null:
		authored.free()
		push_warning("Story NPC asset has an incomplete skeleton or animation player; keeping procedural fallback for %s." % npc_name)
		return false
	var required_clips: Array[String] = ["idle", "walk", "run", "interact", "talk", "gesture", "attack"]
	if npc_name == "Tavin":
		required_clips = ["idle", "walk", "run", "talk", "gesture", "inspect_case"]
	for clip_name in required_clips:
		if not imported_player.has_animation(clip_name):
			authored.free()
			push_warning("Story NPC asset is missing %s; keeping procedural fallback for %s." % [clip_name, npc_name])
			return false
	for looping_clip in ["idle", "walk", "run", "talk"]:
		imported_player.get_animation(looping_clip).loop_mode = Animation.LOOP_LINEAR
	# The world actor keeps its existing per-character scale, origin, collider,
	# marker and interaction node. The authored rig replaces only its visuals.
	authored.name = "AuthoredStoryModel"
	authored.position = Vector3.ZERO
	imported_player.name = "RigAnimationPlayer"
	imported_player.play("idle")
	for fallback_child in model.get_children():
		model.remove_child(fallback_child)
		fallback_child.free()
	model.add_child(authored)
	model.set_meta("authored_story_npc", npc_name)
	if npc_name == "Tavin":
		# The expansion system normally adds Tavin's model after creating his
		# actor. Mark the imported story rig as already attached so that path
		# cannot add a second, unanimated copy beside CharacterModel.
		model.get_parent().set_meta("tavin_model_attached", true)
	return true


func _authored_boss_scene_path(npc_name: String) -> String:
	match npc_name.to_lower():
		"prince vaelor":
			return "res://characters/prince_vaelor.glb"
		"the root-eater":
			return "res://characters/root_eater_boss.glb"
		"the bell-mire bride":
			return "res://characters/bride_of_reeds_boss.glb"
		"the kiln warden":
			return "res://characters/furnace_warden_boss.glb"
	return ""


func _attach_authored_boss_model(model: Node3D, npc_name: String) -> bool:
	var scene_path := _authored_boss_scene_path(npc_name)
	if scene_path.is_empty():
		return false
	var packed_scene := load(scene_path) as PackedScene
	if packed_scene == null:
		push_warning("Boss asset could not be loaded; keeping procedural fallback for %s." % npc_name)
		return false
	var authored := packed_scene.instantiate() as Node3D
	if authored == null:
		push_warning("Boss asset root is not Node3D; keeping procedural fallback for %s." % npc_name)
		return false
	var imported_players := authored.find_children("*", "AnimationPlayer", true, false)
	if imported_players.is_empty():
		authored.free()
		push_warning("Boss asset has no AnimationPlayer; keeping procedural fallback for %s." % npc_name)
		return false
	var imported_player := imported_players[0] as AnimationPlayer
	var required_clips := ["idle", "walk", "attack"]
	if npc_name == "Prince Vaelor":
		required_clips.append("gesture")
	for clip_name in required_clips:
		if not imported_player.has_animation(clip_name):
			authored.free()
			push_warning("Boss asset is missing %s; keeping procedural fallback for %s." % [clip_name, npc_name])
			return false
	for looping_clip in ["idle", "walk"]:
		imported_player.get_animation(looping_clip).loop_mode = Animation.LOOP_LINEAR
	# Leave all authored meshes and their animation paths inside the imported
	# scene; only rename the player so the encounter animation code can find it.
	imported_player.name = "RigAnimationPlayer"
	imported_player.play("idle")
	for fallback_child in model.get_children():
		if fallback_child == imported_player:
			continue
		if fallback_child is AnimationPlayer:
			(fallback_child as AnimationPlayer).name = "ProceduralFallbackAnimationPlayer"
			(fallback_child as AnimationPlayer).stop()
		elif fallback_child is Node3D:
			(fallback_child as Node3D).visible = false
	authored.name = "AuthoredBossModel"
	if npc_name == "The Bell-Mire Bride":
		authored.scale = Vector3.ONE * 0.94
	elif npc_name == "The Kiln Warden":
		authored.scale = Vector3.ONE * 0.96
	model.add_child(authored)
	model.set_meta("authored_boss_asset", scene_path)
	return true

func _creature_profile_for(npc_name: String) -> String:
	var key := npc_name.to_lower()
	if "stalker" in key or "root-eater" in key or "burrow" in key:
		return "quadruped"
	if "wailer" in key or "bride" in key or "astronomer" in key:
		return "wraith"
	if "colossus" in key or "warden" in key or "sentinel" in key or "admiral" in key or "king" in key:
		return "armored_brute"
	if "drowned" in key or "aquatic" in key:
		return "aquatic"
	return "hostile_humanoid"


func _creature_part(parent: Node3D, part_name: String, mesh: Mesh, at: Vector3, tint: Color, scale_value: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = part_name
	part.mesh = mesh
	part.position = at
	part.scale = scale_value
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.88
	material.metallic = 0.08 if tint.r < 0.4 else 0.0
	part.material_override = material
	parent.add_child(part)
	return part


func _build_creature_silhouette(model: Node3D, profile: String, tint: Color, creature_name: String) -> void:
	# Distinct low-poly silhouettes are deliberately assembled from simple meshes
	# so they remain lightweight and can later be replaced by authored rigs.
	for part_name in ["Head", "Torso", "ArmLeft", "ArmRight", "LegLeft", "LegRight"]:
		var old_part := model.find_child(part_name, true, false) as Node3D
		if old_part != null:
			old_part.visible = false
	var motion := Node3D.new()
	motion.name = "CreatureMotion"
	model.add_child(motion)
	var dark := tint.darkened(0.42)
	var mid := tint.darkened(0.18)
	var pale := tint.lightened(0.28)
	if profile == "quadruped" or profile == "aquatic":
		_creature_part(motion, "CreatureBody", CapsuleMesh.new(), Vector3(0, 0.82, 0.02), mid, Vector3(1.0, 0.72, 1.65))
		_creature_part(motion, "CreatureShoulder", SphereMesh.new(), Vector3(0, 1.02, -0.55), tint, Vector3(0.92, 0.78, 0.88))
		_creature_part(motion, "CreatureHead", SphereMesh.new(), Vector3(0, 1.02, -1.18), mid, Vector3(0.64, 0.58, 0.78))
		_creature_part(motion, "CreatureJaw", BoxMesh.new(), Vector3(0, 0.82, -1.55), dark, Vector3(0.42, 0.22, 0.55))
		var tail := _creature_part(motion, "CreatureTail", CapsuleMesh.new(), Vector3(0, 0.78, 1.25), dark, Vector3(0.30, 0.32, 1.25))
		tail.rotation.x = -0.42
		for side in [-1.0, 1.0]:
			for fore in [-1.0, 1.0]:
				var leg := _creature_part(motion, "CreatureLeg_%s_%s" % [str(side), str(fore)], CapsuleMesh.new(), Vector3(side * 0.48, 0.40, fore * 0.78), dark, Vector3(0.23, 0.68, 0.25))
				leg.rotation.z = side * -0.12
		for side in [-1.0, 1.0]:
			var eye := _creature_part(motion, "CreatureEye_%s" % str(side), SphereMesh.new(), Vector3(side * 0.29, 1.12, -1.70), Color(0.95, 0.34, 0.12), Vector3(0.10, 0.10, 0.10))
			eye.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	elif profile == "wraith":
		_creature_part(motion, "WraithCore", SphereMesh.new(), Vector3(0, 1.30, 0), mid, Vector3(0.62, 1.12, 0.48))
		_creature_part(motion, "WraithMask", SphereMesh.new(), Vector3(0, 2.05, -0.10), pale, Vector3(0.46, 0.54, 0.32))
		_creature_part(motion, "WraithVeil", CapsuleMesh.new(), Vector3(0, 0.68, 0.18), dark, Vector3(0.68, 1.25, 0.70))
		for side in [-1.0, 1.0]:
			var wing := _creature_part(motion, "WraithWing_%s" % str(side), PrismMesh.new(), Vector3(side * 0.78, 1.45, 0.12), dark, Vector3(0.92, 0.68, 0.18))
			wing.rotation.z = side * -0.18
			_creature_part(motion, "WraithEye_%s" % str(side), SphereMesh.new(), Vector3(side * 0.18, 2.08, -0.39), Color(0.55, 0.88, 1.0), Vector3(0.075, 0.075, 0.055))
	else:
		_creature_part(motion, "BruteChest", BoxMesh.new(), Vector3(0, 1.28, 0), mid, Vector3(1.32, 1.48, 0.82))
		_creature_part(motion, "BruteShoulders", BoxMesh.new(), Vector3(0, 1.82, 0), tint, Vector3(1.78, 0.52, 0.90))
		_creature_part(motion, "BruteHelm", SphereMesh.new(), Vector3(0, 2.25, -0.08), dark, Vector3(0.66, 0.72, 0.58))
		for side in [-1.0, 1.0]:
			var pauldron := _creature_part(motion, "BrutePauldron_%s" % str(side), SphereMesh.new(), Vector3(side * 0.92, 1.88, 0), pale, Vector3(0.48, 0.50, 0.50))
			pauldron.rotation.z = side * 0.18
			_creature_part(motion, "BruteLeg_%s" % str(side), BoxMesh.new(), Vector3(side * 0.43, 0.36, 0.04), dark, Vector3(0.48, 0.82, 0.55))
	_add_creature_identity_details(motion, profile, tint, creature_name)
	_v86_add_creature_anatomy(motion, profile, tint, creature_name)
	_add_named_boss_details(motion, profile, tint, creature_name)
	motion.set_meta("profile", profile)
	motion.set_meta("creature_name", creature_name)
	motion.set_meta("motion_seed", float(creature_name.length()) * 0.37)


func _boss_emissive_part(parent: Node3D, part_name: String, mesh: Mesh, at: Vector3, tint: Color, scale_value: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var part := _creature_part(parent, part_name, mesh, at, tint, scale_value)
	var material := part.material_override as StandardMaterial3D
	if material != null:
		material.emission_enabled = true
		material.emission = tint * 0.72
		material.emission_energy_multiplier = 1.35
	return part


func _add_named_boss_details(motion: Node3D, profile: String, tint: Color, creature_name: String) -> void:
	var key := creature_name.to_lower()
	if "bride" in key:
		# The Bell-Mire Bride reads as a drowned ceremonial figure rather than
		# a generic floating wraith: reed crown, throat bells, and veil train.
		var reed_crown := TorusMesh.new()
		reed_crown.inner_radius = 0.31
		reed_crown.outer_radius = 0.40
		_creature_part(motion, "BrideReedCrown", reed_crown, Vector3(0, 2.55, -0.06), Color(0.48,0.58,0.40), Vector3(1.0,0.62,0.9))
		for index in range(5):
			var spike := PrismMesh.new()
			spike.size = Vector3(0.10,0.48,0.12)
			var angle := float(index) * TAU / 5.0
			var thorn := _creature_part(motion, "BrideCrownReed_%02d" % index, spike, Vector3(sin(angle)*0.34,2.83,cos(angle)*0.14-0.05), Color(0.57,0.65,0.43))
			thorn.rotation.z = sin(angle) * 0.32
		for index in range(4):
			var bell := SphereMesh.new()
			bell.radius = 0.105
			bell.height = 0.21
			_creature_part(motion, "BrideThroatBell_%02d" % index, bell, Vector3((float(index)-1.5)*0.22,1.23,-0.43), Color(0.73,0.58,0.30))
		var veil := CapsuleMesh.new()
		_creature_part(motion, "BrideVeilTrain", veil, Vector3(0,0.54,0.53), Color(0.16,0.31,0.29), Vector3(0.72,1.20,0.45))
	elif "kiln warden" in key:
		# A furnace door in its chest and twin chimney vents expose its origin.
		var core := SphereMesh.new()
		core.radius = 0.40
		core.height = 0.72
		_boss_emissive_part(motion, "KilnHeart", core, Vector3(0,1.42,-0.60), Color(1.0,0.27,0.055), Vector3(1.0,1.08,0.52))
		var grate := BoxMesh.new()
		grate.size = Vector3(0.55,0.58,0.07)
		_creature_part(motion, "KilnHeartGrate", grate, Vector3(0,1.42,-0.86), Color(0.11,0.075,0.06))
		for index in range(3):
			var ember := BoxMesh.new()
			ember.size = Vector3(0.045,0.43,0.035)
			_creature_part(motion, "KilnGrateBar_%d" % index, ember, Vector3(-0.16+float(index)*0.16,1.42,-0.91), Color(0.49,0.23,0.12))
		for side in [-1.0,1.0]:
			var vent := CylinderMesh.new()
			vent.top_radius = 0.13
			vent.bottom_radius = 0.20
			vent.height = 0.72
			var stack := _creature_part(motion, "KilnBackVent_%s" % str(side), vent, Vector3(side*0.47,2.72,0.30), Color(0.16,0.13,0.11), Vector3(1.0,1.0,0.85))
			stack.rotation.z = side * -0.14
	elif "root-eater" in key:
		# Forked antlers and a split jaw mark the forest guardian as an animal
		# grown into the watch shrine, not an armored quadruped.
		for side in [-1.0,1.0]:
			var antler := PrismMesh.new()
			antler.size = Vector3(0.20,0.94,0.17)
			var beam := _creature_part(motion, "RootAntler_%s" % str(side), antler, Vector3(side*0.39,1.76,-1.08), Color(0.42,0.31,0.20), Vector3(1.0,1.0,0.72))
			beam.rotation.z = side * 0.26
			var tine := PrismMesh.new()
			tine.size = Vector3(0.13,0.48,0.13)
			var branch := _creature_part(motion, "RootAntlerTine_%s" % str(side), tine, Vector3(side*0.64,2.05,-1.04), Color(0.51,0.39,0.24))
			branch.rotation.z = side * -0.52
		var jaw := PrismMesh.new()
		jaw.size = Vector3(0.52,0.32,0.36)
		_creature_part(motion, "RootSplitJaw", jaw, Vector3(0,0.80,-1.57), Color(0.71,0.67,0.51), Vector3(1.0,0.82,1.0))
	elif "pale astronomer" in key:
		# Three orbiting pieces imply the missing constellation around its head.
		var orbit := TorusMesh.new()
		orbit.inner_radius = 0.88
		orbit.outer_radius = 0.96
		var ring := _boss_emissive_part(motion, "AstralOrbit", orbit, Vector3(0,2.12,0.04), Color(0.49,0.75,0.96), Vector3(1.0,0.72,0.55))
		ring.rotation_degrees.x = 68.0
		for index in range(3):
			var star := PrismMesh.new()
			star.size = Vector3(0.22,0.32,0.16)
			var angle := float(index) * TAU / 3.0
			_boss_emissive_part(motion, "AstralStar_%d" % index, star, Vector3(cos(angle)*0.90,2.12+sin(angle)*0.45,0.04), Color(0.72,0.89,1.0))
		var chart := BoxMesh.new()
		chart.size = Vector3(0.42,0.58,0.09)
		_creature_part(motion, "AstronomerStarChart", chart, Vector3(0.48,1.25,-0.35), Color(0.16,0.23,0.34))
	elif "drowned admiral" in key:
		# Naval silhouette: broken bicorne, rope sash, anchor-hook, ship-rib cape.
		var hat := PrismMesh.new()
		hat.size = Vector3(0.95,0.22,0.50)
		_creature_part(motion, "AdmiralBrokenBicorne", hat, Vector3(0,2.72,-0.02), Color(0.09,0.16,0.21))
		var rope := TorusMesh.new()
		rope.inner_radius = 0.29
		rope.outer_radius = 0.36
		_creature_part(motion, "AdmiralRopeSash", rope, Vector3(0,1.10,-0.50), Color(0.69,0.55,0.31), Vector3(1.25,0.8,0.38))
		var hook := TorusMesh.new()
		hook.inner_radius = 0.12
		hook.outer_radius = 0.22
		var hook_part := _creature_part(motion, "AdmiralAnchorHook", hook, Vector3(0.95,0.60,-0.10), Color(0.68,0.70,0.63))
		hook_part.rotation_degrees.x = 90.0
		var rib_cape := PrismMesh.new()
		rib_cape.size = Vector3(1.45,0.68,0.25)
		_creature_part(motion, "AdmiralShipRibCape", rib_cape, Vector3(0,1.30,0.46), Color(0.19,0.31,0.35))
	elif "harvest king" in key:
		# A crown of sickle-like grain heads and a seed-mask distinguish the old
		# granary steward from the game's other plated guardians.
		var mask := PrismMesh.new()
		mask.size = Vector3(0.58,0.60,0.38)
		_creature_part(motion, "HarvestSeedMask", mask, Vector3(0,2.22,-0.44), Color(0.57,0.36,0.15))
		for index in range(7):
			var stalk := CapsuleMesh.new()
			var angle := float(index-3) * 0.19
			var grain := _creature_part(motion, "HarvestCrownStalk_%d" % index, stalk, Vector3(float(index-3)*0.18,2.92-absf(float(index-3))*0.045,-0.04), Color(0.82,0.67,0.29), Vector3(0.12,0.54,0.12))
			grain.rotation.z = angle
		var mantle := PrismMesh.new()
		mantle.size = Vector3(1.72,0.58,0.24)
		_creature_part(motion, "HarvestThreshedMantle", mantle, Vector3(0,1.62,0.38), Color(0.52,0.34,0.14))
	elif "saltbound colossus" in key:
		# Broad coral-like salt spires create a coastal silhouette visible in fog.
		for index in range(7):
			var crystal := PrismMesh.new()
			crystal.size = Vector3(0.22+float(index%2)*0.10,0.82+float(index%3)*0.19,0.20)
			var side := -1.0 if index % 2 == 0 else 1.0
			var position := Vector3(side*(0.56+float(index/2)*0.25),1.68+float(index%3)*0.14,0.16-float(index%3)*0.24)
			var shard := _creature_part(motion, "SaltSpire_%02d" % index, crystal, position, Color(0.80,0.88,0.88))
			shard.rotation.z = side * (0.16+float(index%3)*0.10)
		var tide_core := SphereMesh.new()
		tide_core.radius = 0.40
		_boss_emissive_part(motion, "SaltTideCore", tide_core, Vector3(0,1.38,-0.62), Color(0.38,0.77,0.86), Vector3(1.0,1.0,0.55))


func _add_vaelor_regalia(model: Node3D, tint: Color) -> void:
	# Vaelor keeps a human silhouette; the broken diadem and one Heartfire
	# gauntlet tell the story of a ruler still trying to hold the ward together.
	var crown_material := _mat(Color(0.55,0.28,0.32),0.35)
	for index in range(5):
		var shard := PrismMesh.new()
		shard.size = Vector3(0.11,0.38+float(index%2)*0.14,0.12)
		var angle := float(index)*TAU/5.0
		_add_character_part(model,"VaelorBrokenDiadem_%d" % index,shard,Vector3(cos(angle)*0.20,2.53,sin(angle)*0.10),crown_material,Vector3.ONE,Vector3(0,0,cos(angle)*0.22))
	var heart := SphereMesh.new()
	heart.radius = 0.24
	var core := _add_character_part(model,"VaelorHeartfireGauntlet",heart,Vector3(0.63,0.78,-0.08),_mat(Color(0.88,0.20,0.18),0.25),Vector3(1.0,1.0,0.55))
	var glow := core.material_override as StandardMaterial3D
	if glow != null:
		glow.emission_enabled = true
		glow.emission = Color(0.80,0.10,0.12)
		glow.emission_energy_multiplier = 0.85
	var mantle := PrismMesh.new()
	mantle.size = Vector3(1.12,1.22,0.20)
	_add_character_part(model,"VaelorWinterMantle",mantle,Vector3(0,1.14,0.36),_texture_mat("res://textures/character_fabric.png",tint.darkened(0.45),1.6))


func _v86_add_creature_anatomy(motion: Node3D, profile: String, tint: Color, creature_name: String) -> void:
	# v86: reinforce species anatomy so shared locomotion rigs do not read as
	# recoloured copies. Silhouette parts stay under CreatureMotion for animation.
	var key := creature_name.to_lower()
	var bone := Color(0.72, 0.67, 0.55) if "root" in key or "burrow" in key else Color(0.43, 0.47, 0.48)
	var accent := Color(0.76, 0.30, 0.13) if "ash" in key or "kiln" in key else Color(0.42, 0.72, 0.78)
	if profile == "quadruped":
		for side in [-1.0, 1.0]:
			var claw := PrismMesh.new()
			claw.size = Vector3(0.10, 0.20, 0.11)
			_creature_part(motion, "ForeClaw_%s" % str(side), claw, Vector3(side * 0.49, 0.16, -1.02), bone, Vector3(1.0, 1.0, 1.25))
			var ear := PrismMesh.new()
			ear.size = Vector3(0.16, 0.32, 0.12)
			var ear_part := _creature_part(motion, "Ear_%s" % str(side), ear, Vector3(side * 0.28, 1.43, -1.12), tint.darkened(0.24))
			ear_part.rotation.z = side * -0.22
		var brow := BoxMesh.new()
		brow.size = Vector3(0.62, 0.12, 0.16)
		_creature_part(motion, "PredatorBrow", brow, Vector3(0, 1.34, -1.42), tint.darkened(0.3))
	elif profile == "wraith":
		for index in range(3):
			var shard := PrismMesh.new()
			shard.size = Vector3(0.12, 0.46 + float(index) * 0.08, 0.10)
			var shard_part := _creature_part(motion, "SpectralShard_%02d" % index, shard, Vector3((float(index) - 1.0) * 0.24, 1.36, 0.34), accent, Vector3(1.0, 1.0, 0.65))
			shard_part.rotation.z = deg_to_rad(float(index - 1) * 12.0)
	elif profile == "armored_brute":
		for side in [-1.0, 1.0]:
			var plate := BoxMesh.new()
			plate.size = Vector3(0.42, 0.62, 0.14)
			var armor := _creature_part(motion, "LayeredShoulderPlate_%s" % str(side), plate, Vector3(side * 0.91, 1.78, -0.12), tint.darkened(0.34), Vector3(1.0, 1.0, 0.78))
			armor.rotation.z = side * -0.18
			var rivet := SphereMesh.new()
			rivet.radius = 0.055
			_creature_part(motion, "ShoulderRivet_%s" % str(side), rivet, Vector3(side * 0.91, 1.88, -0.235), accent, Vector3.ONE)



func _add_creature_identity_details(motion: Node3D, profile: String, tint: Color, creature_name: String) -> void:
	# v82 identity pass: shared profile silhouettes gain species-level visual cues.
	var key := creature_name.to_lower()
	var dark := tint.darkened(0.48)
	var accent := Color(0.55, 0.72, 0.76) if "frost" in key or "drowned" in key else Color(0.72, 0.28, 0.12)
	if profile == "aquatic":
		# Distinct aquatic read: dorsal fin, paired gill plates and webbed fins.
		var dorsal := PrismMesh.new()
		dorsal.size = Vector3(0.34, 0.62, 0.18)
		_creature_part(motion, "AquaticDorsalFin", dorsal, Vector3(0, 1.42, 0.28), accent, Vector3(0.8, 1.0, 1.0))
		for side in [-1.0, 1.0]:
			var gill := _creature_part(motion, "AquaticGill_%s" % str(side), BoxMesh.new(), Vector3(side * 0.47, 0.98, -0.72), accent, Vector3(0.08, 0.34, 0.22))
			gill.rotation.z = side * -0.18
			var fin := _creature_part(motion, "AquaticFin_%s" % str(side), PrismMesh.new(), Vector3(side * 0.62, 0.76, -0.12), dark, Vector3(0.8, 0.45, 0.55))
			fin.rotation.z = side * -0.34
	elif profile == "quadruped":
		# Species identity varies by name while retaining a common lightweight rig.
		if "root" in key or "burrow" in key:
			for index in range(5):
				var thorn := PrismMesh.new()
				thorn.size = Vector3(0.16, 0.42, 0.18)
				_creature_part(motion, "BackThorn_%02d" % index, thorn, Vector3(0, 1.34, -0.48 + float(index) * 0.34), accent, Vector3(1, 0.8, 1))
		else:
			for side in [-1.0, 1.0]:
				var cheek := _creature_part(motion, "ManePlate_%s" % str(side), SphereMesh.new(), Vector3(side * 0.43, 1.13, -1.02), accent, Vector3(0.30, 0.38, 0.40))
				cheek.rotation.z = side * 0.2
	elif profile == "wraith":
		# Floating sigil and trailing shroud strips make the silhouette legible in fog.
		var halo := _creature_part(motion, "WraithHalo", TorusMesh.new(), Vector3(0, 2.62, 0.02), accent, Vector3(0.55, 0.55, 0.55))
		halo.rotation.x = deg_to_rad(90)
		for side in [-1.0, 1.0]:
			var ribbon := _creature_part(motion, "WraithRibbon_%s" % str(side), CapsuleMesh.new(), Vector3(side * 0.42, 0.38, 0.34), dark, Vector3(0.12, 0.72, 0.12))
			ribbon.rotation.z = side * 0.24
	else:
		# Brute-specific chest heraldry and layered plate seams.
		var crest := _creature_part(motion, "BruteCrest", PrismMesh.new(), Vector3(0, 1.46, -0.43), accent, Vector3(0.72, 0.72, 0.5))
		crest.rotation.z = PI
		for side in [-1.0, 1.0]:
			_creature_part(motion, "BruteRibPlate_%s" % str(side), BoxMesh.new(), Vector3(side * 0.56, 1.12, -0.40), dark, Vector3(0.18, 0.72, 0.12))


func _npc_occupation(npc_name: String, hostile: bool) -> String:
	if hostile:
		return "threat"
	var roles := {
		"Bram":"farmer", "Nessa":"healer", "Tomas":"villager", "Mira":"villager",
		"Lysa":"archivist", "Old Fen":"fisher", "Pella":"herbalist",
		"Orin":"blacksmith", "Hesta":"miner", "Dain":"miner",
		"Sable the Tracker":"tracker", "Brother Cael":"priest", "Elowen":"noble",
		"Valdris Guard":"guard", "Cinderwatch Guard":"guard"
	}
	return str(roles.get(npc_name, "villager"))


func _build_legacy_rig_animations(model: Node3D) -> void:
	# Low-poly rigid-pivot rig: deliberately closer to PS2-era character rigs
	# than modern deforming film-quality rigs. Limbs remain separate meshes.
	var animation_player := AnimationPlayer.new()
	animation_player.name = "RigAnimationPlayer"
	animation_player.root_node = NodePath("..")
	model.add_child(animation_player)
	var library := AnimationLibrary.new()
	for clip_name in ["idle", "walk", "run"]:
		var clip := Animation.new()
		clip.length = 1.0 if clip_name == "idle" else (0.72 if clip_name == "walk" else 0.48)
		clip.loop_mode = Animation.LOOP_LINEAR
		var amplitude := 0.025 if clip_name == "idle" else (0.42 if clip_name == "walk" else 0.62)
		for limb in ["LegLeft", "LegRight", "ArmLeft", "ArmRight"]:
			var track := clip.add_track(Animation.TYPE_VALUE)
			clip.track_set_path(track, NodePath("RigSkeleton/Attach_" + limb + "/" + limb + ":rotation"))
			var sign := -1.0 if limb == "LegRight" or limb == "ArmLeft" else 1.0
			var limb_amp := amplitude * (0.58 if limb.begins_with("Arm") else 1.0)
			clip.track_insert_key(track, 0.0, Vector3.ZERO)
			clip.track_insert_key(track, clip.length * 0.25, Vector3(sign * limb_amp, 0.0, 0.0))
			clip.track_insert_key(track, clip.length * 0.5, Vector3.ZERO)
			clip.track_insert_key(track, clip.length * 0.75, Vector3(-sign * limb_amp, 0.0, 0.0))
			clip.track_insert_key(track, clip.length, Vector3.ZERO)
		library.add_animation(clip_name, clip)
	# Shared scenario clips: player, residents, hostile mobs and bosses use the
	# same readable low-poly pose language, with role-specific timing in callers.
	var poses := {
		"hit": [0.34, Vector3(-0.22, 0.0, 0.0), Vector3(0.48, 0.0, 0.0), Vector3(-0.48, 0.0, 0.0)],
		"stagger": [0.58, Vector3(-0.34, 0.0, 0.0), Vector3(0.62, 0.0, 0.0), Vector3(-0.62, 0.0, 0.0)],
		"attack": [0.42, Vector3(0.12, 0.0, 0.0), Vector3(-1.05, 0.0, 0.0), Vector3(0.12, 0.0, 0.0)],
		"heavy_attack": [0.68, Vector3(0.18, 0.0, 0.0), Vector3(-1.42, 0.0, 0.0), Vector3(0.18, 0.0, 0.0)],
		"block": [0.30, Vector3(0.0, 0.0, 0.0), Vector3(-0.72, 0.0, 0.0), Vector3(0.0, 0.0, 0.0)],
		"dodge": [0.38, Vector3(0.0, 0.0, -0.18), Vector3(0.0, 0.0, 0.28), Vector3.ZERO],
		"cast": [0.72, Vector3(-0.16, 0.0, 0.0), Vector3(-0.82, 0.0, 0.0), Vector3(-0.16, 0.0, 0.0)],
		"interact": [0.52, Vector3(0.0, 0.0, 0.0), Vector3(-0.58, 0.0, 0.0), Vector3.ZERO],
		"death": [0.92, Vector3(0.0, 0.0, 0.0), Vector3(0.92, 0.0, 0.0), Vector3(1.42, 0.0, 0.0)],
		"talk": [0.64, Vector3(0.0, 0.0, 0.0), Vector3(-0.12, 0.0, 0.0), Vector3.ZERO],
		"work": [0.86, Vector3(0.0, 0.0, 0.0), Vector3(-0.52, 0.0, 0.0), Vector3(0.08, 0.0, 0.0)],
		"celebrate": [0.78, Vector3(0.0, 0.0, 0.0), Vector3(-0.92, 0.0, 0.0), Vector3(-0.18, 0.0, 0.0)],
		"sleep": [1.8, Vector3(0.08, 0.0, 0.0), Vector3(0.18, 0.0, 0.0), Vector3(-0.12, 0.0, 0.0)],
		"greet": [0.72, Vector3(0.0, 0.0, 0.0), Vector3(-1.12, 0.0, 0.18), Vector3.ZERO],
		"fear": [0.62, Vector3(-0.25, 0.0, 0.0), Vector3(0.72, 0.0, 0.0), Vector3(-0.72, 0.0, 0.0)],
		"pray": [1.4, Vector3(-0.12, 0.0, 0.0), Vector3(-0.48, 0.0, 0.0), Vector3(-0.48, 0.0, 0.0)],
		"gather": [0.92, Vector3(0.18, 0.0, 0.0), Vector3(-0.78, 0.0, 0.0), Vector3.ZERO],
		"smith": [0.76, Vector3(0.12, 0.0, 0.0), Vector3(-1.30, 0.0, 0.0), Vector3.ZERO],
		"sit": [1.2, Vector3(0.28, 0.0, 0.0), Vector3(-0.18, 0.0, 0.0), Vector3.ZERO],
		"injured_idle": [1.1, Vector3(0.22, 0.0, 0.12), Vector3(-0.22, 0.0, 0.0), Vector3(0.12, 0.0, 0.0)]
	}
	for action in poses:
		var pose: Array = poses[action]
		var clip := Animation.new()
		clip.length = float(pose[0])
		clip.loop_mode = Animation.LOOP_LINEAR if action in ["sleep", "pray", "gather", "smith", "sit", "injured_idle", "fear"] else Animation.LOOP_NONE
		for limb in ["ArmRight", "ArmLeft"]:
			var arm_track := clip.add_track(Animation.TYPE_VALUE)
			clip.track_set_path(arm_track, NodePath("RigSkeleton/Attach_" + limb + "/" + limb + ":rotation"))
			var arm_pose: Vector3 = pose[2] if limb == "ArmRight" else Vector3(-float(pose[2].x) * 0.65, 0.0, 0.0)
			clip.track_insert_key(arm_track, 0.0, Vector3.ZERO)
			clip.track_insert_key(arm_track, clip.length * 0.42, arm_pose)
			clip.track_insert_key(arm_track, clip.length, Vector3.ZERO if action != "death" else arm_pose * 0.35)
		library.add_animation(action, clip)
	animation_player.add_animation_library("", library)
	animation_player.play("idle")


func _schedule_target_for(npc_name: String, home: Vector3, phase: float) -> Vector3:
	# Five simple daily beats: work, meal, leisure, sleep and home fallback.
	# Anchors are intentionally local to existing settlements and avoid new navmesh costs.
	var role := _npc_occupation(npc_name, false)
	var work := home
	var meal := home + Vector3(1.2, 0, 0.8)
	var leisure := home + Vector3(-1.5, 0, 1.2)
	if npc_name == "Bram": work = Vector3(-10, 0, -9)
	elif npc_name == "Nessa": work = Vector3(9, 0, 10)
	elif npc_name == "Tomas": work = Vector3(-5, 0, 14)
	elif npc_name == "Lysa": work = Vector3(-76, 0, 1)
	elif npc_name == "Old Fen": work = Vector3(-92, 0, -13)
	elif npc_name == "Pella": work = Vector3(-68, 0, 8.5)
	elif npc_name == "Orin": work = Vector3(87, 0, 17)
	elif npc_name == "Hesta": work = Vector3(73, 0, 13)
	elif npc_name == "Dain": work = Vector3(99, 0, 17)
	elif npc_name == "Sable the Tracker": work = Vector3(27, 0, -52)
	elif npc_name == "Brother Cael": work = Vector3(-29, 0, -54)
	elif role == "miner": work = home + Vector3(2.0, 0, -1.0)
	if phase < 0.16:
		return home # sleeping / household hours
	if phase < 0.25:
		return meal # breakfast
	if phase < 0.62:
		return work # occupation
	if phase < 0.72:
		return meal # evening meal
	if phase < 0.88:
		return leisure # social hour
	return home


func _add_character_part(parent: Node3D, part_name: String, mesh: Mesh, pos: Vector3, material: Material, scale_value: Vector3 = Vector3.ONE, rotation_value: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = part_name
	part.mesh = mesh
	part.position = pos
	part.scale = scale_value
	part.rotation = rotation_value
	part.material_override = material
	parent.add_child(part)
	return part

func _v85_make_tapered_cloth_mesh(top_width: float, bottom_width: float, height: float, depth: float) -> ArrayMesh:
	# An authored tapered garment panel with generated normals for stable lighting.
	var hw_top := top_width * 0.5
	var hw_bottom := bottom_width * 0.5
	var hd := depth * 0.5
	var vertices := [
		Vector3(-hw_top, 0.0, -hd), Vector3(hw_top, 0.0, -hd),
		Vector3(hw_bottom, -height, -hd), Vector3(-hw_bottom, -height, -hd),
		Vector3(-hw_top, 0.0, hd), Vector3(hw_top, 0.0, hd),
		Vector3(hw_bottom, -height, hd), Vector3(-hw_bottom, -height, hd)
	]
	var indices := [
		0, 1, 2, 0, 2, 3, 4, 6, 5, 4, 7, 6,
		0, 4, 5, 0, 5, 1, 1, 5, 6, 1, 6, 2,
		2, 6, 7, 2, 7, 3, 3, 7, 4, 3, 4, 0
	]
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in indices:
		surface.add_vertex(vertices[index])
	surface.generate_normals()
	return surface.commit()


func _make_character_model(parent: Node3D, color: Color, hostile: bool, npc_name: String):
	# v48 character art pass: deliberately authored low-poly fantasy silhouettes.
	# The named limb pivots are animated by the existing locomotion/combat system;
	# nested forearms, shins and costume pieces follow those pivots as a simple rig.
	var is_kael := npc_name == "Kael"
	var skin_color := Color(0.30, 0.23, 0.19) if hostile else (Color(0.78, 0.65, 0.58) if is_kael else Color(0.62, 0.46, 0.35))
	var skin := _texture_mat("res://textures/character_skin.png", skin_color, 1.0)
	var cloth_texture_path := "res://textures/character_fabric.png"
	match npc_name:
		"Mira": cloth_texture_path = "res://textures/mira_reedweave.png"
		"Sir Aldric": cloth_texture_path = "res://textures/aldric_ashuniform.png"
		"Magistrate Ysabet Rook": cloth_texture_path = "res://textures/rook_archivecloth.png"
		"Marden Vale": cloth_texture_path = "res://textures/marden_refugewool.png"
		"Ilyra Venn": cloth_texture_path = "res://textures/ilyra_saltglass_weave.png"
		"Noll Fen": cloth_texture_path = "res://textures/noll_boatwright_wool.png"
		"Sella Marr": cloth_texture_path = "res://textures/sella_springkeeper_linen.png"
	var cloth := _texture_mat(cloth_texture_path, color, 2.0)
	var cloth_dark := _texture_mat(cloth_texture_path, color.darkened(0.32), 2.0)
	var leather := _texture_mat("res://textures/character_leather.png", Color(0.88, 0.78, 0.65), 1.0)
	var iron := _texture_mat("res://textures/character_iron.png", Color(0.92, 0.96, 1.0), 1.0)
	var iron_edge := _mat(Color(0.48, 0.43, 0.34), 0.48)
	var bone := _mat(Color(0.67, 0.61, 0.48), 0.85)
	var dark := _mat(Color(0.045, 0.038, 0.035), 0.5)
	var gold := _mat(Color(0.63, 0.40, 0.14), 0.48)
	var silver_hair := _mat(Color(0.82, 0.86, 0.94), 0.34)
	var silver_hair_light := _mat(Color(0.96, 0.97, 1.0), 0.28)
	var iris := _mat(Color(0.32, 0.66, 0.82), 0.25)
	var hair_tone: Material = silver_hair if is_kael else dark
	var mira_iris := _mat(Color(0.38, 0.55, 0.36), 0.28)
	if npc_name == "Mira":
		hair_tone = _mat(Color(0.27, 0.085, 0.038), 0.72)

	# Legs: articulated thigh pivots, knee guards, lower legs and substantial boots.
	for side in [-1.0, 1.0]:
		var leg := Node3D.new()
		leg.name = "LegLeft" if side < 0.0 else "LegRight"
		# Raise the articulated leg pivot so the boot soles meet the model origin
		# instead of sinking below floors at the shared human scale.
		leg.position = Vector3(side * 0.205, 1.18, 0.015)
		parent.add_child(leg)
		var thigh := BoxMesh.new()
		thigh.size = Vector3(0.30, 0.60, 0.34)
		_add_character_part(leg, "Thigh", thigh, Vector3(0, -0.29, 0), cloth_dark)
		var knee := SphereMesh.new()
		knee.radius = 0.17
		_add_character_part(leg, "KneeGuard", knee, Vector3(0, -0.57, -0.025), cloth_dark if npc_name == "Mira" else iron, Vector3(1.0, 0.82, 0.72))
		var shin := BoxMesh.new()
		shin.size = Vector3(0.25, 0.46, 0.29)
		_add_character_part(leg, "Shin", shin, Vector3(0, -0.82, 0.015), leather)
		var greave := BoxMesh.new()
		greave.size = Vector3(0.22, 0.34, 0.055)
		_add_character_part(leg, "Greave", greave, Vector3(0, -0.82, -0.145), leather if npc_name == "Mira" else iron, Vector3.ONE)
		var boot := BoxMesh.new()
		boot.size = Vector3(0.32, 0.20, 0.47)
		_add_character_part(leg, "Boot", boot, Vector3(0, -1.07, -0.07), leather)
		var boot_cuff := TorusMesh.new()
		boot_cuff.inner_radius = 0.105
		boot_cuff.outer_radius = 0.145
		_add_character_part(leg, "BootCuff", boot_cuff, Vector3(0, -0.98, 0), leather if npc_name == "Mira" else iron_edge, Vector3(1.0, 0.72, 1.0), Vector3(deg_to_rad(90), 0, 0))

	# Torso uses overlapping tailored plates rather than a single primitive capsule.
	var torso_mesh: Mesh = BoxMesh.new()
	if is_kael:
		# A tailored tapered core makes Kael read as a lean young courier
		# without changing the skeleton offsets used by movement and combat.
		torso_mesh = _v85_make_tapered_cloth_mesh(0.62, 0.56, 0.83, 0.39)
	else:
		var torso_box := torso_mesh as BoxMesh
		torso_box.size = Vector3(0.76, 0.83, 0.43)
	_add_character_part(parent, "Torso", torso_mesh, Vector3(0, 1.79 if is_kael else 1.37, 0.015), cloth)
	var chest := PrismMesh.new()
	chest.size = Vector3(0.66 if is_kael else 0.78, 0.72, 0.14 if is_kael else 0.18)
	_add_character_part(parent, "ChestHarness", chest, Vector3(0, 1.42, -0.22), cloth_dark if is_kael else leather)
	var tunic_panel := BoxMesh.new()
	tunic_panel.size = Vector3(0.49 if is_kael else 0.55, 0.53, 0.045)
	_add_character_part(parent, "TunicPanel", tunic_panel, Vector3(0, 1.39, -0.315), cloth_dark)
	# Cross-body strap and brass fasteners give each model a readable authored costume.
	var strap := BoxMesh.new()
	strap.size = Vector3(0.13, 0.98, 0.075)
	_add_character_part(parent, "CrossStrap", strap, Vector3(-0.15, 1.40, -0.29), leather, Vector3.ONE, Vector3(0, 0, deg_to_rad(-18)))
	var clasp := SphereMesh.new()
	clasp.radius = 0.075
	_add_character_part(parent, "StrapClasp", clasp, Vector3(-0.15, 1.46, -0.34), gold, Vector3(1.0, 1.0, 0.45))
	var belt := BoxMesh.new()
	belt.size = Vector3(0.82, 0.14, 0.49)
	_add_character_part(parent, "Belt", belt, Vector3(0, 0.99, 0), leather)
	var buckle := BoxMesh.new()
	buckle.size = Vector3(0.17, 0.17, 0.055)
	_add_character_part(parent, "Buckle", buckle, Vector3(0, 0.99, -0.27), gold)
	var skirt := PrismMesh.new()
	skirt.size = Vector3(0.86, 0.54, 0.54)
	_add_character_part(parent, "SplitCoat", skirt, Vector3(0, 0.75, 0.04), cloth_dark)
	# Back mantle and shoulder cape layers.
	var mantle := PrismMesh.new()
	mantle.size = Vector3(0.94, 0.52, 0.22)
	_add_character_part(parent, "Mantle", mantle, Vector3(0, 1.77, 0.16), cloth_dark)
	var cloak := PrismMesh.new()
	cloak.size = Vector3(0.90, 1.18, 0.30)
	_add_character_part(parent, "BackCloak", cloak, Vector3(0, 1.13, 0.29), cloth_dark)

	# Shoulder pivots and forearms form a two-link upper-body rig.
	for side in [-1.0, 1.0]:
		var arm := Node3D.new()
		arm.name = "ArmLeft" if side < 0.0 else "ArmRight"
		arm.position = Vector3(side * 0.48, 1.70, 0.0)
		parent.add_child(arm)
		var shoulder := SphereMesh.new()
		shoulder.radius = 0.19 if is_kael else 0.245
		var shoulder_material: Material = leather if is_kael else (cloth_dark if npc_name == "Mira" else iron)
		_add_character_part(arm, "Pauldron", shoulder, Vector3(0, -0.06, 0), shoulder_material, Vector3(1.0, 0.82, 0.90))
		var upper := CapsuleMesh.new()
		upper.radius = 0.145
		upper.height = 0.62
		_add_character_part(arm, "UpperArm", upper, Vector3(0, -0.37, 0), cloth)
		var elbow := SphereMesh.new()
		elbow.radius = 0.13
		_add_character_part(arm, "Elbow", elbow, Vector3(0, -0.66, 0), leather)
		var forearm := BoxMesh.new()
		forearm.size = Vector3(0.24, 0.42, 0.27)
		_add_character_part(arm, "Bracer", forearm, Vector3(0, -0.88, -0.015), leather if npc_name == "Mira" else iron)
		var cuff := TorusMesh.new()
		cuff.inner_radius = 0.105
		cuff.outer_radius = 0.145
		_add_character_part(arm, "BracerRim", cuff, Vector3(0, -1.02, 0), leather if npc_name == "Mira" else gold, Vector3(1.0, 0.8, 1.0), Vector3(deg_to_rad(90), 0, 0))
		var hand := SphereMesh.new()
		hand.radius = 0.13
		_add_character_part(arm, "Hand", hand, Vector3(0, -1.13, -0.01), skin, Vector3(0.88, 1.05, 0.72))

	# Neck, shaped head, ears, brow, nose, eyes and hair/hood.
	var neck := CylinderMesh.new()
	neck.top_radius = 0.12
	neck.bottom_radius = 0.15
	neck.height = 0.22
	_add_character_part(parent, "Neck", neck, Vector3(0, 1.88, 0), skin)
	var head := SphereMesh.new()
	head.radius = 0.285
	head.height = 0.66
	_add_character_part(parent, "Head", head, Vector3(0, 2.12, -0.005), skin, Vector3(0.90, 1.08, 0.88))
	for side in [-1.0, 1.0]:
		var ear := SphereMesh.new()
		ear.radius = 0.075
		_add_character_part(parent, "Ear", ear, Vector3(side * 0.265, 2.13, 0), skin, Vector3(0.55, 1.0, 0.72))
		var eye_white := SphereMesh.new()
		eye_white.radius = 0.052
		_add_character_part(parent, "Eye", eye_white, Vector3(side * 0.105, 2.16, -0.246), bone, Vector3(1.0, 0.72, 0.55))
		var pupil := SphereMesh.new()
		pupil.radius = 0.025
		_add_character_part(parent, "Pupil", pupil, Vector3(side * 0.105, 2.16, -0.276), dark, Vector3(1.0, 1.0, 0.55))
		var brow := BoxMesh.new()
		brow.size = Vector3(0.13, 0.045, 0.055)
		_add_character_part(parent, "Brow", brow, Vector3(side * 0.105, 2.235, -0.25), hair_tone if npc_name == "Mira" else (silver_hair if is_kael else leather), Vector3.ONE, Vector3(0, 0, side * -0.10))
		if npc_name == "Mira":
			var iris_mesh := SphereMesh.new()
			iris_mesh.radius = 0.031
			_add_character_part(parent, "MiraIris", iris_mesh, Vector3(side * 0.105, 2.16, -0.272), mira_iris, Vector3(1.0, 0.85, 0.50))
	var nose := PrismMesh.new()
	nose.size = Vector3(0.10, 0.16, 0.12)
	_add_character_part(parent, "Nose", nose, Vector3(0, 2.08, -0.29), skin)
	var hair := SphereMesh.new()
	hair.radius = 0.30
	hair.height = 0.30
	_add_character_part(parent, "Hair", hair, Vector3(0, 2.34, 0.025), hair_tone, Vector3(1.0, 0.62, 1.0))
	var hair_back := SphereMesh.new()
	hair_back.radius = 0.24
	_add_character_part(parent, "HairTail", hair_back, Vector3(0, 2.12, 0.20), hair_tone, Vector3(0.75, 1.15, 0.70))
	if is_kael:
		# Kael's signature silhouette: layered silver-white hair, long side locks,
		# a tapered back fall and separated fringe pieces. Kept low-poly on purpose.
		var rear_lock := CylinderMesh.new()
		rear_lock.top_radius = 0.025
		rear_lock.bottom_radius = 0.105
		rear_lock.height = 1.12
		_add_character_part(parent, "SilverRearLock", rear_lock, Vector3(0.0, 1.77, 0.235), silver_hair, Vector3(1.0, 1.0, 0.72), Vector3(deg_to_rad(-7), 0, 0))
		for side in [-1.0, 1.0]:
			var side_lock := CylinderMesh.new()
			side_lock.top_radius = 0.018
			side_lock.bottom_radius = 0.078
			side_lock.height = 0.91
			_add_character_part(parent, "SilverSideLock", side_lock, Vector3(side * 0.235, 1.91, -0.015), silver_hair, Vector3(1.0, 1.0, 0.78), Vector3(deg_to_rad(-5), 0, side * 0.12))
			var highlight_lock := CylinderMesh.new()
			highlight_lock.top_radius = 0.008
			highlight_lock.bottom_radius = 0.022
			highlight_lock.height = 0.62
			_add_character_part(parent, "HairHighlight", highlight_lock, Vector3(side * 0.285, 2.00, -0.075), silver_hair_light, Vector3(1.0, 1.0, 0.72), Vector3(0, 0, side * 0.14))
		for fringe_index in range(3):
			var fringe := SphereMesh.new()
			fringe.radius = 0.115
			fringe.height = 0.42
			_add_character_part(parent, "SilverFringe", fringe, Vector3((float(fringe_index) - 1.0) * 0.13, 2.25, -0.235), silver_hair_light if fringe_index == 1 else silver_hair, Vector3(0.72, 1.0, 0.52), Vector3(deg_to_rad(-13), 0, deg_to_rad((fringe_index - 1) * 13)))
		# Kael's signature burgundy scarf breaks up the dark armor silhouette
		# and echoes the established concept-art palette. It is built from
		# simple low-poly pieces so it remains inexpensive on the GL renderer.
		var scarf_mat := _texture_mat("res://textures/kael_burgundy_braid.png", Color(1.0, 0.95, 0.91), 1.0)
		var scarf_collar := TorusMesh.new()
		scarf_collar.inner_radius = 0.145
		scarf_collar.outer_radius = 0.225
		scarf_collar.rings = 8
		scarf_collar.ring_segments = 12
		_add_character_part(parent, "BurgundyScarfCollar", scarf_collar, Vector3(0, 1.91, -0.015), scarf_mat, Vector3(1.0, 0.82, 1.0), Vector3(deg_to_rad(90), 0, 0))
		# The scarf is mounted to its own pivot so it can lag behind turns and
		# sprinting. Its tapered cloth mesh reads as fabric rather than a slab.
		var scarf_pivot := Node3D.new()
		scarf_pivot.name = "KaelScarfPivot"
		scarf_pivot.position = Vector3(0.22, 1.82, -0.30)
		parent.add_child(scarf_pivot)
		var scarf_tail_mesh := _v85_make_tapered_cloth_mesh(0.27, 0.13, 0.72, 0.055)
		_add_character_part(scarf_pivot, "BurgundyScarfTail", scarf_tail_mesh, Vector3(0.0, -0.06, -0.025), scarf_mat, Vector3(1.0, 1.0, 0.82), Vector3(0, 0, deg_to_rad(-10)))
		var scarf_fold := _v85_make_tapered_cloth_mesh(0.10, 0.055, 0.40, 0.018)
		_add_character_part(scarf_pivot, "BurgundyScarfFold", scarf_fold, Vector3(-0.035, -0.11, -0.061), _mat(Color(0.56, 0.12, 0.13), 0.9), Vector3.ONE, Vector3(0, 0, deg_to_rad(7)))
		# Split coat tails are separate tailored panels with a restrained silver hem.
		for coat_side in [-1.0, 1.0]:
			var tail_mesh := _v85_make_tapered_cloth_mesh(0.34, 0.24, 0.72, 0.075)
			var tail := _add_character_part(parent, "KaelCoatTail", tail_mesh, Vector3(coat_side * 0.22, 0.84, 0.12), cloth_dark, Vector3(1.0, 1.0, 1.0), Vector3(0, 0, coat_side * deg_to_rad(5)))
			tail.rotation.x = deg_to_rad(-5)
			var hem := _add_character_part(parent, "KaelCoatTailHem", _v85_make_tapered_cloth_mesh(0.34, 0.24, 0.055, 0.082), Vector3(coat_side * 0.22, 0.13, 0.115), silver_hair, Vector3.ONE, Vector3(0, 0, coat_side * deg_to_rad(5)))
		# Tailored dark coat, narrow silver edging and a small moonstone clasp.
		var coat_trim := BoxMesh.new()
		coat_trim.size = Vector3(0.055, 0.88, 0.035)
		_add_character_part(parent, "SilverCoatTrim", coat_trim, Vector3(0.0, 1.34, -0.38), silver_hair, Vector3.ONE)
		var moonstone := SphereMesh.new()
		moonstone.radius = 0.075
		_add_character_part(parent, "MoonstoneClasp", moonstone, Vector3(0.0, 1.73, -0.30), iris, Vector3(1.0, 1.0, 0.42))
		for side in [-1.0, 1.0]:
			var iris_mesh := SphereMesh.new()
			iris_mesh.radius = 0.027
			_add_character_part(parent, "KaelIris", iris_mesh, Vector3(side * 0.105, 2.16, -0.292), iris, Vector3(1.0, 1.0, 0.48))
	if npc_name == "Mira":
		# Mira's practical silhouette is built around an open, readable face,
		# auburn crown braids, a field-worn reed shawl, and the bell-thread pin
		# she keeps from her mother. She wears leather and cloth, never plate.
		var hood := SphereMesh.new()
		hood.radius = 0.34
		_add_character_part(parent, "Hood", hood, Vector3(0, 2.24, 0.12), cloth_dark, Vector3(1.0, 1.05, 0.90))
		# A soft cowl sits behind the face so Mira's expressions remain readable.
		var cowl := _v85_make_tapered_cloth_mesh(0.62, 0.96, 0.88, 0.18)
		_add_character_part(parent, "MiraCowl", cowl, Vector3(0, 1.48, 0.24), cloth_dark)
		for side in [-1.0, 1.0]:
			var braid := Node3D.new()
			braid.name = "MiraBraidLeft" if side < 0.0 else "MiraBraidRight"
			braid.position = Vector3(side * 0.235, 2.22, 0.035)
			parent.add_child(braid)
			var tie := _mat(Color(0.63, 0.30, 0.11), 0.6)
			for braid_step in range(5):
				var braid_bead := SphereMesh.new()
				braid_bead.radius = 0.09
				braid_bead.height = 0.23
				var offset_x: float = (0.035 if braid_step % 2 == 0 else -0.035) * side
				_add_character_part(braid, "BraidedLock", braid_bead, Vector3(offset_x, -0.12 - float(braid_step) * 0.115, 0.015 + float(braid_step) * 0.012), hair_tone if braid_step % 2 == 0 else tie, Vector3(0.76, 1.0, 0.72))
			var braid_end := CylinderMesh.new()
			braid_end.top_radius = 0.012
			braid_end.bottom_radius = 0.055
			braid_end.height = 0.19
			_add_character_part(braid, "BraidTie", braid_end, Vector3(0, -0.70, 0.08), tie)
		var scarf_collar := TorusMesh.new()
		scarf_collar.inner_radius = 0.15
		scarf_collar.outer_radius = 0.23
		_add_character_part(parent, "MiraReedScarf", scarf_collar, Vector3(0, 1.89, -0.005), cloth_dark, Vector3(1.0, 0.82, 1.0), Vector3(deg_to_rad(90), 0, 0))
		var scarf_tail := _v85_make_tapered_cloth_mesh(0.20, 0.11, 0.48, 0.035)
		var tail_part := _add_character_part(parent, "MiraScarfTail", scarf_tail, Vector3(0.16, 1.67, -0.23), cloth, Vector3.ONE, Vector3(0, 0, deg_to_rad(-12)))
		tail_part.set_meta("secondary_motion", "mira_scarf")
		var bell_pin := SphereMesh.new()
		bell_pin.radius = 0.085
		_add_character_part(parent, "MiraBellThreadPin", bell_pin, Vector3(0.22, 1.76, -0.34), gold, Vector3(0.82, 1.0, 0.50))
		var pin_clapper := CylinderMesh.new()
		pin_clapper.top_radius = 0.014
		pin_clapper.bottom_radius = 0.02
		pin_clapper.height = 0.10
		_add_character_part(parent, "MiraBellPinClapper", pin_clapper, Vector3(0.22, 1.66, -0.35), gold)
		var field_book := BoxMesh.new()
		field_book.size = Vector3(0.18, 0.24, 0.10)
		_add_character_part(parent, "MiraFieldBook", field_book, Vector3(-0.31, 0.93, 0.18), leather, Vector3.ONE, Vector3(0, 0, deg_to_rad(12)))
		var book_clasp := BoxMesh.new()
		book_clasp.size = Vector3(0.035, 0.17, 0.025)
		_add_character_part(parent, "MiraBookClasp", book_clasp, Vector3(-0.31, 0.93, 0.12), gold)
		var apron := _v85_make_tapered_cloth_mesh(0.48, 0.64, 0.62, 0.035)
		_add_character_part(parent, "MiraWorkApron", apron, Vector3(0, 0.64, -0.28), cloth_dark)
		var stitch := BoxMesh.new()
		stitch.size = Vector3(0.025, 0.50, 0.025)
		_add_character_part(parent, "MiraApronStitch", stitch, Vector3(0.22, 0.64, -0.31), gold)
		var freckles_mat := _mat(Color(0.42, 0.25, 0.17), 0.88)
		for cheek_side in [-1.0, 1.0]:
			for freckle_index in range(3):
				var freckle := SphereMesh.new()
				freckle.radius = 0.012
				_add_character_part(parent, "MiraFreckle", freckle, Vector3(cheek_side * (0.13 + float(freckle_index % 2) * 0.035), 2.045 - float(freckle_index) * 0.025, -0.253), freckles_mat, Vector3.ONE)
	elif npc_name == "Bram":
		var cap := CylinderMesh.new()
		cap.top_radius = 0.22
		cap.bottom_radius = 0.30
		cap.height = 0.16
		_add_character_part(parent, "Cap", cap, Vector3(0, 2.43, 0), leather)
	elif npc_name == "Nessa" or npc_name == "Elowen":
		var veil := PrismMesh.new()
		veil.size = Vector3(0.54, 0.62, 0.12)
		_add_character_part(parent, "Veil", veil, Vector3(0, 2.05, 0.16), cloth_dark)

	# Character-specific heraldry and enemy corruption details.
	if hostile:
		var horn := PrismMesh.new()
		horn.size = Vector3(0.18, 0.42, 0.18)
		for side in [-1.0, 1.0]:
			_add_character_part(parent, "BoneHorn", horn, Vector3(side * 0.22, 2.49, 0.015), bone, Vector3(1, 1, 1), Vector3(0, 0, side * 0.22))
		var eye_mat := StandardMaterial3D.new()
		eye_mat.albedo_color = Color(0.25, 0.88, 0.95)
		eye_mat.emission_enabled = true
		eye_mat.emission = Color(0.08, 0.48, 0.62)
		eye_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		for side in [-1.0, 1.0]:
			var glow_eye := SphereMesh.new()
			glow_eye.radius = 0.047
			_add_character_part(parent, "WraithEye", glow_eye, Vector3(side * 0.105, 2.16, -0.285), eye_mat)
		_add_hostile_archetype_details(parent, npc_name, bone, iron, gold, cloth_dark, eye_mat)
		var warning := MeshInstance3D.new()
		warning.name = "AttackWarning"
		var warning_mesh := TorusMesh.new()
		warning_mesh.inner_radius = 0.48
		warning_mesh.outer_radius = 0.62
		warning_mesh.rings = 8
		warning_mesh.ring_segments = 20
		warning.mesh = warning_mesh
		warning.position.y = 0.055
		warning.rotation_degrees.x = 90.0
		var warning_mat := StandardMaterial3D.new()
		warning_mat.albedo_color = Color(0.95, 0.24, 0.12, 0.82)
		warning_mat.emission_enabled = true
		warning_mat.emission = Color(0.85, 0.08, 0.025)
		warning_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		warning_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		warning.material_override = warning_mat
		warning.visible = false
		parent.add_child(warning)
	else:
		# Small region crest and asymmetric shoulder cloth distinguish civilians/guards.
		var crest := PrismMesh.new()
		crest.size = Vector3(0.20, 0.25, 0.07)
		_add_character_part(parent, "HouseCrest", crest, Vector3(0.18, 1.48, -0.36), gold)
		if npc_name.find("Guard") >= 0 or npc_name.find("Sentinel") >= 0:
			var helmet := SphereMesh.new()
			helmet.radius = 0.31
			_add_character_part(parent, "GuardHelm", helmet, Vector3(0, 2.36, 0.015), iron, Vector3(1.0, 0.72, 0.95))
			var nasal := BoxMesh.new()
			nasal.size = Vector3(0.07, 0.34, 0.07)
			_add_character_part(parent, "HelmNasal", nasal, Vector3(0, 2.15, -0.29), iron_edge)

	# Hip pouch, dagger sheath and shoulder straps add scale-readable silhouette detail.
	var pouch := BoxMesh.new()
	pouch.size = Vector3(0.22, 0.25, 0.18)
	_add_character_part(parent, "HipPouch", pouch, Vector3(-0.34, 0.88, -0.10), leather)
	var sheath := BoxMesh.new()
	sheath.size = Vector3(0.12, 0.64, 0.13)
	_add_character_part(parent, "BackSheath", sheath, Vector3(0.34, 1.20, 0.31), leather, Vector3.ONE, Vector3(0, 0, deg_to_rad(-12)))
	if not is_kael and not hostile:
		_add_npc_role_prop(parent, npc_name, leather, iron, gold, cloth_dark)
		_v86_add_resident_costume(parent, npc_name, cloth, cloth_dark, leather, gold, iron)
	_build_skeletal_character_rig(parent)


func _v86_add_resident_costume(parent: Node3D, npc_name: String, cloth: Material, cloth_dark: Material, leather: Material, gold: Material, iron: Material) -> void:
	# v86: named residents receive profession- and faction-specific costume layers.
	# These are attached to the existing rigid-pivot model and add no collision.
	var apron_names := ["Bram", "Orin", "Hesta", "Dain", "Pella"]
	if npc_name == "Ilyra Venn":
		# The coast's recorder wears salt-dyed layers and keeps her lens close at hand.
		var listening_wrap := _v85_make_tapered_cloth_mesh(0.68, 0.86, 0.70, 0.10)
		_add_character_part(parent, "IlyraListeningWrap", listening_wrap, Vector3(0.0, 1.72, 0.22), cloth_dark, Vector3.ONE, Vector3(deg_to_rad(180),0,0))
		var lens_ring := TorusMesh.new()
		lens_ring.inner_radius = 0.075
		lens_ring.outer_radius = 0.10
		_add_character_part(parent, "IlyraSaltglassLens", lens_ring, Vector3(-0.17, 2.16, -0.30), gold, Vector3(0.8,0.8,0.5), Vector3(deg_to_rad(90),0,deg_to_rad(12)))
		for side in [-1.0,1.0]:
			var bead := SphereMesh.new()
			bead.radius = 0.055
			_add_character_part(parent, "IlyraGlassBead", bead, Vector3(side * 0.22,1.78,-0.30), _mat(Color(0.39,0.71,0.70),0.24))
			var eye_glint := SphereMesh.new()
			eye_glint.radius = 0.025
			_add_character_part(parent, "IlyraSeaGlassIris", eye_glint, Vector3(side * 0.105,2.16,-0.292), _mat(Color(0.40,0.76,0.78),0.2))
	elif npc_name == "Noll Fen":
		# A folded boatwright's cap, tarred shoulder wrap and marked tool loop.
		var cap := CylinderMesh.new()
		cap.top_radius = 0.18
		cap.bottom_radius = 0.27
		cap.height = 0.15
		_add_character_part(parent, "NollBoatwrightCap", cap, Vector3(0,2.42,0.02), cloth_dark)
		var brim := CylinderMesh.new()
		brim.top_radius = 0.34
		brim.bottom_radius = 0.34
		brim.height = 0.045
		_add_character_part(parent, "NollCapBrim", brim, Vector3(0,2.35,-0.015), leather)
		var shoulder_sling := _v85_make_tapered_cloth_mesh(0.24,0.36,0.90,0.07)
		_add_character_part(parent, "NollBoatwrightSling", shoulder_sling, Vector3(0.28,1.32,-0.28), leather, Vector3.ONE, Vector3(0,0,deg_to_rad(-22)))
		var tool_loop := TorusMesh.new()
		tool_loop.inner_radius = 0.10
		tool_loop.outer_radius = 0.15
		_add_character_part(parent, "NollCopperToolLoop", tool_loop, Vector3(-0.36,0.88,-0.20), gold, Vector3(1,0.78,0.6), Vector3(deg_to_rad(90),0,0))
		for side in [-1.0,1.0]:
			var stitch := BoxMesh.new()
			stitch.size = Vector3(0.035,0.44,0.025)
			_add_character_part(parent, "NollApronStitch", stitch, Vector3(side * 0.20,0.80,-0.32), gold)
			var eye_glint := SphereMesh.new()
			eye_glint.radius = 0.025
			_add_character_part(parent, "NollAmberIris", eye_glint, Vector3(side * 0.105,2.16,-0.292), _mat(Color(0.74,0.48,0.22),0.22))
	elif npc_name == "Sella Marr":
		# Spring-keeper details use a pale shoulder stole and a ring of spring keys.
		var stole := _v85_make_tapered_cloth_mesh(0.84,1.02,0.34,0.11)
		_add_character_part(parent, "SellaSpringStole", stole, Vector3(0,1.77,0.18), cloth, Vector3.ONE, Vector3(deg_to_rad(180),0,0))
		var pendant := TorusMesh.new()
		pendant.inner_radius = 0.085
		pendant.outer_radius = 0.13
		_add_character_part(parent, "SellaSpringKeyPendant", pendant, Vector3(0.18,1.44,-0.34), gold, Vector3(1,1,0.48), Vector3(deg_to_rad(90),0,0))
		var glass_drop := SphereMesh.new()
		glass_drop.radius = 0.075
		_add_character_part(parent, "SellaBrineglassDrop", glass_drop, Vector3(0.18,1.31,-0.35), _mat(Color(0.36,0.68,0.65),0.18))
		for side in [-1.0,1.0]:
			var flask := BoxMesh.new()
			flask.size = Vector3(0.15,0.24,0.11)
			_add_character_part(parent, "SellaSpringFlask", flask, Vector3(side * 0.39,0.88,-0.18), cloth_dark)
			var eye_glint := SphereMesh.new()
			eye_glint.radius = 0.023
			_add_character_part(parent, "SellaAmberIris", eye_glint, Vector3(side * 0.105,2.16,-0.292), _mat(Color(0.47,0.50,0.27),0.28))
	elif npc_name == "Sir Aldric":
		# One intact shoulder plate, one stripped side: a career officer who
		# kept wearing the uniform after he stopped believing its excuses.
		var pauldron := PrismMesh.new()
		pauldron.size = Vector3(0.48, 0.34, 0.44)
		_add_character_part(parent, "AldricOldPauldron", pauldron, Vector3(-0.49, 1.76, 0.02), iron)
		var cracked_seal := TorusMesh.new()
		cracked_seal.inner_radius = 0.075
		cracked_seal.outer_radius = 0.12
		_add_character_part(parent, "AldricBrokenSeal", cracked_seal, Vector3(0.22, 1.42, -0.36), gold, Vector3(1.0, 1.0, 0.55), Vector3(deg_to_rad(90), 0, 0))
		var split_tabard := _v85_make_tapered_cloth_mesh(0.32, 0.22, 0.72, 0.065)
		_add_character_part(parent, "AldricUnrankedTabard", split_tabard, Vector3(0.0, 0.80, -0.30), cloth_dark)
	elif npc_name == "Magistrate Ysabet Rook":
		var ink_sash := _v85_make_tapered_cloth_mesh(0.18, 0.28, 0.96, 0.04)
		_add_character_part(parent, "RookCensusSash", ink_sash, Vector3(0.27, 1.30, -0.31), cloth_dark, Vector3.ONE, Vector3(0, 0, deg_to_rad(-18)))
		var seal := BoxMesh.new()
		seal.size = Vector3(0.18, 0.20, 0.07)
		_add_character_part(parent, "RookBrassCensusSeal", seal, Vector3(0.30, 1.06, -0.36), gold)
		var book := BoxMesh.new()
		book.size = Vector3(0.32, 0.40, 0.12)
		_add_character_part(parent, "RookClosedPassengerRoll", book, Vector3(-0.40, 1.42, 0.20), leather)
	elif npc_name == "Marden Vale":
		var key_ring := TorusMesh.new()
		key_ring.inner_radius = 0.08
		key_ring.outer_radius = 0.12
		_add_character_part(parent, "MardenRefugeKeyRing", key_ring, Vector3(0.34, 0.90, -0.22), gold, Vector3.ONE, Vector3(deg_to_rad(90), 0, 0))
		for index in range(3):
			var key := BoxMesh.new()
			key.size = Vector3(0.045, 0.22 + float(index % 2) * 0.06, 0.035)
			_add_character_part(parent, "MardenKey_%d" % index, key, Vector3(0.34 + float(index - 1) * 0.11, 0.72, -0.24), gold)
		var warm_patch := PrismMesh.new()
		warm_patch.size = Vector3(0.38, 0.52, 0.06)
		_add_character_part(parent, "MardenMendedCoatPatch", warm_patch, Vector3(-0.28, 1.42, -0.32), cloth)
	elif npc_name == "Aster Vey":
		var lens_ring := TorusMesh.new()
		lens_ring.inner_radius = 0.075
		lens_ring.outer_radius = 0.105
		_add_character_part(parent, "AsterStarGlassLens", lens_ring, Vector3(0.11, 2.17, -0.30), gold, Vector3(0.8, 0.8, 0.42), Vector3(deg_to_rad(90), 0, 0))
		var chart := BoxMesh.new()
		chart.size = Vector3(0.34, 0.46, 0.035)
		_add_character_part(parent, "AsterFoldedStarChart", chart, Vector3(-0.40, 1.32, -0.27), cloth_dark, Vector3.ONE, Vector3(0, 0, deg_to_rad(-9)))
		var missing_star := SphereMesh.new()
		missing_star.radius = 0.075
		_add_character_part(parent, "AsterChartEmptyStar", missing_star, Vector3(-0.28, 1.44, -0.30), gold)
	elif npc_name == "Brother Halden":
		var key := BoxMesh.new()
		key.size = Vector3(0.08, 0.56, 0.055)
		_add_character_part(parent, "HaldenDoorKey", key, Vector3(0.40, 0.78, -0.20), iron, Vector3.ONE, Vector3(0, 0, deg_to_rad(-16)))
		var empty_key_loop := TorusMesh.new()
		empty_key_loop.inner_radius = 0.075
		empty_key_loop.outer_radius = 0.11
		_add_character_part(parent, "HaldenEmptyKeyLoop", empty_key_loop, Vector3(0.40, 1.06, -0.20), gold)
		var removed_insignia := BoxMesh.new()
		removed_insignia.size = Vector3(0.26, 0.20, 0.035)
		_add_character_part(parent, "HaldenRemovedGuardInsignia", removed_insignia, Vector3(-0.27, 1.62, -0.33), cloth_dark)
	elif npc_name in apron_names:
		var apron := _v85_make_tapered_cloth_mesh(0.46, 0.58, 0.58, 0.045)
		var apron_mat: Material = cloth_dark if npc_name != "Pella" else cloth
		_add_character_part(parent, "WorkApron", apron, Vector3(0.0, 0.78, -0.285), apron_mat, Vector3.ONE, Vector3(deg_to_rad(-2), 0, 0))
		var apron_band := BoxMesh.new()
		apron_band.size = Vector3(0.64, 0.075, 0.075)
		_add_character_part(parent, "ApronWaistBand", apron_band, Vector3(0.0, 1.04, -0.30), leather)
		for side in [-1.0, 1.0]:
			var stitch := BoxMesh.new()
			stitch.size = Vector3(0.025, 0.42, 0.018)
			_add_character_part(parent, "ApronSeam", stitch, Vector3(side * 0.19, 0.77, -0.315), gold)
	elif npc_name == "Brother Cael" or npc_name == "Nessa":
		var stole := _v85_make_tapered_cloth_mesh(0.15, 0.20, 0.78, 0.035)
		_add_character_part(parent, "HealerStole", stole, Vector3(0.18, 1.38, -0.31), cloth_dark, Vector3.ONE, Vector3(0, 0, deg_to_rad(-12)))
		var seal := TorusMesh.new()
		seal.inner_radius = 0.045
		seal.outer_radius = 0.075
		_add_character_part(parent, "OrderSeal", seal, Vector3(0.18, 1.18, -0.345), gold, Vector3.ONE, Vector3(deg_to_rad(90), 0, 0))
	elif npc_name == "Elowen":
		var mantle := _v85_make_tapered_cloth_mesh(0.92, 1.12, 0.38, 0.12)
		_add_character_part(parent, "NobleMantle", mantle, Vector3(0.0, 1.76, 0.17), cloth, Vector3.ONE, Vector3(deg_to_rad(180), 0, 0))
		var clasp := SphereMesh.new()
		clasp.radius = 0.085
		_add_character_part(parent, "NobleClasp", clasp, Vector3(0.0, 1.75, -0.29), gold, Vector3(1.0, 0.75, 0.55))
	elif npc_name == "Sable the Tracker":
		var shoulder_wrap := _v85_make_tapered_cloth_mesh(0.34, 0.52, 0.42, 0.10)
		_add_character_part(parent, "TrackerShoulderWrap", shoulder_wrap, Vector3(-0.30, 1.68, 0.05), cloth_dark, Vector3.ONE, Vector3(0, 0, deg_to_rad(18)))
		var feather := PrismMesh.new()
		feather.size = Vector3(0.10, 0.34, 0.06)
		_add_character_part(parent, "TrackerFeather", feather, Vector3(-0.40, 2.08, 0.02), gold, Vector3.ONE, Vector3(0, 0, deg_to_rad(-20)))



func _add_hostile_archetype_details(parent: Node3D, npc_name: String, bone: Material, iron: Material, gold: Material, cloth: Material, glow: Material) -> void:
	# v72 bestiary art pass: every named threat receives a readable silhouette
	# assembled from inexpensive low-poly pieces, all parented beneath the
	# existing humanoid rig so the same locomotion and combat clips still apply.
	var dark_iron := _mat(Color(0.12, 0.14, 0.16), 0.72)
	var pale_salt := _mat(Color(0.72, 0.78, 0.76), 0.82)
	var ember := StandardMaterial3D.new()
	ember.albedo_color = Color(0.95, 0.27, 0.08)
	ember.emission_enabled = true
	ember.emission = Color(0.72, 0.10, 0.025)
	var crystal := StandardMaterial3D.new()
	crystal.albedo_color = Color(0.34, 0.72, 0.78)
	crystal.emission_enabled = true
	crystal.emission = Color(0.10, 0.38, 0.48)

	if npc_name == "Hollowborn":
		var shroud := PrismMesh.new()
		shroud.size = Vector3(1.05, 1.12, 0.48)
		_add_character_part(parent, "HollowbornShroud", shroud, Vector3(0, 1.02, 0.24), cloth, Vector3(1.0, 1.0, 0.88))
		for side in [-1.0, 1.0]:
			var rib := BoxMesh.new()
			rib.size = Vector3(0.10, 0.62, 0.10)
			_add_character_part(parent, "HollowRib", rib, Vector3(side * 0.22, 1.32, -0.24), bone, Vector3.ONE, Vector3(0, 0, side * 0.24))
	elif npc_name == "Ashbound Stalker":
		for side in [-1.0, 1.0]:
			var claw := PrismMesh.new()
			claw.size = Vector3(0.16, 0.58, 0.15)
			_add_character_part(parent, "StalkerClaw", claw, Vector3(side * 0.62, 0.96, -0.06), bone, Vector3(1, 1.35, 1), Vector3(0, 0, side * -0.30))
			var spine := PrismMesh.new()
			spine.size = Vector3(0.14, 0.40, 0.14)
			_add_character_part(parent, "StalkerSpine", spine, Vector3(side * 0.18, 1.82, 0.30), dark_iron, Vector3.ONE, Vector3(0, 0, side * 0.28))
	elif npc_name == "Wailer":
		var veil := CylinderMesh.new()
		veil.top_radius = 0.10
		veil.bottom_radius = 0.54
		veil.height = 0.92
		_add_character_part(parent, "WailerVeil", veil, Vector3(0, 1.55, 0.10), cloth)
		var bell := SphereMesh.new()
		bell.radius = 0.19
		_add_character_part(parent, "WailerBell", bell, Vector3(0.0, 1.15, -0.38), gold, Vector3(1.0, 1.1, 0.8))
	elif npc_name.begins_with("SealSentinel_"):
		var shield := BoxMesh.new()
		shield.size = Vector3(0.74, 0.96, 0.18)
		_add_character_part(parent, "SentinelWardShield", shield, Vector3(-0.70, 1.15, -0.04), iron, Vector3(1, 1, 0.8), Vector3(0, 0, -0.12))
		var rune := SphereMesh.new()
		rune.radius = 0.17
		_add_character_part(parent, "SentinelRune", rune, Vector3(0, 1.55, -0.34), crystal, Vector3(1, 1, 0.45))
	elif npc_name == "The Bell-Mire Bride":
		var veil := PrismMesh.new()
		veil.size = Vector3(1.0, 1.28, 0.16)
		_add_character_part(parent, "BrideVeil", veil, Vector3(0, 1.55, 0.25), pale_salt)
		var bell := SphereMesh.new()
		bell.radius = 0.24
		_add_character_part(parent, "BrideBell", bell, Vector3(0.0, 0.78, -0.42), gold)
		for side in [-1.0, 1.0]:
			var chain := CylinderMesh.new()
			chain.top_radius = 0.025
			chain.bottom_radius = 0.025
			chain.height = 0.72
			_add_character_part(parent, "BrideChain", chain, Vector3(side * 0.43, 1.0, -0.22), gold, Vector3.ONE, Vector3(0, 0, side * 0.16))
	elif npc_name == "The Kiln Warden":
		var furnace := BoxMesh.new()
		furnace.size = Vector3(0.82, 0.82, 0.52)
		_add_character_part(parent, "WardenFurnace", furnace, Vector3(0, 1.42, 0.28), dark_iron)
		var core := SphereMesh.new()
		core.radius = 0.25
		_add_character_part(parent, "WardenCore", core, Vector3(0, 1.45, -0.03), ember, Vector3(1, 1, 0.35))
		for side in [-1.0, 1.0]:
			var vent := CylinderMesh.new()
			vent.top_radius = 0.06
			vent.bottom_radius = 0.10
			vent.height = 0.42
			_add_character_part(parent, "WardenVent", vent, Vector3(side * 0.34, 2.52, 0.05), dark_iron)
	elif npc_name == "The Root-Eater":
		for side in [-1.0, 1.0]:
			var antler := PrismMesh.new()
			antler.size = Vector3(0.18, 0.92, 0.18)
			_add_character_part(parent, "RootAntler", antler, Vector3(side * 0.40, 2.66, 0.08), bone, Vector3(1, 1.15, 1), Vector3(0, 0, side * 0.42))
			var root := CylinderMesh.new()
			root.top_radius = 0.035
			root.bottom_radius = 0.11
			root.height = 0.92
			_add_character_part(parent, "RootTendril", root, Vector3(side * 0.62, 0.85, 0.18), cloth, Vector3.ONE, Vector3(0, 0, side * 0.32))
	elif npc_name == "The Pale Astronomer":
		var halo := TorusMesh.new()
		halo.inner_radius = 0.48
		halo.outer_radius = 0.57
		_add_character_part(parent, "AstronomerHalo", halo, Vector3(0, 2.55, 0.05), crystal, Vector3(1, 1, 1), Vector3(deg_to_rad(72), 0, 0))
		for index in range(3):
			var star := SphereMesh.new()
			star.radius = 0.11
			_add_character_part(parent, "AstronomerStar", star, Vector3(-0.48 + float(index) * 0.48, 2.78, 0.08), gold)
	elif npc_name == "The Drowned Admiral":
		var hat := CylinderMesh.new()
		hat.top_radius = 0.20
		hat.bottom_radius = 0.36
		hat.height = 0.22
		_add_character_part(parent, "AdmiralHat", hat, Vector3(0, 2.48, 0), dark_iron)
		var coat := PrismMesh.new()
		coat.size = Vector3(1.35, 1.24, 0.20)
		_add_character_part(parent, "AdmiralGreatcoat", coat, Vector3(0, 1.10, 0.36), cloth)
	elif npc_name == "The Harvest King":
		var crown := CylinderMesh.new()
		crown.top_radius = 0.18
		crown.bottom_radius = 0.34
		crown.height = 0.24
		_add_character_part(parent, "HarvestCrown", crown, Vector3(0, 2.48, 0), gold)
		for side in [-1.0, 1.0]:
			var horn := PrismMesh.new()
			horn.size = Vector3(0.16, 0.72, 0.15)
			_add_character_part(parent, "HarvestHorn", horn, Vector3(side * 0.42, 2.52, 0.08), bone, Vector3.ONE, Vector3(0, 0, side * 0.34))
	elif npc_name == "The Saltbound Colossus":
		for side in [-1.0, 1.0]:
			var crystal_shard := PrismMesh.new()
			crystal_shard.size = Vector3(0.42, 0.94, 0.34)
			_add_character_part(parent, "ColossusSaltShard", crystal_shard, Vector3(side * 0.58, 1.86, 0.12), pale_salt, Vector3(1.0, 1.3, 1.0), Vector3(0, 0, side * 0.25))
		var salt_mask := BoxMesh.new()
		salt_mask.size = Vector3(0.48, 0.38, 0.12)
		_add_character_part(parent, "ColossusMask", salt_mask, Vector3(0, 2.16, -0.30), pale_salt)
	elif npc_name == "Prince Vaelor":
		var crown := CylinderMesh.new()
		crown.top_radius = 0.19
		crown.bottom_radius = 0.34
		crown.height = 0.28
		_add_character_part(parent, "VaelorCrown", crown, Vector3(0, 2.48, 0), gold)
		var mantle := PrismMesh.new()
		mantle.size = Vector3(1.42, 1.48, 0.24)
		_add_character_part(parent, "VaelorRoyalMantle", mantle, Vector3(0, 1.18, 0.36), dark_iron)
		var heartfire := SphereMesh.new()
		heartfire.radius = 0.22
		_add_character_part(parent, "VaelorHeartfireShard", heartfire, Vector3(0, 1.58, -0.36), ember, Vector3(1, 1, 0.45))
		var diadem := PrismMesh.new()
		diadem.size = Vector3(0.62, 0.16, 0.12)
		_add_character_part(parent, "VaelorDiadem", diadem, Vector3(0, 2.30, -0.25), gold)
	else:
		# Regional roaming threats get a lighter, asymmetric trophy silhouette.
		var shoulder_spike := PrismMesh.new()
		shoulder_spike.size = Vector3(0.24, 0.66, 0.22)
		_add_character_part(parent, "ThreatShoulderSpike", shoulder_spike, Vector3(-0.54, 1.90, 0.06), bone, Vector3.ONE, Vector3(0, 0, deg_to_rad(-24)))



func _build_skeletal_character_rig(model: Node3D) -> void:
	# v71: full named humanoid bone hierarchy. The low-poly body remains a
	# modular rigid-segment character (PS2-era style), with limb assemblies
	# driven by BoneAttachment3D nodes rather than deforming skin weights.
	if model.get_node_or_null("RigSkeleton") != null:
		return
	var skeleton := Skeleton3D.new()
	skeleton.name = "RigSkeleton"
	model.add_child(skeleton)

	var bone_defs := [
		{"name":"Root", "parent":-1, "pos":Vector3.ZERO},
		{"name":"Pelvis", "parent":0, "pos":Vector3(0, 0.95, 0)},
		{"name":"Spine", "parent":1, "pos":Vector3(0, 0.42, 0)},
		{"name":"Chest", "parent":2, "pos":Vector3(0, 0.34, 0)},
		{"name":"Neck", "parent":3, "pos":Vector3(0, 0.17, 0)},
		{"name":"Head", "parent":4, "pos":Vector3(0, 0.24, 0)},
		{"name":"Shoulder_L", "parent":3, "pos":Vector3(-0.48, -0.02, 0)},
		{"name":"UpperArm_L", "parent":6, "pos":Vector3(0, 0, 0)},
		{"name":"Forearm_L", "parent":7, "pos":Vector3(0, -0.66, 0)},
		{"name":"Hand_L", "parent":8, "pos":Vector3(0, -0.45, 0)},
		{"name":"Shoulder_R", "parent":3, "pos":Vector3(0.48, -0.02, 0)},
		{"name":"UpperArm_R", "parent":10, "pos":Vector3(0, 0, 0)},
		{"name":"Forearm_R", "parent":11, "pos":Vector3(0, -0.66, 0)},
		{"name":"Hand_R", "parent":12, "pos":Vector3(0, -0.45, 0)},
		{"name":"Thigh_L", "parent":1, "pos":Vector3(-0.205, -0.04, 0.015)},
		{"name":"Calf_L", "parent":14, "pos":Vector3(0, -0.57, -0.025)},
		{"name":"Foot_L", "parent":15, "pos":Vector3(0, -0.50, -0.055)},
		{"name":"Thigh_R", "parent":1, "pos":Vector3(0.205, -0.04, 0.015)},
		{"name":"Calf_R", "parent":17, "pos":Vector3(0, -0.57, -0.025)},
		{"name":"Foot_R", "parent":18, "pos":Vector3(0, -0.50, -0.055)}
	]
	for definition in bone_defs:
		var bone_index := skeleton.get_bone_count()
		skeleton.add_bone(str(definition.name))
		if int(definition.parent) >= 0:
			skeleton.set_bone_parent(bone_index, int(definition.parent))
		skeleton.set_bone_rest(bone_index, Transform3D(Basis.IDENTITY, definition.pos))

	# Bind the existing authored limb assemblies to the upper-arm and thigh
	# bones. Their local pivot transforms are preserved by using the matching
	# bone rest offsets; existing animation clips still target these pivots.
	_bind_rigid_limb_to_bone(model, skeleton, "ArmLeft", "UpperArm_L", Vector3(-0.48, 1.70, 0))
	_bind_rigid_limb_to_bone(model, skeleton, "ArmRight", "UpperArm_R", Vector3(0.48, 1.70, 0))
	_bind_rigid_limb_to_bone(model, skeleton, "LegLeft", "Thigh_L", Vector3(-0.205, 0.91, 0.015))
	_bind_rigid_limb_to_bone(model, skeleton, "LegRight", "Thigh_R", Vector3(0.205, 0.91, 0.015))
	_bind_forearms_to_bones(model, skeleton)
	_bind_lower_legs_to_bones(model, skeleton)
	_bind_static_character_parts(model, skeleton)
	skeleton.set_meta("rig_type", "humanoid_modular_skeletal")
	skeleton.set_meta("bone_count", skeleton.get_bone_count())
	skeleton.set_meta("supports_hostile_animation", true)
	skeleton.set_meta("supports_boss_pose", true)
	skeleton.set_meta("supports_elbow_knee_ankle_articulation", true)
	skeleton.set_meta("actor_name", str(model.get_parent().name) if model.get_parent() != null else "Unknown")


func _bind_rigid_limb_to_bone(model: Node3D, skeleton: Skeleton3D, limb_name: String, bone_name: String, rest_position: Vector3) -> void:
	var limb := model.get_node_or_null(limb_name) as Node3D
	if limb == null:
		return
	var attachment := BoneAttachment3D.new()
	attachment.name = "Attach_" + limb_name
	attachment.bone_name = bone_name
	skeleton.add_child(attachment)
	model.remove_child(limb)
	attachment.add_child(limb)
	limb.position = Vector3.ZERO


func _make_bone_attachment(skeleton: Skeleton3D, attachment_name: String, bone_name: String) -> BoneAttachment3D:
	var attachment := BoneAttachment3D.new()
	attachment.name = attachment_name
	attachment.bone_name = bone_name
	skeleton.add_child(attachment)
	return attachment


func _bind_forearms_to_bones(model: Node3D, skeleton: Skeleton3D) -> void:
	# Split upper arm, forearm and hand into independently attached segments.
	# Occupation props are moved to the hand bone so they remain gripped while
	# elbow and wrist poses change.
	for side in ["Left", "Right"]:
		var arm := model.get_node_or_null("RigSkeleton/Attach_Arm" + side + "/Arm" + side) as Node3D
		if arm == null:
			continue
		var bone_side := "L" if side == "Left" else "R"
		var forearm_attachment := _make_bone_attachment(skeleton, "Attach_Forearm" + side, "Forearm_" + bone_side)
		var forearm_pivot := Node3D.new()
		forearm_pivot.name = "ForearmPivot_" + side
		forearm_attachment.add_child(forearm_pivot)
		for part_name in ["Bracer", "BracerRim"]:
			var part := arm.get_node_or_null(part_name)
			if part == null:
				continue
			var old_position := (part as Node3D).position
			arm.remove_child(part)
			forearm_pivot.add_child(part)
			(part as Node3D).position = old_position + Vector3(0, 0.66, 0)
		var hand_attachment := _make_bone_attachment(skeleton, "Attach_Hand" + side, "Hand_" + bone_side)
		var hand_pivot := Node3D.new()
		hand_pivot.name = "HandPivot_" + side
		hand_attachment.add_child(hand_pivot)
		for part_name in ["Hand", "OccupationProp"]:
			var part := arm.get_node_or_null(part_name)
			if part == null:
				continue
			var old_position := (part as Node3D).position
			arm.remove_child(part)
			hand_pivot.add_child(part)
			(part as Node3D).position = old_position + Vector3(0, 1.11, 0)


func _bind_lower_legs_to_bones(model: Node3D, skeleton: Skeleton3D) -> void:
	# Knees and ankles become independent joints. The boot is attached to the
	# foot bone; shin and greave remain together on the calf for a PS2-era
	# rigid-segment silhouette without expensive skin deformation.
	for side in ["Left", "Right"]:
		var leg := model.get_node_or_null("RigSkeleton/Attach_Leg" + side + "/Leg" + side) as Node3D
		if leg == null:
			continue
		var bone_side := "L" if side == "Left" else "R"
		var calf_attachment := _make_bone_attachment(skeleton, "Attach_Calf" + side, "Calf_" + bone_side)
		var calf_pivot := Node3D.new()
		calf_pivot.name = "CalfPivot_" + side
		calf_attachment.add_child(calf_pivot)
		for part_name in ["Shin", "Greave"]:
			var part := leg.get_node_or_null(part_name)
			if part == null:
				continue
			var old_position := (part as Node3D).position
			leg.remove_child(part)
			calf_pivot.add_child(part)
			(part as Node3D).position = old_position + Vector3(0, 0.57, 0)
		var foot_attachment := _make_bone_attachment(skeleton, "Attach_Foot" + side, "Foot_" + bone_side)
		var foot_pivot := Node3D.new()
		foot_pivot.name = "FootPivot_" + side
		foot_attachment.add_child(foot_pivot)
		for part_name in ["Boot", "BootCuff"]:
			var part := leg.get_node_or_null(part_name)
			if part == null:
				continue
			var old_position := (part as Node3D).position
			leg.remove_child(part)
			foot_pivot.add_child(part)
			(part as Node3D).position = old_position + Vector3(0, 1.07, 0)


func _bind_static_character_parts(model: Node3D, skeleton: Skeleton3D) -> void:
	# Bind torso, neck and head geometry to their own bones. Individual low-poly
	# pieces stay rigid (no skin weights), but the major body groups now follow
	# the humanoid skeleton rather than floating as unbound model children.
	var torso_attachment := BoneAttachment3D.new()
	torso_attachment.name = "Attach_Torso"
	torso_attachment.bone_name = "Spine"
	skeleton.add_child(torso_attachment)
	var neck_attachment := BoneAttachment3D.new()
	neck_attachment.name = "Attach_Neck"
	neck_attachment.bone_name = "Neck"
	skeleton.add_child(neck_attachment)
	var head_attachment := BoneAttachment3D.new()
	head_attachment.name = "Attach_Head"
	head_attachment.bone_name = "Head"
	skeleton.add_child(head_attachment)
	var head_names := ["Head", "Ear", "Eye", "Pupil", "Brow", "Nose", "Hair", "HairTail", "SilverRearLock", "SilverSideLock", "HairHighlight", "SilverFringe"]
	var mesh_children: Array[Node] = []
	for child in model.get_children():
		if child is MeshInstance3D:
			mesh_children.append(child)
	for child in mesh_children:
		var part := child as MeshInstance3D
		var old_position := part.position
		model.remove_child(part)
		if part.name == "Torso":
			torso_attachment.add_child(part)
			part.position = old_position - Vector3(0, 1.37, 0)
		elif part.name == "Neck":
			neck_attachment.add_child(part)
			part.position = old_position - Vector3(0, 1.88, 0)
		elif head_names.has(part.name) or old_position.y >= 1.78:
			head_attachment.add_child(part)
			part.position = old_position - Vector3(0, 2.12, 0)
		else:
			torso_attachment.add_child(part)
			part.position = old_position - Vector3(0, 1.37, 0)


func _add_npc_role_prop(model: Node3D, npc_name: String, leather: Material, iron: Material, gold: Material, cloth: Material) -> void:
	# v70: occupation props give named residents a readable silhouette and
	# communicate their role before the player opens dialogue. Props are
	# parented to the existing hand pivot so they follow legacy rig motion.
	var hand := model.find_child("ArmRight", true, false) as Node3D
	if hand == null:
		return
	var prop := Node3D.new()
	prop.name = "OccupationProp"
	prop.position = Vector3(0.0, -1.12, -0.02)
	hand.add_child(prop)
	var shaft := CylinderMesh.new()
	shaft.top_radius = 0.025
	shaft.bottom_radius = 0.035
	shaft.height = 0.92
	var head := BoxMesh.new()
	var accent := gold
	match npc_name:
		"Bram":
			prop.name = "FarmHoe"
			_add_character_part(prop, "Handle", shaft, Vector3(0, -0.34, 0), leather, Vector3(1, 1, 1))
			var blade := BoxMesh.new()
			blade.size = Vector3(0.38, 0.12, 0.075)
			_add_character_part(prop, "HoeBlade", blade, Vector3(0, 0.13, 0), iron)
		"Nessa", "Brother Cael":
			prop.name = "WalkingStaff"
			_add_character_part(prop, "Staff", shaft, Vector3(0, -0.30, 0), leather, Vector3(1, 1.25, 1))
			var crystal := SphereMesh.new()
			crystal.radius = 0.105
			_add_character_part(prop, "StaffCrystal", crystal, Vector3(0, 0.23, 0), accent)
		"Lysa":
			prop.name = "ArchiveBook"
			var book := BoxMesh.new()
			book.size = Vector3(0.34, 0.26, 0.10)
			_add_character_part(prop, "BookCover", book, Vector3(0, -0.03, -0.03), leather)
			var pages := BoxMesh.new()
			pages.size = Vector3(0.29, 0.22, 0.035)
			_add_character_part(prop, "Pages", pages, Vector3(0, -0.03, -0.085), cloth)
		"Old Fen":
			prop.name = "FishingRod"
			var rod := CylinderMesh.new()
			rod.top_radius = 0.012
			rod.bottom_radius = 0.026
			rod.height = 1.42
			_add_character_part(prop, "Rod", rod, Vector3(0, 0.12, 0), leather, Vector3(1, 1, 1), Vector3(deg_to_rad(-18), 0, deg_to_rad(-12)))
			var bobber := SphereMesh.new()
			bobber.radius = 0.045
			_add_character_part(prop, "Bobber", bobber, Vector3(0.12, 0.82, 0), gold)
		"Orin":
			prop.name = "SmithHammer"
			_add_character_part(prop, "Handle", shaft, Vector3(0, -0.34, 0), leather)
			head.size = Vector3(0.34, 0.20, 0.22)
			_add_character_part(prop, "HammerHead", head, Vector3(0, 0.17, 0), iron)
		"Hesta", "Dain":
			prop.name = "MiningPick"
			_add_character_part(prop, "Handle", shaft, Vector3(0, -0.34, 0), leather)
			head.size = Vector3(0.48, 0.10, 0.12)
			_add_character_part(prop, "PickHead", head, Vector3(0, 0.17, 0), iron)
		"Sable the Tracker":
			prop.name = "TrackerBow"
			var bow := TorusMesh.new()
			bow.inner_radius = 0.18
			bow.outer_radius = 0.22
			_add_character_part(prop, "Bow", bow, Vector3(0, -0.02, 0), leather, Vector3(0.7, 1.7, 0.55), Vector3(deg_to_rad(90), 0, 0))
		"Pella":
			prop.name = "HerbBundle"
			var bundle := SphereMesh.new()
			bundle.radius = 0.17
			_add_character_part(prop, "Bundle", bundle, Vector3(0, -0.05, 0), cloth)
			for side in [-1.0, 1.0]:
				var leaf := PrismMesh.new()
				leaf.size = Vector3(0.12, 0.34, 0.06)
				_add_character_part(prop, "Leaf", leaf, Vector3(side * 0.10, 0.12, 0), gold, Vector3.ONE, Vector3(0, 0, side * 0.35))
		"Elowen":
			prop.name = "NobleScroll"
			var scroll := CylinderMesh.new()
			scroll.top_radius = 0.045
			scroll.bottom_radius = 0.045
			scroll.height = 0.38
			_add_character_part(prop, "Scroll", scroll, Vector3(0, -0.02, 0), cloth, Vector3(1, 1, 0.75), Vector3(0, 0, deg_to_rad(90)))
		_:
			prop.free()

func _make_lantern(pos: Vector3) -> void:
	var post := MeshInstance3D.new()
	var post_mesh := CylinderMesh.new()
	post_mesh.top_radius = 0.07
	post_mesh.bottom_radius = 0.10
	post_mesh.height = 2.2
	post.mesh = post_mesh
	post.position = pos + Vector3(0,-1.15,0)
	post.material_override = _mat(Color(0.18,0.13,0.09))
	add_child(post)
	var housing := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.32,0.48,0.32)
	housing.mesh = mesh
	housing.position = pos
	housing.material_override = _mat(Color(0.13,0.10,0.08))
	add_child(housing)
	var flame := MeshInstance3D.new()
	var flame_mesh := SphereMesh.new()
	flame_mesh.radius = 0.075
	flame_mesh.height = 0.15
	flame.mesh = flame_mesh
	flame.position = pos
	var flame_material := StandardMaterial3D.new()
	flame_material.albedo_color = Color(1.0,0.58,0.20)
	flame_material.emission_enabled = true
	flame_material.emission = Color(0.8,0.25,0.04)
	flame.material_override = flame_material
	flame.visible = false
	add_child(flame)
	lantern_flames.append(flame)
	var glow := OmniLight3D.new()
	glow.position = pos
	glow.light_color = Color(1.0,0.57,0.25)
	glow.light_energy = 0.0
	glow.omni_range = 6.0
	glow.shadow_enabled = false
	add_child(glow)
	lantern_lights.append(glow)

func _refresh_lantern_states() -> void:
	var lit_flags := ["lit_west_lantern", "lit_road_lantern", "lit_mill_lantern"]
	var lantern_count := mini(3, mini(lantern_lights.size(), lantern_flames.size()))
	for index in range(lantern_count):
		var lit := world_flags.has(lit_flags[index])
		if world_flags.has("lanterns_sheltered_way") and index > 0:
			lit = false
		lantern_lights[index].light_energy = 0.8 if lit else 0.0
		lantern_flames[index].visible = lit

func _lantern_evidence_note(lantern_name: String) -> String:
	match lantern_name:
		"West Lantern":
			return "The name cut into the west post was scraped from the road-facing side. A first stroke remains under the grain, but it cannot safely identify anyone; it only proves this light marked a remembered place."
		"Road Lantern":
			return "The road wick was kept dry beneath its hood, not weather-rotted. Someone put the light out deliberately, perhaps to hide travelers or prevent a false signal."
		"Mill Lantern":
			return "Two different touches smudge the soot beneath the mill lamp. It may have guided people toward shelter or warned them away; no surviving tally tells us which."
		_:
			return "The flame is restored, but the marks do not identify who the light was meant for."

func _make_pickup(pickup_name: String, pos: Vector3, pickup_type: String) -> void:
	var pickup := Area3D.new()
	pickup.name = pickup_name
	pickup.add_to_group("player_interaction_targets")
	pos.y = _terrain_height(pos.x, pos.z) + pos.y
	pickup.position = pos
	pickup.set_meta("pickup_type", pickup_type)
	pickup.set_meta("npc_name", pickup_name)
	pickup.add_to_group("pickups")
	var visual := Node3D.new()
	visual.name = "PickupVisual"
	visual.position.y = -0.14
	if pickup_type == "iron_sword":
		visual.position.y = -0.07
	elif pickup_type == "token":
		visual.position.y = -0.22
	pickup.add_child(visual)
	match pickup_type:
		"health_potion":
			_make_pickup_phial(visual, Color(0.68, 0.16, 0.13), Color(0.48, 0.30, 0.12), Color(0.12, 0.025, 0.012))
		"mana_vial":
			_make_pickup_phial(visual, Color(0.12, 0.38, 0.70), Color(0.52, 0.38, 0.16), Color(0.02, 0.10, 0.23))
		"memory_shard":
			_make_pickup_memory_shard(visual)
		"iron_sword":
			_make_pickup_sword(visual)
		"ashguard":
			_make_pickup_mantle(visual)
		_:
			_make_pickup_token(visual)
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 1.1
	collision.shape = shape
	pickup.add_child(collision)
	add_child(pickup)


func _pickup_visual_part(parent: Node3D, mesh: Mesh, tint: Color, at: Vector3, roughness: float = 0.68, metallic: float = 0.0, glow: Color = Color.BLACK) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = at
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = roughness
	mat.metallic = metallic
	if glow.r > 0.001 or glow.g > 0.001 or glow.b > 0.001:
		mat.emission_enabled = true
		mat.emission = glow
	part.material_override = mat
	parent.add_child(part)
	return part


func _make_pickup_phial(parent: Node3D, liquid_tint: Color, stopper_tint: Color, glow: Color) -> void:
	var body := CylinderMesh.new()
	body.top_radius = 0.082
	body.bottom_radius = 0.125
	body.height = 0.23
	body.radial_segments = 10
	_pickup_visual_part(parent, body, liquid_tint, Vector3(0.0, 0.115, 0.0), 0.34, 0.06, glow)
	var neck := CylinderMesh.new()
	neck.top_radius = 0.055
	neck.bottom_radius = 0.055
	neck.height = 0.09
	neck.radial_segments = 10
	_pickup_visual_part(parent, neck, liquid_tint.lightened(0.10), Vector3(0.0, 0.265, 0.0), 0.32, 0.04, glow * 0.45)
	var stopper := CylinderMesh.new()
	stopper.top_radius = 0.067
	stopper.bottom_radius = 0.057
	stopper.height = 0.055
	stopper.radial_segments = 8
	_pickup_visual_part(parent, stopper, stopper_tint, Vector3(0.0, 0.338, 0.0), 0.56, 0.24)
	var band := CylinderMesh.new()
	band.top_radius = 0.128
	band.bottom_radius = 0.128
	band.height = 0.024
	band.radial_segments = 10
	_pickup_visual_part(parent, band, Color(0.64, 0.48, 0.22), Vector3(0.0, 0.055, 0.0), 0.54, 0.48)


func _make_pickup_memory_shard(parent: Node3D) -> void:
	var shard := CylinderMesh.new()
	shard.top_radius = 0.014
	shard.bottom_radius = 0.105
	shard.height = 0.37
	shard.radial_segments = 6
	var shard_part := _pickup_visual_part(parent, shard, Color(0.77, 0.58, 0.25), Vector3(0.0, 0.205, 0.0), 0.24, 0.18, Color(0.15, 0.075, 0.015))
	shard_part.rotation.z = 0.16
	var foot := CylinderMesh.new()
	foot.top_radius = 0.085
	foot.bottom_radius = 0.085
	foot.height = 0.035
	foot.radial_segments = 6
	_pickup_visual_part(parent, foot, Color(0.45, 0.30, 0.11), Vector3(0.0, 0.018, 0.0), 0.55, 0.32)


func _make_pickup_sword(parent: Node3D) -> void:
	var blade := BoxMesh.new()
	blade.size = Vector3(0.075, 0.30, 0.034)
	_pickup_visual_part(parent, blade, Color(0.55, 0.62, 0.66), Vector3(0.0, 0.245, 0.0), 0.34, 0.65)
	var guard := BoxMesh.new()
	guard.size = Vector3(0.21, 0.036, 0.055)
	_pickup_visual_part(parent, guard, Color(0.54, 0.36, 0.14), Vector3(0.0, 0.075, 0.0), 0.48, 0.54)
	var grip := BoxMesh.new()
	grip.size = Vector3(0.052, 0.13, 0.06)
	_pickup_visual_part(parent, grip, Color(0.24, 0.15, 0.10), Vector3(0.0, -0.008, 0.0), 0.80)


func _make_pickup_mantle(parent: Node3D) -> void:
	var mantle := PrismMesh.new()
	mantle.size = Vector3(0.34, 0.30, 0.15)
	var body := _pickup_visual_part(parent, mantle, Color(0.13, 0.22, 0.20), Vector3(0.0, 0.15, 0.0), 0.88)
	body.rotation.z = PI
	var clasp := BoxMesh.new()
	clasp.size = Vector3(0.085, 0.09, 0.035)
	_pickup_visual_part(parent, clasp, Color(0.67, 0.49, 0.20), Vector3(0.0, 0.18, -0.09), 0.45, 0.54)


func _make_pickup_token(parent: Node3D) -> void:
	var token := CylinderMesh.new()
	token.top_radius = 0.13
	token.bottom_radius = 0.13
	token.height = 0.055
	token.radial_segments = 12
	var token_part := _pickup_visual_part(parent, token, Color(0.68, 0.52, 0.24), Vector3(0.0, 0.10, 0.0), 0.55, 0.46)
	token_part.rotation.x = deg_to_rad(68.0)
	var stamp := BoxMesh.new()
	stamp.size = Vector3(0.055, 0.055, 0.02)
	_pickup_visual_part(parent, stamp, Color(0.31, 0.21, 0.09), Vector3(0.0, 0.10, -0.074), 0.66, 0.28)


func drop_loot(pos: Vector3):
	if loot_spawned:
		return
	loot_spawned = true
	loot_position = pos + Vector3(0, 0.15, 0)
	loot_type = "health_potion" if randf() < 0.65 else "mana_vial"
	_make_pickup("Hollowborn_Loot", loot_position, loot_type)


func _build_player():
	player = CharacterBody3D.new()
	player.name = "Player"
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	player.position = Vector3(0, maxf(_terrain_height(0.0, 15.0), 0.0) + 0.035, 15.0)
	var player_rig := Node3D.new()
	player_rig.name = "KaelModel"
	player_model = player_rig
	player.add_child(player_rig)
	_make_character_model(player_rig, Color(0.105, 0.13, 0.20), false, "Kael")
	_build_legacy_rig_animations(player_rig)
	var player_rig_anim := player_rig.get_node_or_null("RigAnimationPlayer") as AnimationPlayer
	if player_rig_anim != null:
		player_rig_anim.stop() # Player locomotion/combat controller drives the same pivots.
	# A leaner silhouette reads clearly at the third-person camera distance.
	player_rig.scale = Vector3(0.74, 0.72, 0.78)
	var kael_scene := load("res://characters/kael_whitewake.glb") as PackedScene
	if kael_scene != null:
		kael_imported_model = kael_scene.instantiate() as Node3D
		if kael_imported_model != null:
			kael_imported_model.name = "KaelWhitewakeSkinnedModel"
			player_rig.add_child(kael_imported_model)
			var imported_animations := kael_imported_model.find_children("*", "AnimationPlayer", true, false)
			if not imported_animations.is_empty():
				kael_art_animation = imported_animations[0] as AnimationPlayer
				for clip_name in ["idle", "walk", "run", "block", "climb"]:
					if kael_art_animation.has_animation(clip_name):
						kael_art_animation.get_animation(clip_name).loop_mode = Animation.LOOP_LINEAR
			if is_instance_valid(kael_art_animation):
				for placeholder in player_rig.find_children("*", "MeshInstance3D", true, false):
					if not kael_imported_model.is_ancestor_of(placeholder):
						(placeholder as MeshInstance3D).visible = false
			else:
				player_rig.remove_child(kael_imported_model)
				kael_imported_model.queue_free()
				kael_imported_model = null
				push_warning("Kael's imported asset has no animation player; using the procedural fallback.")
		else:
			push_warning("Kael's imported model root is not a Node3D; the procedural fallback remains visible.")
	else:
		push_warning("Kael's skinned model could not be loaded; the procedural fallback remains visible.")
	player_left_arm = player_rig.find_child("ArmLeft", true, false) as Node3D
	player_right_arm = player_rig.find_child("ArmRight", true, false) as Node3D
	player_left_leg = player_rig.find_child("LegLeft", true, false) as Node3D
	player_right_leg = player_rig.find_child("LegRight", true, false) as Node3D
	player_left_foot_pivot = player_rig.find_child("FootPivot_Left", true, false) as Node3D
	player_right_foot_pivot = player_rig.find_child("FootPivot_Right", true, false) as Node3D
	var pivot = Node3D.new()
	pivot.name = "CameraPivot"
	pivot.position.y = 1.42
	player.add_child(pivot)
	# SpringArm keeps the third-person camera from clipping through walls,
	# cliffs, and building interiors while preserving the existing mouse-look pivot.
	var camera_arm := SpringArm3D.new()
	camera_arm.name = "CameraSpringArm"
	camera_arm.spring_length = 5.8
	camera_arm.margin = 0.22
	camera_arm.collision_mask = 1
	camera_arm.add_excluded_object(player.get_rid())
	pivot.add_child(camera_arm)
	var camera := Camera3D.new()
	# The player controller and cinematic return path locate this camera by
	# name. Camera3D.new() otherwise leaves it engine-generated (for example,
	# @Camera3D@2206), which silently disables E targeting and camera restore.
	camera.name = "Camera3D"
	camera.position = Vector3(0, 0.30, 0)
	camera.rotation_degrees.x = -12
	camera.far = CAMERA_FAR_DISTANCE
	camera.current = true
	camera_arm.add_child(camera)
	var col = CollisionShape3D.new()
	var capsule_shape = CapsuleShape3D.new()
	capsule_shape.radius = 0.42
	capsule_shape.height = 1.8
	col.shape = capsule_shape
	col.position.y = 0.90
	player.add_child(col)
	player.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	player.floor_snap_length = 0.62
	player.floor_max_angle = deg_to_rad(50.0)
	player.floor_constant_speed = true
	player.floor_stop_on_slope = true
	player.floor_block_on_wall = true
	player.max_slides = 8
	player.safe_margin = 0.035
	# Attach the scripted player only after its camera and collision nodes exist.
	# add_child() triggers _ready() immediately; doing this earlier left @onready
	# references null and caused the camera mouse-look crash shown in the report.
	player.set_script(load("res://scripts/player.gd"))
	add_child(player)

func _update_kael_asset_animation(moving: bool, grounded: bool, sprint_factor: float) -> void:
	if not is_instance_valid(kael_art_animation):
		return
	var target := "idle"
	if player_action_timer > 0.0:
		var action_clip := "stagger" if player_action_name == "hit" else player_action_name
		if kael_art_animation.has_animation(action_clip):
			target = action_clip
	elif bool(player.get("guarding")) and kael_art_animation.has_animation("block"):
		target = "block"
	elif not grounded and kael_art_animation.has_animation("jump"):
		target = "jump"
	elif moving:
		target = "run" if sprint_factor > 0.42 else "walk"
	if not kael_art_animation.has_animation(target):
		target = "idle"
	if kael_art_animation.current_animation != target:
		kael_art_animation.play(target, 0.12)
	kael_art_animation.speed_scale = clampf(1.0 + sprint_factor * 0.42, 0.82, 1.5) if moving else 1.0

func _build_hud():
	var canvas := CanvasLayer.new()
	canvas.name = "HUD"
	add_child(canvas)
	var viewport_size := get_viewport().get_visible_rect().size
	var compact_hud: bool = viewport_size.x < 1150.0 or viewport_size.y < 650.0
	var hud_margin := 12.0 if compact_hud else 22.0
	var status_width := minf(392.0, viewport_size.x * 0.49)

	var panel := PanelContainer.new()
	panel.name = "PrimaryStatusPlate"
	panel.position = Vector2(hud_margin, hud_margin)
	panel.custom_minimum_size = Vector2(status_width, 0)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.025, 0.029, 0.031, 0.91)
	panel_style.border_color = Color(0.54, 0.41, 0.24, 0.96)
	panel_style.border_width_left = 3
	panel_style.border_width_top = 1
	panel_style.border_width_right = 1
	panel_style.border_width_bottom = 2
	panel_style.set_corner_radius_all(0)
	panel_style.content_margin_left = 8 if compact_hud else 13
	panel_style.content_margin_right = 8 if compact_hud else 13
	panel_style.content_margin_top = 7 if compact_hud else 10
	panel_style.content_margin_bottom = 7 if compact_hud else 10
	panel.add_theme_stylebox_override("panel", panel_style)
	canvas.add_child(panel)

	var stack := VBoxContainer.new()
	stack.name = "StatusStack"
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stack.custom_minimum_size.x = maxf(0.0, status_width - (16.0 if compact_hud else 28.0))
	stack.add_theme_constant_override("separation", 4 if compact_hud else 6)
	panel.add_child(stack)

	health_bar = _make_hud_bar("VITALITY", Color(0.68, 0.20, 0.17), stack)
	mana_bar = _make_hud_bar("AETHER", Color(0.18, 0.48, 0.78), stack)
	stamina_bar = _make_hud_bar("STAMINA", Color(0.66, 0.53, 0.22), stack)
	provisions_bar = _make_hud_bar("PROVISIONS", Color(0.62, 0.48, 0.25), stack)
	exposure_bar = _make_hud_bar("EXPOSURE", Color(0.37, 0.61, 0.70), stack)
	provisions_bar.get_parent().visible = false
	exposure_bar.get_parent().visible = false
	level_label = Label.new()
	level_label.add_theme_font_size_override("font_size", 10 if compact_hud else 12)
	level_label.add_theme_color_override("font_color", Color(0.87, 0.78, 0.56))
	stack.add_child(level_label)
	xp_bar = _make_hud_bar("EXPERIENCE", Color(0.58, 0.46, 0.24), stack)

	inventory_label = Label.new()
	inventory_label.add_theme_font_size_override("font_size", 10 if compact_hud else 12)
	inventory_label.add_theme_color_override("font_color", Color(0.78, 0.76, 0.68))
	stack.add_child(inventory_label)
	# Supply counts are useful in the Field Journal but add persistent noise to
	# the play view. Keep the label updated for compatibility with existing HUD
	# callers while the inventory screen remains the source for exact quantities.
	inventory_label.visible = false

	equipment_label = Label.new()
	equipment_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	equipment_label.add_theme_font_size_override("font_size", 10 if compact_hud else 12)
	equipment_label.add_theme_color_override("font_color", Color(0.94, 0.84, 0.63))
	stack.add_child(equipment_label)
	var currency_label := Label.new()
	currency_label.name = "CurrencyLabel"
	currency_label.text = "PURSE  ·  85 COIN"
	currency_label.add_theme_font_size_override("font_size", 12 if compact_hud else 13)
	currency_label.add_theme_color_override("font_color", Color(0.95, 0.82, 0.58))
	stack.add_child(currency_label)

	status_label = Label.new()
	status_label.custom_minimum_size = Vector2(356, 34)
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_label.add_theme_font_size_override("font_size", 13)
	status_label.add_theme_color_override("font_shadow_color", Color(0.01, 0.015, 0.02, 0.95))
	status_label.add_theme_constant_override("shadow_offset_x", 1)
	status_label.add_theme_constant_override("shadow_offset_y", 1)
	status_label.add_theme_color_override("font_color", Color(0.72, 0.72, 0.68))
	var status_plate := PanelContainer.new()
	status_plate.name = "ControlLegendPlate"
	status_plate.position = Vector2(hud_margin, maxf(hud_margin, viewport_size.y - 190.0))
	status_plate.custom_minimum_size = Vector2(380, 52)
	var status_style := StyleBoxFlat.new()
	status_style.bg_color = Color(0.025,0.029,0.031,0.84)
	status_style.border_color = Color(0.54,0.41,0.24,0.78)
	status_style.border_width_left = 3
	status_style.border_width_top = 1
	status_style.border_width_bottom = 1
	status_style.set_corner_radius_all(0)
	status_style.content_margin_left = 10
	status_style.content_margin_right = 10
	status_style.content_margin_top = 5
	status_style.content_margin_bottom = 5
	status_plate.add_theme_stylebox_override("panel", status_style)
	canvas.add_child(status_plate)
	status_plate.add_child(status_label)
	# The separate control legend used to cover the lower-left map on shorter
	# windows. Controls remain in Help / Field Manual and this plate stays hidden.
	status_plate.visible = false

	# v80: compact, unified location plate. The previous independent labels
	# floated against the screen edge and read as an oversized debug overlay.
	location_plate = PanelContainer.new()
	location_plate.name = "LocationPlate"
	location_plate.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	var location_width := minf(288.0, viewport_size.x * 0.40)
	location_plate.position = Vector2(-(location_width + hud_margin), hud_margin)
	location_plate.custom_minimum_size = Vector2(location_width, 0)
	var location_style := StyleBoxFlat.new()
	location_style.bg_color = Color(0.025, 0.029, 0.031, 0.87)
	location_style.border_color = Color(0.54, 0.41, 0.24, 0.88)
	location_style.border_width_left = 3
	location_style.border_width_top = 1
	location_style.border_width_right = 1
	location_style.border_width_bottom = 1
	location_style.set_corner_radius_all(0)
	location_style.content_margin_left = 10
	location_style.content_margin_right = 10
	location_style.content_margin_top = 5 if compact_hud else 7
	location_style.content_margin_bottom = 5 if compact_hud else 7
	location_plate.add_theme_stylebox_override("panel", location_style)
	canvas.add_child(location_plate)
	var location_stack := VBoxContainer.new()
	location_stack.name = "LocationStack"
	location_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	location_stack.add_theme_constant_override("separation", 1)
	location_plate.add_child(location_stack)
	var location_heading := Label.new()
	location_heading.text = "LOCATION"
	location_heading.add_theme_font_size_override("font_size", 9 if compact_hud else 10)
	location_heading.add_theme_color_override("font_color", Color(0.67, 0.78, 0.86))
	location_stack.add_child(location_heading)
	location_label = Label.new()
	location_label.text = "VALDRIS  /  ASHEN VALE"
	location_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	location_label.add_theme_font_size_override("font_size", 12 if compact_hud else 14)
	location_label.add_theme_color_override("font_color", Color(0.97, 0.91, 0.77))
	location_stack.add_child(location_label)
	compass_label = Label.new()
	compass_label.add_theme_font_size_override("font_size", 11 if compact_hud else 12)
	compass_label.add_theme_color_override("font_color", Color(0.80, 0.84, 0.88))
	location_stack.add_child(compass_label)
	var context_divider := HSeparator.new()
	context_divider.modulate = Color(0.74, 0.60, 0.38, 0.76)
	location_stack.add_child(context_divider)
	objective_label = Label.new()
	objective_label.name = "ActiveObjective"
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	objective_label.add_theme_font_size_override("font_size", 12 if compact_hud else 14)
	objective_label.add_theme_color_override("font_color", Color(0.97, 0.94, 0.84))
	objective_label.add_theme_constant_override("line_spacing", 2)
	navigation_plate = PanelContainer.new()
	navigation_plate.name = "ObjectiveNavigationPlate"
	navigation_plate.custom_minimum_size.x = maxf(0.0, location_width - 24.0)
	var navigation_style := StyleBoxFlat.new()
	navigation_style.bg_color = Color(0.018, 0.022, 0.028, 0.78)
	navigation_style.border_color = Color(0.82, 0.66, 0.39, 0.80)
	navigation_style.border_width_left = 2
	navigation_style.border_width_top = 1
	navigation_style.border_width_right = 1
	navigation_style.border_width_bottom = 1
	navigation_style.set_corner_radius_all(0)
	navigation_style.content_margin_left = 7
	navigation_style.content_margin_right = 7
	navigation_style.content_margin_top = 5
	navigation_style.content_margin_bottom = 5
	navigation_plate.add_theme_stylebox_override("panel", navigation_style)
	location_stack.add_child(navigation_plate)
	var objective_stack := VBoxContainer.new()
	objective_stack.name = "ObjectiveNavigationStack"
	objective_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	objective_stack.add_theme_constant_override("separation", 3)
	navigation_plate.add_child(objective_stack)
	objective_stack.add_child(objective_label)
	navigation_label = Label.new()
	navigation_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	navigation_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	navigation_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	navigation_label.add_theme_font_size_override("font_size", 12 if compact_hud else 14)
	navigation_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.64))
	objective_stack.add_child(navigation_label)
	achievement_toast_panel = PanelContainer.new()
	achievement_toast_panel.name = "AchievementToast"
	achievement_toast_panel.custom_minimum_size = Vector2(maxf(0.0, location_width - 24.0), 62)
	var toast_style := StyleBoxFlat.new()
	toast_style.bg_color = Color(0.04, 0.045, 0.05, 0.92)
	toast_style.border_color = Color(0.72, 0.55, 0.30, 0.95)
	toast_style.set_border_width_all(1)
	toast_style.content_margin_left = 8
	toast_style.content_margin_right = 8
	toast_style.content_margin_top = 5
	toast_style.content_margin_bottom = 5
	achievement_toast_panel.add_theme_stylebox_override("panel", toast_style)
	location_stack.add_child(achievement_toast_panel)
	achievement_toast = Label.new()
	achievement_toast.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	achievement_toast.add_theme_font_size_override("font_size", 12)
	achievement_toast.add_theme_color_override("font_color", Color(0.94, 0.83, 0.59))
	achievement_toast_panel.add_child(achievement_toast)
	achievement_toast_panel.visible = false
	interaction_prompt_panel = PanelContainer.new()
	interaction_prompt_panel.name = "InteractionPrompt"
	var prompt_width := minf(380.0, maxf(0.0, viewport_size.x - 180.0 - hud_margin * 3.0))
	interaction_prompt_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	interaction_prompt_panel.position = Vector2(hud_margin, -170.0 if not compact_hud else -154.0)
	interaction_prompt_panel.custom_minimum_size = Vector2(prompt_width, 32)
	var interaction_style := StyleBoxFlat.new()
	interaction_style.bg_color = Color(0.025, 0.030, 0.035, 0.92)
	interaction_style.border_color = Color(0.68, 0.50, 0.27, 0.92)
	interaction_style.border_width_left = 2
	interaction_style.border_width_top = 1
	interaction_style.border_width_right = 1
	interaction_style.border_width_bottom = 1
	interaction_style.content_margin_left = 8 if compact_hud else 12
	interaction_style.content_margin_right = 8 if compact_hud else 12
	interaction_style.content_margin_top = 3
	interaction_style.content_margin_bottom = 3
	interaction_prompt_panel.add_theme_stylebox_override("panel", interaction_style)
	canvas.add_child(interaction_prompt_panel)
	interaction_prompt_label = Label.new()
	interaction_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	interaction_prompt_label.add_theme_font_size_override("font_size", 11 if compact_hud else 13)
	interaction_prompt_label.add_theme_color_override("font_color", Color(1.0, 0.91, 0.72))
	interaction_prompt_panel.add_child(interaction_prompt_label)
	interaction_prompt_panel.visible = false

	var crosshair := Label.new()
	crosshair.text = "◇"
	crosshair.set_anchors_preset(Control.PRESET_CENTER)
	crosshair.position = Vector2(-7, -13)
	crosshair.add_theme_font_size_override("font_size", 18)
	crosshair.add_theme_color_override("font_color", Color(0.96, 0.90, 0.72, 0.8))
	canvas.add_child(crosshair)

	message = Label.new()
	message.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	var subtitle_width := minf(620.0, maxf(0.0, viewport_size.x - 180.0 - hud_margin * 3.0))
	message.position = Vector2(hud_margin, -60)
	message.size = Vector2(subtitle_width, 52)
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.add_theme_font_size_override("font_size", subtitle_font_size)
	message.add_theme_color_override("font_color", Color(0.96, 0.91, 0.80))
	message.add_theme_constant_override("line_spacing", 3)
	var subtitle_style := StyleBoxFlat.new()
	subtitle_style.bg_color = Color(0.025, 0.030, 0.035, subtitle_background_alpha)
	subtitle_style.border_color = Color(0.58, 0.44, 0.27, 0.78)
	subtitle_style.border_width_left = 2
	subtitle_style.border_width_right = 2
	subtitle_style.border_width_top = 1
	subtitle_style.border_width_bottom = 1
	subtitle_style.content_margin_left = 10 if compact_hud else 18
	subtitle_style.content_margin_right = 10 if compact_hud else 18
	subtitle_style.content_margin_top = 6 if compact_hud else 8
	subtitle_style.content_margin_bottom = 6 if compact_hud else 8
	message.add_theme_stylebox_override("normal", subtitle_style)
	canvas.add_child(message)
	message.visible = false
	location_plate.size = Vector2(location_width, 190.0)
	_build_tutorial_card(canvas)
	_update_hud()

func _build_tutorial_card(canvas: CanvasLayer) -> void:
	tutorial_panel = PanelContainer.new()
	tutorial_panel.name = "StoryTutorialCard"
	tutorial_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	var viewport_size: Vector2 = get_viewport().get_visible_rect().size
	var compact_view: bool = viewport_size.x < 1150.0 or viewport_size.y < 650.0
	var card_width := 350.0 if compact_view else 420.0
	var card_height := 184.0 if compact_view else 220.0
	tutorial_panel.offset_left = 12.0
	tutorial_panel.offset_right = 12.0 + card_width
	# Keep lessons in the open lower-left lane, clear of the right-side context
	# and map group. Interaction prompts yield while a lesson is visible.
	tutorial_panel.offset_top = 236.0 if compact_view else 260.0
	tutorial_panel.offset_bottom = tutorial_panel.offset_top + card_height
	tutorial_panel.custom_minimum_size = Vector2(card_width, card_height)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.030, 0.035, 0.96)
	style.border_color = Color(0.68, 0.50, 0.27, 0.95)
	style.border_width_left = 3
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.content_margin_left = 15
	style.content_margin_right = 15
	style.content_margin_top = 9
	style.content_margin_bottom = 8
	tutorial_panel.add_theme_stylebox_override("panel", style)
	canvas.add_child(tutorial_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	tutorial_panel.add_child(column)
	tutorial_title = Label.new()
	tutorial_title.add_theme_font_size_override("font_size", 14)
	tutorial_title.add_theme_color_override("font_color", Color(0.94, 0.78, 0.48))
	column.add_child(tutorial_title)
	tutorial_body = Label.new()
	tutorial_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tutorial_body.add_theme_font_size_override("font_size", 14 if compact_view else 16)
	tutorial_body.add_theme_color_override("font_color", Color(0.91, 0.89, 0.82))
	column.add_child(tutorial_body)
	var foot := Label.new()
	foot.name = "TutorialFoot"
	foot.text = "F1  DISMISS  ·  ESC  →  HELP / FIELD MANUAL TO REVISIT"
	foot.add_theme_font_size_override("font_size", 9 if compact_view else 11)
	foot.add_theme_color_override("font_color", Color(0.70, 0.62, 0.47))
	if is_instance_valid(retro_ui):
		retro_ui.call("apply_inscription_font", foot, 11)
	column.add_child(foot)
	tutorial_panel.visible = false

func _show_tutorial(tutorial_id: String, title: String, body: String) -> void:
	if world_flags.has("tutorial_seen_" + tutorial_id) or not is_instance_valid(tutorial_panel):
		return
	world_flags.append("tutorial_seen_" + tutorial_id)
	tutorial_title.text = "FIELD LESSON  /  " + title
	tutorial_body.text = body
	tutorial_timer = 14.0
	tutorial_panel.visible = true
	_refresh_tutorial_competitors()
	save_progress_silent()

func _refresh_tutorial_competitors() -> void:
	var lesson_visible := is_instance_valid(tutorial_panel) and tutorial_panel.visible
	if is_instance_valid(interaction_prompt_panel):
		interaction_prompt_panel.visible = not lesson_visible and not interaction_prompt_label.text.is_empty()
	if is_instance_valid(navigation_label):
		navigation_label.visible = not lesson_visible and not navigation_label.text.is_empty()

func _unhandled_input(event: InputEvent) -> void:
	if opening_cinematic_running or ending_cinematic_running:
		var skip_pressed := false
		if event is InputEventKey:
			skip_pressed = event.pressed and not event.echo and event.keycode in [KEY_ESCAPE, KEY_SPACE, KEY_ENTER]
		elif event is InputEventJoypadButton:
			skip_pressed = event.pressed
		if skip_pressed:
			opening_skip_requested = true
			get_viewport().set_input_as_handled()
			return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F1:
		if is_instance_valid(tutorial_panel) and tutorial_panel.visible:
			tutorial_panel.visible = false
			tutorial_timer = 0.0
			_refresh_tutorial_competitors()
			get_viewport().set_input_as_handled()

func _build_dialogue_choice_ui() -> void:
	dialogue_choice_layer = CanvasLayer.new()
	dialogue_choice_layer.name = "DialogueChoices"
	dialogue_choice_layer.layer = 30
	dialogue_choice_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(dialogue_choice_layer)
	var viewport_size := get_viewport().get_visible_rect().size
	var compact_dialogue := viewport_size.x < 760.0 or viewport_size.y < 560.0

	var shade := ColorRect.new()
	shade.name = "ChoiceShade"
	shade.color = Color(0.008, 0.010, 0.014, 0.58)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	dialogue_choice_layer.add_child(shade)

	dialogue_choice_panel = PanelContainer.new()
	dialogue_choice_panel.name = "ChoicePanel"
	dialogue_choice_panel.anchor_left = 0.5
	dialogue_choice_panel.anchor_right = 0.5
	dialogue_choice_panel.anchor_top = 1.0
	dialogue_choice_panel.anchor_bottom = 1.0
	var choice_width := minf(620.0, maxf(0.0, viewport_size.x - 24.0))
	dialogue_choice_panel.offset_left = -choice_width * 0.5
	dialogue_choice_panel.offset_right = choice_width * 0.5
	dialogue_choice_panel.offset_top = -260
	dialogue_choice_panel.offset_bottom = -28
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.055, 0.050, 0.042, 0.98)
	panel_style.border_color = Color(0.68, 0.50, 0.27, 0.96)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(0)
	panel_style.content_margin_left = 12 if compact_dialogue else 22
	panel_style.content_margin_right = 12 if compact_dialogue else 22
	panel_style.content_margin_top = 10 if compact_dialogue else 16
	panel_style.content_margin_bottom = 10 if compact_dialogue else 16
	dialogue_choice_panel.add_theme_stylebox_override("panel", panel_style)
	shade.add_child(dialogue_choice_panel)

	var stack := VBoxContainer.new()
	stack.name = "ChoiceStack"
	stack.add_theme_constant_override("separation", 9)
	dialogue_choice_panel.add_child(stack)
	var eyebrow := Label.new()
	eyebrow.text = "A MOMENT THAT WILL BE REMEMBERED"
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eyebrow.add_theme_font_size_override("font_size", 9 if compact_dialogue else 11)
	eyebrow.add_theme_color_override("font_color", Color(0.72, 0.56, 0.34))
	stack.add_child(eyebrow)
	var prompt := Label.new()
	prompt.name = "ChoicePrompt"
	prompt.text = "Choose your words."
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt.add_theme_font_size_override("font_size", 15 if compact_dialogue else 17)
	prompt.add_theme_color_override("font_color", Color(0.93, 0.87, 0.73))
	stack.add_child(prompt)
	dialogue_choice_line = Label.new()
	dialogue_choice_line.name = "ChoiceLine"
	dialogue_choice_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dialogue_choice_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_choice_line.add_theme_font_size_override("font_size", 12 if compact_dialogue else 14)
	dialogue_choice_line.add_theme_color_override("font_color", Color(0.78, 0.74, 0.65))
	dialogue_choice_line.visible = false
	stack.add_child(dialogue_choice_line)
	var choice_scroll := ScrollContainer.new()
	choice_scroll.name = "ChoiceScroll"
	choice_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	choice_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	choice_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choice_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stack.add_child(choice_scroll)
	var buttons := VBoxContainer.new()
	buttons.name = "ChoiceButtons"
	buttons.add_theme_constant_override("separation", 7)
	buttons.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choice_scroll.add_child(buttons)
	dialogue_choice_layer.visible = false

func begin_dialogue_choice(prompt_text: String, choices: Array) -> void:
	if dialogue_choice_active or not is_instance_valid(dialogue_choice_layer):
		return
	var shade := dialogue_choice_layer.get_node("ChoiceShade") as ColorRect
	var prompt := shade.get_node("ChoicePanel/ChoiceStack/ChoicePrompt") as Label
	var choice_scroll := shade.get_node("ChoicePanel/ChoiceStack/ChoiceScroll") as ScrollContainer
	var buttons := shade.get_node("ChoicePanel/ChoiceStack/ChoiceScroll/ChoiceButtons") as VBoxContainer
	var viewport_size := get_viewport().get_visible_rect().size
	var viewport_height := viewport_size.y
	var compact_dialogue := viewport_size.x < 760.0 or viewport_height < 560.0
	prompt.text = prompt_text
	dialogue_choice_line.text = ""
	dialogue_choice_line.visible = false
	var first_enabled_button: Button
	for old_button in buttons.get_children():
		old_button.queue_free()
	for choice in choices:
		var button := Button.new()
		button.text = str(choice.get("label", "Continue"))
		button.custom_minimum_size.y = 36 if compact_dialogue else 40
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size", 13 if compact_dialogue else 15)
		button.disabled = bool(choice.get("disabled", false))
		if not button.disabled:
			button.pressed.connect(_resolve_dialogue_choice.bind(str(choice.get("id", ""))))
			if first_enabled_button == null:
				first_enabled_button = button
		buttons.add_child(button)
	var max_panel_height := maxf(160.0, viewport_height - 24.0)
	var fixed_panel_height := 160.0 if compact_dialogue else 208.0
	var desired_scroll_height := minf(float(choices.size()) * (43.0 if compact_dialogue else 47.0), maxf(52.0 if compact_dialogue else 116.0, max_panel_height - fixed_panel_height))
	choice_scroll.custom_minimum_size = Vector2(0.0, desired_scroll_height)
	choice_scroll.size = Vector2(0.0, desired_scroll_height)
	var panel_height := minf(max_panel_height, fixed_panel_height + desired_scroll_height)
	dialogue_choice_panel.offset_top = -panel_height - 28.0
	choice_scroll.scroll_vertical = 0
	dialogue_choice_active = true
	dialogue_choice_restore_tutorial = is_instance_valid(tutorial_panel) and tutorial_panel.visible
	if dialogue_choice_restore_tutorial:
		tutorial_panel.visible = false
	# Modal choices should not compete with a leftover subtitle line.
	if is_instance_valid(message):
		message.text = ""
		message.visible = false
	dialogue_choice_layer.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if first_enabled_button != null:
		first_enabled_button.grab_focus()
	if is_instance_valid(player):
		player.set_physics_process(false)

func set_dialogue_choice_line(line: String) -> void:
	if not dialogue_choice_active or not is_instance_valid(dialogue_choice_line):
		return
	dialogue_choice_line.text = line.strip_edges()
	dialogue_choice_line.visible = not dialogue_choice_line.text.is_empty()

func _resolve_dialogue_choice(choice_id: String) -> void:
	if not dialogue_choice_active:
		return
	if is_instance_valid(thatchmere_corridor):
		thatchmere_corridor.call("resolve_choice", choice_id)
	var training_feedback := ""
	var reopen_training_after_choice := choice_id.begins_with("discipline_")
	if choice_id.begins_with("learn_skill_"):
		var skill_id := choice_id.trim_prefix("learn_skill_")
		var skill_name := skill_id.replace("_", " ").capitalize()
		for skill in player.call("get_skill_tree"):
			if str(skill.get("id", "")) == skill_id:
				skill_name = str(skill.get("name", skill_name))
				break
		if bool(player.call("learn_skill", skill_id)):
			training_feedback = "SKILL LEARNED — %s. Its effect is now active." % skill_name
			show_message(training_feedback)
			if _count_world_flags_with_prefix("skill_learned_") >= 3:
				unlock_achievement("skill_tree_3")
			reopen_training_after_choice = int(player.get("skill_points")) > 0
		else:
			training_feedback = "That skill is not ready. Check its prerequisite and your available skill points in the Field Journal."
			show_message(training_feedback)
	if choice_id.begins_with("orin_forge_"):
		_craft_orin_forge_weapon(choice_id)
	match choice_id:
		"gullwatch_signal_public", "gullwatch_signal_sheltered":
			if world_flags.has("gullwatch_signal_started") and _gullwatch_signal_evidence_count() >= 3 and not _gullwatch_signal_resolved():
				world_flags.append("gullwatch_signal_resolved")
				world_flags.append(choice_id)
				if choice_id == "gullwatch_signal_public":
					_discover_codex_entry("GULLWATCH'S LAST SIGNAL — A Crossing Restored to the Public Record: Rook read the corrected crossing in the harbor square. The passengers' names remain blank by their choice, but Gullwatch can no longer claim no late ferry landed.")
					_record_quest_event("Gullwatch's Last Signal: the harbor chose to publish the corrected crossing without claiming the passengers' names.")
					show_message("Rook reads the corrected crossing in the harbor square. The altered tally is exposed; the passengers' names stay blank.")
				else:
					_discover_codex_entry("GULLWATCH'S LAST SIGNAL — A Crossing Kept in Trust: Corin and the ferry guild keep the duplicate dispatch. Gullwatch challenges the false tally without exposing the passengers or their route.")
					_record_quest_event("Gullwatch's Last Signal: the ferry guild sheltered the duplicate dispatch and challenged the false tally without exposing the passengers.")
					show_message("Corin seals the duplicate with the ferry guild. The false tally is challenged, but the passengers' blank column and route stay private.")
				if not world_flags.has("gullwatch_signal_reward_granted"):
					world_flags.append("gullwatch_signal_reward_granted")
					var signal_expansion := get_node_or_null("V40OpenWorldExpansion")
					if signal_expansion != null:
						signal_expansion.call("award_coins", 45, "Gullwatch's Last Signal")
					if is_instance_valid(player):
						player.call("grant_experience_once", 100, "gullwatch_signal", "Gullwatch's Last Signal")
				_update_hud()
				_refresh_gullwatch_signal_markers()
		"uncounted_public_record", "uncounted_private_record":
			if side_quest_state == 1 and not world_flags.has("uncounted_choice_made"):
				side_quest_state = 2
				world_flags.append("uncounted_choice_made")
				world_flags.append(choice_id)
				if choice_id == "uncounted_public_record":
					_discover_codex_entry("THE UNCOUNTED — A Public Correction: The memorial now says THEY WERE PEOPLE. No name is claimed; the village leaves room for correction by anyone who remembers.")
					_record_quest_event("The Uncounted: Kael chose a public correction that names the erasure without guessing who was erased.")
					show_message("The memorial carries a public correction: THEY WERE PEOPLE. No uncertain name is carved.")
				else:
					_discover_codex_entry("THE UNCOUNTED — An Account Kept in Trust: Elowen keeps the witness accounts privately. The public memorial records that people were omitted, but does not expose private testimony.")
					_record_quest_event("The Uncounted: Kael entrusted the private accounts to Elowen; the public memorial records the omission without exposing its witnesses.")
					show_message("Elowen seals the witness accounts in her care. The public memorial names the omission, not the people.")
				if not world_flags.has("uncounted_reward_granted"):
					world_flags.append("uncounted_reward_granted")
					world_flags.append("elowen_blessing")
					var uncounted_expansion := get_node_or_null("V40OpenWorldExpansion")
					if uncounted_expansion != null:
						uncounted_expansion.call("award_coins", 25, "Memory-keeper's reward")
					if is_instance_valid(player):
						player.set("armor_defense", mini(4, int(player.get("armor_defense")) + 1))
						player.set("equipped_armor", "Elowen's Ward")
						player.set("health", mini(100, int(player.get("health")) + 25))
				_update_hud()
		"lanterns_public_way", "lanterns_sheltered_way":
			if lantern_quest_state == 1 and not world_flags.has("lantern_choice_made"):
				lantern_quest_state = 2
				world_flags.append("lantern_choice_made")
				world_flags.append(choice_id)
				if not world_flags.has("lanterns_restored"):
					world_flags.append("lanterns_restored")
				if not world_flags.has("lantern_reward_granted"):
					world_flags.append("lantern_reward_granted")
					var lantern_expansion := get_node_or_null("V40OpenWorldExpansion")
					if lantern_expansion != null:
						lantern_expansion.call("award_coins", 20, "Bellkeeper's reward")
					if is_instance_valid(player):
						player.call("grant_catalog_item", "keepsake_03", 1, false)
						player.set("mana", mini(60, int(player.get("mana")) + 15))
						player.set("health", mini(100, int(player.get("health")) + 15))
				_refresh_lantern_states()
				if choice_id == "lanterns_public_way":
					_record_quest_event("Lanterns for the Lost: Kael kept all three lights burning as a public way home; the marks remain uncertain.")
					show_message("The three lamps remain lit along the road. Nessa gives you her mother's kitchen spoon, the Bellkeeper's Token.")
				else:
					_record_quest_event("Lanterns for the Lost: Kael kept the west lamp as a sheltered mark and banked the road and mill lights.")
					show_message("The west lamp remains as a sheltered mark; the road and mill lamps go dark. Nessa gives you her mother's kitchen spoon, the Bellkeeper's Token.")
				_update_hud()
		"vaelor_frostspine_accountability":
			if not world_flags.has("vaelor_frostspine_choice_made"):
				world_flags.append("vaelor_frostspine_choice_made")
				world_flags.append("vaelor_frostspine_accountability")
				_discover_codex_entry("VAELOR AT FROSTSPINE — The Witnesses' Question: Vaelor admits he gave Aldric the winter rationale and understood it would become permission. Aldric wrote the village names; Vaelor knew and did not intervene. Kael refuses to let either man's part erase the other's.")
				_record_quest_event("Kael told Vaelor to answer the witnesses in person. No promise of forgiveness was made.")
			show_message("Vaelor will face the witnesses. His reasons will be heard beside the names, not in their place.")
		"vaelor_frostspine_readings":
			if not world_flags.has("vaelor_frostspine_choice_made"):
				world_flags.append("vaelor_frostspine_choice_made")
				world_flags.append("vaelor_frostspine_readings")
				_discover_codex_entry("THE WINTER READINGS — Frostspine's surviving charts show the ward weakening before the first taking. Vaelor's margin notes a missed night, then asks whether the villages could have endured one unpromised winter. The record proves the danger was real, not that stolen memory was the only answer.")
				_record_quest_event("Vaelor showed Kael the winter readings. The ward was failing; the charts cannot prove the Crown's harvest was necessary.")
			show_message("The winter was real. The readings do not say whose lives the Crown had the right to spend.")
		"mira_trust":
			if not world_flags.has("choice_mira_trust"):
				world_flags.append("choice_mira_trust")
			npc_dispositions["Mira"] = "trusting"
			var mira_trust_actor := get_node_or_null("Mira")
			if is_instance_valid(mira_trust_actor):
				mira_trust_actor.set_meta("disposition", "trusting")
			_discover_codex_entry("Mira — An Unasked Question")
			show_message("Kael chose to trust Mira's warning. She will remember that he did not demand every answer.")
		"mira_doubt":
			if not world_flags.has("choice_mira_doubt"):
				world_flags.append("choice_mira_doubt")
			npc_dispositions["Mira"] = "wary"
			var mira_doubt_actor := get_node_or_null("Mira")
			if is_instance_valid(mira_doubt_actor):
				mira_doubt_actor.set_meta("disposition", "wary")
			_discover_codex_entry("Mira — The Cost of Silence")
			show_message("Kael questioned what Mira was withholding. Her answer was honest, but the distance between them remains.")
		"truth_guarded":
			if not world_flags.has("choice_truth_guarded"):
				world_flags.append("choice_truth_guarded")
			_discover_codex_entry("The First Purge — A Kept Secret")
			show_message("Kael kept the Memory Seal hidden. The truth may need protection before it can survive the world.")
		"truth_exposed":
			if not world_flags.has("choice_truth_exposed"):
				world_flags.append("choice_truth_exposed")
			_discover_codex_entry("The First Purge — A Dangerous Truth")
			show_message("Kael vowed that the Crown's crime would not remain buried. The truth will travel ahead of him.")
		"ledger_consent":
			world_flags.append("greyfen_names_consented")
			_discover_codex_entry("The Drowned Ledger — Names Spoken by Consent")
			show_message("Greyfen will speak each name only when its family agrees. Some names remain private, and the empty spaces are respected.")
		"ledger_public":
			world_flags.append("greyfen_names_public")
			_discover_codex_entry("The Drowned Ledger — The Names in the Square")
			show_message("The corrected ledger is read in the square. The Crown's lie is harder to repeat; the families are easier for its clerks to find.")
		"ledger_sheltered":
			world_flags.append("greyfen_names_sheltered")
			_discover_codex_entry("The Drowned Ledger — Proof Without Names")
			show_message("The names stay with the families. Greyfen publishes proof of the erasure without publishing the people the Crown once targeted.")
		"cinder_pay_families":
			world_flags.append("cinder_debt_paid_first")
			_discover_codex_entry("A Debt in Iron — Wages Before Stone")
			show_message("The families receive the miners' wages first. The lift stays closed until the guild can make it safe.")
		"cinder_repair_lift":
			world_flags.append("cinder_lift_first")
			_discover_codex_entry("A Debt in Iron — A Safe Descent")
			show_message("The lift is shored up before the quarry reopens. The families will wait for wages; the workers will not be sent below a failing chain.")
		"cinder_guild_vote":
			world_flags.append("cinder_guild_vote")
			_discover_codex_entry("A Debt in Iron — The Workers Decide")
			show_message("The miners' guild votes to divide the fund between wages, lift braces, and a reserve the workers control.")
		"watch_signal_ring", "watch_signal_shelter":
			if not world_flags.has("blackpine_watch_resolved"):
				world_flags.append("blackpine_watch_resolved")
				world_flags.append("blackpine_watch_restored")
				watch_quest_state = 2
				if choice_id == "watch_signal_ring":
					world_flags.append("blackpine_watch_rung")
					_v130_play_mechanism_action("Watchpost Signal Rope/BlackpineSignalBeacon_Authored")
					var beacon_light := get_node_or_null("Watchpost Signal Rope/WatchBeaconLight") as OmniLight3D
					if beacon_light != null:
						beacon_light.light_energy = 1.35
					var beacon_lens := get_node_or_null("Watchpost Signal Rope/WatchBeaconLens") as MeshInstance3D
					if beacon_lens != null and beacon_lens.material_override is StandardMaterial3D:
						var lit_material := beacon_lens.material_override as StandardMaterial3D
						lit_material.emission_energy_multiplier = 1.35
					if is_instance_valid(bell_player):
						bell_player.play()
					_discover_codex_entry("THE LAST WATCH — The Signal Carried: Cael and the living families rang once for the lost sentries. He turned the warning toward the open valley road, away from the inhabited pine hollows. The signal is a public accusation against the Crown, and a promise that the valley will answer danger together.")
					objective = "The old beacon has been relit. See what its warning changes in Blackpine."
					show_message("The beacon answers across the valley. The Crown can no longer call the sentries deserters without answering the names spoken beneath their signal.")
				else:
					world_flags.append("blackpine_watch_silent")
					_v130_play_mechanism_action("Watchpost Signal Rope/BlackpineSignalBeacon_Authored", "signal_close")
					var dark_beacon_light := get_node_or_null("Watchpost Signal Rope/WatchBeaconLight") as OmniLight3D
					if dark_beacon_light != null:
						dark_beacon_light.light_energy = 0.0
					var dark_beacon_lens := get_node_or_null("Watchpost Signal Rope/WatchBeaconLens") as MeshInstance3D
					if dark_beacon_lens != null and dark_beacon_lens.material_override is StandardMaterial3D:
						var dark_material := dark_beacon_lens.material_override as StandardMaterial3D
						dark_material.emission_energy_multiplier = 0.0
						dark_material.albedo_color = Color(0.15, 0.11, 0.08)
					_discover_codex_entry("THE LAST WATCH — A Signal Kept: Cael retired the beacon and spoke the sentries' names only among the families who came to hear them. The Crown's version remains on its public rolls. The living forest will not be used to draw danger toward its homes, and the people who chose silence are not asked to become symbols.")
					objective = "The watch names are safe with the families. Sable is keeping the forest path."
					show_message("Cael folds the names into the ledger and closes its cover. No bell calls the Crown back through the forest. The families keep the story in their own voices.")
				_record_quest_event("The Last Watch: the valley chose how the sentries' warning and names would be carried.")
				if not world_flags.has("blackpine_watch_reward_granted"):
					world_flags.append("blackpine_watch_reward_granted")
					if is_instance_valid(player):
						player.call("unlock_armor", "watchkeepers_mantle", false)
						player.call("grant_experience", 170, "The Last Watch")
					var watch_expansion := get_node_or_null("V40OpenWorldExpansion")
					if watch_expansion != null:
						watch_expansion.call("award_coins", 35, "The Last Watch")
				unlock_achievement("last_watch_signal")
		"discipline_vanguard":
			player.call("select_archetype", "Vanguard")
		"discipline_spellweaver":
			player.call("select_archetype", "Spellweaver")
		"discipline_wayfarer":
			player.call("select_archetype", "Wayfarer")
		"discipline_oathkeeper":
			player.call("select_archetype", "Oathkeeper")
		"discipline_rune_knight":
			player.call("select_archetype", "Rune Knight")
		"discipline_veil_dancer":
			player.call("select_archetype", "Veil Dancer")
		"census_expose":
			if not world_flags.has("census_resolved"):
				world_flags.append("census_resolved")
				world_flags.append("census_exposed")
				_discover_codex_entry("The Blank Census — Published Under Witness")
				player.call("unlock_archetype", "Veil Dancer", "You learned to move between the official record and the people it erased.")
				player.call("grant_experience", 180, "the Westreach census case")
				unlock_achievement("census_exposed")
				unlock_achievement("rook_heard")
				objective = "The census is public. Seek Aldric when you are ready to pursue the Crown's origin."
			show_message("Rook reads the names in the harbor square. A few people leave. More stay and begin correcting her list aloud.")
		"census_shelter":
			if not world_flags.has("census_resolved"):
				world_flags.append("census_resolved")
				world_flags.append("census_sheltered")
				_discover_codex_entry("The Blank Census — A Living Archive")
				player.call("unlock_archetype", "Veil Dancer", "You carried the truth through the blind spots in the Crown's record.")
				player.call("grant_experience", 180, "the Westreach census case")
				unlock_achievement("census_sheltered")
				unlock_achievement("rook_heard")
				objective = "The families are safe for now. Seek Aldric when you are ready to pursue the Crown's origin."
			show_message("Rook hides the corrected census in the ferry guild's duplicate manifests. The names survive, beyond the Crown's reach.")
		"marden_council":
			if not world_flags.has("warm_room_resolved"):
				world_flags.append("warm_room_resolved")
				world_flags.append("warm_room_council")
				_discover_codex_entry("The Warm Room — A Door Held Open")
				player.call("unlock_archetype", "Rune Knight", "You turned the refuge's ward into a promise that residents can choose to leave.")
				player.call("grant_experience", 160, "Marden's refuge")
				unlock_achievement("marden_heard")
				objective = "The warm room has become a public refuge. Follow the unanswered census line."
			show_message("Marden gives the key to the residents. They vote to keep the room, repair the latch, and decide together who is welcome.")
		"marden_leave":
			if not world_flags.has("warm_room_resolved"):
				world_flags.append("warm_room_resolved")
				world_flags.append("warm_room_left")
				_discover_codex_entry("The Warm Room — Trust Without a Warden")
				player.call("unlock_archetype", "Rune Knight", "You gave the residents a ward they can dismantle from inside.")
				player.call("grant_experience", 160, "Marden's refuge")
				unlock_achievement("marden_heard")
				objective = "Marden has left the key with the residents. Follow the unanswered census line."
			show_message("Marden leaves his key on the table. Before he goes, he removes the inside bolt. No one asks him to stay.")
		"vesper_keep_private", "vesper_share_refrain":
			if not world_flags.has("vesper_refrain_resolved"):
				world_flags.append("vesper_refrain_resolved")
				if choice_id == "vesper_keep_private":
					world_flags.append("vesper_names_private")
					_discover_codex_entry("A Name Returned Twice — The Unwritten Refrain: Ilyra keeps the recordings sealed. The singers may return to them when they wish; the town keeps a copy of their consent, not their voices.")
					show_message("Ilyra locks the cylinders away. Noll leaves the key beside the spring, where either singer can find it.")
				else:
					world_flags.append("vesper_refrain_shared")
					_discover_codex_entry("A Name Returned Twice — The Refrain at the Spring: The singers approve a public humming version with no words and no names. The melody can be shared without turning either life into evidence.")
					show_message("Noll teaches the refrain without its words. The town takes it up softly; nobody asks who sang it first.")
				player.call("grant_experience",190,"A Name Returned Twice")
				player.call("unlock_armor","saltglass_wayfarer_wrap",false)
				unlock_achievement("vesper_named")
				objective = "The Vesper singers have chosen how their refrain will live. Follow the new song, or return to the First Door."
				_record_quest_event("A Name Returned Twice: the singers chose how their shared refrain may be carried.")
				save_progress_silent()
		"tomas_caller_public", "tomas_caller_private":
			if not world_flags.has("tomas_memory_resolved"):
				world_flags.append("tomas_memory_resolved")
				if choice_id == "tomas_caller_public":
					world_flags.append("tomas_memory_public")
					_discover_codex_entry("THE MILL'S CALLER — A Question Left Open: Tomas and Bram placed 'IVEN?' on the mill stone and invited corrections. The first reply repeats the caller's two notes but gives no name. The inscription is public, explicitly uncertain, and open to the living.")
					show_message("The mill stone reads IVEN? — CORRECT US. The name is a question the village may answer, not a fact Kael can restore.")
				else:
					world_flags.append("tomas_memory_private")
					_discover_codex_entry("THE MILL'S CALLER — The Account Kept Close: Tomas and Bram keep the evidence among the mill workers. The public stone says a worker lived; the possible name stays with those who knew the caller, until they choose otherwise.")
					show_message("The mill workers keep the account private. The stone names a life without claiming the uncertain name.")
				var marker := get_node_or_null("Mill Caller Stone") as Area3D
				if is_instance_valid(marker):
					marker.set_meta("tomas_memory_resolved", true)
				_refresh_tomas_memory_marker()
				npc_dispositions["Tomas"] = "grateful"
				var tomas_actor := get_node_or_null("Tomas") as Area3D
				if is_instance_valid(tomas_actor):
					tomas_actor.set_meta("disposition", "grateful")
				_record_quest_event("The Mill's Caller: the village chose whether to publish an uncertain name or preserve the evidence privately.")
				if is_instance_valid(player):
					player.call("grant_experience", 140, "The Mill's Caller")
					player.call("grant_catalog_item", "waybread_ration", 2, false)
				_update_hud()
		"ending_shared":
			_finish_crown_ending("shared")
		"ending_extinguished":
			_finish_crown_ending("extinguished")
		"ending_crowned":
			_finish_crown_ending("crowned")
	if choice_id in ["ledger_consent", "ledger_public", "ledger_sheltered"]:
		if not world_flags.has("greyfen_ledger_choice_made"):
			_v130_play_mechanism_action("GreyfenSluiceGate_Authored")
		drowned_ledger_state = 2
		world_flags.append("greyfen_ledger_choice_made")
		if not world_flags.has("greyfen_ledger_restored"):
			world_flags.append("greyfen_ledger_restored")
		objective = "Greyfen has chosen how to keep its ledger. Speak with Lysa or inspect the drowned chapel to see what changed."
		_record_quest_event("The Drowned Ledger: Greyfen chose how to preserve the names and proof in its record.")
		if is_instance_valid(player):
			player.call("grant_experience", 140, "The Drowned Ledger")
			player.call("unlock_armor", "reedweaver_mantle", false)
		var greyfen_expansion := get_node_or_null("V40OpenWorldExpansion")
		if greyfen_expansion != null:
			greyfen_expansion.call("award_coins", 25, "Greyfen ledger reward")
	if choice_id in ["cinder_pay_families", "cinder_repair_lift", "cinder_guild_vote"]:
		if not world_flags.has("cinder_debt_choice_made") and (world_flags.has("cinder_lift_first") or world_flags.has("cinder_guild_vote")):
			_v130_play_mechanism_action("CinderwatchQuarryLift_Authored")
		iron_debt_state = 2
		world_flags.append("cinder_debt_choice_made")
		if not world_flags.has("cinderwatch_debt_paid"):
			world_flags.append("cinderwatch_debt_paid")
		objective = "The miners' debt has been settled. Return to Hesta after the last shift; the cold smelter may answer differently now."
		_record_quest_event("A Debt in Iron: Cinderwatch chose how to answer the missing miners' debt.")
		if is_instance_valid(player):
			player.call("grant_catalog_item", "oath_forged_edge", 1, true)
			player.call("equip_weapon", "oath_forged_edge")
			player.call("grant_experience", 150, "A Debt in Iron")
		var cinder_expansion := get_node_or_null("V40OpenWorldExpansion")
		if cinder_expansion != null:
			cinder_expansion.call("award_coins", 30, "Cinderwatch wage reward")
	if not choice_id.begins_with("learn_skill_") and not choice_id.begins_with("discipline_") and not choice_id.begins_with("orin_forge_") and choice_id != "training_close":
		_record_quest_event("Kael made a consequential choice: " + choice_id.replace("_", " ") + ".")
	save_progress_silent()
	dialogue_choice_active = false
	dialogue_choice_layer.visible = false
	if dialogue_choice_restore_tutorial and tutorial_timer > 0.0 and is_instance_valid(tutorial_panel):
		tutorial_panel.visible = true
		_refresh_tutorial_competitors()
	dialogue_choice_restore_tutorial = false
	if choice_id in ["mira_trust", "mira_doubt"] and quest_stage == 1:
		_show_tutorial("following_the_evidence", "FOLLOWING THE EVIDENCE", "Mira's warning points to the old mill. The objective and compass marker update as the story changes. Speak to witnesses, inspect unusual places, and check the Field Journal when you need the thread of the investigation.")
	if is_instance_valid(player):
		player.set_physics_process(true)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if reopen_training_after_choice:
		call_deferred("_begin_aldric_training")

func _build_inventory_panel():
	var canvas := get_node("HUD") as CanvasLayer
	var viewport_size := get_viewport().get_visible_rect().size
	var compact_journal: bool = viewport_size.x < 900.0 or viewport_size.y < 580.0
	var narrow_journal: bool = viewport_size.x < 560.0
	inventory_panel = PanelContainer.new()
	inventory_panel.name = "InventoryPanel"
	inventory_panel.set_anchors_preset(Control.PRESET_CENTER)
	var journal_margin := 10.0 if compact_journal else 24.0
	var journal_width := minf(780.0, maxf(0.0, viewport_size.x - journal_margin * 2.0))
	var journal_height := minf(570.0, maxf(0.0, viewport_size.y - journal_margin * 2.0))
	inventory_panel.position = Vector2(-journal_width * 0.5, -journal_height * 0.5)
	inventory_panel.custom_minimum_size = Vector2(journal_width, journal_height)
	inventory_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.029, 0.031, 0.98)
	style.border_color = Color(0.62, 0.47, 0.28, 0.98)
	style.border_width_left = 3
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 3
	style.set_corner_radius_all(0)
	style.content_margin_left = 8 if narrow_journal else (14 if compact_journal else 30)
	style.content_margin_right = 8 if narrow_journal else (14 if compact_journal else 30)
	style.content_margin_top = 8 if narrow_journal else (12 if compact_journal else 26)
	style.content_margin_bottom = 8 if narrow_journal else (12 if compact_journal else 26)
	inventory_panel.add_theme_stylebox_override("panel", style)
	canvas.add_child(inventory_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4 if narrow_journal else (6 if compact_journal else 12))
	inventory_panel.add_child(column)
	var compendium_heading := HBoxContainer.new()
	compendium_heading.alignment = BoxContainer.ALIGNMENT_CENTER
	compendium_heading.add_theme_constant_override("separation", 10)
	column.add_child(compendium_heading)
	var compendium_sigil := TextureRect.new()
	compendium_sigil.texture = load("res://textures/ui_ashen_sigil.svg") as Texture2D
	compendium_sigil.custom_minimum_size = Vector2(26 if narrow_journal else 32, 24 if narrow_journal else 28)
	compendium_sigil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	compendium_sigil.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	compendium_sigil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	compendium_heading.add_child(compendium_sigil)
	var title := Label.new()
	title.name = "CompendiumTitle"
	title.text = "FIELD COMPENDIUM" if narrow_journal else "THE ASHEN CROWN  /  FIELD COMPENDIUM"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 13 if narrow_journal else (17 if compact_journal else 22))
	title.add_theme_color_override("font_color", Color(0.91, 0.76, 0.48))
	compendium_heading.add_child(title)
	var hint := Label.new()
	hint.name = "CompendiumSubtitle"
	hint.text = "CHARACTER  ·  GEAR  ·  SUPPLIES  ·  CHRONICLES"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 9 if compact_journal else 11)
	hint.add_theme_color_override("font_color", Color(0.68, 0.69, 0.68))
	column.add_child(hint)
	var divider := HSeparator.new()
	divider.modulate = Color(0.78,0.63,0.40,0.82)
	column.add_child(divider)
	inventory_tabs = HBoxContainer.new()
	inventory_tabs.add_theme_constant_override("separation", 2 if narrow_journal else (4 if compact_journal else 8))
	column.add_child(inventory_tabs)
	for page in ["CHARACTER", "EQUIPMENT", "SUPPLIES", "JOURNAL", "CODEX"]:
		var tab := Button.new()
		tab.name = "JournalTab_" + page
		tab.text = _journal_tab_title(page) if narrow_journal else page
		tab.tooltip_text = page.capitalize()
		tab.toggle_mode = true
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.custom_minimum_size.y = 30 if narrow_journal else (34 if compact_journal else 42)
		tab.add_theme_font_size_override("font_size", 10 if narrow_journal else (12 if compact_journal else 14))
		tab.pressed.connect(_set_inventory_page.bind(page))
		inventory_tabs.add_child(tab)
	inventory_tabs_secondary = HBoxContainer.new()
	inventory_tabs_secondary.add_theme_constant_override("separation", 2 if narrow_journal else (4 if compact_journal else 8))
	column.add_child(inventory_tabs_secondary)
	for page in ["SKILLS", "RELICS", "ITEMS", "BESTIARY", "MILESTONES"]:
		var tab := Button.new()
		tab.name = "JournalTab_" + page
		tab.text = _journal_tab_title(page) if narrow_journal else page
		tab.tooltip_text = page.capitalize()
		tab.toggle_mode = true
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.custom_minimum_size.y = 30 if narrow_journal else (32 if compact_journal else 38)
		tab.add_theme_font_size_override("font_size", 10 if narrow_journal else (12 if compact_journal else 14))
		tab.pressed.connect(_set_inventory_page.bind(page))
		inventory_tabs_secondary.add_child(tab)
	var page_rule := HSeparator.new()
	page_rule.modulate = Color(0.72,0.56,0.32,0.76)
	column.add_child(page_rule)
	var details_scroll := ScrollContainer.new()
	details_scroll.name = "CompendiumPageScroll"
	details_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	details_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var details_frame := PanelContainer.new()
	details_frame.name = "CompendiumPageFrame"
	details_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	details_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var details_style := StyleBoxFlat.new()
	details_style.bg_color = Color(0.018, 0.022, 0.025, 0.82)
	details_style.border_color = Color(0.38, 0.42, 0.44, 0.82)
	details_style.border_width_left = 2
	details_style.border_width_top = 1
	details_style.border_width_right = 1
	details_style.border_width_bottom = 2
	details_style.set_corner_radius_all(0)
	details_style.content_margin_left = 10 if compact_journal else 16
	details_style.content_margin_right = 10 if compact_journal else 16
	details_style.content_margin_top = 8 if compact_journal else 12
	details_style.content_margin_bottom = 8 if compact_journal else 12
	details_frame.add_theme_stylebox_override("panel", details_style)
	column.add_child(details_frame)
	details_frame.add_child(details_scroll)
	inventory_details = Label.new()
	inventory_details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inventory_details.custom_minimum_size.y = 90 if narrow_journal else (130 if compact_journal else 210)
	inventory_details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inventory_details.add_theme_font_size_override("font_size", 12 if narrow_journal else (14 if compact_journal else 17))
	inventory_details.add_theme_color_override("font_color", Color(0.94, 0.92, 0.85))
	details_scroll.add_child(inventory_details)
	equipment_panel = PanelContainer.new()
	equipment_panel.name = "EquipmentLoadoutPanel"
	var equipment_style := StyleBoxFlat.new()
	equipment_style.bg_color = Color(0.030, 0.034, 0.036, 0.94)
	equipment_style.border_color = Color(0.72, 0.56, 0.32, 0.88)
	equipment_style.border_width_left = 3
	equipment_style.border_width_top = 1
	equipment_style.border_width_right = 1
	equipment_style.border_width_bottom = 2
	equipment_style.set_corner_radius_all(0)
	equipment_style.content_margin_left = 8 if compact_journal else 12
	equipment_style.content_margin_right = 8 if compact_journal else 12
	equipment_style.content_margin_top = 5 if compact_journal else 8
	equipment_style.content_margin_bottom = 5 if compact_journal else 8
	equipment_panel.add_theme_stylebox_override("panel", equipment_style)
	equipment_panel.visible = false
	column.add_child(equipment_panel)
	equipment_loadout_controls = VBoxContainer.new()
	equipment_loadout_controls.name = "EquipmentLoadoutControls"
	equipment_loadout_controls.add_theme_constant_override("separation", 4 if compact_journal else 6)
	equipment_panel.add_child(equipment_loadout_controls)
	var loadout_heading := Label.new()
	loadout_heading.text = "LOADOUT  ·  OWNED GEAR"
	loadout_heading.add_theme_font_size_override("font_size", 10 if compact_journal else 12)
	loadout_heading.add_theme_color_override("font_color", Color(0.89, 0.72, 0.45))
	equipment_loadout_controls.add_child(loadout_heading)
	var weapon_row := HBoxContainer.new()
	weapon_row.add_theme_constant_override("separation", 8)
	equipment_loadout_controls.add_child(weapon_row)
	var weapon_label := Label.new()
	weapon_label.text = "WEAPON"
	weapon_label.custom_minimum_size.x = 66 if compact_journal else 82
	weapon_row.add_child(weapon_label)
	equipment_weapon_select = OptionButton.new()
	equipment_weapon_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	equipment_weapon_select.item_selected.connect(_update_equipment_button_states)
	weapon_row.add_child(equipment_weapon_select)
	equipment_weapon_button = Button.new()
	equipment_weapon_button.text = "EQUIP"
	equipment_weapon_button.pressed.connect(_equip_selected_weapon)
	weapon_row.add_child(equipment_weapon_button)
	var armor_row := HBoxContainer.new()
	armor_row.add_theme_constant_override("separation", 8)
	equipment_loadout_controls.add_child(armor_row)
	var armor_label := Label.new()
	armor_label.text = "ARMOR"
	armor_label.custom_minimum_size.x = 66 if compact_journal else 82
	armor_row.add_child(armor_label)
	equipment_armor_select = OptionButton.new()
	equipment_armor_select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	equipment_armor_select.item_selected.connect(_update_equipment_button_states)
	armor_row.add_child(equipment_armor_select)
	equipment_armor_button = Button.new()
	equipment_armor_button.text = "EQUIP"
	equipment_armor_button.pressed.connect(_equip_selected_armor)
	armor_row.add_child(equipment_armor_button)
	field_supply_actions = HBoxContainer.new()
	field_supply_actions.name = "FieldSupplyActions"
	field_supply_actions.add_theme_constant_override("separation", 5 if compact_journal else 8)
	field_supply_panel = PanelContainer.new()
	field_supply_panel.name = "FieldSupplyPanel"
	var supply_style := equipment_style.duplicate() as StyleBoxFlat
	supply_style.border_color = Color(0.42, 0.62, 0.70, 0.88)
	field_supply_panel.add_theme_stylebox_override("panel", supply_style)
	field_supply_panel.visible = false
	column.add_child(field_supply_panel)
	field_supply_panel.add_child(field_supply_actions)
	for supply in [["waybread_ration", "WAYBREAD", "WAYBREAD"], ["clean_water_flask", "WATER", "CLEAN WATER"], ["warming_broth", "BROTH", "WARM BROTH"], ["windbreak_wrap", "WIND", "WIND WRAP"]]:
		var item_id := str(supply[0])
		var use_button := Button.new()
		use_button.name = "UseFieldSupply_" + item_id
		use_button.text = "%s  ×0" % str(supply[1] if narrow_journal else supply[2])
		use_button.tooltip_text = str(supply[2])
		use_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		use_button.custom_minimum_size.y = 30 if narrow_journal else (34 if compact_journal else 38)
		use_button.add_theme_font_size_override("font_size", 9 if narrow_journal else (11 if compact_journal else 13))
		use_button.focus_mode = Control.FOCUS_ALL
		use_button.pressed.connect(_use_field_supply.bind(item_id))
		field_supply_actions.add_child(use_button)
		field_supply_buttons[item_id] = use_button
	var accessibility_row := HBoxContainer.new()
	accessibility_row.alignment = BoxContainer.ALIGNMENT_CENTER
	accessibility_row.add_theme_constant_override("separation", 10)
	column.add_child(accessibility_row)
	var subtitle_label := Label.new()
	subtitle_label.text = "SUBTITLES"
	subtitle_label.add_theme_color_override("font_color", Color(0.77, 0.65, 0.43))
	accessibility_row.add_child(subtitle_label)
	var smaller := Button.new()
	smaller.text = "A−"
	smaller.tooltip_text = "Decrease subtitle text size"
	smaller.pressed.connect(_adjust_subtitle_size.bind(-2))
	accessibility_row.add_child(smaller)
	var larger := Button.new()
	larger.text = "A+"
	larger.tooltip_text = "Increase subtitle text size"
	larger.pressed.connect(_adjust_subtitle_size.bind(2))
	accessibility_row.add_child(larger)
	var background_button := Button.new()
	background_button.text = "BG" if narrow_journal else "SUBTITLE BACKGROUND"
	background_button.tooltip_text = "Cycle subtitle background opacity"
	background_button.pressed.connect(_cycle_subtitle_background)
	accessibility_row.add_child(background_button)
	var close_hint := Label.new()
	close_hint.name = "CompendiumFooter"
	close_hint.text = "I / ESC CLOSE  ·  NOTES SAVED WITH YOUR JOURNEY" if narrow_journal else "I  /  ESC  —  CLOSE COMPENDIUM                         FIELD NOTES ARE SAVED WITH YOUR JOURNEY"
	close_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	close_hint.add_theme_color_override("font_color", Color(0.77, 0.65, 0.43))
	column.add_child(close_hint)


func _set_inventory_page(page: String) -> void:
	inventory_page = page
	if is_instance_valid(inventory_details):
		inventory_details.text = _inventory_page_text()
	if is_instance_valid(inventory_tabs):
		for child in inventory_tabs.get_children():
			if child is Button:
				child.button_pressed = child.name == "JournalTab_" + page
	if is_instance_valid(inventory_tabs_secondary):
		for child in inventory_tabs_secondary.get_children():
			if child is Button:
				child.button_pressed = child.name == "JournalTab_" + page
	if is_instance_valid(equipment_loadout_controls):
		equipment_loadout_controls.visible = true
	if is_instance_valid(equipment_panel):
		equipment_panel.visible = page == "EQUIPMENT"
	if is_instance_valid(field_supply_actions):
		field_supply_actions.visible = true
	if is_instance_valid(field_supply_panel):
		field_supply_panel.visible = page == "SUPPLIES"
	if page == "EQUIPMENT":
		_refresh_equipment_choices()
	if page == "SUPPLIES":
		_refresh_field_supply_actions()

func _journal_tab_title(page: String) -> String:
	var short_titles := {
		"CHARACTER": "HERO",
		"EQUIPMENT": "GEAR",
		"SUPPLIES": "SUPPLY",
		"JOURNAL": "QUESTS",
		"CODEX": "CODEX",
		"SKILLS": "SKILL",
		"RELICS": "RELIC",
		"ITEMS": "ITEMS",
		"BESTIARY": "BEASTS",
		"MILESTONES": "RECORD"
	}
	return str(short_titles.get(page, page))

func _refresh_field_supply_actions() -> void:
	if not is_instance_valid(player):
		return
	var counts: Dictionary = player.get("item_stacks")
	var compact_supplies := get_viewport().get_visible_rect().size.x < 560.0
	var supplies := [
		["waybread_ration", "WAYBREAD", "WAYBREAD"],
		["clean_water_flask", "WATER", "CLEAN WATER"],
		["warming_broth", "BROTH", "WARM BROTH"],
		["windbreak_wrap", "WIND", "WIND WRAP"]
	]
	for supply in supplies:
		var item_id := str(supply[0])
		var button := field_supply_buttons.get(item_id) as Button
		if not is_instance_valid(button):
			continue
		var count := int(counts.get(item_id, 0))
		button.text = "%s  ×%d" % [str(supply[1] if compact_supplies else supply[2]), count]
		button.disabled = count <= 0

func _use_field_supply(item_id: String) -> void:
	if is_instance_valid(player):
		player.call("consume_field_supply", item_id)

func _refresh_equipment_choices() -> void:
	if not is_instance_valid(player) or not is_instance_valid(equipment_weapon_select) or not is_instance_valid(equipment_armor_select):
		return
	equipment_weapon_select.clear()
	var weapon_ids: Array = player.call("owned_weapon_ids")
	var equipped_weapon_id := str(player.get("equipped_weapon_id"))
	var selected_weapon := 0
	for weapon_id_value in weapon_ids:
		var weapon_id := str(weapon_id_value)
		var info: Dictionary = player.call("get_weapon_info", weapon_id)
		equipment_weapon_select.add_item(str(info.get("name", weapon_id)))
		var item_index := equipment_weapon_select.item_count - 1
		equipment_weapon_select.set_item_metadata(item_index, weapon_id)
		equipment_weapon_select.set_item_tooltip(item_index, "Damage bonus: +%d\nStyle: %s\n%s" % [int(info.get("bonus", 0)), str(info.get("type", "sword")).capitalize(), str(info.get("lore", "A weapon shaped by the road."))])
		if weapon_id == equipped_weapon_id:
			selected_weapon = item_index
	if equipment_weapon_select.item_count > 0:
		equipment_weapon_select.select(selected_weapon)

	equipment_armor_select.clear()
	var armor_ids: Array = player.call("owned_armor_ids")
	var equipped_armor_id := str(player.get("equipped_armor_id"))
	var selected_armor := 0
	for armor_id_value in armor_ids:
		var armor_id := str(armor_id_value)
		var info: Dictionary = player.call("get_armor_info", armor_id)
		equipment_armor_select.add_item(str(info.get("name", armor_id)))
		var item_index := equipment_armor_select.item_count - 1
		equipment_armor_select.set_item_metadata(item_index, armor_id)
		equipment_armor_select.set_item_tooltip(item_index, "Defense: %d\n%s" % [int(info.get("defense", 0)), str(info.get("perk", "A practical layer for the road."))])
		if armor_id == equipped_armor_id:
			selected_armor = item_index
	if equipment_armor_select.item_count > 0:
		equipment_armor_select.select(selected_armor)
	_update_equipment_button_states()

func _update_equipment_button_states(_selected_index: int = -1) -> void:
	if not is_instance_valid(player):
		return
	if is_instance_valid(equipment_weapon_button) and is_instance_valid(equipment_weapon_select):
		var weapon_already_equipped := equipment_weapon_select.item_count == 0
		if not weapon_already_equipped and equipment_weapon_select.selected >= 0:
			weapon_already_equipped = str(equipment_weapon_select.get_item_metadata(equipment_weapon_select.selected)) == str(player.get("equipped_weapon_id"))
		equipment_weapon_button.disabled = weapon_already_equipped
	if is_instance_valid(equipment_armor_button) and is_instance_valid(equipment_armor_select):
		var armor_already_equipped := equipment_armor_select.item_count == 0
		if not armor_already_equipped and equipment_armor_select.selected >= 0:
			armor_already_equipped = str(equipment_armor_select.get_item_metadata(equipment_armor_select.selected)) == str(player.get("equipped_armor_id"))
		equipment_armor_button.disabled = armor_already_equipped

func _equip_selected_weapon() -> void:
	if not is_instance_valid(player) or equipment_weapon_select.item_count == 0:
		return
	var weapon_id := str(equipment_weapon_select.get_item_metadata(equipment_weapon_select.selected))
	if player.call("equip_weapon", weapon_id):
		show_message("Equipped: " + str(player.get("equipped_weapon")) + ".")
		_set_inventory_page("EQUIPMENT")

func _equip_selected_armor() -> void:
	if not is_instance_valid(player) or equipment_armor_select.item_count == 0:
		return
	var armor_id := str(equipment_armor_select.get_item_metadata(equipment_armor_select.selected))
	if player.call("equip_armor", armor_id):
		show_message("Equipped: " + str(player.get("equipped_armor")) + ".")
		_set_inventory_page("EQUIPMENT")

func _inventory_page_text() -> String:
	if not is_instance_valid(player):
		return "No character record is available."
	var expansion := get_node_or_null("V40OpenWorldExpansion")
	var coins := int(expansion.get("currency")) if expansion != null else 0
	var item_stacks: Dictionary = player.get("item_stacks")
	match inventory_page:
		"EQUIPMENT":
			var weapon_info: Dictionary = player.call("get_weapon_info", str(player.get("equipped_weapon_id")))
			var armor_info: Dictionary = player.call("get_armor_info", str(player.get("equipped_armor_id")))
			var relic_slot_one: Dictionary = player.call("get_relic_info", str(player.get("equipped_relics")[0]))
			var relic_slot_two: Dictionary = player.call("get_relic_info", str(player.get("equipped_relics")[1]))
			var equipment_lines := [
				"ARMAMENT  ·  %s" % str(player.get("equipped_weapon")),
				"Damage: %d  ·  Style: %s  ·  G quick-cycles owned weapons" % [1 + int(player.get("weapon_bonus")), str(weapon_info.get("type", "sword")).capitalize()],
				str(weapon_info.get("lore", "A weapon shaped by the road.")),
				"",
				"ARMOR  ·  %s  ·  DEF %d" % [str(player.get("equipped_armor")), int(player.get("armor_defense"))],
				str(armor_info.get("perk", "A practical layer for the road.")),
				"Choose owned weapons and armor below. Collection never changes your loadout automatically.",
				"",
				"AETHER ATTUNEMENT  ·  %s  ·  C to change" % str(player.call("get_selected_spell_name")),
				"",
				"MEMORY RELICS  ·  Z / X rotate a slot",
				"1  %s  —  %s" % [str(relic_slot_one.get("name", "Empty")), str(relic_slot_one.get("perk", "No effect"))],
				"2  %s  —  %s" % [str(relic_slot_two.get("name", "Empty")), str(relic_slot_two.get("perk", "No effect"))]
			]
			if str(player.get("equipped_armor_id")) == "underfurnace_plate" and player.call("_has_relic", "cinderwatch_coal_eye"):
				equipment_lines.append("\nSET RESONANCE  ·  The Underfurnace Plate and Coal-Eye Bead extend Cinderwake's reach and force.")
			return "\n".join(equipment_lines)
		"SKILLS":
			var skill_lines := ["DISCIPLINE  ·  %s" % str(player.get("archetype")), "AVAILABLE SKILL POINTS  ·  %d" % int(player.get("skill_points")), "Each skill costs one point. Follow its prerequisite chain; learned effects apply while this discipline is active.", ""]
			var skill_catalog: Array = player.call("get_skill_tree")
			for skill in skill_catalog:
				if str(skill.get("class", "")) != str(player.get("archetype")):
					continue
				var learned := bool(player.call("has_skill", str(skill.get("id", ""))))
				var state := "LEARNED"
				if not learned:
					if not bool(skill.get("available", false)):
						var prerequisite_id := str(skill.get("requires", ""))
						var prerequisite_name := prerequisite_id.replace("_", " ").capitalize()
						for prerequisite_skill in skill_catalog:
							if str(prerequisite_skill.get("id", "")) == prerequisite_id:
								prerequisite_name = str(prerequisite_skill.get("name", prerequisite_name))
								break
						state = "REQUIRES  ·  " + prerequisite_name
					elif int(player.get("skill_points")) <= 0:
						state = "READY  ·  NEED 1 SKILL POINT"
					else:
						state = "READY TO LEARN  ·  1 SKILL POINT"
				var branch := str(skill.get("branch", "Discipline"))
				var tier := int(skill.get("tier", 1))
				skill_lines.append("%s  ·  %s\n%s  /  TIER %d\n%s" % [state, str(skill.get("name", "Skill")), branch.to_upper(), tier, str(skill.get("description", "A practiced discipline."))])
			skill_lines.append("\nSpeak with Aldric to learn a ready skill or change to a discipline you have unlocked. Level gains and major story witnesses award skill points.")
			return "\n".join(skill_lines)
		"RELICS":
			var relic_lines := ["MEMORY RELICS  ·  TWO CARRY SLOTS", "Slot 1: %s" % str(player.call("get_relic_info", str(player.get("equipped_relics")[0])).get("name", "Empty")), "Slot 2: %s" % str(player.call("get_relic_info", str(player.get("equipped_relics")[1])).get("name", "Empty")), ""]
			var owned_relics: Array = player.call("get_owned_relic_ids")
			if owned_relics.is_empty():
				relic_lines.append("No memory relics have been recovered. Echo shrines preserve one unique relic each.")
			else:
				for relic_id in owned_relics:
					var relic_info: Dictionary = player.call("get_relic_info", str(relic_id))
					relic_lines.append("%s\n%s" % [str(relic_info.get("name", relic_id)), str(relic_info.get("perk", relic_info.get("effect", "A small fragment of remembered power.")))])
				relic_lines.append("\nPress Z or X to cycle the corresponding slot.")
			return "\n".join(relic_lines)
		"ITEMS":
			var owned_items: Array = player.call("get_owned_catalog_items")
			var item_lines := ["FIELD INVENTORY  ·  %d / %d CATALOG ENTRIES" % [owned_items.size(), int(player.call("get_catalog_size"))], ""]
			if owned_items.is_empty():
				item_lines.append("The field inventory is empty. Explore, hunt, complete stories and search old places.")
			else:
				owned_items.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return str(a.get("name", "")) < str(b.get("name", "")))
				for index in range(mini(24, owned_items.size())):
					var item: Dictionary = owned_items[index]
					var stack_count := int(player.get("item_stacks").get(str(item.get("id", "")), 0))
					item_lines.append("%s  ·  %s%s" % [str(item.get("name", "Item")), str(item.get("rarity", "Common")), "  ×%d" % stack_count if stack_count > 0 else ""])
				if owned_items.size() > 24:
					item_lines.append("\n…and %d more recorded discoveries." % (owned_items.size() - 24))
			item_lines.append("\nEach discovery is recorded in the Chronicle and saved with this journey.")
			return "\n".join(item_lines)
		"BESTIARY":
			var bestiary_lines := ["FIELD BESTIARY  ·  THREATS & WILDLIFE", "", "REGIONAL THREATS"]
			var seen_count := 0
			for entry in encounter_catalog:
				var seen := world_flags.has("bestiary_seen_" + str(entry.get("id", "")))
				if seen:
					seen_count += 1
					var defeated := defeated_enemies.has(str(entry.get("name", "")))
					bestiary_lines.append("%s  ·  %s  ·  %s" % [str(entry.get("name", "Threat")), str(entry.get("profile", "unknown")).replace("_", " "), "DEFEATED" if defeated else "SIGHTED"])
			bestiary_lines.append("\nEncounter entries discovered: %d / %d. Only a handful of nearby enemies are active at once." % [seen_count, encounter_catalog.size()])
			var fauna_seen_count := 0
			var fauna_lines: Array[String] = []
			for entry in fauna_catalog:
				var fauna_id := str(entry.get("id", ""))
				if fauna_id.is_empty() or not world_flags.has("bestiary_fauna_seen_" + fauna_id):
					continue
				fauna_seen_count += 1
				var temperament := str(entry.get("temperament", _fauna_temperament(entry)))
				var temperament_note: String = str({
					"passive":"FLEES",
					"defensive":"WARNS / DEFENDS",
					"aggressive":"ATTACKS ON SIGHT",
					"protected":"STORY-PROTECTED"
				}.get(temperament, "UNKNOWN"))
				var hunt_status := "HUNTED" if world_flags.has("fauna_hunted_" + fauna_id) else "FIELD SIGN RECORDED"
				fauna_lines.append("%s  ·  %s  ·  %s  ·  %s" % [str(entry.get("name", "Wildlife")), str(entry.get("region", "UNKNOWN REGION")), str(temperament_note), hunt_status])
			bestiary_lines.append("\nREGIONAL WILDLIFE  ·  %d / %d species recorded" % [fauna_seen_count, fauna_catalog.size()])
			for index in range(mini(fauna_lines.size(), 24)):
				bestiary_lines.append(fauna_lines[index])
			if fauna_lines.size() > 24:
				bestiary_lines.append("…and %d more entries recorded." % (fauna_lines.size() - 24))
			if fauna_seen_count < fauna_catalog.size():
				bestiary_lines.append("\nApproach a regional animal to record its field sign; hunting is optional.")
			return "\n".join(bestiary_lines)
		"MILESTONES":
			var milestone_lines := ["CHRONICLE MILESTONES", ""]
			var earned_count := 0
			for achievement in achievements:
				var achieved := world_flags.has("achievement_" + str(achievement.get("id", "")))
				if achieved:
					earned_count += 1
				milestone_lines.append("%s  %s\n%s" % ["✦" if achieved else "◇", str(achievement.get("name", "Milestone")), str(achievement.get("desc", ""))])
			milestone_lines.insert(1, "%d / %d earned" % [earned_count, achievements.size()])
			return "\n".join(milestone_lines)
		"SUPPLIES":
			return "FIELD SUPPLIES\n\nPROVISIONS  ·  %d%%\nEXPOSURE  ·  %d%%  ·  %s PRESSURE\n\nROADKEEPER'S WAYBREAD  ·  %d\nSEALED SPRING FLASK  ·  %d\nHEARTHSIDE BROTH  ·  %d\nOILED WINDBREAK WRAP  ·  %d\n\nHEALTH POTIONS  ·  %02d\nAETHER VIALS  ·  %02d\nPURSE  ·  %d COIN\n\nUse a field supply below. Provisions and Exposure ease down slowly during outdoor travel. Empty meters only slow stamina and Aether recovery; they never drain health." % [roundi(float(player.get("provisions"))), roundi(float(player.get("exposure"))), str(survival_pressure_mode).to_upper(), int(item_stacks.get("waybread_ration", 0)), int(item_stacks.get("clean_water_flask", 0)), int(item_stacks.get("warming_broth", 0)), int(item_stacks.get("windbreak_wrap", 0)), int(player.get("health_potions")), int(player.get("mana_vials")), coins]
		"CODEX":
			var entries := [
				"THE ASHEN VALE — An island kingdom whose old roads converge on the buried Crown.",
				"AETHER — The living current beneath stone, memory and breath. Spellcraft shapes it; it is not without cost."
			]
			if quest_stage >= 1 or world_flags.has("mira_spoken"):
				entries.append("MIRA — Keeper of the village well. She remembers the names the ash tried to erase.")
			if memory_fragments > 0:
				entries.append("THE UNCOUNTED — %d distinct local account(s) recorded. The evidence does not establish a missing person's name." % _uncounted_evidence_count())
			if side_quest_state > 0:
				entries.append("THE UNCOUNTED — A local account of lives omitted from the kingdom's official rolls.")
			if lantern_quest_state > 0:
				entries.append("LANTERNS FOR THE LOST — Lights raised for travellers who never returned from the old road.")
			if drowned_ledger_state > 0:
				entries.append("THE DROWNED LEDGER — Names and debts preserved in Greyfen's flooded archive.")
			if iron_debt_state > 0:
				entries.append("A DEBT IN IRON — Cinderwatch's quarry tallies reveal the price of the Crown's old works.")
			if watch_quest_state > 0:
				entries.append("THE LAST WATCH — The Blackpine watchposts were built to observe something beyond the tree line.")
			if buried_chime_state > 0:
				entries.append("A BELL WITHOUT A HAND — A dusk chime whose missing clapper is tied to the village's buried history.")
			var saved_records := codex_entries.duplicate()
			if not saved_records.is_empty():
				entries.append("FIELD RECORDS")
				entries.append_array(saved_records)
			return "FIELD CODEX  /  DISCOVERED LORE\n\n" + "\n\n".join(entries) + "\n\nUndiscovered names remain absent until the world gives you reason to know them."
		"JOURNAL":
			var side_notes := []
			if world_flags.has("thatchmere_parish_started") or (is_instance_valid(thatchmere_corridor) and int(thatchmere_corridor.get("arc_stage")) > 0):
				var parish_status := "Complete — record held by the households"
				if world_flags.has("thatchmere_parish_choice=public"):
					parish_status = "Complete — public roster and corrected date posted"
				elif world_flags.has("thatchmere_parish_choice=anonymous"):
					parish_status = "Complete — anonymous ferry record published"
				elif not world_flags.has("thatchmere_parish_choice=community"):
					parish_status = "Choose the road record" if world_flags.has("thatchmere_route_signal_set") else ("Restore the return signal" if world_flags.has("thatchmere_testimony_sella") else "Compare the ledger, lintel and ferrymaster's account")
				side_notes.append("The Parish Road — " + parish_status)
			if world_flags.has("gullwatch_signal_started"):
				var signal_status := "Compare three records (%d/3)" % _gullwatch_signal_evidence_count()
				if _gullwatch_signal_resolved():
					signal_status = "Complete — public crossing" if world_flags.has("gullwatch_signal_public") else "Complete — crossing held in trust"
				elif _gullwatch_signal_evidence_count() >= 3:
					signal_status = "Choose how Gullwatch preserves the crossing"
				side_notes.append("Gullwatch's Last Signal — " + signal_status)
				if not _gullwatch_signal_resolved():
					var signal_evidence_notes: Array[String] = []
					for evidence_id in ["drum", "tide", "stub"]:
						var evidence_name := str({"drum":"service slate", "tide":"western tide gauge", "stub":"ferry dispatch"}[evidence_id])
						signal_evidence_notes.append(("✓ " if world_flags.has("gullwatch_signal_evidence_" + evidence_id) else "○ ") + evidence_name)
					side_notes.append("  Gullwatch traces  ·  " + "  /  ".join(signal_evidence_notes))
				elif world_flags.has("gullwatch_signal_public"):
					side_notes.append("  Rook corrected the public tally; passenger names remain blank.")
				elif world_flags.has("gullwatch_signal_sheltered"):
					side_notes.append("  Ferry guild holds the duplicate; route and passengers remain private.")
				else:
					side_notes.append("  The crossing is recorded; its local aftermath is not known.")
			if world_flags.has("tavin_ferry_started"):
				var ferry_status := "Reach Gullwatch's western landing; hear the crew and clerk; read the manifest"
				if world_flags.has("tavin_ferry_resolved"):
					if world_flags.has("tavin_ferry_sealed"):
						ferry_status = "Complete — verified copy sealed with Rook"
					elif world_flags.has("tavin_ferry_false_tally"):
						ferry_status = "Complete — false cargo tally; crew license at risk"
					else:
						ferry_status = "Complete — altered manifest challenged publicly"
				elif world_flags.has("tavin_ferry_manifest_read") and world_flags.has("tavin_ferry_heard_corin") and world_flags.has("tavin_ferry_heard_maraen"):
					ferry_status = "Choose how Gullwatch protects the crossing"
				else:
					var ferry_evidence: Array[String] = [
						("✓" if world_flags.has("tavin_ferry_manifest_read") else "○") + " manifest",
						("✓" if world_flags.has("tavin_ferry_heard_corin") else "○") + " crew account",
						("✓" if world_flags.has("tavin_ferry_heard_maraen") else "○") + " clerk account"
					]
					ferry_status = "Investigate the crossing — " + " / ".join(ferry_evidence)
				side_notes.append("Tavin — No Passenger List — " + ferry_status)
				if world_flags.has("tavin_ferry_resolved"):
					side_notes.append("  Passenger column remains blank; no survivor names were added.")
			if world_flags.has("tavin_name_hand_started"):
				var finale_status := "Compare the Greyfen docket, Gullwatch crossing and Warm Room decision"
				if world_flags.has("tavin_name_hand_resolved"):
					if world_flags.has("tavin_name_hand_family"):
						finale_status = "Complete — families keep their own copies"
					elif world_flags.has("tavin_name_hand_harbor"):
						finale_status = "Complete — harbor method; survivors choose names in person"
					else:
						finale_status = "Complete — method distributed along family-held routes"
				elif world_flags.has("tavin_watermark_read") and world_flags.has("tavin_ferry_resolved") and world_flags.has("tavin_warm_resolved"):
					finale_status = "Choose record custody; each survivor decides about their own name"
				side_notes.append("Tavin — The Name in His Hand — " + finale_status)
				if world_flags.has("tavin_name_hand_resolved"):
					side_notes.append("  Explicit refusal stays private; silence and proxy are not consent.")
			var testimony_count := 0
			for region_id in ["greyfen_silt_cathedral", "cinderwatch_underfurnace", "blackpine_root_hollow", "highcrown_starless_vault", "westreach_gull_king_grave", "sunmere_buried_granary", "southwatch_salt_grotto"]:
				if world_flags.has("regional_testimony_shared_" + region_id):
					testimony_count += 1
			side_notes.append("REGIONAL TESTIMONIES  •  %d / 7 shared with survivors" % testimony_count)
			var main_state := "Not yet begun" if quest_stage == 0 else ("Chapter I complete" if quest_stage >= 4 else "In progress")
			var main_lines := "CHAPTER I — NAMES IN THE ASH\n%s\n\nCURRENT OBJECTIVE\n%s" % [main_state, objective]
			var recent_events: Array[String] = []
			for event_index in range(maxi(0, quest_history.size() - 3), quest_history.size()):
				recent_events.append(quest_history[event_index])
			var recent_recap := "\n".join(recent_events) if not recent_events.is_empty() else "No earlier events recorded yet."
			var full_chronicle := "\n".join(quest_history) if not quest_history.is_empty() else "No major events recorded yet."
			var chapter_archive := "\n\nPREVIOUSLY · RECENT EVENTS\n%s\n\nFULL CHRONICLE\n%s" % [recent_recap, full_chronicle]
			if side_quest_state > 0:
				var uncounted_status := "Investigate the three accounts"
				if side_quest_state == 2:
					uncounted_status = "Complete — public record" if world_flags.has("uncounted_public_record") else ("Complete — private account" if world_flags.has("uncounted_private_record") else "Complete — legacy Chronicle")
				elif _uncounted_evidence_count() >= 3:
					uncounted_status = "Choose how the account should be kept"
				side_notes.append("The Uncounted — %s (%d/3 accounts)" % [uncounted_status, _uncounted_evidence_count()])
			if lantern_quest_state > 0: side_notes.append("Lanterns for the Lost — %s" % ("In progress" if lantern_quest_state == 1 else "Complete"))
			if drowned_ledger_state > 0:
				var family_count := int(world_flags.has("greyfen_heard_pella")) + int(world_flags.has("greyfen_heard_old_fen"))
				var ledger_status := "Complete" if drowned_ledger_state == 2 else ("Return to Lysa" if family_count >= 2 else ("Hear both families" if ledger_pages >= 3 else "Recover pages"))
				side_notes.append("The Drowned Ledger — %s (%d/3 pages, %d/2 families heard)" % [ledger_status, ledger_pages, family_count])
			if iron_debt_state > 0:
				var cinder_witness_count := int(world_flags.has("cinder_heard_hesta")) + int(world_flags.has("cinder_heard_dain"))
				var debt_status := "Complete" if iron_debt_state == 2 else ("Return to Orin" if cinder_witness_count >= 2 else ("Hear witnesses" if iron_tallies >= 3 else "Recover tallies"))
				side_notes.append("A Debt in Iron — %s (%d/3 tallies, %d/2 witnesses heard)" % [debt_status, iron_tallies, cinder_witness_count])
			if watch_quest_state > 0:
				var watch_evidence := int(world_flags.has("blackpine_rope_examined")) + int(world_flags.has("blackpine_ledger_examined")) + int(world_flags.has("blackpine_sable_testimony"))
				var watch_status := "Investigate the order"
				if watch_quest_state == 2:
					watch_status = "Complete — warning carried to the valley" if world_flags.has("blackpine_watch_rung") else ("Complete — names kept with families" if world_flags.has("blackpine_watch_silent") else "Complete — legacy signal")
				elif watch_relics >= 3 and watch_evidence >= 3:
					watch_status = "Choose how the warning is carried"
				side_notes.append("The Last Watch — %s (%d/3 sigils, %d/3 accounts)" % [watch_status, watch_relics, watch_evidence])
				var watch_traces: Array[String] = []
				for watch_trace in [
					["watch_sigil_post", "fallen-post sigil"],
					["watch_sigil_roots", "root-hollow sigil"],
					["watch_sigil_bell", "bell-tree sigil"],
					["blackpine_rope_examined", "cut signal rope"],
					["blackpine_ledger_examined", "crossed-out ledger"],
					["blackpine_sable_testimony", "Sable's track account"]
				]:
					watch_traces.append(("✓ " if world_flags.has(str(watch_trace[0])) else "○ ") + str(watch_trace[1]))
				side_notes.append("  Watch evidence  ·  " + "  /  ".join(watch_traces))
			if buried_chime_state > 0:
				var bell_progress := "Seeking the dusk tone"
				if buried_chime_state == 2:
					bell_progress = "Recover the heirloom" if world_flags.has("cellar_rite_complete") else ("Restore the hearth, bell, and blank-name rite" if world_flags.has("cellar_open") else "Enter the opened cellar")
				elif buried_chime_state == 3:
					bell_progress = "Complete"
				side_notes.append("A Bell Without a Hand — " + bell_progress)
			if world_flags.has("tomas_memory_started"):
				var caller_status := "Read mill traces (%d/3)" % _tomas_memory_clue_count()
				if _tomas_memory_clue_count() >= 3 and not world_flags.has("tomas_bram_witness"):
					caller_status = "Hear Bram's account"
				elif _tomas_memory_clue_count() >= 3 and not world_flags.has("tomas_memory_resolved"):
					caller_status = "Return to Tomas and choose what the mill should remember"
				elif world_flags.has("tomas_memory_public"):
					caller_status = "Complete — public question left open to correction"
				elif world_flags.has("tomas_memory_private"):
					caller_status = "Complete — account kept with the workers"
				side_notes.append("The Mill's Caller — " + caller_status)
			var regional_state := "\n".join(side_notes) if not side_notes.is_empty() else "No regional stories discovered."
			return "%s\n\nREGIONAL STORIES\n%s%s\n\nFIELD NOTE\nThe journal records only events witnessed or earned. Unstarted chapters remain rumours, not completed adventures." % [main_lines, regional_state, chapter_archive]
		_:
			return "CHARACTER RECORD  ·  LEVEL %02d\n\nEXPERIENCE  %d / %d\nSKILL POINTS  %d  ·  ATTRIBUTE POINTS  %d\n\nVITALITY          %3d / %d\nAETHER             %3d / %d\nSTAMINA           %3d / 100\n\nDISCIPLINE  %s\nARMAMENT  %s\nARMOR  %s\n\nCOIN PURSE       %d\n\nATTUNEMENT  %s\n\nThe Ashen Vale remembers the choices you make." % [int(player.get("player_level")), int(player.get("experience")), int(player.call("get_xp_to_next")), int(player.get("skill_points")), int(player.get("attribute_points")), int(player.get("health")), int(player.call("get_max_health")), int(player.get("mana")), int(player.call("get_max_mana")), int(player.get("stamina")), str(player.get("archetype")), str(player.get("equipped_weapon")), str(player.get("equipped_armor")), coins, str(player.call("get_selected_spell_name"))]


func _adjust_subtitle_size(amount: int) -> void:
	subtitle_font_size = clampi(subtitle_font_size + amount, 14, 28)
	if is_instance_valid(message):
		message.add_theme_font_size_override("font_size", subtitle_font_size)
	if is_instance_valid(inventory_details):
		inventory_details.text = _inventory_page_text()
	save_progress_silent()

func _cycle_subtitle_background() -> void:
	if subtitle_background_alpha >= 0.95:
		subtitle_background_alpha = 0.55
	elif subtitle_background_alpha <= 0.60:
		subtitle_background_alpha = 0.35
	else:
		subtitle_background_alpha = 0.96
	if is_instance_valid(message):
		var style := message.get_theme_stylebox("normal") as StyleBoxFlat
		if style != null:
			style = style.duplicate() as StyleBoxFlat
			style.bg_color.a = subtitle_background_alpha
			message.add_theme_stylebox_override("normal", style)
	save_progress_silent()

func _discover_codex_entry(entry: String) -> void:
	if entry.strip_edges().is_empty() or codex_entries.has(entry):
		return
	codex_entries.append(entry)
	if codex_entries.size() > 48:
		codex_entries.pop_front()
	save_progress_silent()

func _record_quest_event(entry: String) -> void:
	if entry.strip_edges().is_empty() or quest_history.has(entry):
		return
	quest_history.append(entry)
	_discover_codex_entry("CHRONICLE — " + entry)
	if quest_history.size() > 24:
		quest_history.pop_front()
	save_progress_silent()

func toggle_inventory():
	if not is_instance_valid(inventory_panel):
		return
	var open_inventory := not inventory_panel.visible
	inventory_panel.visible = open_inventory
	if open_inventory:
		_set_inventory_page(inventory_page)
		inventory_panel.modulate.a = 0.0
		var reveal := create_tween()
		reveal.tween_property(inventory_panel, "modulate:a", 1.0, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_update_hud()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		inventory_panel.modulate.a = 1.0
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _make_hud_bar(caption: String, tint: Color, parent: VBoxContainer) -> ProgressBar:
	var compact_bar := get_viewport().get_visible_rect().size.x < 1150.0 or get_viewport().get_visible_rect().size.y < 650.0
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5 if compact_bar else 8)
	parent.add_child(row)
	var label := Label.new()
	label.text = caption
	label.custom_minimum_size.x = 66 if compact_bar else 82
	label.add_theme_font_size_override("font_size", 10 if compact_bar else 12)
	label.add_theme_color_override("font_color", Color(0.89, 0.88, 0.82))
	row.add_child(label)
	var bar := ProgressBar.new()
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.custom_minimum_size.y = 18 if compact_bar else 20
	bar.show_percentage = true
	bar.add_theme_font_size_override("font_size", 9 if compact_bar else 10)
	bar.add_theme_color_override("font_color", Color(1.0, 0.97, 0.88))
	bar.add_theme_color_override("font_outline_color", Color(0.015, 0.018, 0.02, 0.95))
	bar.add_theme_constant_override("outline_size", 2)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.018, 0.022, 0.026, 1.0)
	bg.border_color = Color(0.44, 0.39, 0.30, 0.95)
	bg.set_border_width_all(1)
	bg.set_corner_radius_all(0)
	bar.add_theme_stylebox_override("background", bg)
	var fill := StyleBoxFlat.new()
	fill.bg_color = tint
	fill.set_corner_radius_all(0)
	bar.add_theme_stylebox_override("fill", fill)
	row.add_child(bar)
	return bar

func _process(delta):
	if hud_layout_pending and is_instance_valid(location_plate) and location_plate.is_visible_in_tree():
		location_plate.size.y = 250.0 if is_instance_valid(achievement_toast_panel) and achievement_toast_panel.visible else 190.0
		hud_layout_pending = false
	ambience_crossfade_remaining = maxf(0.0, ambience_crossfade_remaining - delta)
	if tutorial_timer > 0.0 and not dialogue_choice_active:
		tutorial_timer = maxf(0.0, tutorial_timer - delta)
		if tutorial_timer <= 0.0 and is_instance_valid(tutorial_panel):
			tutorial_panel.visible = false
			_refresh_tutorial_competitors()
	time_of_day = fmod(time_of_day + delta * 0.0015, 1.0)
	_advance_weather(delta)
	_animate_player(delta)
	# Recover from an invalid spawn or a missed terrain collision rather than
	# leaving the player trapped below the world with no way to move.
	if is_instance_valid(player) and player.global_position.y < -8.0 and not _player_is_in_authored_sublevel():
		var recovery := Vector3(0.0, maxf(_terrain_height(0.0, 15.0), 0.0) + 0.35, 15.0)
		player.global_position = recovery
		player.velocity = Vector3.ZERO
		show_message("The road steadies beneath your feet.")
	_animate_world_characters(delta)
	_animate_settlement_signs(delta)
	_update_ambient_ecology(delta)
	_animate_echo_shrines(delta)
	_refresh_crownscar_gate()
	_update_regional_encounter_population(delta)
	_update_footstep_audio(delta)
	hud_update_timer += delta
	if hud_update_timer >= 0.12:
		hud_update_timer = 0.0
		if is_instance_valid(health_bar):
			_update_hud()
		_update_daylight()
		_update_region_music()
		_update_regional_haze(delta * 8.0)

func _player_is_in_authored_sublevel() -> bool:
	if not is_instance_valid(player):
		return false
	var expansion := get_node_or_null("V40OpenWorldExpansion")
	if expansion != null and str(expansion.get("current_interior")) != "":
		return true
	var gate_names := [
		"The Silt Cathedral", "The Underfurnace Gate", "Root Choir Hollow",
		"The Starless Vault", "Gull King's Grave", "The Buried Granary",
		"The Salt Mother's Grotto"
	]
	for gate_name in gate_names:
		var gate := get_node_or_null(NodePath(gate_name)) as Area3D
		if gate == null:
			continue
		var root := get_node_or_null(NodePath(str(gate.get_meta("dungeon_root", "")))) as Node3D
		if root == null:
			continue
		var local_position := root.to_local(player.global_position)
		if absf(local_position.x) <= 27.0 and local_position.y >= -3.0 and local_position.y <= 9.0 and local_position.z >= -4.0 and local_position.z <= 54.0:
			return true
	return false


func _animate_echo_shrines(delta: float) -> void:
	var clock := float(Time.get_ticks_msec()) * 0.001
	echo_shrine_refresh_timer -= delta
	if echo_shrine_refresh_timer <= 0.0:
		echo_shrine_refresh_timer = 0.25
		echo_shrine_visuals.clear()
		for candidate in get_tree().get_nodes_in_group("echo_shrine_visuals"):
			if candidate is Node3D:
				echo_shrine_visuals.append(candidate as Node3D)
	for visual in echo_shrine_visuals:
		if not is_instance_valid(visual):
			continue
		visual.rotation.y += delta * 0.42
		visual.position.y = 1.63 + sin(clock * 1.7 + float(visual.get_instance_id() % 17)) * 0.09

func _update_regional_haze(delta: float) -> void:
	if not is_instance_valid(player) or not is_instance_valid(world_environment) or world_environment.environment == null:
		return
	var p: Vector3 = player.global_position
	var region := "valdris"
	var target_density := 0.0018
	var target_color := Color(0.40, 0.37, 0.32)
	if p.x > 100.0 and p.x < 250.0 and p.z < -400.0:
		region = "vesper"
		target_density = 0.0015
		target_color = Color(0.46,0.59,0.60)
	elif p.z < -185.0:
		region = "high_crown"
		target_density = 0.0026
		target_color = Color(0.36, 0.40, 0.48)
	elif p.x < -245.0:
		region = "westreach"
		target_density = 0.0023
		target_color = Color(0.38, 0.43, 0.47)
	elif p.x > 245.0 and p.z < 105.0:
		region = "sunmere"
		target_density = 0.0014
		target_color = Color(0.53, 0.43, 0.32)
	elif p.z > 185.0:
		region = "southwatch"
		target_density = 0.0025
		target_color = Color(0.35, 0.43, 0.47)
	elif p.x < -55.0 and p.z > -65.0 and p.z < 85.0:
		region = "greyfen"
		target_density = 0.0031
		target_color = Color(0.31, 0.39, 0.38)
	elif absf(p.x) < 70.0 and p.z < -50.0:
		region = "blackpine"
		target_density = 0.0029
		target_color = Color(0.29, 0.37, 0.34)
	elif p.x > 90.0 and p.z > -100.0 and p.z < 115.0:
		region = "cinderwatch"
		target_density = 0.0021
		target_color = Color(0.47, 0.32, 0.27)
	current_haze_region = region
	var environment := world_environment.environment
	var blend := clampf(delta * 0.32, 0.0, 1.0)
	environment.fog_density = lerpf(environment.fog_density, target_density, blend)
	environment.fog_light_color = environment.fog_light_color.lerp(target_color, blend)

func _update_footstep_audio(delta: float) -> void:
	if not is_instance_valid(player) or not is_instance_valid(footstep_player):
		return
	footstep_timer = maxf(0.0, footstep_timer - delta)
	var planar_speed := Vector2(player.velocity.x, player.velocity.z).length()
	if player.is_on_floor() and planar_speed > 1.4 and footstep_timer <= 0.0:
		if footstep_player.playing:
			footstep_player.stop()
		footstep_player.pitch_scale = randf_range(0.91, 1.08)
		footstep_player.play()
		footstep_timer = 0.29 if planar_speed > 6.0 else (0.39 if planar_speed > 3.2 else 0.52)

func _animate_world_characters(delta: float) -> void:
	character_anim_clock += delta
	character_animation_refresh_timer -= delta
	var player_position := player.global_position if is_instance_valid(player) else Vector3.ZERO
	var player_moved_far := Vector2(player_position.x - character_animation_sort_origin.x, player_position.z - character_animation_sort_origin.z).length_squared() >= 64.0
	if character_animation_refresh_timer <= 0.0 or player_moved_far:
		character_animation_refresh_timer = CHARACTER_ANIMATION_REFRESH_INTERVAL
		character_animation_sort_origin = player_position
		for rig_index in range(character_rigs.size() - 1, -1, -1):
			if not is_instance_valid(character_rigs[rig_index]):
				character_rigs.remove_at(rig_index)
		character_rigs.sort_custom(func(a: Node3D, b: Node3D) -> bool:
			return a.global_position.distance_squared_to(player_position) < b.global_position.distance_squared_to(player_position)
		)
		active_character_rigs.clear()
		for rig in character_rigs:
			if not is_instance_valid(rig):
				continue
			if rig.global_position.distance_squared_to(player_position) > CHARACTER_ANIMATION_RADIUS_SQUARED:
				break
			active_character_rigs.append(rig)
			if active_character_rigs.size() >= CHARACTER_ANIMATION_ACTIVE_CAP:
				break
	var blend := minf(1.0, delta * 4.5)
	for rig in active_character_rigs:
		if not is_instance_valid(rig):
			continue
		var animation_parts: Dictionary = rig.get_meta("animation_parts", {})
		var phase := character_anim_clock * 1.7 + float(rig.get_meta("idle_seed", 0.0))
		var hostile := bool(rig.get_parent().get_meta("hostile", false)) if rig.get_parent() != null else false
		var parent_actor := rig.get_parent() as Node
		var winding_up := bool(parent_actor.get_meta("attack_winding_up", false)) if parent_actor != null else false
		var is_boss := bool(parent_actor.get_meta("boss", false)) if parent_actor != null else false
		var idle_breath := sin(phase) * (0.018 if not hostile else 0.028)
		rig.position.y = lerpf(rig.position.y, idle_breath, blend)
		# Secondary motion is kept on axes not owned by the walk-cycle clips:
		# a quiet chest rise, small head settle and relaxed wrist/shoulder sway.
		var torso := animation_parts.get("torso") as Node3D
		if torso != null:
			var breath_scale := 1.0 + sin(phase) * 0.008
			torso.scale.y = lerpf(torso.scale.y, breath_scale, blend)
		var head := animation_parts.get("head") as Node3D
		if head != null:
			var head_nod := sin(phase * 0.53 + 0.7) * (0.018 if not hostile else 0.035)
			head.rotation.x = lerpf(head.rotation.x, head_nod, blend)
		var left_arm := animation_parts.get("arm_left") as Node3D
		var right_arm := animation_parts.get("arm_right") as Node3D
		if left_arm != null:
			left_arm.rotation.z = lerpf(left_arm.rotation.z, sin(phase * 0.7) * 0.025, blend)
		if right_arm != null:
			right_arm.rotation.z = lerpf(right_arm.rotation.z, -sin(phase * 0.7) * 0.025, blend)
		if parent_actor != null and str(parent_actor.get_meta("npc_name", "")) == "Mira":
			var braid_left := animation_parts.get("mira_braid_left") as Node3D
			var braid_right := animation_parts.get("mira_braid_right") as Node3D
			var scarf_tail := animation_parts.get("mira_scarf_tail") as Node3D
			if braid_left != null:
				braid_left.rotation.z = lerpf(braid_left.rotation.z, sin(phase * 0.82) * 0.055, blend)
			if braid_right != null:
				braid_right.rotation.z = lerpf(braid_right.rotation.z, -sin(phase * 0.82 + 0.45) * 0.055, blend)
			if scarf_tail != null:
				scarf_tail.rotation.x = lerpf(scarf_tail.rotation.x, sin(phase * 0.68 + 0.6) * 0.035, blend)
		var action_locked := Time.get_ticks_msec() < int(parent_actor.get_meta("action_animation_until_ms", 0)) if parent_actor != null else false
		# v94: hostile actors now select locomotion clips from their actual AI
		# velocity. Previously their transforms moved toward Kael while their
		# humanoid rigs remained in idle, producing a visible skating effect.
		# Action clips retain priority until their authored duration expires.
		if hostile and parent_actor != null and not action_locked:
			var hostile_anim := animation_parts.get("animation_player") as AnimationPlayer
			if hostile_anim != null:
				var hostile_speed := float(parent_actor.get_meta("motion_speed", 0.0))
				var hostile_clip := "run" if hostile_speed >= 2.45 else ("walk" if hostile_speed >= 0.18 else "idle")
				if not hostile_anim.has_animation(hostile_clip):
					hostile_clip = "walk" if hostile_speed >= 0.18 else "idle"
				if hostile_anim.has_animation(hostile_clip) and hostile_anim.current_animation != hostile_clip:
					hostile_anim.play(hostile_clip, 0.14)
				hostile_anim.speed_scale = clampf(hostile_speed / 2.2, 0.72, 1.38) if hostile_speed > 0.18 else 1.0
		if hostile and not action_locked:
			rig.rotation.z = lerpf(rig.rotation.z, sin(phase * 0.5) * (0.012 if not is_boss else 0.022), blend)
			var left_forearm := animation_parts.get("forearm_left") as Node3D
			var right_forearm := animation_parts.get("forearm_right") as Node3D
			var left_hand := animation_parts.get("hand_left") as Node3D
			var right_hand := animation_parts.get("hand_right") as Node3D
			if left_forearm != null:
				left_forearm.rotation.x = lerpf(left_forearm.rotation.x, 0.24 if winding_up else sin(phase * 0.8) * 0.025, blend)
			if right_forearm != null:
				right_forearm.rotation.x = lerpf(right_forearm.rotation.x, -0.36 if winding_up else sin(phase * 0.9) * 0.03, blend)
			if left_hand != null:
				left_hand.rotation.x = lerpf(left_hand.rotation.x, -0.10 if winding_up else 0.0, blend)
			if right_hand != null:
				right_hand.rotation.x = lerpf(right_hand.rotation.x, 0.14 if winding_up else 0.0, blend)
			if left_arm != null:
				var left_pose := 0.42 if winding_up else sin(phase * 1.1) * 0.035
				left_arm.rotation.x = lerpf(left_arm.rotation.x, left_pose, minf(1.0, delta * (10.0 if winding_up else 3.0)))
			if right_arm != null:
				var right_pose := -1.08 if winding_up else sin(phase * 0.9 + 1.1) * 0.04
				right_arm.rotation.x = lerpf(right_arm.rotation.x, right_pose, minf(1.0, delta * (10.0 if winding_up else 3.0)))
			var threat_head := animation_parts.get("head") as Node3D
			if threat_head != null and winding_up:
				threat_head.rotation.x = lerpf(threat_head.rotation.x, -0.12, minf(1.0, delta * 7.0))
		var creature_motion := rig.get_node_or_null("CreatureMotion") as Node3D
		if creature_motion != null:
			_animate_creature_motion(creature_motion, parent_actor, phase, delta, winding_up)


func _animate_creature_motion(creature: Node3D, actor: Node, phase: float, delta: float, winding_up: bool) -> void:
	var profile := str(creature.get_meta("profile", ""))
	var creature_name := str(creature.get_meta("creature_name", "")).to_lower()
	var blend := minf(1.0, delta * 6.0)
	var moving := false
	if actor is Node3D:
		moving = float(actor.get_meta("motion_speed", 0.0)) > 0.05
	if profile == "quadruped" or profile == "aquatic":
		var body := creature.get_node_or_null("CreatureBody") as Node3D
		var head := creature.get_node_or_null("CreatureHead") as Node3D
		var tail := creature.get_node_or_null("CreatureTail") as Node3D
		var gait := sin(phase * (7.8 if moving else 1.4))
		if body != null:
			body.position.y = lerpf(body.position.y, 0.82 + (absf(gait) * 0.07 if moving else sin(phase) * 0.018), blend)
			body.rotation.x = lerpf(body.rotation.x, -0.08 if winding_up else (0.06 * gait if moving else 0.0), blend)
		if head != null:
			head.rotation.x = lerpf(head.rotation.x, -0.28 if winding_up else sin(phase * 1.7) * 0.025, blend)
		if tail != null:
			tail.rotation.x = lerpf(tail.rotation.x, -0.42 + sin(phase * 2.3) * 0.18, blend)
		for child in creature.get_children():
			if child is Node3D and str(child.name).begins_with("CreatureLeg_"):
				var side_phase := 0.0 if str(child.name).contains("-1") else PI
				child.rotation.x = lerpf(child.rotation.x, sin(phase * 7.8 + side_phase) * (0.34 if moving else 0.025), blend)
			elif child is Node3D and str(child.name).begins_with("AquaticFin_"):
				var fin_side := -1.0 if str(child.name).ends_with("-1") else 1.0
				child.rotation.z = lerpf(child.rotation.z, fin_side * (0.34 + sin(phase * 4.2) * 0.12), blend)
		if profile == "aquatic":
			var dorsal := creature.get_node_or_null("AquaticDorsalFin") as Node3D
			if dorsal != null:
				dorsal.rotation.x = lerpf(dorsal.rotation.x, sin(phase * 3.1) * 0.08, blend)
	elif profile == "wraith":
		creature.position.y = lerpf(creature.position.y, sin(phase * 1.8) * 0.16 + (0.10 if winding_up else 0.0), blend)
		for child in creature.get_children():
			if child is Node3D and str(child.name).begins_with("WraithWing_"):
				var side_sign := -1.0 if str(child.name).ends_with("-1") else 1.0
				child.rotation.z = lerpf(child.rotation.z, side_sign * (0.18 + sin(phase * 2.2) * 0.16 + (0.22 if winding_up else 0.0)), blend)
			elif child is Node3D and str(child.name).begins_with("SpectralShard_"):
				var shard_index := float(str(child.name).get_slice("_", 1).to_int())
				child.rotation.z = lerpf(child.rotation.z, sin(phase * 1.7 + shard_index) * 0.10 + (0.18 if winding_up else 0.0), blend)
	else:
		var chest := creature.get_node_or_null("BruteChest") as Node3D
		if chest != null:
			chest.rotation.x = lerpf(chest.rotation.x, -0.14 if winding_up else sin(phase * 1.3) * 0.018, blend)
		for child in creature.get_children():
			if child is Node3D and str(child.name).begins_with("LayeredShoulderPlate_"):
				var plate_side := -1.0 if str(child.name).ends_with("-1") else 1.0
				child.rotation.z = lerpf(child.rotation.z, plate_side * (-0.18 + sin(phase * 1.4) * 0.025), blend)
		creature.position.y = lerpf(creature.position.y, sin(phase * 1.5) * 0.012, blend)
	_animate_named_boss_details(creature, creature_name, phase, delta, winding_up)


func _animate_named_boss_details(creature: Node3D, creature_name: String, phase: float, delta: float, winding_up: bool) -> void:
	var blend := minf(1.0, delta * 5.0)
	if "bride" in creature_name:
		var veil := creature.get_node_or_null("BrideVeilTrain") as Node3D
		if veil != null:
			veil.rotation.z = lerpf(veil.rotation.z, sin(phase * 1.7) * 0.08 + (0.16 if winding_up else 0.0), blend)
		for child in creature.get_children():
			if child is Node3D and str(child.name).begins_with("BrideThroatBell_"):
				child.rotation.z = lerpf(child.rotation.z, sin(phase * 5.2 + float(str(child.name).get_slice("_",2).to_int())) * 0.10, blend)
	elif "kiln warden" in creature_name:
		var core := creature.get_node_or_null("KilnHeart") as Node3D
		if core != null:
			var pulse := 1.0 + (0.08 if winding_up else 0.035 * sin(phase * 3.1))
			core.scale = core.scale.lerp(Vector3(1.0,1.08,0.52) * pulse, blend)
	elif "root-eater" in creature_name:
		for side_index in range(2):
			var side := -1.0 if side_index == 0 else 1.0
			var antler := creature.get_node_or_null("RootAntler_%s" % str(side)) as Node3D
			if antler != null:
				antler.rotation.z = lerpf(antler.rotation.z, side * (0.26 + sin(phase * 1.2) * 0.035 + (0.18 if winding_up else 0.0)), blend)
	elif "pale astronomer" in creature_name:
		var orbit := creature.get_node_or_null("AstralOrbit") as Node3D
		if orbit != null:
			orbit.rotation.y = phase * 0.24
		for index in range(3):
			var star := creature.get_node_or_null("AstralStar_%d" % index) as Node3D
			if star != null:
				var angle := phase * 0.55 + float(index) * TAU / 3.0
				star.position = Vector3(cos(angle)*0.90,2.12+sin(angle)*0.45,0.04)
	elif "drowned admiral" in creature_name:
		var hook := creature.get_node_or_null("AdmiralAnchorHook") as Node3D
		if hook != null:
			hook.rotation.z = lerpf(hook.rotation.z, sin(phase * 1.5) * 0.08 + (-0.30 if winding_up else 0.0), blend)
		var cape := creature.get_node_or_null("AdmiralShipRibCape") as Node3D
		if cape != null:
			cape.rotation.x = lerpf(cape.rotation.x, sin(phase * 1.8) * 0.045, blend)
	elif "harvest king" in creature_name:
		for child in creature.get_children():
			if child is Node3D and str(child.name).begins_with("HarvestCrownStalk_"):
				var stalk_index := float(str(child.name).get_slice("_",2).to_int())
				child.rotation.z = lerpf(child.rotation.z, sin(phase * 1.6 + stalk_index * 0.35) * 0.035 + (0.10 if winding_up else 0.0), blend)
	elif "saltbound colossus" in creature_name and winding_up:
		for child in creature.get_children():
			if child is Node3D and str(child.name).begins_with("SaltSpire_"):
				child.rotation.z = lerpf(child.rotation.z, sin(phase * 8.0) * 0.045, blend)


func _animate_player(delta: float) -> void:
	if not is_instance_valid(player) or not is_instance_valid(player_model):
		return
	player_anim_clock += delta
	var horizontal_speed := Vector2(player.velocity.x, player.velocity.z).length()
	var grounded := player.is_on_floor()
	var moving := horizontal_speed > 0.35 and grounded
	var sprint_factor := clampf((horizontal_speed - 3.0) / 5.0, 0.0, 1.0)
	var stride_rate := 8.2 + sprint_factor * 4.2
	var gait_phase := player_anim_clock * stride_rate
	var stride := sin(gait_phase) if moving else 0.0
	var blend := minf(1.0, delta * 14.0)
	var airborne_pose := not grounded
	var vertical_pose := clampf(player.velocity.y / 6.0, -1.0, 1.0) if airborne_pose else 0.0
	player_action_timer = maxf(0.0, player_action_timer - delta)
	var action_weight := clampf(player_action_timer / 0.32, 0.0, 1.0)
	var target_bob := absf(stride) * (0.045 + sprint_factor * 0.025) if moving else (0.0 if grounded else 0.035)
	player_model.position.y = lerpf(player_model.position.y, target_bob, blend)
	var target_lean := -0.035 * sprint_factor if moving else 0.0
	if airborne_pose:
		target_lean = -0.055 if vertical_pose > 0.0 else 0.075
	if is_instance_valid(player_model):
		player_model.rotation.x = lerpf(player_model.rotation.x, target_lean, blend)
		# Subtle counter-rotation gives the shoulders weight as the legs cycle.
		var torso_counter_sway := -stride * 0.018 if moving else 0.0
		player_model.rotation.y = lerpf(player_model.rotation.y, torso_counter_sway, blend)
	var leg_swing := stride * (0.48 + sprint_factor * 0.10) if moving else 0.0
	var arm_swing := stride * (0.28 + sprint_factor * 0.06) if moving else 0.0
	if airborne_pose:
		leg_swing = -0.20 if vertical_pose > 0.0 else 0.26
		arm_swing = -0.16
	# v71: give the modular skeletal rig a readable swing/stance rhythm. The
	# forward leg lifts only during its swing half-cycle; the opposite boot
	# remains planted, reducing the skating look without a costly skeleton.
	var left_foot_lift := maxf(0.0, sin(gait_phase)) * 0.052 if moving else 0.0
	var right_foot_lift := maxf(0.0, -sin(gait_phase)) * 0.052 if moving else 0.0
	if is_instance_valid(player_left_leg):
		player_left_leg.rotation.x = lerpf(player_left_leg.rotation.x, leg_swing, blend)
		player_left_leg.position.y = lerpf(player_left_leg.position.y, left_foot_lift, blend)
	if is_instance_valid(player_right_leg):
		player_right_leg.rotation.x = lerpf(player_right_leg.rotation.x, -leg_swing, blend)
		player_right_leg.position.y = lerpf(player_right_leg.position.y, right_foot_lift, blend)
	var left_foot_pivot := player_left_foot_pivot
	var right_foot_pivot := player_right_foot_pivot
	if left_foot_pivot != null:
		left_foot_pivot.rotation.x = lerpf(left_foot_pivot.rotation.x, -maxf(0.0, stride) * 0.12, blend)
	if right_foot_pivot != null:
		right_foot_pivot.rotation.x = lerpf(right_foot_pivot.rotation.x, -maxf(0.0, -stride) * 0.12, blend)
	if is_instance_valid(player_left_arm):
		player_left_arm.rotation.x = lerpf(player_left_arm.rotation.x, -arm_swing, blend)
	if is_instance_valid(player_right_arm):
		player_right_arm.rotation.x = lerpf(player_right_arm.rotation.x, arm_swing, blend)
	if player_action_timer > 0.0:
		if player_action_name == "attack" or player_action_name == "heavy_attack":
			var swing_power := 1.65 if player_action_name == "heavy_attack" else 1.35
			if is_instance_valid(player_right_arm):
				player_right_arm.rotation.x = lerpf(player_right_arm.rotation.x, -swing_power * action_weight, blend)
				player_right_arm.rotation.z = lerpf(player_right_arm.rotation.z, -0.82 * action_weight, blend)
			if is_instance_valid(player_model):
				player_model.rotation.z = lerpf(player_model.rotation.z, -0.14 * action_weight, blend)
		elif player_action_name == "climb":
			var rung_phase := sin(player_anim_clock * 8.2)
			if is_instance_valid(player_left_arm):
				player_left_arm.rotation.x = lerpf(player_left_arm.rotation.x, -0.92 + rung_phase * 0.18, blend)
				player_left_arm.rotation.z = lerpf(player_left_arm.rotation.z, 0.12, blend)
			if is_instance_valid(player_right_arm):
				player_right_arm.rotation.x = lerpf(player_right_arm.rotation.x, -0.92 - rung_phase * 0.18, blend)
				player_right_arm.rotation.z = lerpf(player_right_arm.rotation.z, -0.12, blend)
			if is_instance_valid(player_left_leg):
				player_left_leg.rotation.x = lerpf(player_left_leg.rotation.x, 0.22 + rung_phase * 0.22, blend)
			if is_instance_valid(player_right_leg):
				player_right_leg.rotation.x = lerpf(player_right_leg.rotation.x, 0.22 - rung_phase * 0.22, blend)
			if is_instance_valid(player_model):
				player_model.rotation.x = lerpf(player_model.rotation.x, -0.14, blend)
		elif player_action_name == "block":
			if is_instance_valid(player_right_arm):
				player_right_arm.rotation.x = lerpf(player_right_arm.rotation.x, -0.95 * action_weight, blend)
				player_right_arm.rotation.z = lerpf(player_right_arm.rotation.z, -0.35 * action_weight, blend)
			if is_instance_valid(player_left_arm):
				player_left_arm.rotation.x = lerpf(player_left_arm.rotation.x, -0.75 * action_weight, blend)
		elif player_action_name == "cast":
			if is_instance_valid(player_right_arm):
				player_right_arm.rotation.x = lerpf(player_right_arm.rotation.x, -1.0 * action_weight, blend)
				player_right_arm.rotation.z = lerpf(player_right_arm.rotation.z, -0.25 * action_weight, blend)
		elif player_action_name == "dodge":
			if is_instance_valid(player_model):
				player_model.rotation.z = lerpf(player_model.rotation.z, 0.22 * action_weight, blend)
		elif player_action_name == "hit":
			if is_instance_valid(player_left_arm):
				player_left_arm.rotation.x = lerpf(player_left_arm.rotation.x, -0.72 * action_weight, blend)
			if is_instance_valid(player_right_arm):
				player_right_arm.rotation.x = lerpf(player_right_arm.rotation.x, -0.72 * action_weight, blend)
			if is_instance_valid(player_model):
				player_model.rotation.z = lerpf(player_model.rotation.z, 0.14 * action_weight, blend)
		elif player_action_name == "death":
			# A readable fall-back death pose: arms open, knees soften and the
			# torso tips away from the fatal blow before the safe respawn.
			if is_instance_valid(player_left_arm):
				player_left_arm.rotation.x = lerpf(player_left_arm.rotation.x, -0.95 * action_weight, blend)
				player_left_arm.rotation.z = lerpf(player_left_arm.rotation.z, 0.52 * action_weight, blend)
			if is_instance_valid(player_right_arm):
				player_right_arm.rotation.x = lerpf(player_right_arm.rotation.x, -0.95 * action_weight, blend)
				player_right_arm.rotation.z = lerpf(player_right_arm.rotation.z, -0.52 * action_weight, blend)
			if is_instance_valid(player_left_leg):
				player_left_leg.rotation.x = lerpf(player_left_leg.rotation.x, 0.34 * action_weight, blend)
			if is_instance_valid(player_right_leg):
				player_right_leg.rotation.x = lerpf(player_right_leg.rotation.x, 0.34 * action_weight, blend)
			if is_instance_valid(player_model):
				player_model.rotation.z = lerpf(player_model.rotation.z, 0.62 * action_weight, blend)
				player_model.rotation.x = lerpf(player_model.rotation.x, 0.20 * action_weight, blend)
	else:
		# Guard is a held combat stance, not a one-shot pose.
		var holding_guard := bool(player.get("guarding"))
		if is_instance_valid(player_right_arm):
			player_right_arm.rotation.x = lerpf(player_right_arm.rotation.x, -0.88 if holding_guard else (stride * 0.28 if moving else 0.0), blend)
			player_right_arm.rotation.z = lerpf(player_right_arm.rotation.z, -0.30 if holding_guard else 0.0, blend)
		if is_instance_valid(player_left_arm):
			player_left_arm.rotation.x = lerpf(player_left_arm.rotation.x, -0.68 if holding_guard else (-stride * 0.28 if moving else 0.0), blend)
			player_left_arm.rotation.z = lerpf(player_left_arm.rotation.z, 0.20 if holding_guard else 0.0, blend)
		if is_instance_valid(player_model):
			player_model.rotation.z = lerpf(player_model.rotation.z, 0.0, blend)
	# Loose hair and coat tails lag behind the body to avoid a rigid mannequin read.
	if is_instance_valid(player_model):
		for loose_part in player_model.get_children():
			if loose_part is Node3D and (loose_part.name == "SilverSideLock" or loose_part.name == "SilverRearLock"):
				var hair_sway := sin(player_anim_clock * 5.0 + loose_part.position.x * 8.0) * (0.035 if moving else 0.012)
				loose_part.rotation.z = lerpf(loose_part.rotation.z, hair_sway, blend)
	# v85 cloth response: scarf and split coat tails lag with gait and turns.
	var scarf_pivot := player_model.get_node_or_null("KaelScarfPivot") as Node3D
	if scarf_pivot != null:
		var scarf_target := Vector3(0.0, sin(player_anim_clock * (7.0 if moving else 1.8)) * (0.10 if moving else 0.025), 0.0)
		scarf_target.x = -0.12 * sprint_factor + (0.035 if airborne_pose else 0.0)
		scarf_pivot.rotation = scarf_pivot.rotation.lerp(scarf_target, blend)
	var coat_index := 0
	for coat_tail in player_model.get_children():
		if coat_tail is Node3D and str(coat_tail.name) == "KaelCoatTail":
			var tail_side := -1.0 if coat_index == 0 else 1.0
			var tail_target := tail_side * sin(player_anim_clock * (5.5 if moving else 1.4)) * (0.055 if moving else 0.018)
			coat_tail.rotation.z = lerpf(coat_tail.rotation.z, tail_target, blend)
			coat_index += 1
	_update_kael_asset_animation(moving, grounded, sprint_factor)
	if is_instance_valid(location_label):
		location_label.text = _region_display_name(_region_id_at(_region_context_position()))
	if is_instance_valid(compass_label):
		var degrees := fposmod(rad_to_deg(player.rotation.y), 360.0)
		var direction := "N" if degrees < 45.0 or degrees >= 315.0 else ("E" if degrees < 135.0 else ("S" if degrees < 225.0 else "W"))
		compass_label.text = "✦  %s  ·  %03d°  ·  %s  ·  %s" % [direction, int(degrees), day_phase_name, weather_state.to_upper()]

func trigger_player_animation(action_name: String) -> void:
	player_action_name = action_name
	var action_durations := {"dodge":0.30, "heavy_attack":0.68, "block":0.24, "death":1.05, "stagger":0.58, "hit":0.38, "cast":0.72, "climb":1.8}
	player_action_timer = float(action_durations.get(action_name, 0.42))
	if action_name == "cast":
		_spawn_spell_sigil()
	if is_instance_valid(player_model):
		var rig_anim := player_model.get_node_or_null("RigAnimationPlayer") as AnimationPlayer
		if rig_anim != null and rig_anim.has_animation(action_name):
			rig_anim.play(action_name, 0.07)


func _spawn_spell_sigil() -> void:
	if not is_instance_valid(player):
		return
	var rune := MeshInstance3D.new()
	rune.name = "WitnessSigilFlash"
	var quad := QuadMesh.new()
	quad.size = Vector2(1.55, 1.55)
	rune.mesh = quad
	rune.rotation_degrees.x = -90.0
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.albedo_texture = load("res://world_assets/vfx/kenney_particle_pack/magic_01.png") as Texture2D
	var spell_index := int(player.get("selected_spell"))
	var tint := Color(0.91, 0.69, 0.36)
	match spell_index:
		1, 4, 5, 8:
			tint = Color(0.45, 0.77, 0.91)
		3, 7:
			tint = Color(0.94, 0.39, 0.20)
		9:
			tint = Color(0.70, 0.61, 0.43)
		11:
			tint = Color(0.94, 0.81, 0.59)
	material.albedo_color = Color(tint.r, tint.g, tint.b, 0.70)
	material.emission_enabled = true
	material.emission = tint * 0.58
	material.emission_energy_multiplier = 0.7
	rune.material_override = material
	add_child(rune)
	rune.global_position = player.global_position + Vector3.UP * 0.055
	rune.scale = Vector3.ONE * 0.42
	var tween := create_tween()
	tween.tween_property(rune, "scale", Vector3.ONE * 1.14, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(rune, "transparency", 1.0, 0.42)
	tween.tween_callback(rune.queue_free)

func trigger_actor_animation(actor: Node, action_name: String, hold_for_seconds: float = 0.0) -> void:
	if not is_instance_valid(actor):
		return
	if action_name in ["attack", "heavy_attack"] and bool(actor.get_meta("hostile", false)):
		_show_tutorial("combat_basics", "THE HOLLOWBORN STRIKES", "Left mouse attacks. F makes a heavy strike, R guards, and Q dodges. Tab locks onto a nearby threat. Watch its wind-up and move before it lands.")
	# Combat targets are Area3D actors; other callers may pass their visual rig.
	var model := actor.get_node_or_null("CharacterModel") as Node3D
	if model == null:
		model = actor.get_node_or_null("KaelModel") as Node3D
	if model == null and actor.get_parent() != null:
		model = actor.get_parent().get_node_or_null("CharacterModel") as Node3D
	if model == null and actor is Node3D and actor.name == "CharacterModel":
		model = actor as Node3D
	if model == null:
		return
	if action_name == "hit" or action_name == "stagger":
		_spawn_combat_hit_vfx(actor, action_name)
	var rig_anim := model.find_child("RigAnimationPlayer", true, false) as AnimationPlayer
	var clip_name := action_name
	if rig_anim != null and not rig_anim.has_animation(clip_name) and action_name == "heavy_attack" and model.has_meta("authored_boss_asset"):
		clip_name = "attack"
	if rig_anim != null and rig_anim.has_animation(clip_name):
		var clip := rig_anim.get_animation(clip_name)
		var duration_seconds := maxf(0.18, clip.length / maxf(0.1, absf(rig_anim.speed_scale)))
		if model.has_meta("authored_story_npc") and action_name == "talk":
			duration_seconds = maxf(duration_seconds, 2.8)
		duration_seconds = maxf(duration_seconds, hold_for_seconds)
		var duration_ms := int(duration_seconds * 1000.0)
		var owner_actor := model.get_parent()
		if owner_actor != null:
			owner_actor.set_meta("action_animation_until_ms", Time.get_ticks_msec() + duration_ms)
		rig_anim.play(clip_name, 0.08)


func _spawn_combat_hit_vfx(actor: Node, action_name: String) -> void:
	# A short broken-crown flash gives melee and spell hits a readable contact
	# cue without a CPU/GPU particle simulation or full-screen post effect.
	# One MultiMesh draw contains a few tiny glass/brass shards and is freed in
	# under half a second.
	if not is_instance_valid(actor) or not actor is Node3D:
		return
	var effect := Node3D.new()
	effect.name = "HitCrownFlash"
	var burst := MultiMeshInstance3D.new()
	var multi := MultiMesh.new()
	var shard := BoxMesh.new()
	shard.size = Vector3(0.065, 0.19, 0.045)
	multi.mesh = shard
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.instance_count = 5
	for index in range(multi.instance_count):
		var angle := TAU * float(index) / float(multi.instance_count)
		var radial := Vector3(cos(angle) * 0.16, 0.04 + float(index % 2) * 0.07, sin(angle) * 0.16)
		var shard_basis := Basis(Vector3.UP, angle + PI * 0.5).scaled(Vector3(0.65, 0.85 + float(index % 2) * 0.2, 0.65))
		multi.set_instance_transform(index, Transform3D(shard_basis, radial))
	burst.multimesh = multi
	burst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var color := Color(0.91, 0.72, 0.42) if action_name == "stagger" else Color(0.58, 0.78, 0.88)
	if bool(actor.get_meta("boss", false)):
		color = Color(0.96, 0.39, 0.20)
	material.albedo_color = Color(color.r, color.g, color.b, 0.86)
	material.emission_enabled = true
	material.emission = color * 0.68
	material.emission_energy_multiplier = 0.9
	burst.material_override = material
	effect.add_child(burst)
	add_child(effect)
	effect.global_position = (actor as Node3D).global_position + Vector3.UP * 1.08
	effect.scale = Vector3.ONE * 0.62
	var tween := create_tween()
	tween.tween_property(effect, "scale", Vector3.ONE * 1.18, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(effect, "rotation:y", 0.42, 0.34)
	tween.parallel().tween_property(burst, "transparency", 1.0, 0.34)
	tween.tween_callback(effect.queue_free)


func _update_region_music():
	if opening_cinematic_running:
		return
	if not is_instance_valid(player):
		return
	var expansion := get_node_or_null("V40OpenWorldExpansion")
	var in_interior := expansion != null and str(expansion.get("current_interior")) != ""
	var pos: Vector3 = player.global_position
	if in_interior:
		pos = expansion.get("return_position")
	var region := "heartfire" if final_arena_active else _region_id_at(pos)
	if in_interior and str(expansion.get("current_interior")) == "Veyron Cellar":
		region = "veyron_cellar"
	if region != current_music_region:
		_set_region_music(region)
	var ambience_region := "interior" if in_interior else region
	if ambience_region != current_ambience_region:
		_set_region_ambience(ambience_region)
	if not in_interior and region != "heartfire" and region != current_encounter_region:
		if region != "crownscar" or crownscar_unlocked:
			_ensure_regional_encounters(region)
	var wants_combat := false
	for hostile in get_tree().get_nodes_in_group("hostiles"):
		if is_instance_valid(hostile) and hostile.global_position.distance_to(pos) < 22.0:
			wants_combat = true
			break
	var target_mix := 1.0 if wants_combat else 0.0
	combat_mix = move_toward(combat_mix, target_mix, 0.22)
	if is_instance_valid(combat_music_player):
		var combat_db := _audio_level_db(audio_music_volume) - 3.0 if combat_mix > 0.02 else -60.0
		combat_music_player.volume_db = lerpf(combat_music_player.volume_db, combat_db, 0.22)
		if combat_mix > 0.04 and not combat_music_player.playing:
			combat_music_player.play()
		elif combat_mix <= 0.02 and combat_music_player.playing:
			combat_music_player.stop()
	if is_instance_valid(active_music_player) and active_music_player.playing:
		var base_db := _audio_level_db(audio_music_volume) - (5.0 * combat_mix)
		active_music_player.volume_db = lerpf(active_music_player.volume_db, base_db, 0.10)
	if is_instance_valid(weather_audio_player):
		var rain_db := -60.0
		if not in_interior and weather_intensity > 0.02 and audio_ambience_volume > 0.0:
			rain_db = _audio_level_db(audio_ambience_volume) + lerpf(-27.0, -18.0, weather_intensity)
			if not weather_audio_player.playing:
				weather_audio_player.play()
		weather_audio_player.volume_db = lerpf(weather_audio_player.volume_db, rain_db, 0.045)
		if weather_intensity <= 0.02 and weather_audio_player.playing and weather_audio_player.volume_db <= -54.0:
			weather_audio_player.stop()

func _set_region_music(region: String):
	current_music_region = region
	if not is_instance_valid(music_player) or not is_instance_valid(music_crossfade_player):
		return
	var tracks := {
		"prologue":"music_prologue.wav", "opening_cinematic":"music_opening_cinematic.wav",
		"veyron_cellar":"music_veyron_cellar.wav",
		"valdris":"music_valdris.wav", "greyfen":"music_greyfen_download.wav", "cinderwatch":"music_cinderwatch_download.wav",
		"blackpine":"music_blackpine_download.wav", "highcrown":"music_highcrown_download.wav", "westreach":"music_westreach_download.wav",
		"sunmere":"music_sunmere_download.wav", "southwatch":"music_southwatch_download.wav", "heartfire":"music_vaelor_theme.wav",
		"crownscar":"music_crownscar_download.wav", "vesper":"music_vesper_download.wav", "briar_march":"music_briar_march.wav"
	}
	var fallback_name := "music_heartfire.wav" if region == "heartfire" else ("music_prologue.wav" if region == "opening_cinematic" else "music_valdris.wav")
	var requested_path := "res://audio/" + str(tracks.get(region, "music_valdris.wav"))
	var track_path := requested_path if ResourceLoader.exists(requested_path) else "res://audio/" + fallback_name
	if is_instance_valid(active_music_player) and active_music_player.stream != null and active_music_player.stream.resource_path == track_path:
		return
	var track := _load_looping_audio(track_path)
	if track != null:
		# The cinematic has a composed beginning and end; region themes remain loops.
		track.loop_mode = AudioStreamWAV.LOOP_DISABLED if region == "opening_cinematic" else AudioStreamWAV.LOOP_FORWARD
		# A skipped opening can request Valdris before its first fade finishes.
		# Kill that transition before reusing either player, or its old stop callback
		# could stop the newly loaded region cue.
		if is_instance_valid(music_transition_tween):
			music_transition_tween.kill()
		var outgoing := active_music_player
		var incoming := music_crossfade_player if outgoing == music_player else music_player
		incoming.stop()
		incoming.stream = track
		incoming.volume_db = -80.0 if audio_music_volume <= 0.0 else -60.0
		incoming.play()
		active_music_player = incoming
		var target_db := _audio_level_db(audio_music_volume) - (5.0 * combat_mix)
		music_transition_tween = create_tween()
		music_transition_tween.set_parallel(true)
		music_transition_tween.tween_property(incoming, "volume_db", target_db, 2.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		if is_instance_valid(outgoing) and outgoing.playing:
			music_transition_tween.tween_property(outgoing, "volume_db", -60.0, 2.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			music_transition_tween.chain().tween_callback(outgoing.stop)

func _physics_process(delta):
	if get_tree().paused or opening_cinematic_running or not is_instance_valid(player):
		return
	if is_instance_valid(inventory_panel) and inventory_panel.visible:
		return
	enemy_ai_timer += delta
	if enemy_ai_timer < 0.08:
		return
	var ai_step: float = minf(enemy_ai_timer, 0.16)
	enemy_ai_timer = 0.0
	_update_villager_ai(ai_step)
	if quest_stage < 1:
		var active_regional_boss := false
		for candidate in get_tree().get_nodes_in_group("hostiles"):
			if is_instance_valid(candidate) and bool(candidate.get_meta("boss", false)):
				active_regional_boss = true
				break
		if not active_regional_boss and get_tree().get_nodes_in_group("fauna_combatants").is_empty():
			return
	for enemy in get_tree().get_nodes_in_group("hostiles"):
		if not is_instance_valid(enemy):
			continue
		if quest_stage < 1 and not enemy.is_in_group("fauna_combatants") and not bool(enemy.get_meta("boss", false)):
			continue
		var distance: float = enemy.global_position.distance_to(player.global_position)
		enemy.set_meta("motion_speed", 0.0)
		var frost_time := maxf(0.0, float(enemy.get_meta("frost_slow_timer", 0.0)) - ai_step)
		enemy.set_meta("frost_slow_timer", frost_time)
		if distance < 13.0 and distance > 1.55:
			var chase: Vector3 = (player.global_position - enemy.global_position).normalized()
			var movement_scale := 0.32 if frost_time > 0.0 else 1.0
			var profile := str(enemy.get_meta("creature_profile", "hostile_humanoid"))
			var profile_speed := 2.75 if profile == "quadruped" else (1.45 if profile == "armored_brute" else (2.35 if profile == "wraith" else 2.1))
			if profile == "aquatic":
				profile_speed = 2.2
			var chase_speed := profile_speed * (1.32 if bool(enemy.get_meta("boss_phase_two", false)) else 1.0)
			enemy.set_meta("motion_speed", chase_speed * movement_scale)
			var enemy_origin: Vector3 = enemy.global_position
			var enemy_destination := enemy_origin + Vector3(chase.x, 0.0, chase.z) * ai_step * chase_speed * movement_scale
			if not enemy.has_meta("dungeon_id"):
				enemy.global_position = _terrain_safe_actor_step(enemy_origin, enemy_destination, 0.9)
			else:
				enemy.global_position = enemy_destination
				enemy.global_position.y = float(enemy.get_meta("dungeon_floor_y", enemy.global_position.y))
			enemy.look_at(Vector3(player.global_position.x, enemy.global_position.y, player.global_position.z))
		var enemy_id := enemy.get_instance_id()
		var timer: float = maxf(0.0, float(enemy_attack_timers.get(enemy_id, 0.0)) - ai_step)
		var windup: float = maxf(0.0, float(enemy_windup_timers.get(enemy_id, 0.0)) - ai_step)
		var warning: Node = enemy.get_node_or_null("CharacterModel/AttackWarning")
		if warning == null:
			warning = enemy.get_node_or_null("AttackWarning")
		var is_boss := bool(enemy.get_meta("boss", false))
		# Regional guardians telegraph a committed lunge from farther away. The
		# player can read the warning, dodge laterally, or interrupt with control magic.
		var creature_profile := str(enemy.get_meta("creature_profile", "hostile_humanoid"))
		var attack_reach := 5.4 if is_boss else (3.6 if creature_profile == "wraith" else (2.35 if creature_profile == "armored_brute" else (2.15 if creature_profile == "quadruped" else 1.8)))
		if distance <= attack_reach and timer <= 0.0:
			if windup <= 0.0 and not bool(enemy.get_meta("attack_winding_up", false)):
				windup = 0.82 if is_boss else (0.68 if creature_profile == "armored_brute" else (0.42 if creature_profile == "quadruped" else 0.56))
				enemy.set_meta("attack_winding_up", true)
				if warning != null:
					if warning is VisualInstance3D:
						(warning as VisualInstance3D).visible = true
					if warning is Node3D:
						(warning as Node3D).scale = Vector3.ONE * (1.35 if is_boss else 1.0)
				trigger_actor_animation(enemy, "heavy_attack" if is_boss or creature_profile == "armored_brute" else "attack")
				if is_boss:
					show_message(str(enemy.get_meta("npc_name", "The guardian")) + " gathers its strength — evade the coming strike!")
				elif enemy.is_in_group("fauna_combatants"):
					show_message(str(enemy.get_meta("fauna_telegraph", "The animal lowers its head and prepares to charge!")))
			elif windup <= 0.0:
				var base_damage := int(enemy.get_meta("boss_damage", 12))
				var hit_reach := 2.45 if is_boss else (3.0 if creature_profile == "wraith" else (2.25 if creature_profile == "quadruped" else 2.05))
				if is_boss and distance > hit_reach:
					var lunge_direction: Vector3 = player.global_position - enemy.global_position
					lunge_direction.y = 0.0
					if lunge_direction.length_squared() > 0.01:
						enemy.global_position += lunge_direction.normalized() * (2.35 if bool(enemy.get_meta("boss_phase_two", false)) else 1.75)
						if not enemy.has_meta("dungeon_id"):
							enemy.global_position.y = _terrain_height(enemy.global_position.x, enemy.global_position.z)
						else:
							enemy.global_position.y = float(enemy.get_meta("dungeon_floor_y", enemy.global_position.y))
						enemy.look_at(Vector3(player.global_position.x, enemy.global_position.y, player.global_position.z))
				var final_distance: float = enemy.global_position.distance_to(player.global_position)
				if final_distance <= hit_reach:
					var phase_bonus := 7 if is_boss and bool(enemy.get_meta("boss_phase_two", false)) else (3 if is_boss else 0)
					player.call("take_damage", maxi(1, base_damage + phase_bonus - int(player.get("armor_defense"))))
					if is_boss:
						player.set("stamina", maxf(0.0, float(player.get("stamina")) - 12.0))
				timer = float(enemy.get_meta("boss_cooldown", 1.25))
				enemy.set_meta("attack_winding_up", false)
				trigger_actor_animation(enemy, "stagger" if final_distance <= hit_reach else "interact")
				if warning != null:
					if warning is VisualInstance3D:
						(warning as VisualInstance3D).visible = false
					if warning is Node3D:
						(warning as Node3D).scale = Vector3.ONE
				if is_boss:
					show_message(str(enemy.get_meta("npc_name", "The guardian")) + " completes its sweeping assault. Keep moving!")
				elif final_distance <= hit_reach:
					show_message(str(enemy.get_meta("npc_name", "The enemy")) + " strikes! Dodge or create distance before its next attack.")
		else:
			if windup > 0.0:
				windup = 0.0
				enemy.set_meta("attack_winding_up", false)
				if warning != null:
					warning.visible = false
		enemy_attack_timers[enemy_id] = timer
		enemy_windup_timers[enemy_id] = windup

func _build_weather_system() -> void:
	# One player-following emitter keeps rain local to the camera/player and avoids
	# simulating precipitation across the entire island.
	weather_particles = GPUParticles3D.new()
	weather_particles.name = "LocalRain"
	weather_particles.amount = 420
	weather_particles.lifetime = 1.35
	weather_particles.explosiveness = 0.0
	weather_particles.emitting = false
	weather_particles.visibility_aabb = AABB(Vector3(-22, -14, -22), Vector3(44, 32, 44))
	var process_material := ParticleProcessMaterial.new()
	process_material.direction = Vector3(0.0, -1.0, 0.0)
	process_material.spread = 5.0
	process_material.initial_velocity_min = 15.0
	process_material.initial_velocity_max = 22.0
	process_material.gravity = Vector3(0.0, -18.0, 0.0)
	process_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process_material.emission_box_extents = Vector3(18.0, 7.0, 18.0)
	weather_particles.process_material = process_material
	var streak := QuadMesh.new()
	streak.size = Vector2(0.025, 0.58)
	var rain_material := StandardMaterial3D.new()
	rain_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rain_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rain_material.albedo_color = Color(0.62, 0.74, 0.88, 0.42)
	rain_material.no_depth_test = false
	streak.material = rain_material
	weather_particles.draw_pass_1 = streak
	add_child(weather_particles)
	weather_particles.position = Vector3(0.0, 9.0, 0.0)
	_apply_weather_state()


func _advance_weather(delta: float) -> void:
	weather_change_timer -= delta
	if weather_change_timer <= 0.0:
		var choices := ["Clear", "Clear", "Overcast", "Rain"]
		var next_state := weather_state
		while next_state == weather_state:
			next_state = choices[weather_rng.randi_range(0, choices.size() - 1)]
		weather_state = next_state
		weather_change_timer = weather_rng.randf_range(115.0, 220.0)
		weather_target_intensity = 1.0 if weather_state == "Rain" else (0.34 if weather_state == "Overcast" else 0.0)
		show_message("The weather turns: " + weather_state.to_lower() + ".")
	weather_intensity = move_toward(weather_intensity, weather_target_intensity, delta * 0.075)
	if is_instance_valid(weather_particles):
		if is_instance_valid(player):
			weather_particles.global_position = player.global_position + Vector3(0.0, 9.0, 0.0)
		weather_particles.emitting = weather_intensity > 0.18
		weather_particles.amount_ratio = clampf(weather_intensity, 0.0, 1.0)


func _apply_weather_state() -> void:
	weather_target_intensity = 1.0 if weather_state == "Rain" else (0.34 if weather_state == "Overcast" else 0.0)
	weather_intensity = weather_target_intensity
	if is_instance_valid(weather_particles):
		weather_particles.emitting = weather_intensity > 0.18
		weather_particles.amount_ratio = clampf(weather_intensity, 0.0, 1.0)


func _update_daylight():
	if not is_instance_valid(sun_light) or not is_instance_valid(world_environment):
		return
	var daylight := clampf(0.5 + 0.5 * sin((time_of_day - 0.22) * TAU), 0.10, 1.0)
	sun_light.light_energy = lerpf(0.16, 1.05, daylight) * (1.0 - weather_intensity * 0.28)
	sun_light.rotation_degrees.x = -18.0 - time_of_day * 324.0
	sun_light.light_color = Color(0.78, 0.68, 0.58).lerp(Color(1.0, 0.91, 0.79), daylight)
	var night_color := Color(0.12, 0.16, 0.27)
	var day_color := Color(0.56, 0.58, 0.62)
	world_environment.environment.ambient_light_color = night_color.lerp(day_color, daylight)
	# Retain enough broad fill to keep authored materials and character faces
	# readable under roofs and at overcast/dusk values, without costly lights.
	world_environment.environment.ambient_light_energy = lerpf(0.30, 0.82, daylight) * (1.0 - weather_intensity * 0.18)
	var horizon_night := Color(0.15, 0.12, 0.14)
	var horizon_day := Color(0.53, 0.47, 0.39)
	world_environment.environment.fog_light_color = horizon_night.lerp(horizon_day, daylight)
	world_environment.environment.fog_density = lerpf(0.0032, 0.0013, daylight) + weather_intensity * 0.0018
	if ambience_crossfade_remaining <= 0.0 and is_instance_valid(active_ambience_player) and active_ambience_player.playing:
		active_ambience_player.volume_db = _audio_level_db(audio_ambience_volume) + lerpf(-17.0, -23.0, daylight)
	# Keep the flag list explicitly typed: indexing an untyped literal array
	# can produce an inference error in Godot 4.x. Guard parallel arrays too.
	var lantern_flag_names: Array[String] = [
		"lit_west_lantern",
		"lit_road_lantern",
		"lit_mill_lantern"
	]
	for i in range(lantern_lights.size()):
		if i >= lantern_flag_names.size() or i >= lantern_flames.size():
			continue
		var lit_flag: String = lantern_flag_names[i]
		var lantern_lit := world_flags.has(lit_flag)
		if world_flags.has("lanterns_sheltered_way") and i > 0:
			lantern_lit = false
		if lantern_lit:
			lantern_lights[i].light_energy = 0.72 + 0.05 * sin(Time.get_ticks_msec() * 0.004 + float(i))
			lantern_flames[i].visible = true
		else:
			lantern_lights[i].light_energy = 0.0
			lantern_flames[i].visible = false
	var settlement_night := 1.0 - smoothstep(0.18, 0.48, daylight)
	for settlement_light in v91_settlement_lights:
		if is_instance_valid(settlement_light):
			settlement_light.light_energy = 0.72 * settlement_night
	if time_of_day >= 0.62 and time_of_day <= 0.88:
		day_phase_name = "Dusk"
	elif daylight < 0.25:
		day_phase_name = "Night"
	else:
		day_phase_name = "Day"


# v83: terrain-aware step selection for lightweight NPC/hostile movement.
# Actors do not have full NavigationServer paths yet, but they must not snap
# across cliff edges or leave the island while following a direct target.
func _terrain_safe_actor_step(origin: Vector3, desired: Vector3, max_height_delta: float = 0.95) -> Vector3:
	var candidate := Vector3(desired.x, origin.y, desired.z)
	if origin.x > 100.0 and origin.x < 250.0 and origin.z < -400.0:
		if candidate.x > 114.0 and candidate.x < 234.0 and candidate.z > -542.0 and candidate.z < -418.0:
			candidate.y = 0.06
			return candidate
		return origin
	if _island_edge_factor(candidate.x, candidate.z) > 0.985:
		return origin
	var origin_height := _terrain_height(origin.x, origin.z)
	var candidate_height := _terrain_height(candidate.x, candidate.z)
	if absf(candidate_height - origin_height) <= max_height_delta:
		candidate.y = candidate_height
		return candidate
	# Try either side of the intended direction to skirt a sharp ridge while
	# retaining the actor's original destination over subsequent AI updates.
	var direction := Vector3(candidate.x - origin.x, 0.0, candidate.z - origin.z).normalized()
	var side := Vector3(-direction.z, 0.0, direction.x)
	for sign_value in [1.0, -1.0]:
		var alternate: Vector3 = origin + (direction * 0.25 + side * float(sign_value) * 0.38)
		if _island_edge_factor(alternate.x, alternate.z) > 0.985:
			continue
		var alternate_height := _terrain_height(alternate.x, alternate.z)
		if absf(alternate_height - origin_height) <= max_height_delta:
			alternate.y = alternate_height
			return alternate
	return origin

func _update_villager_ai(step: float) -> void:
	# Low-cost utility AI: schedules, awareness, threat response, personal space,
	# gaze direction and short wander goals. Decisions are timer-driven.
	var hostile_nodes: Array[Node] = []
	for hostile_node in get_tree().get_nodes_in_group("hostiles"):
		hostile_nodes.append(hostile_node)
	var player_pos: Vector3 = player.global_position
	var phase: float = fposmod(time_of_day, 1.0)

	for npc_key in npc_home_positions.keys():
		var npc_name: String = str(npc_key)
		var npc: Area3D = get_node_or_null(NodePath(npc_name)) as Area3D
		if npc == null:
			continue

		var home: Vector3 = npc_home_positions.get(npc_name, npc.position)
		var think_left: float = float(npc_think_timers.get(npc_name, 0.0)) - step
		var player_distance: float = npc.global_position.distance_to(player_pos)
		var nearest_threat_distance: float = 9999.0
		var threat_direction: Vector3 = Vector3.ZERO
		for hostile in hostile_nodes:
			if not is_instance_valid(hostile):
				continue
			var threat_offset: Vector3 = npc.global_position - hostile.global_position
			var threat_distance: float = threat_offset.length()
			if threat_distance < nearest_threat_distance:
				nearest_threat_distance = threat_distance
				threat_direction = threat_offset.normalized()

		var alert_left: float = maxf(0.0, float(npc_alert_timers.get(npc_name, 0.0)) - step)
		var fleeing: bool = nearest_threat_distance < 10.0 and threat_direction.length_squared() > 0.01
		if fleeing:
			alert_left = 2.5
			npc.set_meta("mood", "terrified")
			var flee_goal: Vector3 = npc.global_position + threat_direction * 4.5
			var from_home: Vector3 = flee_goal - home
			if from_home.length() > 7.0:
				flee_goal = home + from_home.normalized() * 7.0
			npc_wander_targets[npc_name] = flee_goal
		elif player_distance < 4.2:
			alert_left = maxf(alert_left, 0.7)
			npc.set_meta("mood", "wary" if npc_name == "Mira" else "attentive")
			npc_wander_targets[npc_name] = npc.global_position
		elif alert_left > 0.0:
			npc.set_meta("mood", "watchful")
		else:
			npc.set_meta("mood", "weary" if npc_name != "Mira" else "guarded")

		npc_alert_timers[npc_name] = alert_left
		if think_left <= 0.0:
			var target: Vector3 = _schedule_target_for(npc_name, home, phase)
			var routine_name := "sleep" if phase < 0.16 else ("breakfast" if phase < 0.25 else ("work" if phase < 0.62 else ("supper" if phase < 0.72 else ("leisure" if phase < 0.88 else "home"))))
			if str(npc.get_meta("occupation", "")) == "guard":
				target = _v91_guard_patrol_target(npc_name)
				routine_name = "guard_patrol"
			npc_routine_states[npc_name] = routine_name
			npc.set_meta("schedule_state", routine_name)
			if not fleeing and player_distance >= 4.2:
				npc_wander_targets[npc_name] = target
			npc_think_timers[npc_name] = randf_range(3.0, 5.5)
		else:
			npc_think_timers[npc_name] = think_left

		var destination: Vector3 = npc_wander_targets.get(npc_name, home)
		var offset: Vector3 = destination - npc.global_position
		offset.y = 0.0
		var move_speed: float = 1.15 if fleeing else 0.62
		if player_distance < 4.2 and not fleeing:
			move_speed = 0.0
		if offset.length() > 0.22 and move_speed > 0.0:
			var travel: float = minf(offset.length(), move_speed * step)
			var old_position: Vector3 = npc.global_position
			var desired_position := old_position + offset.normalized() * travel
			npc.global_position = _terrain_safe_actor_step(old_position, desired_position, 0.85)
			npc.rotation.y = lerp_angle(npc.rotation.y, atan2(-offset.x, -offset.z), minf(1.0, step * 7.0))
		elif player_distance < 9.0:
			var look: Vector3 = player_pos - npc.global_position
			if look.length_squared() > 0.01:
				npc.rotation.y = lerp_angle(npc.rotation.y, atan2(-look.x, -look.z), minf(1.0, step * 3.0))

		var model: Node3D = npc.get_node_or_null("CharacterModel") as Node3D
		if model != null:
			model.position.y = 0.025 * sin(Time.get_ticks_msec() * 0.002 + float(npc_name.length()))
			var head: Node3D = model.find_child("Head", true, false) as Node3D
			if head != null and player_distance < 9.0:
				var local_look: Vector3 = npc.to_local(player_pos)
				if local_look.length_squared() > 0.01:
					var desired_head_y: float = clampf(atan2(local_look.x, local_look.z), -0.75, 0.75)
					head.rotation.y = lerp_angle(head.rotation.y, desired_head_y, minf(1.0, step * 2.5))
			elif head != null:
				head.rotation.y = 0.045 * sin(Time.get_ticks_msec() * 0.0015 + float(npc_name.length()))
			var rig_anim := model.find_child("RigAnimationPlayer", true, false) as AnimationPlayer
			if rig_anim != null:
				var action_until := int(npc.get_meta("action_animation_until_ms", 0))
				var action_locked := Time.get_ticks_msec() < action_until
				if not action_locked:
					var desired_clip := "idle"
					if model.has_meta("authored_story_npc"):
						# Mira and Aldric use their authored motion set: deliberate
						# idle, walk and run clips, with talk/gesture action locks.
						desired_clip = "run" if fleeing and offset.length() > 0.22 else ("walk" if offset.length() > 0.22 and move_speed > 0.0 else "idle")
					else:
						desired_clip = "run" if fleeing and offset.length() > 0.22 else ("walk" if offset.length() > 0.22 and move_speed > 0.0 else "idle")
						if fleeing:
							desired_clip = "fear" if rig_anim.has_animation("fear") else desired_clip
						elif str(npc.get_meta("schedule_state", "idle")) == "sleep":
							desired_clip = "sleep"
						elif str(npc.get_meta("schedule_state", "idle")) in ["work", "breakfast", "supper"]:
							var occupation := str(npc.get_meta("occupation", "villager"))
							if occupation == "blacksmith":
								desired_clip = "smith"
							elif occupation in ["farmer", "herbalist", "fisher", "miner", "tracker"]:
								desired_clip = "gather"
							elif occupation == "priest":
								desired_clip = "pray"
							elif offset.length() <= 0.35:
								desired_clip = "sit"
						elif str(npc.get_meta("mood", "")) == "injured":
							desired_clip = "injured_idle"
					if rig_anim.current_animation != desired_clip:
						rig_anim.play(desired_clip, 0.16)
					rig_anim.speed_scale = 1.25 if fleeing else (0.72 if desired_clip in ["sleep", "sit", "pray"] else 1.0)




func _build_v88_regional_ecology() -> void:
	# v88: ambient fauna gives each established region a little independent life.
	# These are non-hostile, low-cost actors; they avoid the player and roam within
	# small home ranges instead of behaving like combat encounters.
	var fauna: Array[Dictionary] = [
		{"name":"Greyfen Marsh Heron", "pos":Vector3(-126,0,48), "color":Color(0.34,0.39,0.37), "kind":"bird", "scale":0.92},
		{"name":"Greyfen Reed Hare", "pos":Vector3(-112,0,68), "color":Color(0.43,0.34,0.25), "kind":"hare", "scale":0.72},
		{"name":"Blackpine Fox", "pos":Vector3(-112,0,-156), "color":Color(0.34,0.19,0.12), "kind":"hare", "scale":0.86},
		{"name":"Blackpine Forest Deer", "pos":Vector3(-62,0,-182), "color":Color(0.38,0.27,0.18), "kind":"deer", "scale":1.12},
		{"name":"Sunmere Field Hare", "pos":Vector3(312,0,82), "color":Color(0.48,0.37,0.24), "kind":"hare", "scale":0.76},
		{"name":"Sunmere Grazing Goat", "pos":Vector3(286,0,-94), "color":Color(0.43,0.41,0.34), "kind":"deer", "scale":1.0},
		{"name":"Westreach Cliff Goat", "pos":Vector3(-340,0,8), "color":Color(0.36,0.38,0.34), "kind":"deer", "scale":1.0},
		{"name":"High Crown Snow Hare", "pos":Vector3(34,0,-306), "color":Color(0.58,0.59,0.56), "kind":"hare", "scale":0.72},
		{"name":"Southwatch Shorebird", "pos":Vector3(81,0,300), "color":Color(0.48,0.47,0.40), "kind":"bird", "scale":0.84},
		{"name":"Cinderwatch Rock Lizard", "pos":Vector3(145,0,8), "color":Color(0.35,0.30,0.24), "kind":"lizard", "scale":0.62},
		{"name":"Valdris Orchard Boar", "pos":Vector3(31,0,53), "color":Color(0.35,0.22,0.17), "kind":"boar", "scale":1.05,"drop":"material_18"},
		{"name":"Valdris Meadow Stoat", "pos":Vector3(-26,0,44), "color":Color(0.54,0.44,0.30), "kind":"hare", "scale":0.56,"drop":"material_27"},
		{"name":"Greyfen Blackwater Otter", "pos":Vector3(-136,0,36), "color":Color(0.24,0.31,0.29), "kind":"otter", "scale":0.78,"drop":"material_00"},
		{"name":"Greyfen Lantern Moth", "pos":Vector3(-119,0,-20), "color":Color(0.56,0.48,0.29), "kind":"moth", "scale":0.42,"drop":"material_23"},
		{"name":"Cinderwatch Furnace Salamander", "pos":Vector3(142,0,43), "color":Color(0.52,0.24,0.12), "kind":"lizard", "scale":0.58,"drop":"material_01"},
		{"name":"Cinderwatch Ash Goat", "pos":Vector3(153,0,-38), "color":Color(0.36,0.31,0.27), "kind":"goat", "scale":0.92,"drop":"material_10"},
		{"name":"Sunmere Burrow Hare", "pos":Vector3(302,0,103), "color":Color(0.57,0.40,0.27), "kind":"hare", "scale":0.78,"drop":"material_26"},
		{"name":"Blackpine Rootback Tortoise", "pos":Vector3(-85,0,-125), "color":Color(0.27,0.34,0.22), "kind":"tortoise", "scale":0.80,"drop":"material_02"},
		{"name":"Blackpine Crowned Hare", "pos":Vector3(6,0,-114), "color":Color(0.46,0.43,0.36), "kind":"hare", "scale":0.74,"drop":"material_15"},
		{"name":"High Crown Snow Owl", "pos":Vector3(65,0,-305), "color":Color(0.63,0.65,0.63), "kind":"bird", "scale":1.10,"drop":"material_16"},
		{"name":"High Crown Snow Mare", "pos":Vector3(-20,0,-322), "color":Color(0.55,0.56,0.54), "kind":"deer", "scale":1.32,"drop":"material_16"},
		{"name":"High Crown Snow Fox", "pos":Vector3(-73,0,-332), "color":Color(0.78,0.80,0.79), "kind":"hare", "scale":0.90,"drop":"material_16"},
		{"name":"Westreach Tideback Seal", "pos":Vector3(-360,0,-64), "color":Color(0.32,0.42,0.45), "kind":"seal", "scale":1.18,"drop":"material_12"},
		{"name":"Westreach Cliff Gull", "pos":Vector3(-372,0,8), "color":Color(0.72,0.71,0.63), "kind":"bird", "scale":0.82,"drop":"material_04"},
		{"name":"Westreach Cliff Raven", "pos":Vector3(-324,0,-4), "color":Color(0.18,0.22,0.25), "kind":"bird", "scale":0.95,"drop":"material_17"},
		{"name":"Sunmere Bell Finch", "pos":Vector3(326,0,-88), "color":Color(0.65,0.47,0.20), "kind":"bird", "scale":0.45,"drop":"material_05"},
		{"id":"sunmere_longhorn", "region_id":"sunmere", "name":"Sunmere Longhorn", "pos":Vector3(326,0,-16), "color":Color(0.37,0.29,0.20), "kind":"goat", "scale":1.10,"drop":"material_26"},
		{"id":"sunmere_dusk_wool_alpaca", "region_id":"sunmere", "name":"Sunmere Dusk-Wool Alpaca", "pos":Vector3(276,0,-57), "color":Color(0.40,0.33,0.24), "kind":"alpaca", "scale":0.72,"drop":"material_26"},
		{"id":"highcrown_wickrunner_husky", "region_id":"highcrown", "name":"High Crown Wickrunner Husky", "pos":Vector3(-126,0,-356), "color":Color(0.42,0.47,0.51), "kind":"dog", "scale":0.64,"drop":"material_16"},
		{"name":"Southwatch Salt Crab", "pos":Vector3(12,0,319), "color":Color(0.58,0.55,0.47), "kind":"crab", "scale":0.72,"drop":"material_06"},
		{"name":"Southwatch Tideback Tortoise", "pos":Vector3(48,0,334), "color":Color(0.34,0.39,0.32), "kind":"tortoise", "scale":0.94,"drop":"material_12"},
		{"name":"Southwatch Tide Gull", "pos":Vector3(105,0,316), "color":Color(0.64,0.63,0.57), "kind":"bird", "scale":0.92,"drop":"material_12"},
		{"name":"Crownscar Glasswing Moth", "pos":Vector3(455,0,-74), "color":Color(0.39,0.56,0.63), "kind":"moth", "scale":0.70,"drop":"material_13"},
		{"name":"Crownscar Ash Badger", "pos":Vector3(510,0,-26), "color":Color(0.38,0.34,0.31), "kind":"boar", "scale":0.86,"drop":"material_24"},
		{"name":"Crownscar Ember Wren", "pos":Vector3(492,0,-92), "color":Color(0.69,0.33,0.20), "kind":"bird", "scale":0.48,"drop":"material_25"},
		{"name":"Vesper Saltglass Skimmer", "pos":Vector3(135,0,-493), "color":Color(0.49,0.68,0.67), "kind":"bird", "scale":0.58,"drop":"material_21"},
		{"name":"Vesper Brineback Hare", "pos":Vector3(232,0,-480), "color":Color(0.44,0.52,0.49), "kind":"hare", "scale":0.74,"drop":"material_22"},
		{"name":"Southwatch Kelp Hare", "pos":Vector3(19,0,281), "color":Color(0.35,0.41,0.34), "kind":"hare", "scale":0.76,"drop":"material_06"},
		{"name":"High Crown Glass Fox", "pos":Vector3(-57,0,-296), "color":Color(0.47,0.52,0.56), "kind":"hare", "scale":0.88,"drop":"material_16"},
		{"name":"Valdris Bell Finch", "pos":Vector3(34,0,12), "color":Color(0.57,0.37,0.20), "kind":"bird", "scale":0.44,"drop":"material_07"},
		{"name":"Greyfen Reed Deer", "pos":Vector3(-135,0,-48), "color":Color(0.38,0.35,0.26), "kind":"deer", "scale":1.02,"drop":"material_03"},
		{"name":"Cinderwatch Glass Gecko", "pos":Vector3(124,0,-62), "color":Color(0.47,0.36,0.24), "kind":"lizard", "scale":0.52,"drop":"material_14"},
		{"name":"Blackpine Pale Moth", "pos":Vector3(-50,0,-144), "color":Color(0.63,0.63,0.50), "kind":"moth", "scale":0.52,"drop":"material_14"},
		{"name":"Westreach Rock Hound", "pos":Vector3(-348,0,17), "color":Color(0.41,0.38,0.34), "kind":"otter", "scale":0.92,"drop":"material_19"},
		{"id":"valdris_millstream_otter", "region_id":"valdris", "name":"Valdris Millstream Otter", "pos":Vector3(-23,0,102), "color":Color(0.25,0.34,0.31), "kind":"otter", "scale":0.84,"drop":"material_00"},
		{"id":"crownscar_soot_moth", "region_id":"crownscar", "name":"Crownscar Soot Moth", "pos":Vector3(470,0,-84), "color":Color(0.31,0.29,0.27), "kind":"moth", "scale":0.62,"drop":"material_23"},
		{"id":"blackpine_pine_marten", "region_id":"blackpine", "name":"Blackpine Pine Marten", "pos":Vector3(-30,0,-176), "color":Color(0.57,0.31,0.16), "kind":"marten", "scale":0.78,"drop":"material_14"},
		{"id":"westreach_scree_skink", "region_id":"westreach", "name":"Westreach Scree Skink", "pos":Vector3(-350,0,30), "color":Color(0.35,0.38,0.39), "kind":"lizard", "scale":0.72,"drop":"material_04"},
		{"id":"sunmere_harvest_badger", "region_id":"sunmere", "name":"Sunmere Harvest Badger", "pos":Vector3(314,0,62), "color":Color(0.39,0.28,0.19), "kind":"badger", "scale":0.91,"drop":"material_26"},
		{"id":"southwatch_keel_crab", "region_id":"southwatch", "name":"Southwatch Keel Crab", "pos":Vector3(80,0,250), "color":Color(0.54,0.28,0.22), "kind":"crab", "scale":0.78,"drop":"material_06"},
		{"id":"highcrown_snow_grouse", "region_id":"highcrown", "name":"High Crown Snow Grouse", "pos":Vector3(62,0,-238), "color":Color(0.82,0.86,0.85), "kind":"bird", "scale":0.92,"drop":"material_16"},
		{"id":"valdris_ash_shouldered_crow", "region_id":"valdris", "name":"Valdris Ash-Shouldered Crow", "pos":Vector3(-16,0,24), "color":Color(0.16,0.19,0.23), "kind":"bird", "scale":0.72,"drop":"material_07"}
	]
	fauna_catalog.clear()
	for entry in fauna:
		var fauna_id := str(entry.get("id", str(entry.name).to_snake_case()))
		var catalog_entry: Dictionary = entry.duplicate(true)
		catalog_entry["id"] = fauna_id
		catalog_entry["region_id"] = str(entry.get("region_id", _region_id_at(entry.pos)))
		catalog_entry["region"] = _region_short_name(str(catalog_entry["region_id"]))
		catalog_entry["asset"] = _fauna_asset_path(str(entry.name))
		catalog_entry["temperament"] = _fauna_temperament(entry)
		fauna_catalog.append(catalog_entry)
	for entry in fauna:
		var fauna_id := str(entry.get("id", str(entry.name).to_snake_case()))
		var fauna_flag := "fauna_hunted_" + fauna_id
		if world_flags.has(fauna_flag):
			continue
		var root := Area3D.new()
		root.name = str(entry.name).replace(" ", "")
		root.add_to_group("player_interaction_targets")
		root.set_meta("npc_name", str(entry.name))
		var crownscar_animal := str(entry.name).begins_with("Crownscar")
		var vesper_animal := str(entry.name).begins_with("Vesper")
		root.position = Vector3(entry.pos.x, 1.38 if crownscar_animal else (0.06 if vesper_animal else _terrain_height(entry.pos.x, entry.pos.z)), entry.pos.z)
		root.set_meta("fauna_name", entry.name)
		root.set_meta("fauna_id", fauna_id)
		root.set_meta("fauna_kind", entry.kind)
		var temperament := _fauna_temperament(entry)
		var fauna_protected := bool(entry.get("protected", false))
		root.set_meta("fauna_temperament", temperament)
		root.set_meta("fauna_protected", fauna_protected)
		root.set_meta("interactable", "fauna_hunt")
		root.set_meta("fauna_drop_id", _fauna_default_drop(entry))
		root.set_meta("fauna_hunt_flag", fauna_flag)
		root.set_meta("hostile", not fauna_protected)
		root.set_meta("health", _fauna_health(entry))
		root.set_meta("fauna_max_health", _fauna_health(entry))
		root.set_meta("loot_item_id", _fauna_default_drop(entry))
		root.set_meta("creature_profile", "quadruped")
		root.set_meta("boss_damage", _fauna_attack_damage(entry))
		root.set_meta("boss_cooldown", 2.15 if temperament == "aggressive" else 2.65)
		root.set_meta("fauna_alerted", temperament == "aggressive" and not fauna_protected)
		if temperament == "aggressive" and not fauna_protected:
			root.add_to_group("hostiles")
			root.add_to_group("fauna_combatants")
		root.set_meta("region_id", str(entry.get("region_id", "crownscar" if crownscar_animal else _region_id_at(root.position))))
		root.set_meta("home_position", root.position)
		root.set_meta("roam_target", root.position)
		root.set_meta("decision_timer", randf_range(0.5, 2.5))
		root.set_meta("motion_phase", randf_range(0.0, TAU))
		root.set_meta("fauna_scale", float(entry.scale))
		root.add_to_group("ambient_fauna")
		var hunt_shape := CollisionShape3D.new()
		var hunt_sphere := SphereShape3D.new()
		hunt_sphere.radius = 1.0 * float(entry.scale)
		hunt_shape.shape = hunt_sphere
		hunt_shape.position.y = 0.62 * float(entry.scale)
		root.add_child(hunt_shape)
		if temperament != "passive" and not fauna_protected:
			var warning := Label3D.new()
			warning.name = "AttackWarning"
			warning.text = "!"
			warning.position = Vector3(0.0, 1.72 * float(entry.scale), 0.0)
			warning.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			warning.no_depth_test = true
			warning.font_size = 54
			warning.pixel_size = 0.008
			warning.modulate = Color(1.0, 0.43, 0.24)
			warning.visible = false
			root.add_child(warning)
		add_child(root)
		var tint: Color = entry.color
		var body := MeshInstance3D.new()
		var body_mesh: Mesh
		if str(entry.kind) == "crab":
			var crab_shape := SphereMesh.new()
			crab_shape.radius = 0.40 * float(entry.scale)
			crab_shape.height = 0.52 * float(entry.scale)
			body_mesh = crab_shape
		else:
			var mammal_shape := CapsuleMesh.new()
			mammal_shape.radius = (0.29 if entry.kind == "bird" or entry.kind == "moth" else 0.34) * float(entry.scale)
			mammal_shape.height = (0.74 if entry.kind == "bird" or entry.kind == "moth" else 1.05) * float(entry.scale)
			body_mesh = mammal_shape
		body.mesh = body_mesh
		body.position = Vector3(0, 0.56 * float(entry.scale), 0)
		body.rotation.z = PI * 0.5 if entry.kind in ["bird","moth","seal","otter"] else 0.0
		body.material_override = _mat(tint, 0.94)
		root.add_child(body)
		var head := MeshInstance3D.new()
		var head_mesh := SphereMesh.new()
		head_mesh.radius = 0.24 * float(entry.scale)
		head_mesh.height = 0.48 * float(entry.scale)
		head.mesh = head_mesh
		head.position = Vector3(0, 0.92 * float(entry.scale), -0.43 * float(entry.scale))
		head.material_override = _mat(tint.lightened(0.08), 0.92)
		root.add_child(head)
		for side in [-1.0, 1.0]:
			var ear := MeshInstance3D.new()
			var ear_mesh := CapsuleMesh.new()
			ear_mesh.radius = (0.055 if entry.kind == "bird" else 0.075) * float(entry.scale)
			ear_mesh.height = (0.22 if entry.kind == "bird" else 0.42) * float(entry.scale)
			ear.mesh = ear_mesh
			ear.position = Vector3(side * 0.14 * float(entry.scale), 1.18 * float(entry.scale), -0.48 * float(entry.scale))
			ear.material_override = _mat(tint.darkened(0.12), 0.9)
			root.add_child(ear)
		if str(entry.kind) in ["deer","goat"]:
			for side in [-1.0,1.0]:
				var horn := MeshInstance3D.new()
				var horn_mesh := PrismMesh.new()
				horn_mesh.size = Vector3(0.10,0.46,0.10) * float(entry.scale)
				horn.mesh = horn_mesh
				horn.position = Vector3(side * 0.16 * float(entry.scale),1.34 * float(entry.scale),-0.42 * float(entry.scale))
				horn.rotation.z = side * -0.35
				horn.material_override = _mat(Color(0.62,0.56,0.43),0.75)
				root.add_child(horn)
		if str(entry.kind) == "bird":
			var beak := MeshInstance3D.new()
			var beak_mesh := PrismMesh.new()
			beak_mesh.size = Vector3(0.15,0.12,0.32) * float(entry.scale)
			beak.mesh = beak_mesh
			beak.position = Vector3(0,0.88 * float(entry.scale),-0.68 * float(entry.scale))
			beak.material_override = _mat(Color(0.70,0.48,0.22),0.62)
			root.add_child(beak)
			for side in [-1.0,1.0]:
				var wing := MeshInstance3D.new()
				var wing_mesh := PrismMesh.new()
				wing_mesh.size = Vector3(0.60,0.16,0.56) * float(entry.scale)
				wing.mesh = wing_mesh
				wing.position = Vector3(side * 0.35 * float(entry.scale),0.64 * float(entry.scale),0)
				wing.rotation.z = side * 0.24
				wing.material_override = _mat(tint.darkened(0.13),0.92)
				wing.name = "FaunaWing_%s" % str(side)
				root.add_child(wing)


		elif str(entry.kind) == "moth":
			for side in [-1.0,1.0]:
				var wing := MeshInstance3D.new()
				var wing_mesh := PrismMesh.new()
				wing_mesh.size = Vector3(0.64,0.08,0.48) * float(entry.scale)
				wing.mesh = wing_mesh
				wing.position = Vector3(side * 0.36 * float(entry.scale),0.70 * float(entry.scale),0.0)
				wing.rotation.z = side * 0.35
				wing.material_override = _mat(tint.lightened(0.22),0.7)
				wing.name = "FaunaWing_%s" % str(side)
				root.add_child(wing)
		elif str(entry.kind) == "crab":
			for side in [-1.0,1.0]:
				var claw := MeshInstance3D.new()
				var claw_mesh := SphereMesh.new()
				claw_mesh.radius = 0.16 * float(entry.scale)
				claw.mesh = claw_mesh
				claw.position = Vector3(side * 0.52 * float(entry.scale),0.48 * float(entry.scale),-0.32 * float(entry.scale))
				claw.material_override = _mat(tint.lightened(0.16),0.78)
				root.add_child(claw)
		for side in [-1.0, 1.0]:
			for fore in [-1.0, 1.0]:
				var leg_pivot := Node3D.new()
				leg_pivot.position = Vector3(side * 0.20 * float(entry.scale),0.40 * float(entry.scale),fore * 0.25 * float(entry.scale))
				leg_pivot.name = "FaunaLeg_%s_%s" % [str(side),str(fore)]
				root.add_child(leg_pivot)
				var leg := MeshInstance3D.new()
				var leg_mesh := CapsuleMesh.new()
				leg_mesh.radius = 0.07 * float(entry.scale)
				leg_mesh.height = 0.48 * float(entry.scale)
				leg.mesh = leg_mesh
				leg.position.y = -0.20 * float(entry.scale)
				leg.material_override = _mat(tint.darkened(0.25), 0.95)
				leg_pivot.add_child(leg)
		var tail_pivot := Node3D.new()
		tail_pivot.name = "FaunaTailPivot"
		tail_pivot.position = Vector3(0,0.60 * float(entry.scale),0.46 * float(entry.scale))
		root.add_child(tail_pivot)
		var tail := MeshInstance3D.new()
		var tail_mesh := SphereMesh.new()
		tail_mesh.radius = 0.13 * float(entry.scale)
		tail_mesh.height = 0.22 * float(entry.scale)
		tail.mesh = tail_mesh
		tail.position = Vector3(0,0,0.18 * float(entry.scale))
		tail.material_override = _mat(tint.darkened(0.18), 0.95)
		tail_pivot.add_child(tail)
		_attach_authored_fauna(root, str(entry.name), float(entry.scale))


func _fauna_temperament(entry: Dictionary) -> String:
	# Keep familiar prey readable, make territorial species react to intrusion,
	# and reserve open aggression for dangerous wildlife.
	if bool(entry.get("protected", false)):
		return "protected"
	var kind := str(entry.get("kind", ""))
	if kind == "boar":
		return "aggressive"
	if kind in ["goat", "crab", "badger", "dog", "marten"]:
		return "defensive"
	return "passive"


func _fauna_health(entry: Dictionary) -> int:
	var kind := str(entry.get("kind", ""))
	if kind in ["crab", "tortoise", "badger", "boar"]:
		return 3
	return 2


func _fauna_attack_damage(entry: Dictionary) -> int:
	var kind := str(entry.get("kind", ""))
	if kind == "boar":
		return 8
	if kind in ["crab", "badger", "dog", "marten"]:
		return 5
	return 4


func _fauna_default_drop(entry: Dictionary) -> String:
	# Legacy fauna rows without an authored drop must still yield a material from
	# their home region instead of silently giving every animal Mireglass.
	var region_id := str(entry.get("region_id", _region_id_at(entry.get("pos", Vector3.ZERO))))
	var regional_drops := {
		"valdris":"material_07", "greyfen":"material_00", "cinderwatch":"material_01",
		"blackpine":"material_02", "highcrown":"material_16", "westreach":"material_04",
		"sunmere":"material_26", "southwatch":"material_06", "crownscar":"material_22",
		"vesper":"material_13"
	}
	return str(entry.get("drop", regional_drops.get(region_id, "material_00")))


func _fauna_asset_path(fauna_name: String) -> String:
	match fauna_name:
		"Westreach Cliff Gull":
			return "res://characters/cliff_gull.glb"
		"Sunmere Burrow Hare":
			return "res://characters/sunmere_burrow_hare.glb"
		"Southwatch Tideback Tortoise":
			return "res://characters/southwatch_tideback_tortoise.glb"
		"High Crown Snow Fox":
			return "res://characters/high_crown_snow_fox.glb"
		"Valdris Millstream Otter":
			return "res://characters/valdris_millstream_otter.glb"
		"Crownscar Soot Moth":
			return "res://characters/crownscar_soot_moth.glb"
		"Blackpine Pine Marten":
			return "res://characters/blackpine_pine_marten.glb"
		"Westreach Scree Skink":
			return "res://characters/westreach_scree_skink.glb"
		"Sunmere Harvest Badger":
			return "res://characters/sunmere_harvest_badger.glb"
		"Southwatch Keel Crab":
			return "res://characters/southwatch_keel_crab.glb"
		"High Crown Snow Grouse":
			return "res://characters/highcrown_snow_grouse.glb"
		"Valdris Ash-Shouldered Crow":
			return "res://characters/valdris_ash_shouldered_crow.glb"
		"Sunmere Longhorn":
			return "res://characters/quaternius/sunmere_longhorn_bull.gltf"
		"Sunmere Dusk-Wool Alpaca":
			return "res://characters/quaternius/sunmere_dusk_wool_alpaca.gltf"
		"High Crown Wickrunner Husky":
			return "res://characters/quaternius/highcrown_wickrunner_husky.gltf"
		"Valdris Meadow Stoat":
			return "res://characters/valdris_meadow_stoat.glb"
		"Greyfen Marsh Heron":
			return "res://characters/greyfen_marsh_heron.glb"
		"Cinderwatch Ash Goat":
			return "res://characters/cinderwatch_ash_goat.glb"
		"Blackpine Forest Deer":
			return "res://characters/blackpine_forest_stag.glb"
	return ""


func _attach_authored_fauna(animal: Area3D, fauna_name: String, fauna_scale: float) -> bool:
	var asset_path := _fauna_asset_path(fauna_name)
	if asset_path.is_empty():
		return false
	var packed := load(asset_path) as PackedScene
	if packed == null:
		push_warning("Wildlife asset could not be loaded; keeping procedural fallback for %s." % fauna_name)
		return false
	var authored := packed.instantiate() as Node3D
	if authored == null:
		push_warning("Wildlife asset root is not Node3D; keeping procedural fallback for %s." % fauna_name)
		return false
	var players := authored.find_children("*", "AnimationPlayer", true, false)
	if players.is_empty():
		authored.free()
		push_warning("Wildlife asset has no animation player; keeping procedural fallback for %s." % fauna_name)
		return false
	var animation_player := players[0] as AnimationPlayer
	for clip_name in ["idle", "walk", "run"]:
		if not animation_player.has_animation(clip_name):
			authored.free()
			push_warning("Wildlife asset is missing %s; keeping procedural fallback for %s." % [clip_name, fauna_name])
			return false
	for clip_name in ["idle", "walk", "run"]:
		animation_player.get_animation(clip_name).loop_mode = Animation.LOOP_LINEAR
	animation_player.name = "FaunaAnimationPlayer"
	animation_player.play("idle")
	authored.name = "AuthoredFaunaModel"
	authored.scale = Vector3.ONE * fauna_scale
	# Preserve the hunt Area3D and its CollisionShape3D; only hide the old render rig.
	for fallback_part in animal.get_children():
		if fallback_part is CollisionShape3D:
			continue
		if fallback_part is Node3D:
			(fallback_part as Node3D).visible = false
	animal.add_child(authored)
	animal.set_meta("authored_fauna_asset", asset_path)
	return true


func _update_ambient_ecology(delta: float) -> void:
	var player_pos := player.global_position if is_instance_valid(player) else Vector3(9999, 0, 9999)
	var clock := float(Time.get_ticks_msec()) * 0.001
	ambient_fauna_refresh_timer -= delta
	var player_moved_far := Vector2(player_pos.x - ambient_fauna_sort_origin.x, player_pos.z - ambient_fauna_sort_origin.z).length_squared() >= 64.0
	if ambient_fauna_refresh_timer <= 0.0 or player_moved_far:
		ambient_fauna_refresh_timer = AMBIENT_FAUNA_REFRESH_INTERVAL
		ambient_fauna_sort_origin = player_pos
		ambient_fauna_nodes.clear()
		for candidate in get_tree().get_nodes_in_group("ambient_fauna"):
			if not is_instance_valid(candidate) or not candidate is Node3D:
				continue
			var observed := candidate as Node3D
			if observed.global_position.distance_to(player_pos) < 18.0:
				var observed_id := str(observed.get_meta("fauna_id", str(observed.get_meta("fauna_name", "")).to_snake_case()))
				var seen_flag := "bestiary_fauna_seen_" + observed_id
				if not observed_id.is_empty() and not world_flags.has(seen_flag):
					world_flags.append(seen_flag)
					_record_quest_event("Field notes recorded: " + str(observed.get_meta("fauna_name", "regional wildlife")))
			ambient_fauna_nodes.append(observed)
		ambient_fauna_nodes.sort_custom(func(a: Node3D, b: Node3D) -> bool:
			return a.global_position.distance_squared_to(player_pos) < b.global_position.distance_squared_to(player_pos)
		)
		for animal_index in range(AMBIENT_FAUNA_ACTIVE_CAP, ambient_fauna_nodes.size()):
			var distant_animation := ambient_fauna_nodes[animal_index].find_child("FaunaAnimationPlayer", true, false) as AnimationPlayer
			if distant_animation != null and distant_animation.is_playing():
				distant_animation.stop()
	for animal_index in range(mini(AMBIENT_FAUNA_ACTIVE_CAP, ambient_fauna_nodes.size())):
		var animal := ambient_fauna_nodes[animal_index]
		if not is_instance_valid(animal):
			continue
		var home: Vector3 = animal.get_meta("home_position", animal.global_position)
		var target: Vector3 = animal.get_meta("roam_target", home)
		var distance_to_player: float = animal.global_position.distance_to(player_pos)
		var temperament := str(animal.get_meta("fauna_temperament", "passive"))
		var max_health := int(animal.get_meta("fauna_max_health", animal.get_meta("health", 1)))
		var provoked := int(animal.get_meta("health", max_health)) < max_health
		var alerted := bool(animal.get_meta("fauna_alerted", false))
		if temperament == "defensive" and not bool(animal.get_meta("fauna_protected", false)):
			if provoked or distance_to_player < 7.0:
				alerted = true
				animal.set_meta("fauna_alerted", true)
				if not animal.is_in_group("hostiles"):
					animal.add_to_group("hostiles")
					animal.add_to_group("fauna_combatants")
					animal.set_meta("fauna_telegraph", str(animal.get_meta("fauna_name", "The animal")) + " feels cornered and lashes out!")
			elif alerted and distance_to_player > 18.0:
				alerted = false
				animal.set_meta("fauna_alerted", false)
				animal.remove_from_group("hostiles")
				animal.remove_from_group("fauna_combatants")
				animal.set_meta("attack_winding_up", false)
				var faded_warning := animal.get_node_or_null("AttackWarning") as VisualInstance3D
				if faded_warning != null:
					faded_warning.visible = false
		if temperament == "aggressive" and not bool(animal.get_meta("fauna_protected", false)):
			alerted = true
		# Combat AI owns movement while a defensive creature is committed; passive
		# wildlife instead breaks away when the player comes close.
		if alerted and animal.is_in_group("hostiles"):
			continue
		var timer := float(animal.get_meta("decision_timer", 0.0)) - delta
		if distance_to_player < 8.0 and temperament in ["passive", "protected"]:
			var away: Vector3 = animal.global_position - player_pos
			away.y = 0.0
			if away.length_squared() < 0.01:
				away = Vector3.RIGHT
			target = animal.global_position + away.normalized() * 9.0
			timer = 1.4
		elif timer <= 0.0 or animal.global_position.distance_to(target) < 0.8:
			var offset := Vector3(randf_range(-5.0, 5.0), 0.0, randf_range(-5.0, 5.0))
			target = home + offset
			timer = randf_range(2.5, 6.0)
		animal.set_meta("roam_target", target)
		animal.set_meta("decision_timer", timer)
		var direction: Vector3 = target - animal.global_position
		direction.y = 0.0
		var moving: bool = direction.length() > 0.35
		var fauna_animation := animal.find_child("FaunaAnimationPlayer", true, false) as AnimationPlayer
		if fauna_animation != null:
			var desired_fauna_clip := "run" if moving and distance_to_player < 8.0 else ("walk" if moving else "idle")
			if not fauna_animation.has_animation(desired_fauna_clip):
				desired_fauna_clip = "walk" if moving else "idle"
			if fauna_animation.has_animation(desired_fauna_clip) and fauna_animation.current_animation != desired_fauna_clip:
				fauna_animation.play(desired_fauna_clip, 0.14)
		if moving:
			var speed := 1.7 if distance_to_player < 8.0 else 0.48
			var step: Vector3 = direction.normalized() * minf(direction.length(), speed * delta)
			var desired: Vector3 = animal.global_position + step
			var animal_region := str(animal.get_meta("region_id", ""))
			if animal_region == "vesper":
				desired.x = clampf(desired.x, 114.0, 234.0)
				desired.z = clampf(desired.z, -542.0, -418.0)
			desired.y = 1.38 if animal_region == "crownscar" else (0.06 if animal_region == "vesper" else _terrain_height(desired.x, desired.z))
			animal.global_position = desired
			animal.rotation.y = lerp_angle(animal.rotation.y, atan2(-direction.x, -direction.z), minf(1.0, delta * 4.0))
		var phase := float(animal.get_meta("motion_phase", 0.0))
		var scale_value := float(animal.get_meta("fauna_scale", 1.0))
		var species_region := str(animal.get_meta("region_id", ""))
		var ground_y := 1.38 if species_region == "crownscar" else _terrain_height(animal.global_position.x, animal.global_position.z)
		animal.global_position.y = ground_y + absf(sin(clock * (9.0 if moving else 2.0) + phase)) * (0.045 if moving else 0.018) * scale_value
		for part in animal.get_children():
			if not (part is Node3D):
				continue
			var part_name := str(part.name)
			if part_name.begins_with("FaunaLeg_"):
				var swing_side := -1.0 if part_name.contains("-1") else 1.0
				part.rotation.x = sin(clock * 8.0 + phase + swing_side) * (0.28 if moving else 0.025)
			elif part_name.begins_with("FaunaWing_"):
				var wing_side := -1.0 if part_name.ends_with("-1") else 1.0
				part.rotation.z = wing_side * (0.28 + sin(clock * 6.0 + phase) * 0.16)
			elif part_name == "FaunaTailPivot":
				part.rotation.y = sin(clock * 2.4 + phase) * 0.18
		if str(animal.get_meta("fauna_kind", "")) in ["bird","moth"]:
			animal.rotation.z = sin(clock * 2.4 + phase) * 0.035


func _update_hud():
	if not is_instance_valid(player):
		return
	health_bar.max_value = int(player.call("get_max_health"))
	health_bar.value = int(player.get("health"))
	mana_bar.max_value = int(player.call("get_max_mana"))
	mana_bar.value = int(player.get("mana"))
	stamina_bar.max_value = 100.0
	stamina_bar.value = float(player.get("stamina"))
	if is_instance_valid(provisions_bar):
		provisions_bar.max_value = 100.0
		provisions_bar.value = float(player.get("provisions"))
		provisions_bar.get_parent().visible = float(player.get("provisions")) < 75.0
	if is_instance_valid(exposure_bar):
		exposure_bar.max_value = 100.0
		exposure_bar.value = float(player.get("exposure"))
		exposure_bar.get_parent().visible = float(player.get("exposure")) < 75.0
	var xp_required := int(player.call("get_xp_to_next"))
	if xp_bar != null:
		xp_bar.max_value = maxi(1, xp_required)
		xp_bar.value = int(player.get("experience"))
	if level_label != null:
		level_label.text = "LEVEL %02d  ·  %s  ·  %d / %d XP" % [int(player.get("player_level")), str(player.get("archetype")).to_upper(), int(player.get("experience")), xp_required]
	# Keep the persistent objective focused on the main story. Side stories and
	# their exact steps remain in the Journal, avoiding a permanent quest-log
	# block that competes with the scene and subtitles.
	objective_label.text = "CURRENT THREAD\n" + objective
	inventory_label.text = "SUPPLIES  ·  1 POTION %d  /  2 AETHER %d" % [int(player.get("health_potions")), int(player.get("mana_vials"))]
	# The combat-relevant choice stays visible; armor, relic bindings, and supply
	# counts live in the Journal where they can be compared without crowding play.
	equipment_label.text = "READY  ·  %s  /  %s" % [str(player.get("equipped_weapon")), str(player.call("get_selected_spell_name"))]
	if is_instance_valid(inventory_details):
		inventory_details.text = _inventory_page_text()
	status_label.text = "WASD MOVE  ·  SHIFT RUN  ·  SPACE JUMP  ·  E INTERACT\nI JOURNAL  ·  M MAP  ·  F1 LESSON  ·  ESC PAUSE"
	_update_interaction_prompt()
	_update_objective_navigation()
	_update_world_markers()

func _update_interaction_prompt() -> void:
	if not is_instance_valid(interaction_prompt_panel) or not is_instance_valid(interaction_prompt_label):
		return
	if not is_instance_valid(player) or get_tree().paused or opening_cinematic_running:
		interaction_prompt_panel.visible = false
		return
	var prompt := str(player.call("get_interaction_prompt"))
	interaction_prompt_label.text = prompt
	interaction_prompt_panel.visible = not prompt.is_empty() and not (is_instance_valid(tutorial_panel) and tutorial_panel.visible)

func _objective_target() -> Vector3:
	var active_expansion := get_node_or_null("V40OpenWorldExpansion")
	if buried_chime_state == 2 and active_expansion != null and str(active_expansion.get("current_interior")) == "Veyron Cellar":
		return Vector3(0.0, -999.0, -1.0) if world_flags.has("cellar_rite_complete") else Vector3(0.0, -999.0, -7.0)
	if buried_chime_state == 1:
		return Vector3(-23.0, _terrain_height(-23.0, 18.0), 18.0)
	if buried_chime_state == 2:
		return Vector3(15.0, _terrain_height(15.0, -25.0), -25.0)
	if quest_stage == 0 or quest_stage == 3:
		return Vector3(3.0, _terrain_height(3.0, -8.0), -8.0)
	if quest_stage >= 4:
		return player.global_position
	if quest_stage == 1:
		return Vector3(4.0, _terrain_height(4.0, 27.0), 27.0)
	return Vector3(-3.0, _terrain_height(-3.0, 27.0), 27.0)

func _update_objective_navigation() -> void:
	if not is_instance_valid(player) or not is_instance_valid(navigation_label):
		return
	navigation_label.visible = not (is_instance_valid(tutorial_panel) and tutorial_panel.visible)
	if is_instance_valid(navigation_plate):
		navigation_plate.visible = true
	if buried_chime_state == 3:
		navigation_label.text = "✦  A BELL WITHOUT A HAND  ·  COMPLETE"
		return
	if buried_chime_state == 1 or buried_chime_state == 2:
		var mission_target := _objective_target()
		var mission_offset := mission_target - player.global_position
		var mission_distance := Vector2(mission_offset.x, mission_offset.z).length()
		var mission_bearing := fposmod(rad_to_deg(atan2(mission_offset.x, -mission_offset.z)), 360.0)
		var mission_relative := fposmod(mission_bearing - rad_to_deg(player.rotation.y) + 360.0, 360.0)
		var mission_direction := "N" if mission_relative < 22.5 or mission_relative >= 337.5 else ("NE" if mission_relative < 67.5 else ("E" if mission_relative < 112.5 else ("SE" if mission_relative < 157.5 else ("S" if mission_relative < 202.5 else ("SW" if mission_relative < 247.5 else ("W" if mission_relative < 292.5 else "NW"))))))
		navigation_label.text = "◆  %dm  ·  %s" % [int(mission_distance), mission_direction]
		return
	if quest_stage >= 4:
		navigation_label.text = "✦  CHAPTER I COMPLETE  ·  THE ROAD REMAINS"
		return
	var target := _objective_target()
	var offset := target - player.global_position
	var distance := Vector2(offset.x, offset.z).length()
	var bearing := fposmod(rad_to_deg(atan2(offset.x, -offset.z)), 360.0)
	var relative := fposmod(bearing - rad_to_deg(player.rotation.y) + 360.0, 360.0)
	var direction := "N" if relative < 22.5 or relative >= 337.5 else ("NE" if relative < 67.5 else ("E" if relative < 112.5 else ("SE" if relative < 157.5 else ("S" if relative < 202.5 else ("SW" if relative < 247.5 else ("W" if relative < 292.5 else "NW"))))))
	navigation_label.text = "◆  %dm  ·  %s" % [int(distance), direction]

func _update_world_markers() -> void:
	var marker_states := {
		"Mira": quest_stage == 0 or quest_stage == 3,
		"Hollowborn": quest_stage == 1,
		"Memory Seal": quest_stage == 2
	}
	for npc_name in marker_states.keys():
		var npc := get_node_or_null(NodePath(str(npc_name)))
		if npc == null:
			continue
		var marker := npc.get_node_or_null("CharacterModel/QuestMarker") as Label3D
		if marker != null:
			marker.visible = bool(marker_states[npc_name])

func show_message(t: String):
	message.text = t
	message.visible = true
	var subtitle_duration := clampf(3.2 + float(t.length()) * 0.035, 4.0, 10.0)
	await get_tree().create_timer(subtitle_duration).timeout
	if is_instance_valid(message) and message.text == t:
		message.text = ""
		message.visible = false

func _position_for_save() -> Vector3:
	if not is_instance_valid(player):
		return Vector3(0, 0.08, 15)
	if player.get("authored_traversal_active") == true:
		var safe_traversal_position: Vector3 = player.get("authored_traversal_save_position")
		return safe_traversal_position if safe_traversal_position != Vector3.ZERO else Vector3(0, 0.08, 15)
	var expansion := get_node_or_null("V40OpenWorldExpansion")
	if expansion != null and str(expansion.get("current_interior")) != "":
		var return_to: Vector3 = expansion.get("return_position")
		return return_to
	return player.global_position

func _save_slot_path(slot: int) -> String:
	return "%s%d.cfg" % [save_slot_prefix, slot] if slot >= 1 and slot <= SAVE_SLOT_COUNT else ""

func _legacy_save_exists() -> bool:
	return FileAccess.file_exists("user://ashen_crown_save.cfg")

func _slot_file_exists(slot: int) -> bool:
	var path := _save_slot_path(slot)
	return not path.is_empty() and FileAccess.file_exists(path)

func _slot_read_path(slot: int) -> String:
	var slot_path := _save_slot_path(slot)
	if not slot_path.is_empty() and FileAccess.file_exists(slot_path):
		return slot_path
	if slot == 1 and _legacy_save_exists():
		return "user://ashen_crown_save.cfg"
	return ""

func _copy_legacy_to_slot_one() -> bool:
	var slot_one := _save_slot_path(1)
	if FileAccess.file_exists(slot_one):
		return true
	var legacy := "user://ashen_crown_save.cfg"
	if not FileAccess.file_exists(legacy):
		return false
	var copy_error := DirAccess.copy_absolute(ProjectSettings.globalize_path(legacy), ProjectSettings.globalize_path(slot_one))
	if copy_error != OK:
		push_warning("Could not preserve the legacy chronicle as save slot 1 (error %d)." % copy_error)
		return false
	return true

func _initialize_save_slots() -> void:
	active_save_slot = 0
	autosave_suspended = false
	var profile := ConfigFile.new()
	if profile.load(save_slot_state_path) == OK:
		var remembered_slot := clampi(int(profile.get_value("slots", "last_slot", 0)), 0, SAVE_SLOT_COUNT)
		if remembered_slot > 0 and _slot_file_exists(remembered_slot):
			active_save_slot = remembered_slot
			save_path = _save_slot_path(remembered_slot)
			return
	for slot in range(1, SAVE_SLOT_COUNT + 1):
		if _slot_file_exists(slot):
			active_save_slot = slot
			save_path = _save_slot_path(slot)
			return
	# Do not eagerly migrate or rewrite a user's original single-file chronicle.
	save_path = "user://ashen_crown_save.cfg"

func has_any_save() -> bool:
	if _legacy_save_exists() or has_recovery_save():
		return true
	for slot in range(1, SAVE_SLOT_COUNT + 1):
		if _slot_file_exists(slot):
			return true
	return false

func _objective_fallback_for_stage(stage: int) -> String:
	var objectives: Array[String] = [
		"Speak with Mira at the village well.",
		"Follow the road east and defeat the Hollowborn near the old mill.",
		"Enter the old mill and inspect the memory seal.",
		"Return to Mira at the village well.",
		"Chapter I complete — prepare to leave Valdris."
	]
	return objectives[clampi(stage, 0, objectives.size() - 1)]

func _save_preview_region(position: Vector3) -> String:
	if position.x > 750.0 and position.z > 750.0: return "HEARTFIRE"
	if position.x > 375.0 and position.z < 30.0 and position.z > -145.0: return "CROWNSCAR"
	if position.x > 100.0 and position.x < 250.0 and position.z < -400.0: return "VESPER"
	if position.x < -250.0: return "WESTREACH"
	if position.x < -55.0 and position.z > -65.0 and position.z < 85.0: return "GREYFEN"
	if position.x > 55.0 and position.x < 205.0 and position.z > -90.0 and position.z < 100.0: return "CINDERWATCH"
	if position.x > 205.0 and position.z > -110.0 and position.z < 120.0: return "SUNMERE"
	if position.z > 175.0: return "SOUTHWATCH"
	if position.z < -90.0 and position.x < -70.0: return "BLACKPINE"
	if position.z < -200.0: return "HIGH CROWN"
	return "VALDRIS"

func get_save_slot_preview(slot: int) -> Dictionary:
	var source_path := _slot_read_path(slot)
	var result := {"slot":slot, "exists":false, "occupied":false, "loadable":false, "legacy":false, "chapter":"EMPTY", "objective":"No chronicle recorded.", "level":0, "region":"—", "saved_unix_time":0}
	if source_path.is_empty(): return result
	# Keep unreadable or newer-version files visibly occupied so a slot picker
	# cannot mistake them for empty slots and offer a destructive replacement.
	result["exists"] = true
	result["occupied"] = true
	result["legacy"] = source_path == "user://ashen_crown_save.cfg"
	var config := ConfigFile.new()
	if config.load(source_path) != OK:
		result["chapter"] = "UNREADABLE"
		result["objective"] = "This chronicle could not be read. It has not been changed."
		return result
	var version := int(config.get_value("meta", "save_version", 1))
	if version > 19:
		result["chapter"] = "NEWER VERSION"
		result["objective"] = "This chronicle was made by a newer game version."
		return result
	var stage := clampi(int(config.get_value("progress", "quest_stage", 0)), 0, 4)
	var chapter_names := ["NAMES IN THE ASH", "NAMES IN THE ASH", "NAMES IN THE ASH", "NAMES IN THE ASH", "THE REGIONAL TESTIMONIES"]
	var position: Vector3 = config.get_value("progress", "player_position", Vector3(0, 0.08, 15))
	result["loadable"] = true
	result["chapter"] = str(chapter_names[stage])
	result["objective"] = str(config.get_value("progress", "objective", _objective_fallback_for_stage(stage)))
	result["level"] = clampi(int(config.get_value("progress", "player_level", 1)), 1, 40)
	result["region"] = _save_preview_region(position)
	result["saved_unix_time"] = int(config.get_value("meta", "saved_unix_time", 0))
	return result

func get_save_slots() -> Array[Dictionary]:
	var previews: Array[Dictionary] = []
	for slot in range(1, SAVE_SLOT_COUNT + 1): previews.append(get_save_slot_preview(slot))
	return previews

func has_recovery_save() -> bool:
	return FileAccess.file_exists(recovery_save_path)

func get_recovery_preview() -> Dictionary:
	var result := {"exists":false, "occupied":false, "loadable":false, "chapter":"NO RECOVERY", "objective":"No automatic checkpoint recorded.", "level":1, "region":"—", "saved_unix_time":0}
	if not has_recovery_save():
		return result
	result["exists"] = true
	result["occupied"] = true
	var config := ConfigFile.new()
	if config.load(recovery_save_path) != OK:
		result["chapter"] = "UNREADABLE RECOVERY"
		result["objective"] = "This checkpoint could not be read. Your manual Chronicles are untouched."
		return result
	var version := int(config.get_value("meta", "save_version", 1))
	if version > 19:
		result["chapter"] = "NEWER VERSION"
		result["objective"] = "This checkpoint was made by a newer game version."
		return result
	var stage := clampi(int(config.get_value("progress", "quest_stage", 0)), 0, 4)
	var chapter_names := ["NAMES IN THE ASH", "NAMES IN THE ASH", "NAMES IN THE ASH", "NAMES IN THE ASH", "THE REGIONAL TESTIMONIES"]
	var raw_position: Variant = config.get_value("progress", "player_position", Vector3(0, 0.08, 15))
	if not raw_position is Vector3:
		result["chapter"] = "INVALID RECOVERY"
		result["objective"] = "This checkpoint has invalid location data. Your manual Chronicles are untouched."
		return result
	var position: Vector3 = raw_position
	result["loadable"] = true
	result["chapter"] = str(chapter_names[stage])
	result["objective"] = str(config.get_value("progress", "objective", _objective_fallback_for_stage(stage)))
	result["level"] = clampi(int(config.get_value("progress", "player_level", 1)), 1, 40)
	result["region"] = _save_preview_region(position)
	result["saved_unix_time"] = int(config.get_value("meta", "saved_unix_time", 0))
	return result

func load_recovery() -> void:
	var preview := get_recovery_preview()
	if not bool(preview.get("loadable", false)):
		show_message("No readable recovery checkpoint is available. Your manual Chronicles are untouched.")
		return
	load_game(RECOVERY_LOAD_SENTINEL)

func save_recovery_checkpoint() -> bool:
	if creative_test_mode:
		show_message("Creative test session: saving is disabled until you restart the game.")
		return false
	var saved := save_progress_silent()
	show_message("Recovery checkpoint saved." if saved else "Could not save the recovery checkpoint.")
	return saved

func _remember_active_save_slot(slot: int) -> void:
	if slot < 1 or slot > SAVE_SLOT_COUNT: return
	var profile := ConfigFile.new()
	profile.set_value("slots", "last_slot", slot)
	profile.save(save_slot_state_path)
	active_save_slot = slot

func _prepare_new_journey_save_target() -> void:
	autosave_suspended = false
	if creative_test_mode:
		active_save_slot = 0
		autosave_suspended = true
		return
	# A legacy chronicle is kept byte-for-byte in slot 1 before a fresh run uses
	# another slot. This protects Continue instead of silently replacing it.
	if _legacy_save_exists() and not _slot_file_exists(1):
		if not _copy_legacy_to_slot_one():
			active_save_slot = 0
			autosave_suspended = true
			show_message("The existing chronicle could not be preserved. Your new journey will not autosave over it.")
			return
	for slot in range(1, SAVE_SLOT_COUNT + 1):
		if not _slot_file_exists(slot):
			active_save_slot = slot
			save_path = _save_slot_path(slot)
			_remember_active_save_slot(slot)
			return
	active_save_slot = 0
	autosave_suspended = true
	show_message("All eight chronicle slots are occupied. Your new journey is not being saved over them; choose a slot to replace before saving.")

func save_game_to_slot(slot: int, allow_overwrite: bool = false) -> bool:
	if creative_test_mode:
		show_message("Creative test session: chronicle saves are disabled until you restart the game.")
		return false
	if slot < 1 or slot > SAVE_SLOT_COUNT:
		show_message("Choose one of the eight chronicle slots.")
		return false
	var occupied := _slot_file_exists(slot) or (slot == 1 and active_save_slot == 0 and _legacy_save_exists())
	if occupied and not allow_overwrite:
		show_message("That chronicle slot is occupied. Review its preview and confirm replacement first.")
		return false
	if slot == 1 and not _slot_file_exists(1) and _legacy_save_exists() and not _copy_legacy_to_slot_one():
		show_message("The existing chronicle could not be preserved, so this slot was left untouched.")
		return false
	save_path = _save_slot_path(slot)
	active_save_slot = slot
	autosave_suspended = false
	return save_game()

func load_game_from_slot(slot: int) -> void:
	load_game(slot)

func save_game() -> bool:
	if creative_test_mode:
		show_message("Creative test session: saving is disabled until you restart the game.")
		return false
	if autosave_suspended:
		show_message("All chronicle slots are occupied. No existing save was overwritten.")
		return false
	if active_save_slot == 0 and save_path == "user://ashen_crown_save.cfg" and _legacy_save_exists():
		if not _copy_legacy_to_slot_one():
			show_message("The existing chronicle could not be preserved. It was not overwritten.")
			return false
		save_path = _save_slot_path(1)
		_remember_active_save_slot(1)
	var config := ConfigFile.new()
	config.set_value("meta", "save_version", 19)
	config.set_value("meta", "saved_unix_time", int(Time.get_unix_time_from_system()))
	config.set_value("meta", "field_needs_schema", 1)
	config.set_value("progress", "quest_stage", quest_stage)
	config.set_value("progress", "objective", str(objective).substr(0, 240))
	config.set_value("progress", "quest_history", PackedStringArray(quest_history))
	config.set_value("accessibility", "subtitle_font_size", subtitle_font_size)
	config.set_value("accessibility", "subtitle_background_alpha", subtitle_background_alpha)
	config.set_value("codex", "entries", PackedStringArray(codex_entries))
	config.set_value("progress", "player_position", _position_for_save())
	config.set_value("progress", "player_rotation_y", player.global_rotation.y if is_instance_valid(player) else 0.0)
	config.set_value("progress", "health", int(player.get("health")) if is_instance_valid(player) else 100)
	config.set_value("progress", "mana", int(player.get("mana")) if is_instance_valid(player) else 60)
	config.set_value("progress", "stamina", float(player.get("stamina")) if is_instance_valid(player) else 100.0)
	config.set_value("progress", "provisions", float(player.get("provisions")) if is_instance_valid(player) else 100.0)
	config.set_value("progress", "exposure", float(player.get("exposure")) if is_instance_valid(player) else 100.0)
	config.set_value("progress", "selected_spell", int(player.get("selected_spell")) if is_instance_valid(player) else 0)
	config.set_value("progress", "player_level", int(player.get("player_level")) if is_instance_valid(player) else 1)
	config.set_value("progress", "experience", int(player.get("experience")) if is_instance_valid(player) else 0)
	config.set_value("progress", "skill_points", int(player.get("skill_points")) if is_instance_valid(player) else 0)
	config.set_value("progress", "attribute_points", int(player.get("attribute_points")) if is_instance_valid(player) else 0)
	config.set_value("progress", "archetype", str(player.get("archetype")) if is_instance_valid(player) else "Vanguard")
	config.set_value("inventory", "health_potions", int(player.get("health_potions")) if is_instance_valid(player) else 2)
	config.set_value("inventory", "mana_vials", int(player.get("mana_vials")) if is_instance_valid(player) else 1)
	config.set_value("inventory", "collected_pickups", collected_pickups)
	config.set_value("inventory", "weapon", str(player.get("equipped_weapon")) if is_instance_valid(player) else "Worn Sword")
	config.set_value("inventory", "weapon_id", str(player.get("equipped_weapon_id")) if is_instance_valid(player) else "worn_sword")
	config.set_value("inventory", "weapon_bonus", int(player.get("weapon_bonus")) if is_instance_valid(player) else 0)
	config.set_value("inventory", "armor", str(player.get("equipped_armor")) if is_instance_valid(player) else "Traveler's Coat")
	config.set_value("inventory", "armor_id", str(player.get("equipped_armor_id")) if is_instance_valid(player) else "traveler_coat")
	config.set_value("inventory", "armor_defense", int(player.get("armor_defense")) if is_instance_valid(player) else 0)
	config.set_value("inventory", "item_stacks", player.get("item_stacks") if is_instance_valid(player) else {})
	config.set_value("inventory", "equipped_relics", player.get("equipped_relics") if is_instance_valid(player) else ["", ""])
	config.set_value("world", "defeated_enemies", defeated_enemies)
	config.set_value("world", "loot_spawned", loot_spawned)
	config.set_value("world", "loot_position", loot_position)
	config.set_value("world", "loot_type", loot_type)
	config.set_value("world", "side_quest_state", side_quest_state)
	config.set_value("world", "memory_fragments", memory_fragments)
	config.set_value("world", "world_flags", world_flags)
	config.set_value("world", "lantern_quest_state", lantern_quest_state)
	config.set_value("world", "drowned_ledger_state", drowned_ledger_state)
	config.set_value("world", "ledger_pages", ledger_pages)
	config.set_value("world", "iron_debt_state", iron_debt_state)
	config.set_value("world", "iron_tallies", iron_tallies)
	config.set_value("world", "watch_quest_state", watch_quest_state)
	config.set_value("world", "watch_relics", watch_relics)
	config.set_value("world", "buried_chime_state", buried_chime_state)
	config.set_value("world", "cellar_puzzle_step", cellar_puzzle_step)
	config.set_value("world", "npc_talk_counts", npc_talk_counts)
	config.set_value("world", "npc_dispositions", npc_dispositions)
	config.set_value("world", "npc_routine_states", npc_routine_states)
	config.set_value("world", "dialogue_choice_schema", 1)
	config.set_value("world", "time_of_day", time_of_day)
	config.set_value("world", "weather_state", weather_state)
	config.set_value("world", "weather_change_timer", weather_change_timer)
	var expansion = get_node_or_null("V40OpenWorldExpansion")
	if expansion != null:
		expansion.call("save_to_config", config)
	var error := config.save(save_path)
	show_message("Game saved." if error == OK else "Could not save the game.")
	if error == OK and active_save_slot >= 1:
		_remember_active_save_slot(active_save_slot)
	return error == OK

func _restore_world_pickups():
	# Rebuild from the selected save so loading older progress restores items.
	for pickup in get_tree().get_nodes_in_group("pickups"):
		pickup.free()
	var static_pickups := [
		["HealthPotion_Well", Vector3(-3, 0.15, -5), "health_potion"],
		["AetherVial_Tomas", Vector3(-7, 0.15, 10), "mana_vial"],
		["Millwarden_Blade", Vector3(5, 0.2, 31), "iron_sword"],
		["Ashguard_Mantle", Vector3(-5, 0.2, 31), "ashguard"],
		["MemoryFragment_Well", Vector3(-4,0.2,-11), "memory_shard"],
		["MemoryFragment_Road", Vector3(20,0.2,22), "memory_shard"],
		["MemoryFragment_Mill", Vector3(-7,0.2,37), "memory_shard"],
		["Blackpine Memory Shard", Vector3(-28,0.3,-54), "memory_shard"],
		["Tracker's Cache", Vector3(30,0.3,-44), "health_potion"]
	]
	for entry in static_pickups:
		var pickup_name: String = entry[0]
		if not collected_pickups.has(pickup_name):
			_make_pickup(pickup_name, entry[1], entry[2])
	# The Veyron Heirloom is spawned inside the authored cellar, never on the hatch.
	if loot_spawned and not collected_pickups.has("Hollowborn_Loot"):
		_make_pickup("Hollowborn_Loot", loot_position, loot_type)


func _restore_world_enemies():
	# Rebuild every authored hostile, not just the chapter boss. Otherwise loading
	# a save silently removes the Blackpine encounters from the world.
	for enemy in get_tree().get_nodes_in_group("hostiles"):
		enemy.free()
	enemy_attack_timers.clear()
	enemy_windup_timers.clear()
	if quest_stage < 2 and not defeated_enemies.has("Hollowborn"):
		_make_npc("Hollowborn", Vector3(4, 0, 27), Color(0.25, 0.58, 0.63), "The Hollowborn whispers your name...", true)
	if not defeated_enemies.has("Ashbound Stalker"):
		_make_npc("Ashbound Stalker", Vector3(-17, 0, -47), Color(0.25, 0.31, 0.29), "Ashbound Stalker: The path remembers your footsteps.", true)
	if not defeated_enemies.has("Wailer"):
		_make_npc("Wailer", Vector3(38, 0, -57), Color(0.34, 0.43, 0.48), "Wailer: Leave the names beneath the roots.", true)
	var dungeon_bosses: Array[Dictionary] = [
		{"id":"greyfen_silt_cathedral","gate":"The Silt Cathedral"},
		{"id":"cinderwatch_underfurnace","gate":"The Underfurnace Gate"},
		{"id":"blackpine_root_hollow","gate":"Root Choir Hollow"},
		{"id":"highcrown_starless_vault","gate":"The Starless Vault"},
		{"id":"westreach_gull_king_grave","gate":"Gull King's Grave"},
		{"id":"sunmere_buried_granary","gate":"The Buried Granary"},
		{"id":"southwatch_salt_grotto","gate":"The Salt Mother's Grotto"}
	]
	for dungeon: Dictionary in dungeon_bosses:
		var puzzle_flag := "dungeon_puzzle_" + str(dungeon["id"])
		if world_flags.has(puzzle_flag):
			var gate := get_node_or_null(NodePath(str(dungeon["gate"]))) as Area3D
			if gate != null:
				var sentinel_name := "SealSentinel_" + str(dungeon["id"])
				var boss_name := str(gate.get_meta("boss_name", "Guardian"))
				if not defeated_enemies.has(sentinel_name):
					_spawn_dungeon_sentinel(gate)
				elif not defeated_enemies.has(boss_name):
					_spawn_biome_boss(gate)
	# Fauna are built before the title screen, while the loaded world flags are
	# applied later. Reconcile them here on Continue and New Journey so hunted
	# animals stay gone in a save and return when a fresh journey clears flags.
	for animal in get_tree().get_nodes_in_group("ambient_fauna"):
		if is_instance_valid(animal):
			animal.free()
	_build_v88_regional_ecology()


func _sanitize_saved_string_array(value: Variant) -> Array:
	var result: Array = []
	if value is Array or value is PackedStringArray:
		for item in value:
			var clean := str(item).strip_edges()
			if not clean.is_empty() and not result.has(clean):
				result.append(clean)
	return result

func _sanitize_saved_dictionary(value: Variant) -> Dictionary:
	return value if value is Dictionary else {}

func _repair_equipped_gear_ownership(config: ConfigFile) -> void:
	# Legacy saves can name the last equipped item without its separate ownership
	# marker. An item that was already equipped is valid progress, so restore its
	# inventory ownership before the guarded equip path runs.
	if not is_instance_valid(player):
		return
	var saved_weapon_id := str(config.get_value("inventory", "weapon_id", "worn_sword"))
	if saved_weapon_id != "worn_sword" and not player.call("get_weapon_info", saved_weapon_id).is_empty():
		var weapon_flag := "owned_weapon_" + saved_weapon_id
		if not world_flags.has(weapon_flag):
			world_flags.append(weapon_flag)
	var saved_armor_id := str(config.get_value("inventory", "armor_id", "traveler_coat"))
	if not player.call("get_armor_info", saved_armor_id).is_empty():
		var armor_flag := "owned_armor_" + saved_armor_id
		if not world_flags.has(armor_flag):
			world_flags.append(armor_flag)
	var saved_relics: Variant = config.get_value("inventory", "equipped_relics", [])
	if saved_relics is Array or saved_relics is PackedStringArray:
		for slot_index in range(mini(2, saved_relics.size())):
			var relic_id := str(saved_relics[slot_index])
			if relic_id.is_empty() or player.call("get_relic_info", relic_id).is_empty():
				continue
			var relic_flag := "owned_relic_" + relic_id
			if not world_flags.has(relic_flag):
				world_flags.append(relic_flag)

func load_game(slot: int = -1):
	var previous_save_path := save_path
	var previous_active_save_slot := active_save_slot
	var loaded_legacy_save := false
	if slot == RECOVERY_LOAD_SENTINEL:
		if not has_recovery_save():
			show_message("No recovery checkpoint found. Your manual Chronicles are untouched.")
			return
		save_path = recovery_save_path
		active_save_slot = 0
	elif slot >= 1 and slot <= SAVE_SLOT_COUNT:
		var selected_path := _slot_read_path(slot)
		if selected_path.is_empty():
			show_message("That chronicle slot is empty.")
			return
		save_path = selected_path
		active_save_slot = slot if selected_path == _save_slot_path(slot) else 0
	elif active_save_slot >= 1 and active_save_slot <= SAVE_SLOT_COUNT and _slot_file_exists(active_save_slot):
		save_path = _save_slot_path(active_save_slot)
	elif not FileAccess.file_exists(save_path):
		var fallback_path := ""
		for candidate_slot in range(1, SAVE_SLOT_COUNT + 1):
			fallback_path = _slot_read_path(candidate_slot)
			if not fallback_path.is_empty():
				active_save_slot = candidate_slot if fallback_path == _save_slot_path(candidate_slot) else 0
				break
		if fallback_path.is_empty():
			show_message("No chronicle found. Begin a journey or save at a safe place.")
			return
		save_path = fallback_path
	loaded_legacy_save = save_path == "user://ashen_crown_save.cfg"
	var config := ConfigFile.new()
	var error := config.load(save_path)
	if error != OK:
		if slot == RECOVERY_LOAD_SENTINEL:
			save_path = previous_save_path
			active_save_slot = previous_active_save_slot
		show_message("The recovery checkpoint could not be read; manual Chronicles are untouched." if slot == RECOVERY_LOAD_SENTINEL else "No save found yet. Use F5 for a recovery checkpoint or save at a Chronicle stand.")
		return
	var version := int(config.get_value("meta", "save_version", 1))
	if version > 19:
		if slot == RECOVERY_LOAD_SENTINEL:
			save_path = previous_save_path
			active_save_slot = previous_active_save_slot
		show_message("This save was made by a newer game version.")
		return
	# Copy legacy progress before restore-time achievement repair or another
	# automatic event can write. The original remains as an untouched backup.
	if loaded_legacy_save and not _slot_file_exists(1):
		if _copy_legacy_to_slot_one():
			save_path = _save_slot_path(1)
			_remember_active_save_slot(1)
		else:
			autosave_suspended = true
	quest_stage = clampi(int(config.get_value("progress", "quest_stage", 0)), 0, 4)
	subtitle_font_size = clampi(int(config.get_value("accessibility", "subtitle_font_size", 18)), 14, 28)
	subtitle_background_alpha = clampf(float(config.get_value("accessibility", "subtitle_background_alpha", 0.88)), 0.35, 0.98)
	if is_instance_valid(message):
		message.add_theme_font_size_override("font_size", subtitle_font_size)
		var subtitle_box := message.get_theme_stylebox("normal") as StyleBoxFlat
		if subtitle_box != null:
			var adjusted_box := subtitle_box.duplicate() as StyleBoxFlat
			adjusted_box.bg_color.a = subtitle_background_alpha
			message.add_theme_stylebox_override("normal", adjusted_box)
	var saved_codex = config.get_value("codex", "entries", PackedStringArray())
	codex_entries.clear()
	if saved_codex is Array or saved_codex is PackedStringArray:
		for codex_entry in saved_codex:
			codex_entries.append(str(codex_entry))
	var saved_history = config.get_value("progress", "quest_history", PackedStringArray())
	quest_history.clear()
	if saved_history is Array or saved_history is PackedStringArray:
		for history_entry in saved_history:
			quest_history.append(str(history_entry))
	var saved_objective := ""
	if config.has_section_key("progress", "objective"):
		saved_objective = str(config.get_value("progress", "objective", "")).strip_edges()
	var saved_pickups = config.get_value("inventory", "collected_pickups", [])
	var saved_defeated = config.get_value("world", "defeated_enemies", [])
	collected_pickups = _sanitize_saved_string_array(saved_pickups)
	defeated_enemies = _sanitize_saved_string_array(saved_defeated)
	loot_spawned = bool(config.get_value("world", "loot_spawned", false))
	loot_position = config.get_value("world", "loot_position", Vector3.ZERO)
	if version < 18 and loot_position is Vector3:
		loot_position += _frontier_offset_for_point(loot_position)
	loot_type = str(config.get_value("world", "loot_type", "health_potion"))
	side_quest_state = clampi(int(config.get_value("world", "side_quest_state", 0)), 0, 2)
	memory_fragments = clampi(int(config.get_value("world", "memory_fragments", 0)), 0, 3)
	var saved_flags = config.get_value("world", "world_flags", [])
	world_flags = _sanitize_saved_string_array(saved_flags)
	var repaired_gullwatch_signal_save := _repair_gullwatch_signal_save()
	_repair_equipped_gear_ownership(config)
	if is_instance_valid(thatchmere_corridor):
		thatchmere_corridor.call("restore_saved_state")
	_refresh_field_flora()
	_refresh_tomas_memory_marker()
	# Older saves restored the bell before the signal's moral choice existed. Preserve that audible ending.
	if world_flags.has("blackpine_watch_restored") and not world_flags.has("blackpine_watch_resolved"):
		world_flags.append("blackpine_watch_resolved")
		world_flags.append("blackpine_watch_rung")
	crownscar_unlocked = world_flags.has("crownscar_unlocked")
	var loaded_ilyra_marker := get_node_or_null("Ilyra Venn/CharacterModel/VesperQuestMarker") as Label3D
	var loaded_noll_marker := get_node_or_null("Noll Fen/CharacterModel/VesperQuestMarker") as Label3D
	if loaded_ilyra_marker != null:
		loaded_ilyra_marker.visible = world_flags.has("vesper_route_open") and not world_flags.has("vesper_refrain_started")
	if loaded_noll_marker != null:
		loaded_noll_marker.visible = world_flags.has("vesper_refrain_started") and world_flags.has("vesper_clue_chamber") and world_flags.has("vesper_clue_saltglass") and not world_flags.has("vesper_refrain_resolved")
	lantern_quest_state = clampi(int(config.get_value("world", "lantern_quest_state", 0)), 0, 2)
	_refresh_lantern_states()
	drowned_ledger_state = clampi(int(config.get_value("world", "drowned_ledger_state", 0)), 0, 2)
	ledger_pages = clampi(int(config.get_value("world", "ledger_pages", 0)), 0, 3)
	iron_debt_state = clampi(int(config.get_value("world", "iron_debt_state", 0)), 0, 2)
	iron_tallies = clampi(int(config.get_value("world", "iron_tallies", 0)), 0, 3)
	watch_quest_state = clampi(int(config.get_value("world", "watch_quest_state", 0)), 0, 2)
	watch_relics = clampi(int(config.get_value("world", "watch_relics", 0)), 0, 3)
	buried_chime_state = clampi(int(config.get_value("world", "buried_chime_state", 0)), 0, 3)
	cellar_puzzle_step = clampi(int(config.get_value("world", "cellar_puzzle_step", 0)), 0, 3)
	if buried_chime_state == 0 and quest_stage >= 4 and world_flags.has("bell_secret"):
		buried_chime_state = 2
	var saved_talk_counts = config.get_value("world", "npc_talk_counts", {})
	npc_talk_counts = _sanitize_saved_dictionary(saved_talk_counts)
	var saved_dispositions = config.get_value("world", "npc_dispositions", {})
	npc_dispositions = _sanitize_saved_dictionary(saved_dispositions)
	for resident_name in npc_dispositions.keys():
		var resident_node := get_node_or_null(NodePath(str(resident_name)))
		if resident_node != null:
			resident_node.set_meta("disposition", str(npc_dispositions[resident_name]))
	var saved_routines = config.get_value("world", "npc_routine_states", {})
	npc_routine_states = _sanitize_saved_dictionary(saved_routines)
	for routine_name in npc_routine_states.keys():
		var routine_node := get_node_or_null(NodePath(str(routine_name)))
		if routine_node != null:
			routine_node.set_meta("schedule_state", str(npc_routine_states[routine_name]))
	time_of_day = fposmod(float(config.get_value("world", "time_of_day", time_of_day)), 1.0)
	weather_state = str(config.get_value("world", "weather_state", "Clear"))
	if not ["Clear", "Overcast", "Rain"].has(weather_state):
		weather_state = "Clear"
	weather_change_timer = clampf(float(config.get_value("world", "weather_change_timer", 145.0)), 10.0, 600.0)
	weather_target_intensity = 1.0 if weather_state == "Rain" else (0.34 if weather_state == "Overcast" else 0.0)
	var expansion = get_node_or_null("V40OpenWorldExpansion")
	if expansion != null:
		expansion.call("load_from_config", config)
	_restore_world_pickups()
	_restore_world_enemies()
	_apply_weather_state()
	_update_daylight()
	if is_instance_valid(player):
		player.set("player_level", clampi(int(config.get_value("progress", "player_level", 1)), 1, 40))
		player.set("experience", maxi(0, int(config.get_value("progress", "experience", 0))))
		player.set("skill_points", clampi(int(config.get_value("progress", "skill_points", 0)), 0, 999))
		player.set("attribute_points", clampi(int(config.get_value("progress", "attribute_points", 0)), 0, 999))
		var saved_stacks := _sanitize_saved_dictionary(config.get_value("inventory", "item_stacks", {}))
		if int(config.get_value("meta", "field_needs_schema", 0)) < 1:
			if int(saved_stacks.get("waybread_ration", 0)) <= 0:
				saved_stacks["waybread_ration"] = 2
			if int(saved_stacks.get("clean_water_flask", 0)) <= 0:
				saved_stacks["clean_water_flask"] = 2
			if int(saved_stacks.get("warming_broth", 0)) <= 0:
				saved_stacks["warming_broth"] = 1
		player.set("item_stacks", saved_stacks)
		var saved_relics = config.get_value("inventory", "equipped_relics", ["", ""])
		if saved_relics is Array and saved_relics.size() >= 2:
			var restored_relics: Array[String] = [str(saved_relics[0]), str(saved_relics[1])]
			player.set("equipped_relics", restored_relics)
		elif saved_relics is PackedStringArray and saved_relics.size() >= 2:
			var restored_packed_relics: Array[String] = [str(saved_relics[0]), str(saved_relics[1])]
			player.set("equipped_relics", restored_packed_relics)
		var saved_class := str(config.get_value("progress", "archetype", "Vanguard"))
		player.call("select_archetype", saved_class, false)
		player.set("equipped_weapon", str(config.get_value("inventory", "weapon", "Worn Sword")))
		player.set("weapon_bonus", clampi(int(config.get_value("inventory", "weapon_bonus", 0)), 0, 3))
		var saved_weapon_id := str(config.get_value("inventory", "weapon_id", "worn_sword"))
		if player.call("get_weapon_info", saved_weapon_id).is_empty():
			saved_weapon_id = "worn_sword"
		player.call("equip_weapon", saved_weapon_id, false)
		player.set("equipped_armor", str(config.get_value("inventory", "armor", "Traveler's Coat")))
		player.set("armor_defense", clampi(int(config.get_value("inventory", "armor_defense", 0)), 0, 4))
		var saved_armor_id := str(config.get_value("inventory", "armor_id", "traveler_coat"))
		if player.call("get_armor_info", saved_armor_id).is_empty():
			saved_armor_id = "traveler_coat"
		player.set("equipped_armor_id", saved_armor_id)
		player.call("_update_armor_visual")
		var has_canonical_position := config.has_section_key("progress", "player_position")
		var saved_player_position: Vector3 = config.get_value("progress", "player_position", Vector3(0, 0.08, 15))
		# v62 save fix: the world position is authoritative. Older expansion
		# saves may contain a stale interior return point, so consult it only
		# when migrating a save that predates the canonical progress key.
		var expansion_for_position = get_node_or_null("V40OpenWorldExpansion")
		if not has_canonical_position and expansion_for_position != null:
			var legacy_resume_position: Vector3 = expansion_for_position.call("get_resume_position")
			if legacy_resume_position != Vector3.ZERO:
				saved_player_position = legacy_resume_position
		if version < 18:
			saved_player_position += _frontier_offset_for_point(saved_player_position)
			if expansion_for_position != null:
				var old_return_position: Vector3 = expansion_for_position.get("return_position")
				expansion_for_position.set("return_position", old_return_position + _frontier_offset_for_point(old_return_position))
		# Dungeon saves intentionally retain their sub-level elevation;
		# overworld saves are snapped to the authored terrain for legacy safety.
		if saved_player_position.y > -10.0:
			if saved_player_position.x > 750.0 and saved_player_position.z > 750.0:
				saved_player_position.y = 1.0
			elif saved_player_position.x > 375.0 and saved_player_position.z < 30.0 and saved_player_position.z > -145.0:
				saved_player_position.y = 1.7
			elif saved_player_position.x > 100.0 and saved_player_position.x < 250.0 and saved_player_position.z < -400.0:
				saved_player_position.y = 0.15
			elif absf(saved_player_position.x + 28.0) < 2.5 and (absf(saved_player_position.z + 55.4) < 2.5 or absf(saved_player_position.z + 75.4) < 2.5) and saved_player_position.y > _terrain_height(saved_player_position.x, saved_player_position.z) + 3.2:
				# Preserve a high Blackpine route save at its actual authored landing.
				# The second coordinate accepts saves made before frontier spacing.
				var signal_route := get_node_or_null("Watchpost Signal Rope") as Area3D
				var authored_landing: Variant = signal_route.get_meta("traversal_destination", Vector3(-28.0, _terrain_height(-28.0, -54.0) + 4.435, -55.63)) if signal_route != null else Vector3(-28.0, _terrain_height(-28.0, -54.0) + 4.435, -55.63)
				if authored_landing is Vector3:
					saved_player_position = authored_landing
			else:
				saved_player_position.y = _terrain_height(saved_player_position.x, saved_player_position.z) + 0.08
		player.global_position = saved_player_position
		player.global_rotation.y = float(config.get_value("progress", "player_rotation_y", player.global_rotation.y))
		player.set("health", clampi(int(config.get_value("progress", "health", 100)), 1, int(player.call("get_max_health"))))
		player.set("mana", clampi(int(config.get_value("progress", "mana", 60)), 0, int(player.call("get_max_mana"))))
		var saved_spell := clampi(int(config.get_value("progress", "selected_spell", 0)), 0, 11)
		if not bool(player.call("_is_spell_unlocked", saved_spell)):
			saved_spell = 0
		player.set("selected_spell", saved_spell)
		player.set("selected_spell_name", str(player.call("get_spell_name", saved_spell)))
		player.set("stamina", clampf(float(config.get_value("progress", "stamina", 100.0)), 0.0, 100.0))
		var saved_provisions := float(config.get_value("progress", "provisions", 100.0))
		var saved_exposure := float(config.get_value("progress", "exposure", 100.0))
		player.set("provisions", clampf(saved_provisions, 0.0, 100.0) if is_finite(saved_provisions) else 100.0)
		player.set("exposure", clampf(saved_exposure, 0.0, 100.0) if is_finite(saved_exposure) else 100.0)
		player.set("health_potions", clampi(int(config.get_value("inventory", "health_potions", 2)), 0, 9))
		player.set("mana_vials", clampi(int(config.get_value("inventory", "mana_vials", 1)), 0, 9))
		player.velocity = Vector3.ZERO
		var saved_region_position: Vector3 = config.get_value("progress", "player_position", Vector3(0,0.08,15))
		final_arena_active = saved_region_position.x > 750.0 and saved_region_position.z > 750.0
		if final_arena_active and not world_flags.has("ending_resolved") and not defeated_enemies.has("Prince Vaelor"):
			final_arena_active = false
			_enter_crown_heart()
	var objectives: Array[String] = [
		"Speak with Mira at the village well.",
		"Follow the road east and defeat the Hollowborn near the old mill.",
		"Enter the old mill and inspect the memory seal.",
		"Return to Mira at the village well.",
		"Chapter I complete — prepare to leave Valdris."
	]
	objective = objectives[clampi(quest_stage, 0, objectives.size() - 1)]
	if buried_chime_state == 1:
		objective = "Ring the old village bell at dusk (late afternoon)."
	elif buried_chime_state == 2:
		objective = "Open the cellar hatch beneath the old village house." if not world_flags.has("cellar_open") else ("Take the Veyron Heirloom from the reliquary." if world_flags.has("cellar_rite_complete") else "Restore the household rite in the cellar.")
	elif buried_chime_state == 3:
		objective = "A Bell Without a Hand — complete."
	# v19 stores the actual active objective. Earlier builds always replaced it
	# with the main chapter line on Continue, losing a side-story's current step.
	if not saved_objective.is_empty() and saved_objective.length() <= 240:
		objective = saved_objective
	_update_hud()
	_refresh_crownscar_gate()
	_v130_apply_saved_mechanism_state()
	# Backfill achievement triggers for saves created before these milestones
	# were wired. Run only after all saved state has been restored.
	if quest_stage >= 4:
		unlock_achievement("chapter_one")
	if world_flags.has("census_resolved"):
		unlock_achievement("rook_heard")
	if is_instance_valid(player):
		# Leveling predates the achievement registry in earlier saves. Reconcile
		# the milestone from restored progression so old characters do not miss it.
		if int(player.get("player_level")) >= 2:
			unlock_achievement("first_level")
		player.call("check_equipment_achievements")
	if active_save_slot >= 1:
		_remember_active_save_slot(active_save_slot)
	# Rebuild the ending's physical memorial from its persisted choice. If a
	# previous run ended during the epilogue, let the unresolved scene play again
	# after the saved world is fully restored.
	if world_flags.has("ending_resolved"):
		_apply_crown_ending_aftermath()
		var ending_id := _resolved_crown_ending_id()
		if not ending_id.is_empty() and not world_flags.has("ending_epilogue_seen_" + ending_id):
			call_deferred("_play_crown_ending_epilogue", ending_id)
	if repaired_gullwatch_signal_save:
		save_progress_silent()
	show_message("Save loaded. The village remembers what you have changed.")

func _discipline_display_name(discipline: String) -> String:
	var labels := {
		"Vanguard":"Vanguard — blade and guard",
		"Spellweaver":"Spellweaver — Aether and wards",
		"Wayfarer":"Wayfarer — bow and fieldcraft",
		"Oathkeeper":"Oathkeeper — parry and protection",
		"Rune Knight":"Rune Knight — runes and control",
		"Veil Dancer":"Veil Dancer — feints and evasive strikes"
	}
	return str(labels.get(discipline, discipline))

func _aldric_training_choices() -> Array[Dictionary]:
	var choices: Array[Dictionary] = []
	if not is_instance_valid(player):
		return choices
	var active_discipline := str(player.get("archetype"))
	var point_count := int(player.get("skill_points"))
	var all_skills: Array = player.call("get_skill_tree")
	for skill in all_skills:
		if str(skill.get("class", "")) != active_discipline:
			continue
		var skill_id := str(skill.get("id", ""))
		var skill_name := str(skill.get("name", skill_id.replace("_", " ").capitalize()))
		var learned := bool(skill.get("learned", false))
		var prerequisite := str(skill.get("requires", ""))
		var prereq_name := prerequisite.replace("_", " ").capitalize()
		for prerequisite_skill in all_skills:
			if str(prerequisite_skill.get("id", "")) == prerequisite:
				prereq_name = str(prerequisite_skill.get("name", prereq_name))
				break
		var option := {"id":"learn_skill_" + skill_id, "disabled":false}
		if learned:
			option["label"] = "LEARNED  ·  %s" % skill_name
			option["disabled"] = true
		elif not bool(skill.get("available", false)):
			option["label"] = "LOCKED  ·  %s — requires %s" % [skill_name, prereq_name]
			option["disabled"] = true
		elif point_count <= 0:
			option["label"] = "NEEDS 1 SKILL POINT  ·  %s" % skill_name
			option["disabled"] = true
		else:
			option["label"] = "LEARN  ·  %s  —  1 skill point" % skill_name
		choices.append(option)
	var available_classes: Array = player.call("get_available_classes")
	for discipline_value in available_classes:
		var discipline := str(discipline_value)
		if discipline == active_discipline:
			choices.append({"id":"training_current", "label":"CURRENT DISCIPLINE  ·  " + discipline, "disabled":true})
		else:
			choices.append({"id":"discipline_" + discipline.to_snake_case(), "label":"CHANGE DISCIPLINE  ·  " + discipline})
	choices.append({"id":"training_close", "label":"Return to the road"})
	return choices

func _begin_aldric_training() -> void:
	if not is_instance_valid(player):
		return
	var discipline := str(player.get("archetype"))
	var points := int(player.get("skill_points"))
	var prompt := "ALDRIC'S TRAINING  ·  %s  ·  %d skill point(s). Choose a ready skill to learn, or change discipline. Learned skills and unmet prerequisites are shown below." % [discipline.to_upper(), points]
	begin_dialogue_choice(prompt, _aldric_training_choices())
	set_dialogue_choice_line("Aldric: Skill is not a title. It is a habit you keep when the road becomes difficult.")

func _orin_forge_recipes() -> Array[Dictionary]:
	return [
		{"class":"Vanguard", "item_id":"weapon_cinderfall_maul_ashenwake", "materials":{"material_01":2, "material_24":1}, "label":"Cinderfall Maul · Ashenwake", "cost":"2 Cinderheart Ore + 1 Warden's Cinder"},
		{"class":"Spellweaver", "item_id":"weapon_emberglass_staff_emberbound", "materials":{"material_01":2, "material_24":1}, "label":"Emberglass Staff · Emberbound", "cost":"2 Cinderheart Ore + 1 Warden's Cinder"},
		{"class":"Wayfarer", "item_id":"weapon_gullwing_bow_floodmarked", "materials":{"material_04":1, "material_17":2}, "label":"Gullwing Bow · Floodmarked", "cost":"1 Gull King's Brass + 2 Ferry Rope Fiber"},
		{"class":"Oathkeeper", "item_id":"weapon_watchkeepers_spear_oathkept", "materials":{"material_07":1, "material_18":2}, "label":"Watchkeeper's Spear · Oathkept", "cost":"1 Valdris Bell Wire + 2 Ashen Iron Sand"},
		{"class":"Rune Knight", "item_id":"weapon_ashwarden_falchion_staretched", "materials":{"material_01":2, "material_03":1}, "label":"Ashwarden Falchion · Star-Etched", "cost":"2 Cinderheart Ore + 1 Starless Silver"},
		{"class":"Veil Dancer", "item_id":"weapon_mothglass_twinblade_veilkissed", "materials":{"material_14":2, "material_18":1}, "label":"Mothglass Twinblade · Veil-Kissed", "cost":"2 Mothwing Silk + 1 Ashen Iron Sand"}
	]

func _orin_forge_choices() -> Array[Dictionary]:
	var choices: Array[Dictionary] = []
	if not is_instance_valid(player):
		return choices
	var available_classes: Array = player.call("get_available_classes")
	for recipe in _orin_forge_recipes():
		if not available_classes.has(str(recipe["class"])):
			continue
		if bool(player.call("owns_weapon", str(recipe["item_id"]))):
			continue
		choices.append({
			"id":"orin_forge_" + str(recipe["class"]).to_snake_case(),
			"label":"Forge %s  ·  %s" % [str(recipe["label"]), str(recipe["cost"])]
		})
	return choices

func _craft_orin_forge_weapon(choice_id: String) -> void:
	if not is_instance_valid(player):
		return
	var class_key := choice_id.trim_prefix("orin_forge_")
	for recipe in _orin_forge_recipes():
		if str(recipe["class"]).to_snake_case() != class_key:
			continue
		var item_id := str(recipe["item_id"])
		if bool(player.call("owns_weapon", item_id)):
			show_message("Orin sets the tools down. You already carry that pattern.")
			return
		var stacks: Dictionary = player.get("item_stacks")
		var costs: Dictionary = recipe["materials"]
		var missing: Array[String] = []
		for material_id in costs:
			var required := int(costs[material_id])
			var held := int(stacks.get(material_id, 0))
			if held < required:
				var material: Dictionary = player.call("get_item_record", str(material_id))
				missing.append("%d %s" % [required - held, str(material.get("name", material_id))])
		if not missing.is_empty():
			show_message("Orin checks the stock and shakes his head. Still needed: " + ", ".join(missing) + ".")
			return
		if not bool(player.call("grant_catalog_item", item_id, 1, false)):
			show_message("That forge pattern is already recorded in your armory.")
			return
		for material_id in costs:
			stacks[material_id] = int(stacks.get(material_id, 0)) - int(costs[material_id])
			if int(stacks[material_id]) <= 0:
				stacks.erase(material_id)
		player.set("item_stacks", stacks)
		var forged_record: Dictionary = player.call("get_item_record", item_id)
		if str(player.get("archetype")) == str(recipe["class"]):
			player.call("equip_weapon", item_id, false)
		show_message("FORGED  ·  %s. The Chronicle records what the road gave up for it." % str(forged_record.get("name", recipe["label"])))
		_record_quest_event("Orin forged %s from regional materials: %s." % [str(forged_record.get("name", recipe["label"])), str(recipe["cost"])])
		_discover_codex_entry("ORIN'S ROAD FORGE — %s: Orin used materials gathered beyond Cinderwatch to make a class-bound weapon. The regional matter changed its temper; the pattern cannot be copied without those places." % str(forged_record.get("name", recipe["label"])))
		_show_tutorial("regional_forging", "REGIONAL FORGING", "Orin turns specific regional materials into class weapons. Materials are spent only when a pattern is forged. Check the Field Journal's Supplies page and return when you have the missing pieces.")
		play_world_sfx("combat_impact_stone")
		save_progress_silent()
		_update_hud()
		return

func advance_quest(npc_name: String) -> String:
	if npc_name != "" and not get_tree().get_nodes_in_group("hostiles").has(get_node_or_null(NodePath(npc_name))):
		npc_talk_counts[npc_name] = int(npc_talk_counts.get(npc_name, 0)) + 1
		var talking_resident := get_node_or_null(NodePath(npc_name))
		if talking_resident != null:
			trigger_actor_animation(talking_resident, "talk")
		var current_disposition := str(npc_dispositions.get(npc_name, "neutral"))
		if current_disposition not in ["trusting", "wary", "ashamed", "grateful", "resentful"]:
			var conversations := int(npc_talk_counts[npc_name])
			var disposition := "friendly" if conversations >= 4 else ("familiar" if conversations >= 2 else "neutral")
			npc_dispositions[npc_name] = disposition
			var resident := get_node_or_null(NodePath(npc_name))
			if resident != null:
				resident.set_meta("disposition", disposition)
	var expansion = get_node_or_null("V40OpenWorldExpansion")
	if expansion != null:
		var faction_response := str(expansion.call("handle_npc_interaction", npc_name))
		if faction_response != "":
			save_progress_silent()
			return faction_response
	if npc_name == "Prince Vaelor":
		var frostspine_vaelor := get_node_or_null("Frostspine Vaelor")
		if is_instance_valid(frostspine_vaelor) and bool(frostspine_vaelor.get_meta("pre_finale_encounter", false)):
			if world_flags.has("vaelor_frostspine_choice_made"):
				if world_flags.has("vaelor_frostspine_accountability"):
					return "Vaelor: I will stand before them. You have made it harder to mistake silence for mercy."
				return "Vaelor: The readings are yours. They explain my fear. They do not excuse what I chose."
			begin_dialogue_choice("Vaelor has found you beneath the starless charts. He gave Aldric the fear that made the purge seem necessary, then let another man write the villages into the order. What do you ask of him now?", [
				{"id":"vaelor_frostspine_accountability", "label":"You will answer before the people whose names you used."},
				{"id":"vaelor_frostspine_readings", "label":"Show me the winter readings you trusted."}
			])
			set_dialogue_choice_line("Vaelor: I remember the night the ward failed. I remember how quickly fear became an instruction.")
			return "Vaelor: I gave Aldric a reason. I knew what he would hear in it. I did not write the names, and I did not stop him."
	if npc_name == "Sir Aldric":
		if quest_stage < 4:
			return "Aldric: Finish what began at the mill before you ask what the Crown did to the island. Some truths need a witness who has seen the first page."
		if not world_flags.has("crown_witness_started"):
			world_flags.append("crown_witness_started")
			player.call("unlock_archetype", "Spellweaver", "Aldric teaches the old warding forms.")
			player.call("unlock_archetype", "Wayfarer", "Aldric opens the road discipline to you.")
			player.call("grant_experience", 100, "Aldric's testimony")
			player.set("skill_points", int(player.get("skill_points")) + 1)
			objective = "Preserve four regional testimonies. The Heartfire's original record is beyond the Crownscar fog."
			_record_quest_event("Aldric admitted he carried the purge order and began Kael's road to the regional witnesses.")
			_discover_codex_entry("Aldric's Confession — He carried the Crown's purge order because he believed the wards would otherwise fail. He kept the original order because he knew belief did not absolve him.")
			var first_discipline_choices: Array[Dictionary] = []
			for discipline_value in player.call("get_available_classes"):
				first_discipline_choices.append({"id":"discipline_" + str(discipline_value).to_snake_case(), "label":_discipline_display_name(str(discipline_value))})
			begin_dialogue_choice("Aldric offers the disciplines whose teachers are already known to you. Choose one; you may retrain when another tradition opens.", first_discipline_choices)
			var aldric_confession_actor := get_node_or_null("Sir Aldric")
			if is_instance_valid(aldric_confession_actor):
				trigger_actor_animation(aldric_confession_actor, "gesture")
			save_progress_silent()
			return "Aldric: I carried the order that emptied the first villages. Vaelor told me the winter wards would fail without it. He may have believed that. I did. We were wrong about who had the right to decide."
		if _completed_testimony_count() >= 4 and not world_flags.has("aldric_margin_confession"):
			world_flags.append("aldric_margin_confession")
			npc_dispositions["Sir Aldric"] = "ashamed"
			var aldric_actor := get_node_or_null("Sir Aldric")
			if is_instance_valid(aldric_actor):
				aldric_actor.set_meta("disposition", "ashamed")
				trigger_actor_animation(aldric_actor, "gesture")
			_record_quest_event("Aldric confessed that he filled the Crown's blank order with the names of villages. The order gave him room to refuse; he did not.")
			_discover_codex_entry("Aldric's Margin — The purge order did not list the villages. Aldric wrote their names in its margin, believing the winter ward required a measured sacrifice. The Crown supplied the excuse; his hand supplied the victims. He kept the order because its blank space was his, not Vaelor's.")
			save_progress_silent()
			return "Aldric: You brought back four witnesses. I owe you the part I left out. The order named no villages. There was a blank in the margin. I filled it with places I thought the ward could afford to lose. Vaelor gave me a reason. The names were mine."
		# Older saves may remember the regional-training chapter without the two
		# class flags written by the original chapter-completion flow.
		player.call("unlock_archetype", "Spellweaver", "Aldric teaches the old warding forms.")
		player.call("unlock_archetype", "Wayfarer", "Aldric opens the road discipline to you.")
		_begin_aldric_training()
		return "Aldric: A class is a way of seeing danger. A skill becomes yours only when you have practiced it enough to trust it."
	if npc_name == "Magistrate Ysabet Rook":
		if world_flags.has("census_resolved"):
			if world_flags.has("census_exposed"):
				return "Rook: I read the names aloud. One family came to the square before I finished. Another sent word that the Crown's clerks had already found them. I will not pretend the truth was harmless; I will keep the public record guarded."
			if world_flags.has("census_sheltered"):
				return "Rook: The families are safe in the duplicate rolls. They asked me not to publish their names yet. I used to believe a public record protected people. Now I ask them first."
			return "Rook: The passenger list is safe. The truth is where you chose to place it: in the square, or beyond the Crown's reach."
		if not world_flags.has("census_started"):
			world_flags.append("census_started")
			objective = "Investigate three contradictions in Rook's altered passenger census, then decide who can safely hear it."
			_record_quest_event("The Blank Census began: Rook asked Kael to establish why the passenger record changed after the ferry returned.")
			save_progress_silent()
			_update_hud()
			return "Rook: I signed the harbor census after the ferry came in. The Crown's copy lists fewer passengers than I counted. I need to know whether the missing names were cargo, witnesses, or a mistake before I expose anyone who survived."
		var census_evidence := _count_world_flags_with_prefix("census_clue_")
		if census_evidence >= 3:
			begin_dialogue_choice("The evidence proves the census was altered to erase living passengers. What does Rook owe them now?", [
				{"id":"census_expose","label":"Read every recovered name in the harbor square; let the Crown answer publicly."},
				{"id":"census_shelter","label":"Hide the corrected roll in ferry records and protect the survivors first."}
			])
			return "Rook: I can publish the corrected list and make the families visible. Or I can keep the names out of the Crown's hands and risk letting the lie live longer. I will not choose for them twice."
		return "Rook: The tally, order and name plate contradict each other. I will not call that proof until we know how they disagree. Evidence: %d/3." % census_evidence
	if npc_name == "Marden Vale":
		if not crownscar_unlocked:
			return "Marden: The fog is still sealed. I keep the lamps lit for whoever comes across when it opens."
		if world_flags.has("warm_room_resolved"):
			if world_flags.has("warm_room_council"):
				return "Marden: They made a rota for the key. I am on it, but I do not keep the only copy. Last night someone left the door open for a stranger. I wanted to ask why. I let them decide."
			if world_flags.has("warm_room_left"):
				return "Marden: They left the inside bolt on the table. No one has taken the key from me, but no one waits for my permission now. I am trying to learn the difference between being needed and being obeyed."
			return "Marden: The key stays with the people who use the room. I don't get to call that generosity. They do."
		if not world_flags.has("warm_room_started"):
			world_flags.append("warm_room_started")
			objective = "Read the warm room's traces, then ask Marden who has the right to keep a refuge."
			_record_quest_event("A Room Kept Warm began: residents remember being cared for and being gently prevented from leaving.")
			save_progress_silent()
			_update_hud()
			return "Marden: I found people at the counting house who had forgotten their homes. I gave them a warm room, food, a key. Then I kept choosing when the door should be used. Look around before you tell me whether that was kindness."
		var warm_evidence := _count_world_flags_with_prefix("warm_clue_")
		if warm_evidence >= 3:
			begin_dialogue_choice("The refuge is loved, and its residents were still managed without being asked. How should it continue?", [
				{"id":"marden_council","label":"Give the key to the residents. Let them set the rules together."},
				{"id":"marden_leave","label":"Leave the door open and let every resident decide alone."}
			])
			return "Marden: I wanted a place where nobody was afraid. Somewhere along the way, I began mistaking my fear for their answer. What should I do with the key?"
		return "Marden: Do not look for a hidden lock. Look at what each of us has stopped asking. The room's details gathered: %d/3." % warm_evidence
	if npc_name == "Aster Vey":
		if world_flags.has("ninth_witness_found"):
			return "Aster: The empty line finally has a voice. The archive did not lose the ninth name. It lost the question that made the Crown."
		return "Aster: Eight signatures, eight different inks, one repeated phrase: 'I had no other choice.' The missing line is marked in another hand. It says nothing about a name."
	if npc_name == "Ilyra Venn":
		if not world_flags.has("vesper_route_open"):
			return "Ilyra: The tide signal has gone quiet. We cannot risk the coast until the First Door changes what the Crown made of it."
		if world_flags.has("vesper_refrain_resolved"):
			if world_flags.has("vesper_names_private"):
				return "Ilyra: The cylinders are sealed, but the singers have the key. I used to think preserving a voice meant keeping it. Now I know it can mean leaving it alone."
			return "Ilyra: They approved a wordless version. It is strange, hearing the melody travel without the names that made it. Strange, and lighter."
		if not world_flags.has("vesper_refrain_started"):
			world_flags.append("vesper_refrain_started")
			var ilyra_marker := get_node_or_null("Ilyra Venn/CharacterModel/VesperQuestMarker") as Label3D
			if ilyra_marker != null: ilyra_marker.visible = false
			objective = "Listen to the paired recordings and read the saltglass marker. Then ask Noll what the town should carry."
			_record_quest_event("A Name Returned Twice began: Ilyra found the same refrain in two unrelated recordings and asked who has the right to preserve it.")
			save_progress_silent()
			_update_hud()
			return "Ilyra: Two people left a song here on different nights, in different years. The words match. One singer asked me to keep it; the other asked me to erase it. Noll found a way they might both live with. Hear the recordings before you ask him."
		var evidence := int(world_flags.has("vesper_clue_chamber")) + int(world_flags.has("vesper_clue_saltglass"))
		return "Ilyra: The chamber keeps two versions on one cylinder. One line changes each time. Accounts heard: %d/2. Please do not mistake a matching song for a shared life." % evidence
	if npc_name == "Noll Fen":
		if world_flags.has("vesper_refrain_resolved"):
			return "Noll: I wanted proof my mother had been here. I still do. But the song isn't mine to use as proof. Either it stays between those who sang it, or it travels without their words."
		if not world_flags.has("vesper_refrain_started"):
			return "Noll: Ask Ilyra about the two cylinders. I won't decide what happens to a song I only half remember."
		var heard := int(world_flags.has("vesper_clue_chamber")) + int(world_flags.has("vesper_clue_saltglass"))
		if heard < 2:
			return "Noll: Did you hear both accounts? One singer asked to be remembered. The other asked not to be found. I won't call either request the truer one. (%d/2)" % heard
		begin_dialogue_choice("Both singers left the same refrain, but one wanted it kept and the other wanted it erased. How can Vesper respect both choices?", [
			{"id":"vesper_keep_private","label":"Seal the recordings; leave the key with both singers and preserve no copy."},
			{"id":"vesper_share_refrain","label":"Share a wordless melody only, if both consent; keep the recordings private."}
		])
		var noll_marker := get_node_or_null("Noll Fen/CharacterModel/VesperQuestMarker") as Label3D
		if noll_marker != null: noll_marker.visible = false
		return "Noll: I wanted the song to prove my mother had existed. But a proof can become a leash. If we share the melody without words, both singers must agree. If not, we keep the key and let silence be enough."
	var testimony_reaction := _regional_testimony_reaction(npc_name)
	if testimony_reaction != "":
		return testimony_reaction
	if npc_name == "Brother Cael":
		if watch_quest_state == 0:
			watch_quest_state = 1
			objective = "Trace the last watch's three sigils. Examine the signal rope and ledger; ask Sable what she found."
			_record_quest_event("The Last Watch began: Cael asked you to recover the three sentries' names and learn why the Crown erased them.")
			save_progress_silent()
			_update_hud()
			return "Brother Cael: I was the last keeper of the northern watch. The Crown said the Hollowborn were gone and ordered us to silence the beacon. I signed before I saw the riders moving beneath a false all-clear. Three sentries refused. Bring back their sigils. Then read what the ledger says about the order. I will not ask you to restore a signal until you know who it might lead here."
		if watch_quest_state == 1 and watch_relics < 3:
			return "Brother Cael: The old watch marks are near the fallen post, root hollow, and bell tree. Sable saw the tracks. The rope and ledger tell different halves of what I did. Do not mistake the voices for the dead themselves. Sigils: %d/3." % watch_relics
		if watch_quest_state == 1 and watch_relics >= 3:
			var evidence_count := int(world_flags.has("blackpine_rope_examined")) + int(world_flags.has("blackpine_ledger_examined")) + int(world_flags.has("blackpine_sable_testimony"))
			if evidence_count < 3:
				return "Cael looks at the three sigils but does not take them. 'Names are not a verdict. Read the cut rope and ledger, and hear Sable's account. Then decide whether our beacon should call across the valley.' Evidence: %d/3." % evidence_count
			begin_dialogue_choice("The sentries disobeyed Cael, but their signal saved the valley and drew Crown riders toward Blackpine's living homes. Their names deserve to be heard. Who should bear the risk of hearing them?", [
				{"id":"watch_signal_ring","label":"Relight the beacon toward the open road. Let the valley hear their names and share the watch."},
				{"id":"watch_signal_shelter","label":"Retire the beacon. Keep the names with the families; do not turn the forest into a warning post again."}
			])
			return "Cael sets the three sigils on the ledger. For the first time, he does not call the sentries traitors or heroes. 'I signed the order. They made the choice that saved us. Now the people who live here should decide what their signal costs.'"
		if watch_quest_state == 2:
			if world_flags.has("blackpine_watch_rung"):
				return "Cael: We ring once at dusk, toward the valley road. The families know the Crown may hear us. They chose to be heard together."
			return "Cael: The names are safe with the families. I used to think a silent bell meant I had obeyed. Now I know silence can be a choice people make for themselves."
		return "Brother Cael: I ring the bell at dusk now. Not to warn the Crown. To remember the ones who stood their ground."
	if npc_name == "Sable the Tracker":
		if watch_quest_state == 1:
			if not world_flags.has("blackpine_sable_testimony"):
				world_flags.append("blackpine_sable_testimony")
				_discover_codex_entry("THE LAST WATCH — Sable's Tracks: Three sets of sentry prints lead back toward the beacon after Crown riders entered the forest. A fourth set—Cael's—leads away, then turns back. Sable will not say whether he ran from fear or went to draw the riders off.")
				_record_quest_event("The Last Watch: Sable traced the sentries' path back toward the beacon, not away from it.")
				save_progress_silent()
				_update_hud()
			return "Sable: I found the sentries' tracks in the roots. They led toward the beacon after the Crown riders came in. Cael's prints went the other way, then turned back. Maybe he ran. Maybe he drew them off. I track what happened, not what makes a good ballad."
		if world_flags.has("blackpine_watch_rung"):
			return "Sable: The signal points down the open road now. I can live with a warning that asks the valley to stand together. I won't let it point into the homes under these roots again."
		if world_flags.has("blackpine_watch_silent"):
			return "Sable: The bell is dark. Some names are safer spoken beside a hearth than shouted into a forest that remembers every sound."
		if weather_state == "Rain":
			return "Sable: Rain carries sound strangely in these pines. If you hear someone walking beside you, stop. Let the footsteps pass."
		if time_of_day < 0.22 or time_of_day > 0.82:
			return "Sable: I only track in daylight now. At night the forest gives back tracks that have not been made yet."
		return "Sable: The deer have moved south. Something is nesting in the high roots, and it knows the old watch signals."
	if npc_name == "Tomas":
		if world_flags.has("tomas_memory_resolved"):
			if world_flags.has("tomas_memory_public"):
				return "Tomas: They left the question mark. Someone upstream answered with the same two notes, but gave no name. Maybe Iven; maybe they only remembered the call. I'm glad the stone can be corrected."
			return "Tomas: The account stays with the workers. Bram still leaves a cup by the wheel at closing. I say the caller's name in my head, but I don't make him carry my certainty."
		if quest_stage == 0:
			return "Tomas: The east road is wrong these days. I hear footsteps behind me when I walk alone. If Mira sends you out there, watch the mill windows."
		if quest_stage < 2:
			return "Tomas: Keep moving. The Hollowborn follow the sound of a living heart."
		if not world_flags.has("tomas_memory_started"):
			world_flags.append("tomas_memory_started")
			_record_quest_event("The Mill's Caller began: Tomas remembered the Hollowborn as a person, but could not trust his memory of the name.")
			_discover_codex_entry("THE MILL'S CALLER — Tomas remembers a worker who called the end of shift in two notes. He recognized the Hollowborn's answering laugh, but cannot recover a name. The old mill traces suggest 'Iven' without proving who the mark belonged to.")
			save_progress_silent()
			_update_hud()
			return "Tomas: He called closing with two notes, every night. The thing at the mill answered him with that same laugh. I thought his name was Iven, but I have heard the mill mark it three ways. If we're going to remember him, I want the uncertainty kept with the story."
		if _tomas_memory_clue_count() < 3:
			return "Tomas: The rota, the copper shim, and the cup each tell a different piece. Read all three before we put a name on the stone. Evidence: %d/3." % _tomas_memory_clue_count()
		if not world_flags.has("tomas_bram_witness"):
			return "Tomas: Bram fitted the caller's clapper. Ask him what he remembers before we choose what the village should write."
		begin_dialogue_choice("The traces point toward 'Iven,' but none proves that was the caller's name. What should the mill remember in public?", [
			{"id":"tomas_caller_public", "label":"Write 'IVEN?' on the stone, and invite anyone who remembers to correct it."},
			{"id":"tomas_caller_private", "label":"Leave the name unclaimed. Keep the account with Tomas, Bram, and the mill workers."}
		])
		set_dialogue_choice_line("Tomas: I don't want the Crown to erase him again. I also won't turn a guess into a fact. Help me decide what the village can carry.")
		return "Tomas waits beside the wheel. The old mill makes its two-note creak in the wind."
	if npc_name == "Bram":
		if world_flags.has("tomas_memory_started") and not world_flags.has("tomas_memory_resolved"):
			if _tomas_memory_clue_count() < 3:
				return "Bram: I remember the caller, but not a name. Read the three mill traces first; I don't want to make a missing mark fit my memory."
			if not world_flags.has("tomas_bram_witness"):
				world_flags.append("tomas_bram_witness")
				_record_quest_event("Bram remembered the caller's two-note close and the repair mark I.V.; he could not say whether it named a person or the millwright.")
				_discover_codex_entry("THE MILL'S CALLER — BRAM'S ACCOUNT — Bram recalls repairing the clapper for a worker who closed the mill with two notes. The repair ticket says I.V.; Bram cannot tell whether that was the caller's initials or the maker's. Tomas's memory and the physical mark agree on the sound, not the name.")
				save_progress_silent()
				_update_hud()
				return "Bram: I fitted that clapper with the man standing beside me. He tapped the two notes while I worked. The repair ticket says I.V. I thought it meant Iven until I remembered the millwright signed with those initials too. I won't tell Tomas which memory is true."
		if world_flags.has("tomas_memory_public"):
			return "Bram: Someone answered the question mark with the same two notes. They left no name. That's enough for now; the village can keep asking without pretending it knows."
		if world_flags.has("tomas_memory_private"):
			return "Bram: The account stays with the workers who knew him. They can read it without making a stranger's guess into his only public name."
		if world_flags.has("lanterns_restored"):
			return "Bram: The bell frame has stopped creaking. I slept through the night for the first time in years. I had forgotten what silence sounded like."
		if world_flags.has("cellar_open"):
			return "Bram: That crest on the reliquary... Veyron. Your family seal was struck from the village records before you were born."
		if side_quest_state == 1:
			return "Bram: The old roll was copied after the names were scraped away. I remember a cup left by the mill wheel; I don't remember whose it was."
		return "Bram: I repaired the old bell frame twice. Both times, the rope was cut from the inside."
	if npc_name == "Lysa":
		if drowned_ledger_state == 0:
			return "Lysa: The archive sank with the chapel. If you can recover its three pages, the families here may learn who they were before the Crown crossed them out."
		if drowned_ledger_state == 1 and ledger_pages < 3:
			return "Lysa: The ledger is incomplete. I can almost remember my mother's handwriting. Find the pages, then let the families speak before we decide what their names mean. (%d/3)" % ledger_pages
		if drowned_ledger_state == 1 and ledger_pages >= 3:
			var heard_families := int(world_flags.has("greyfen_heard_pella")) + int(world_flags.has("greyfen_heard_old_fen"))
			if heard_families < 2:
				objective = "Speak with Pella and Old Fen. They are named in the ledger and disagree about what should become public."
				save_progress_silent()
				_update_hud()
				return "Lysa: I know the names, but that does not make them mine to read. Pella and Old Fen are named here. Hear what they want before we choose. Families heard: %d/2." % heard_families
			if not world_flags.has("greyfen_ledger_choice_made"):
				begin_dialogue_choice("Pella wants families to choose what is spoken. Old Fen fears any public list can become another Crown roll. The recovered record can expose the lie, protect the names, or let each family choose. What should Lysa carry to supper?", [
					{"id":"ledger_consent","label":"Let each family choose which names may be spoken; leave the rest private."},
					{"id":"ledger_public","label":"Read every recovered name beside the Crown's edited roll; make the erasure undeniable."},
					{"id":"ledger_sheltered","label":"Seal the names; publish proof of the erasure without identifying the families."}
				])
				return "Lysa: I will not make this choice while their voices are only ink. You have heard them. Tell me what the record should become."
		if world_flags.has("greyfen_names_consented"):
			return "Lysa: At supper, each family chooses what to speak. Some names have returned to the room. Others stay in the book, held in trust. We do not call a blank space a failure anymore."
		if world_flags.has("greyfen_names_public"):
			return "Lysa: The square has the names now. The Crown can no longer claim the families never existed. Some residents are angry with me for letting the list travel. I understand why."
		if world_flags.has("greyfen_names_sheltered"):
			return "Lysa: We published the proof and kept the names close. It is safer. It is also harder to tell the children exactly who was taken. We will keep asking them what they need."
		return "Lysa: We speak the names at supper now. The water has not given us back our homes, but it has not taken our history."
	if npc_name == "Orin":
		if iron_debt_state == 0:
			return "Orin: Three miners' tallies were lost in the final shift. Bring them back and I can settle the wages owed to their families."
		if iron_debt_state == 1 and iron_tallies < 3:
			return "Orin: No tally, no proof of who worked that shift. The quarry, lift and smelter each took one. Their families have waited long enough. (%d/3)" % iron_tallies
		if iron_debt_state == 1 and iron_tallies >= 3:
			var cinder_witnesses := int(world_flags.has("cinder_heard_hesta")) + int(world_flags.has("cinder_heard_dain"))
			if cinder_witnesses < 2:
				objective = "Hear Hesta and Dain about the final shift, then return to Orin with the miners' account as well as their tallies."
				save_progress_silent()
				_update_hud()
				return "Orin: The tallies prove the debt. They don't tell me what happened on that shift. Hesta heard something under the mountain; Dain saw the lift moving after the crew was gone. Hear them before we decide what the fund should do. Witnesses: %d/2." % cinder_witnesses
			if not world_flags.has("cinder_debt_choice_made"):
				begin_dialogue_choice("The shift tallies prove the miners were owed. Hesta heard something calling beneath the furnace; Dain fears the lift will take more workers. The debt fund cannot do everything at once. What should Cinderwatch do first?", [
					{"id":"cinder_pay_families","label":"Pay the families now. Keep the lift closed until the guild can afford repairs."},
					{"id":"cinder_repair_lift","label":"Brace the lift first. Let no new crew descend before it is safe; families wait for wages."},
					{"id":"cinder_guild_vote","label":"Let the workers vote to divide the fund between wages, repairs, and a reserve."}
				])
				return "Orin: I can put the money in the families' hands, make the lift safe, or let the guild divide it. Someone will have to wait. I won't call that a clean answer."
		if world_flags.has("cinder_debt_choice_made"):
			var smith_options := _orin_forge_choices()
			if not smith_options.is_empty():
				var smith_line := "Orin: We settled the debt in the open. Bring me the right regional materials and I can give your weapon a second life."
				if world_flags.has("cinder_debt_paid_first"):
					smith_line = "Orin: The families were paid before the lift was opened. Now I can work the iron that remained, if you bring the right materials."
				elif world_flags.has("cinder_lift_first"):
					smith_line = "Orin: The lift is safe, though some families still wait for their wages. I can work a weapon from what the crews left, if you bring the right materials."
				elif world_flags.has("cinder_guild_vote"):
					smith_line = "Orin: The guild chose together. I kept one small forge allotment for your road; choose carefully, and bring the materials yourself."
				begin_dialogue_choice("ORIN'S ROAD FORGE  ·  These are one-time regional patterns. The materials are consumed only when the weapon is made.", smith_options)
				set_dialogue_choice_line(smith_line)
				return smith_line
		if world_flags.has("cinder_debt_paid_first"):
			return "Orin: The families have their wages. The lift is still sealed; I will not send another crew down until we can brace it. The Oath-forged Edge was made from iron the Crown never paid for."
		if world_flags.has("cinder_lift_first"):
			return "Orin: The lift is safe now. Some families are angry that stone came before wages. I will make every payment public, so no one has to trust my word again."
		if world_flags.has("cinder_guild_vote"):
			return "Orin: The guild split the fund. It was slower, and the families argued in the open. They also know exactly where every coin went. That's more than the Crown ever gave them."
		return "Orin: The furnace is burning again. Not for the Crown. For the people who live here."
	if npc_name == "Old Fen":
		if drowned_ledger_state == 1 and ledger_pages >= 3 and not world_flags.has("greyfen_heard_old_fen"):
			world_flags.append("greyfen_heard_old_fen")
			objective = "Return to Lysa with both families' wishes." if world_flags.has("greyfen_heard_pella") else "Speak with Pella, then return to Lysa with both families' wishes."
			_record_quest_event("Greyfen's ledger: Old Fen asked that the names in the record not become another public roll without the families' consent.")
			save_progress_silent()
			_update_hud()
			return "Old Fen: My wife's name is there. I want it remembered. I don't want a Crown clerk copying it into a list of people to find. Keep the original safe. Ask each family before you read a name aloud."
		if world_flags.has("greyfen_names_consented"):
			return "Old Fen: We still have not spoken my wife's name. The children asked if she liked rain. I told them she hated it. That is a memory no ledger can take from us."
		if world_flags.has("greyfen_names_public"):
			return "Old Fen: They put her name on the square wall. I wanted the lie exposed. I did not expect to see strangers copy her letters. I have taken the original home."
		if world_flags.has("greyfen_names_sheltered"):
			return "Old Fen: The proof is public; her name is not. I am relieved. I am still afraid the Crown can make a person disappear twice—first from the roll, then from the story."
		return "Old Fen: My wife kept the archive. She said a name spoken by someone who loved you could outlast stone. I hope she was right."
	if npc_name == "Pella":
		if drowned_ledger_state == 1 and ledger_pages >= 3 and not world_flags.has("greyfen_heard_pella"):
			world_flags.append("greyfen_heard_pella")
			objective = "Return to Lysa with both families' wishes." if world_flags.has("greyfen_heard_old_fen") else "Speak with Old Fen, then return to Lysa with both families' wishes."
			_record_quest_event("Greyfen's ledger: Pella wants families to decide for themselves which names can be spoken.")
			save_progress_silent()
			_update_hud()
			return "Pella: My brother's name is in that book. I want the children to know he was here. But his little girl still lives under a borrowed surname. Ask us first. Don't turn his name into a beacon for the Crown."
		if world_flags.has("greyfen_names_consented"):
			return "Pella: His daughter chose the name for supper. She said it herself, then asked for the story about his terrible singing. That's how we remembered him tonight."
		if world_flags.has("greyfen_names_public"):
			return "Pella: My brother's name is in the square. His daughter saw strangers copying it. I wanted the Crown's lie answered. I did not want her to feel watched again."
		if world_flags.has("greyfen_names_sheltered"):
			return "Pella: The proof is out there, his name is safe, and his daughter can decide when to tell his story. For now she calls him uncle, though she never met him."
		return "Pella: I used to leave a lamp in the window for my brother. I stopped when I forgot his face. Lysa says the ledger might help."
	if npc_name == "Hesta":
		if iron_debt_state == 1 and iron_tallies >= 3 and not world_flags.has("cinder_heard_hesta"):
			world_flags.append("cinder_heard_hesta")
			var hesta_witnesses := int(world_flags.has("cinder_heard_hesta")) + int(world_flags.has("cinder_heard_dain"))
			objective = "Return to Orin with both accounts of the final shift." if hesta_witnesses >= 2 else "Speak with Dain, then return to Orin with both accounts of the final shift."
			_record_quest_event("A Debt in Iron: Hesta remembers the missing miners answering three knocks beneath the mountain.")
			save_progress_silent()
			_update_hud()
			return "Hesta: I heard three knocks from below the furnace. The miners heard them too. One tried to answer with his name. I grabbed his coat and told him a mountain doesn't know you. It was the last time I saw him."
		if world_flags.has("cinder_debt_paid_first"):
			return "Hesta: The families ate warm tonight. The furnace still knocks. Don't mistake a paid debt for a quiet mountain."
		if world_flags.has("cinder_lift_first"):
			return "Hesta: They braced the lift. The chain no longer sings when it turns. I still hear the three knocks under it."
		if world_flags.has("cinder_guild_vote"):
			return "Hesta: The workers argued until the lamps burned low. Then each family took a turn at the table. I have not heard them speak that freely in years."
		return "Hesta: The mountain has a pulse. Three knocks, then silence. The miners heard it before the last shift vanished."
	if npc_name == "Dain":
		if iron_debt_state == 1 and iron_tallies >= 3 and not world_flags.has("cinder_heard_dain"):
			world_flags.append("cinder_heard_dain")
			var dain_witnesses := int(world_flags.has("cinder_heard_hesta")) + int(world_flags.has("cinder_heard_dain"))
			objective = "Return to Orin with both accounts of the final shift." if dain_witnesses >= 2 else "Speak with Hesta, then return to Orin with both accounts of the final shift."
			_record_quest_event("A Debt in Iron: Dain saw the lift descend after the final crew had left the platform.")
			save_progress_silent()
			_update_hud()
			return "Dain: The final shift was already out. I watched the lift descend by itself. Lamps moved below the quarry floor. I told Orin the brake was failing; he kept the mine open because a week without ore meant a week without pay. Both things were true."
		if world_flags.has("cinder_debt_paid_first"):
			return "Dain: The lift is locked. Families can pay rent now; no crew gets crushed because we rushed back underground. I know which promise came first."
		if world_flags.has("cinder_lift_first"):
			return "Dain: The braces hold. The families are waiting on the wages, so we opened the accounts where they can inspect them. I hope they believe the numbers."
		if world_flags.has("cinder_guild_vote"):
			return "Dain: The workers chose the split themselves. I have the lift crew and the payment book. If either one is hidden, the guild closes the mine again."
		if world_flags.has("cinderwatch_debt_paid"):
			return "Dain: Orin has the lift inspected now. He says no one goes below until the families are paid."
		return "Dain: I saw lanterns moving beneath the quarry floor. No one was carrying them."
	if npc_name == "Mira" and quest_stage >= 4:
		if world_flags.has("aldric_margin_confession"):
			if world_flags.has("choice_truth_exposed"):
				return "Mira: Aldric put the village names in the margin himself. I wanted a single monster to blame. It would have been easier. We can tell the truth about what he did and still ask what made the order sound reasonable."
			if world_flags.has("choice_truth_guarded"):
				return "Mira: Aldric's hand wrote the village names. He kept the page all these years because he knew it was his. Hiding the seal does not make his part disappear. It only gives us time to decide how to tell it."
		if world_flags.has("cellar_open"):
			return "Mira: A Veyron heirloom in a village cellar? Kael, someone wanted you to find it. I don't know whether that is a blessing or a warning."
		return "Mira: We leave before dawn. The road north is watched, but I know another way."
	if npc_name == "Nessa":
		if quest_stage >= 4 and buried_chime_state == 0:
			if world_flags.has("bell_secret"):
				buried_chime_state = 2
				objective = "Open the cellar hatch beneath the old village house."
				save_progress_silent()
				_update_hud()
				return "Nessa: You heard it too, then. The bell's second voice came from under the earth. The cellar hatch is near the old house. Whatever is below has your family's mark."
			buried_chime_state = 1
			objective = "Ring the old village bell at dusk (late afternoon)."
			save_progress_silent()
			_update_hud()
			return "Nessa: Before you leave Valdris, there is something I should have told you. My mother heard a second bell beneath the village one, but only at dusk. The sound came from the sealed cellar. If the old stories are true, it knows the Veyron name."
		if buried_chime_state == 1:
			return "Nessa: Wait until the light begins to fail, then ring the old bell. Listen for the note beneath the first one."
		if buried_chime_state == 2:
			return "Nessa: The cellar is waiting. I heard the wax crack when the second tone passed under the house."
		if buried_chime_state == 3:
			return "Nessa: I heard the reliquary open. Your family left more than a name in this village, Kael. Do not let the Crown decide what it means."
		if world_flags.has("lanterns_public_way"):
			return "Nessa: The three lights stay on. Anyone can follow them home, though I cannot promise every traveler will understand what the marks mean."
		if world_flags.has("lanterns_sheltered_way"):
			return "Nessa: The west lamp is enough for those who know the mark. The road and mill stay dark; no stranger needs to follow the mourners."
		if lantern_quest_state == 0:
			lantern_quest_state = 1
			save_progress_silent()
			_update_hud()
			return "Nessa: The lamps once marked the way home for the dead. Three went dark after the mill fell silent. Their posts carry different marks. Relight them, and tell me whether they were meant for every traveler or only those who knew the way."
		if lantern_quest_state == 1:
			var lit_count := int(world_flags.has("lit_west_lantern")) + int(world_flags.has("lit_road_lantern")) + int(world_flags.has("lit_mill_lantern"))
			if lit_count < 3:
				return "Nessa: The three lamps do not tell the same story. Bring me the marks from the road, the west post, and the mill; then we can decide who should be able to follow them. (%d/3)" % lit_count
			begin_dialogue_choice("The lamps were deliberately darkened, but their marks do not identify everyone they once served. Who should be able to follow the restored lights?", [
				{"id":"lanterns_public_way", "label":"Keep all three shining as a public way home for any traveler."},
				{"id":"lanterns_sheltered_way", "label":"Keep only the west lamp as a sheltered mark; bank the road and mill lights."}
			])
			set_dialogue_choice_line("Nessa: Light can welcome someone home, or tell the wrong person where to look. The marks cannot choose for us.")
			return "Nessa waits while you decide what the three lights should mean."
		if lantern_quest_state == 2 and world_flags.has("lanterns_restored"):
			if world_flags.has("lantern_choice_made"):
				return "Nessa: The lamps have been set as you chose. The marks remain uncertain, but the village knows what kind of way it means to keep."
			return "Nessa: The earlier Chronicle records all three lamps restored. It never settled what their marks meant, so I will not claim we chose more than we did."
		return "Nessa: I saw a light moving beyond the eastern road last night. It stopped when I called its name."
	if npc_name == "Elowen":
		if side_quest_state == 0:
			return "Elowen: The dead are not gone while someone remembers them. There is a notice on the board if you wish to help."
		if side_quest_state == 1 and _uncounted_evidence_count() < 3:
			return "Elowen: The memorial, the grave, and the cart each hold a different account. None gives us the right to supply a missing name. Compare all three, then we can decide how to keep what is known. Evidence: %d/3." % _uncounted_evidence_count()
		if side_quest_state == 1 and _uncounted_evidence_count() >= 3:
			begin_dialogue_choice("The evidence proves lives were omitted, but it does not identify everyone or establish the child's name. How should Valdris keep the account?", [
				{"id":"uncounted_public_record", "label":"Correct the memorial publicly: THEY WERE PEOPLE. Leave the uncertain names open to correction."},
				{"id":"uncounted_private_record", "label":"Keep the witness accounts in Elowen's care. Publish the omission, not private testimony."}
			])
			set_dialogue_choice_line("Elowen: A blank must not become a name just because we are afraid of losing the story. Whose account we make public is a choice, not a proof.")
			return "Elowen waits for you to decide how the village will remember."
		if world_flags.has("uncounted_public_record"):
			return "Elowen: The memorial says THEY WERE PEOPLE, and leaves room for correction. The record is public; no uncertain name is presented as fact."
		if world_flags.has("uncounted_private_record"):
			return "Elowen: The accounts remain with those who choose to share them. The public record names the erasure, not its witnesses."
		if world_flags.has("elowen_blessing"):
			return "Elowen: The names we know are not all the people who were lost. Keep the empty places honest."
		if side_quest_state == 2:
			return "Elowen: Your Chronicle already records the earlier account. The old tally was settled before this choice was kept."
		return "Elowen: Keep their names. That is all the dead ever ask."
	if npc_name == "Mira" and quest_stage == 0:
		quest_stage = 1
		_record_quest_event("Mira entrusted Kael with the road to the old mill.")
		objective = "Follow the road east and defeat the Hollowborn near the old mill."
		_update_hud()
		save_progress_silent()
		var mira_intro_actor := get_node_or_null("Mira")
		if is_instance_valid(mira_intro_actor):
			trigger_actor_animation(mira_intro_actor, "gesture")
		begin_dialogue_choice("Mira studies you, weighing how much of the truth you can carry.", [
			{"id": "mira_trust", "label": "“I trust you. Tell me what I need to know.”"},
			{"id": "mira_doubt", "label": "“You are hiding something. Why should I follow you?”"}
		])
		return "Mira: The old mill. Follow the road east. If you hear your own voice, do not answer."
	if npc_name == "Hollowborn":
		return "Hollowborn: We remember... what the Crown erased. We were not born empty. We were emptied."
	if npc_name == "Memory Seal" and quest_stage == 2:
		var mill_expansion := get_node_or_null("V40OpenWorldExpansion")
		if mill_expansion == null or str(mill_expansion.get("current_interior")) != "Valdris Mill":
			return "The Hollowborn is gone. Aldric's warning still holds: enter the mill to face the Memory Seal."
	if npc_name == "Memory Seal" and quest_stage == 2:
		quest_stage = 3
		_v130_play_mechanism_action("ValdrisMillWaterwheel_Authored")
		_record_quest_event("The Memory Seal revealed the Crown’s first purge.")
		objective = "Return to Mira at the village well."
		_update_hud()
		save_progress_silent()
		return "The seal warms in your hand. A child's memory flashes before you: a royal procession, and a thousand names burning away."
	if npc_name == "Mira" and quest_stage == 3:
		quest_stage = 4
		_record_quest_event("Chapter I — Names in the Ash: complete.")
		unlock_achievement("chapter_one")
		objective = "Chapter I complete — prepare to leave Valdris."
		_update_hud()
		save_progress_silent()
		var mira_chapter_actor := get_node_or_null("Mira")
		if is_instance_valid(mira_chapter_actor):
			trigger_actor_animation(mira_chapter_actor, "gesture")
		begin_dialogue_choice("The Memory Seal has shown you the Crown's first purge. What will you do with the truth?", [
			{"id": "truth_guarded", "label": "“Keep it hidden until we understand it.”"},
			{"id": "truth_exposed", "label": "“The people deserve to know what was done.”"}
		])
		return "Mira: Then it is true. The Crown fed the Heartfire with us. We must decide how this truth can survive its first telling. We leave before dawn."
	if npc_name == "Memory Seal" and quest_stage < 2:
		return "The seal is protected by the Hollowborn. Its whisper crawls beneath your thoughts."
	if npc_name == "Mira" and quest_stage >= 4:
		if world_flags.has("choice_mira_trust") and world_flags.has("choice_truth_exposed"):
			return "Mira: You trusted me when the road was dark, then chose to let the truth walk ahead of us. That takes courage. It may also bring the Crown to our door."
		if world_flags.has("choice_mira_doubt") and world_flags.has("choice_truth_guarded"):
			return "Mira: You questioned me, and still chose silence. I understand both decisions. I only hope we have not mistaken caution for safety."
		if world_flags.has("choice_mira_trust"):
			return "Mira: I remember that you trusted me at the well. I will try to deserve it."
		if world_flags.has("choice_mira_doubt"):
			return "Mira: You were right to question me. There are things I have not told you. I will not ask for blind faith again."
		if world_flags.has("choice_truth_exposed"):
			return "Mira: The truth is already moving through Valdris. Some are afraid. Some are angry. No one is untouched."
		if world_flags.has("choice_truth_guarded"):
			return "Mira: The seal stays hidden for now. Secrets have a way of becoming heavier the longer we carry them."
	if npc_name == "Elowen" and world_flags.has("choice_truth_exposed"):
		return "Elowen: The names are being spoken again. Be careful, Kael. A truth can free the living, but it can also make them targets."
	if npc_name == "Brother Cael" and world_flags.has("choice_truth_guarded"):
		return "Brother Cael: I have heard the seal's truth is being kept close. Sometimes a flame must be shielded before it can be carried into the wind."
	# Every named non-hostile resident has a repeatable, state-aware conversation.
	var talk_index := maxi(0, int(npc_talk_counts.get(npc_name, 0)) - 1)
	var local_lines: Dictionary = {
		"Mira": ["Mira: Keep your voice low. The road has ears now.", "Mira: I used to think leaving was the same as surviving. I am no longer sure."],
		"Bram": ["Bram: A hinge, a roof, a bell rope. Small repairs keep a village standing.", "Bram: If the bell rings twice tonight, wake me. If it rings three times, run."],
		"Nessa": ["Nessa: I keep a candle for every name I can still remember.", "Nessa: The lantern glass is old. It turns every flame the color of honey."],
		"Elowen": ["Elowen: A memory is not a possession. It is a promise between people.", "Elowen: Do not force a name from someone who is not ready to speak it."],
		"Old Fen": ["Old Fen: The reeds bend before the wind reaches the water. Watch them if you want to know what is coming.", "Old Fen: My wife could tell rain by the smell of the archive paper."],
		"Pella": ["Pella: I have started leaving the window lamp lit again. I do not need to remember his face to miss him.", "Pella: The river brings strange things after a storm. Some should be left where they land."],
		"Orin": ["Orin: Iron keeps the shape of every hammer blow. People should be treated with the same care.", "Orin: I have put the old wage book by the door. No more debts hidden in drawers."],
		"Hesta": ["Hesta: Put your palm against the quarry wall. There. Three knocks, far below.", "Hesta: The mountain is not angry. It is answering something."],
		"Dain": ["Dain: I grease the lift chain every morning. It still moves when nobody touches it.", "Dain: If the lift cage arrives empty, do not step inside. Wait for the second bell."],
		"Sable the Tracker": ["Sable: Follow the broken fern stems. They show where the heavy things pass.", "Sable: I found a trail that ends at a tree. No tracks leave it."],
		"Brother Cael": ["Cael: The bell is quiet, but I still keep the rope dry.", "Cael: A watch is only as good as the people it protects."]
	}
	if local_lines.has(npc_name):
		var lines: Array = local_lines[npc_name]
		return str(lines[talk_index % lines.size()])
	return "The villager watches you for a moment, then returns to their work. The silence says more than a greeting."

func save_progress_silent() -> bool:
	if creative_test_mode:
		return false
	# Automatic progression writes never follow save_path: that path belongs to
	# the user's selected manual Chronicle. Recovery remains available even if
	# all manual slots are occupied or the current journey has not claimed one.
	var config := ConfigFile.new()
	config.set_value("meta", "save_version", 19)
	config.set_value("meta", "saved_unix_time", int(Time.get_unix_time_from_system()))
	config.set_value("meta", "field_needs_schema", 1)
	config.set_value("progress", "quest_stage", quest_stage)
	config.set_value("progress", "objective", str(objective).substr(0, 240))
	config.set_value("progress", "quest_history", PackedStringArray(quest_history))
	config.set_value("accessibility", "subtitle_font_size", subtitle_font_size)
	config.set_value("accessibility", "subtitle_background_alpha", subtitle_background_alpha)
	config.set_value("codex", "entries", PackedStringArray(codex_entries))
	config.set_value("progress", "player_position", _position_for_save())
	config.set_value("progress", "player_rotation_y", player.global_rotation.y if is_instance_valid(player) else 0.0)
	config.set_value("progress", "health", int(player.get("health")) if is_instance_valid(player) else 100)
	config.set_value("progress", "mana", int(player.get("mana")) if is_instance_valid(player) else 60)
	config.set_value("progress", "stamina", float(player.get("stamina")) if is_instance_valid(player) else 100.0)
	config.set_value("progress", "provisions", float(player.get("provisions")) if is_instance_valid(player) else 100.0)
	config.set_value("progress", "exposure", float(player.get("exposure")) if is_instance_valid(player) else 100.0)
	config.set_value("progress", "selected_spell", int(player.get("selected_spell")) if is_instance_valid(player) else 0)
	config.set_value("progress", "player_level", int(player.get("player_level")) if is_instance_valid(player) else 1)
	config.set_value("progress", "experience", int(player.get("experience")) if is_instance_valid(player) else 0)
	config.set_value("progress", "skill_points", int(player.get("skill_points")) if is_instance_valid(player) else 0)
	config.set_value("progress", "attribute_points", int(player.get("attribute_points")) if is_instance_valid(player) else 0)
	config.set_value("progress", "archetype", str(player.get("archetype")) if is_instance_valid(player) else "Vanguard")
	config.set_value("inventory", "health_potions", int(player.get("health_potions")) if is_instance_valid(player) else 2)
	config.set_value("inventory", "mana_vials", int(player.get("mana_vials")) if is_instance_valid(player) else 1)
	config.set_value("inventory", "collected_pickups", collected_pickups)
	config.set_value("inventory", "weapon", str(player.get("equipped_weapon")) if is_instance_valid(player) else "Worn Sword")
	config.set_value("inventory", "weapon_id", str(player.get("equipped_weapon_id")) if is_instance_valid(player) else "worn_sword")
	config.set_value("inventory", "weapon_bonus", int(player.get("weapon_bonus")) if is_instance_valid(player) else 0)
	config.set_value("inventory", "armor", str(player.get("equipped_armor")) if is_instance_valid(player) else "Traveler's Coat")
	config.set_value("inventory", "armor_id", str(player.get("equipped_armor_id")) if is_instance_valid(player) else "traveler_coat")
	config.set_value("inventory", "armor_defense", int(player.get("armor_defense")) if is_instance_valid(player) else 0)
	config.set_value("inventory", "item_stacks", player.get("item_stacks") if is_instance_valid(player) else {})
	config.set_value("inventory", "equipped_relics", player.get("equipped_relics") if is_instance_valid(player) else ["", ""])
	config.set_value("world", "defeated_enemies", defeated_enemies)
	config.set_value("world", "loot_spawned", loot_spawned)
	config.set_value("world", "loot_position", loot_position)
	config.set_value("world", "loot_type", loot_type)
	config.set_value("world", "side_quest_state", side_quest_state)
	config.set_value("world", "memory_fragments", memory_fragments)
	config.set_value("world", "world_flags", world_flags)
	config.set_value("world", "lantern_quest_state", lantern_quest_state)
	config.set_value("world", "drowned_ledger_state", drowned_ledger_state)
	config.set_value("world", "ledger_pages", ledger_pages)
	config.set_value("world", "iron_debt_state", iron_debt_state)
	config.set_value("world", "iron_tallies", iron_tallies)
	config.set_value("world", "watch_quest_state", watch_quest_state)
	config.set_value("world", "watch_relics", watch_relics)
	config.set_value("world", "buried_chime_state", buried_chime_state)
	config.set_value("world", "cellar_puzzle_step", cellar_puzzle_step)
	config.set_value("world", "npc_talk_counts", npc_talk_counts)
	config.set_value("world", "npc_dispositions", npc_dispositions)
	config.set_value("world", "npc_routine_states", npc_routine_states)
	config.set_value("world", "dialogue_choice_schema", 1)
	config.set_value("world", "time_of_day", time_of_day)
	config.set_value("world", "weather_state", weather_state)
	config.set_value("world", "weather_change_timer", weather_change_timer)
	var expansion = get_node_or_null("V40OpenWorldExpansion")
	if expansion != null:
		expansion.call("save_to_config", config)
	var error := config.save(recovery_save_path)
	return error == OK

func on_hostile_defeated(npc_name: String, loot_item_id: String = ""):
	# Wildlife uses the combat defeat path, but receives only its own regional
	# harvest and modest fieldcraft XP; it never rolls humanoid bounty gear.
	for fauna_entry in fauna_catalog:
		if str(fauna_entry.get("name", "")) != npc_name:
			continue
		if bool(fauna_entry.get("protected", false)):
			return
		var fauna_id := str(fauna_entry.get("id", npc_name.to_snake_case()))
		var fauna_flag := "fauna_hunted_" + fauna_id
		if world_flags.has(fauna_flag):
			return
		world_flags.append(fauna_flag)
		if not defeated_enemies.has(npc_name):
			defeated_enemies.append(npc_name)
		var fauna_drop := str(fauna_entry.get("drop", loot_item_id if not loot_item_id.is_empty() else _fauna_default_drop(fauna_entry)))
		var fauna_kind := str(fauna_entry.get("kind", ""))
		var yield_count := 2 if fauna_kind in ["boar", "crab", "tortoise", "badger"] else 1
		var temperament := str(fauna_entry.get("temperament", _fauna_temperament(fauna_entry)))
		var hunt_xp := 20 if temperament == "aggressive" else (15 if temperament == "defensive" else 9)
		if is_instance_valid(player):
			player.call("grant_catalog_item", fauna_drop, yield_count, false)
			player.call("grant_experience", hunt_xp, "field hunting " + npc_name)
		unlock_achievement("first_hunt")
		_discover_codex_entry("Field sign — " + npc_name + ": a distinct island animal whose tracks, coat and feeding ground belong to this region.")
		show_message("Field harvest: %s ×%d. The species is recorded in your field notes." % [str(player.call("get_item_record", fauna_drop).get("name", fauna_drop)) if is_instance_valid(player) else fauna_drop, yield_count])
		save_progress_silent()
		_update_hud()
		return
	var first_defeat := not defeated_enemies.has(npc_name)
	if first_defeat:
		defeated_enemies.append(npc_name)
		var expansion = get_node_or_null("V40OpenWorldExpansion")
		if expansion != null:
			var reward := 35 if npc_name == "Hollowborn" else 12
			expansion.call("award_coins", reward, "Bounty earned")
		if is_instance_valid(player):
			var xp_reward := 260 if npc_name == "Prince Vaelor" else (150 if npc_name.begins_with("The ") else (55 if npc_name.begins_with("SealSentinel_") else 26))
			player.call("grant_experience", xp_reward, npc_name)
			if not loot_item_id.is_empty():
				player.call("grant_catalog_item", loot_item_id, 1, false)
			if npc_name != "Hollowborn" and randf() < 0.18:
				var rolled_gear := str(player.call("roll_equipment_drop"))
				if not rolled_gear.is_empty():
					player.call("grant_catalog_item", rolled_gear, 1, false)
					show_message("A rare piece of equipment survives the fight: " + str(player.call("get_item_record", rolled_gear).get("name", rolled_gear)) + ".")
			if not npc_name.begins_with("The ") and not npc_name.begins_with("SealSentinel_") and randf() < 0.22:
				var field_region := _region_id_at(_region_context_position())
				var field_supply := "waybread_ration"
				if field_region == "highcrown":
					field_supply = "windbreak_wrap"
				elif field_region in ["greyfen", "southwatch"]:
					field_supply = "clean_water_flask"
				elif field_region == "cinderwatch":
					field_supply = "warming_broth"
				player.call("grant_catalog_item", field_supply, 1, false)
				show_message("Field supply recovered: " + str(player.call("get_item_record", field_supply).get("name", field_supply)) + ".")
	if npc_name.begins_with("SealSentinel_"):
		var dungeon_id := npc_name.trim_prefix("SealSentinel_")
		var gate_names := {
			"greyfen_silt_cathedral":"The Silt Cathedral",
			"cinderwatch_underfurnace":"The Underfurnace Gate",
			"blackpine_root_hollow":"Root Choir Hollow",
			"highcrown_starless_vault":"The Starless Vault",
			"westreach_gull_king_grave":"Gull King's Grave",
			"sunmere_buried_granary":"The Buried Granary",
			"southwatch_salt_grotto":"The Salt Mother's Grotto"
		}
		if gate_names.has(dungeon_id):
			var gate := get_node_or_null(NodePath(str(gate_names[dungeon_id]))) as Area3D
			if gate != null:
				_spawn_biome_boss(gate)
				show_message("The seal sentinel breaks. The regional guardian is revealed beyond it.")
				save_progress_silent()
	var regional_boss_rewards := {
		"The Bell-Mire Bride":"greyfen_boss_reward", "The Kiln Warden":"cinderwatch_boss_reward",
		"The Root-Eater":"blackpine_boss_reward", "The Pale Astronomer":"highcrown_boss_reward",
		"The Drowned Admiral":"westreach_boss_reward", "The Harvest King":"sunmere_boss_reward",
		"The Saltbound Colossus":"southwatch_boss_reward"
	}
	if regional_boss_rewards.has(npc_name):
		var reward_flag: String = str(regional_boss_rewards[npc_name])
		if not world_flags.has(reward_flag):
			world_flags.append(reward_flag)
			if is_instance_valid(player):
				player.set("health", mini(int(player.call("get_max_health")), int(player.get("health")) + 25))
				player.set("mana", mini(int(player.call("get_max_mana")), int(player.get("mana")) + 20))
				player.set("stamina", 100.0)
				match npc_name:
					"The Bell-Mire Bride":
						player.set("mana", mini(60, int(player.get("mana")) + 20))
					"The Kiln Warden":
						player.set("weapon_bonus", mini(3, int(player.get("weapon_bonus")) + 1))
					"The Root-Eater":
						player.set("armor_defense", mini(4, int(player.get("armor_defense")) + 1))
					"The Pale Astronomer":
						player.set("mana_vials", mini(9, int(player.get("mana_vials")) + 1))
					"The Drowned Admiral":
						player.set("health_potions", mini(9, int(player.get("health_potions")) + 1))
					"The Harvest King":
						player.set("health", 100)
					"The Saltbound Colossus":
						player.set("mana", 60)
				var guardian_gear := {
					"The Bell-Mire Bride":"bellmire_fork", "The Kiln Warden":"cinderfall_maul",
					"The Root-Eater":"rootbound_halberd", "The Pale Astronomer":"starfall_scepter",
					"The Drowned Admiral":"ferryguard_cutlass", "The Harvest King":"sunmere_harvest_vest",
					"The Saltbound Colossus":"salt_mothers_trident"
				}
				var guardian_spells := {
					"The Bell-Mire Bride":"spell_unlocked_tidecall", "The Kiln Warden":"spell_unlocked_cinderwake",
					"The Root-Eater":"spell_unlocked_rootsnare", "The Pale Astronomer":"spell_unlocked_starfall",
					"The Drowned Admiral":"spell_unlocked_mirror_veil", "The Harvest King":"spell_unlocked_stonewake",
					"The Saltbound Colossus":"spell_unlocked_thread_of_mercy"
				}
				if guardian_gear.has(npc_name):
					player.call("grant_catalog_item", str(guardian_gear[npc_name]), 1, false)
				if guardian_spells.has(npc_name):
					player.call("unlock_spell", str(guardian_spells[npc_name]))
			var expansion_reward = get_node_or_null("V40OpenWorldExpansion")
			if expansion_reward != null:
				var coin_reward := 100 if npc_name == "The Harvest King" else 60
				expansion_reward.call("award_coins", coin_reward, "Regional guardian defeated")
			_discover_codex_entry("Guardian defeated: " + npc_name + ". The region's old seal has fallen silent.")
			show_message("REGIONAL GUARDIAN DEFEATED — The seal's reward is yours. A new account has been entered in the Chronicle.")
			if is_instance_valid(campaign_director):
				campaign_director.call("on_guardian_defeated", npc_name)
			save_progress_silent()
			unlock_achievement("first_guardian")
			if _completed_testimony_count() >= 7:
				unlock_achievement("seven_guardians")
	if npc_name == "The Pale Astronomer" and not world_flags.has("wind_mount_unlocked"):
		world_flags.append("wind_mount_unlocked")
		unlock_achievement("wind_mount")
		_discover_codex_entry("THE GALESTRIDER — The observatory's keepers raised wind-born grazers on the frost ridges. They carry a rider only when the rider stops trying to command the sky.")
		show_message("A pale winged shape descends from the ridge. The Galestrider waits outside the Starless Vault.")
	if npc_name == "Prince Vaelor" and not world_flags.has("finale_boss_defeated"):
		world_flags.append("finale_boss_defeated")
		final_arena_active = true
		_record_quest_event("Vaelor laid down the crown. The Heartfire remains, and the witnesses are asked to choose what happens next.")
		player.call("grant_experience", 300, "the Heartfire reckoning")
		_offer_ending_choices()
		save_progress_silent()
	if npc_name == "Hollowborn" and quest_stage == 1:
		quest_stage = 2
		objective = "Enter the old mill and inspect the memory seal."
		_update_hud()
		save_progress_silent()
		show_message("The Hollowborn collapses into ash. Something glimmers inside the mill.")


func _v130_integrate_regional_mechanisms() -> void:
	# Replace the old wheel's duplicate primitive ring/spokes with the authored
	# model. Its ground-centered origin keeps the support frame on the terrain.
	var old_wheel := get_node_or_null("ValdrisMillWaterwheel")
	if old_wheel != null:
		old_wheel.queue_free()
	_v130_add_mechanism(
		"ValdrisMillWaterwheel_Authored",
		"res://world_assets/mechanisms/valdris_mill_waterwheel.glb",
		Vector3(4.35, _terrain_height(4.35, 34.0), 34.0),
		"turn_wheel"
	)

	# The ledger page remains the interaction target; the new gate is art-only
	# and keeps the existing quest pickup and movement collision untouched.
	_v130_add_mechanism(
		"GreyfenSluiceGate_Authored",
		"res://world_assets/mechanisms/greyfen_sluice_gate.glb",
		Vector3(-106.0, _terrain_height(-106.0, -3.0), -3.0),
		"sluice_open"
	)

	# Cinderwatch's old ore crane remains a separate skyline prop. The lift is
	# placed beside the existing lift tally, so its open cage makes the clue legible.
	_v130_add_mechanism(
		"CinderwatchQuarryLift_Authored",
		"res://world_assets/mechanisms/cinderwatch_quarry_lift.glb",
		Vector3(60.0, _terrain_height(60.0, 18.0), 18.0),
		"lift_operate"
	)

	# Remove only the old non-colliding watch-post silhouette at this exact site;
	# keep its Area3D interaction and quest-state light while the new beacon supplies art.
	_v130_hide_static_box(Vector3(-28.0, 0.18, -54.0), Vector3(4.8, 0.35, 4.8))
	_v130_hide_static_box(Vector3(-30.0, 2.9, -54.0), Vector3(0.45, 5.8, 0.45))
	_v130_hide_static_box(Vector3(-28.4, 5.2, -54.0), Vector3(3.6, 0.35, 0.35))
	var signal_target := get_node_or_null("Watchpost Signal Rope") as Area3D
	if signal_target != null:
		for child in signal_target.get_children():
			if child is MeshInstance3D and child.name != "WatchBeaconLight":
				child.visible = false
		_v130_add_mechanism(
			"BlackpineSignalBeacon_Authored",
			"res://world_assets/mechanisms/blackpine_signal_beacon.glb",
			Vector3(-28.0, _terrain_height(-28.0, -54.0), -54.0),
			"signal_open",
			signal_target
		)
		_v132_build_blackpine_climb_route(signal_target)


func _v132_build_blackpine_climb_route(signal_target: Area3D) -> void:
	if not is_instance_valid(signal_target):
		return
	var ground_y := _terrain_height(-28.0, -54.0)
	var lower_rung := Vector3(-28.0, ground_y + 0.055, -55.06)
	var upper_rung := Vector3(-28.0, ground_y + 4.435, -55.63)
	signal_target.set_meta("traversal_start", lower_rung)
	signal_target.set_meta("traversal_destination", upper_rung)
	signal_target.set_meta("traversal_label", "BLACKPINE SIGNAL PLATFORM")
	signal_target.set_meta("traversal_facing", Vector3(0.0, 0.0, 1.0))

	# A pair of old heartwood rails and broad rungs makes the route readable in
	# silhouette. The ladder is a route marker, not an all-walls climbing system.
	var ladder_wood := _texture_mat("res://textures/timber_dark.png", Color(0.62, 0.50, 0.35), 1.0)
	for side in [-1.0, 1.0]:
		_box(signal_target, Vector3(0.14, 4.30, 0.14), Vector3(side * 0.58, 2.16, -0.76), ladder_wood, false)
	for rung_index in range(10):
		var rung_y := 0.28 + float(rung_index) * 0.42
		_box(signal_target, Vector3(1.30, 0.12, 0.16), Vector3(0.0, rung_y, -0.77), ladder_wood, false)
	# The cap is a small walkable lookout, with collision on the floor and rails.
	var deck_y := ground_y + 4.28
	var deck_pos := Vector3(-28.0, deck_y, -55.0)
	var deck := _box(self, Vector3(2.75, 0.24, 2.35), deck_pos, ladder_wood, true)
	deck.name = "Blackpine Beacon Lookout Deck"
	for side in [-1.0, 1.0]:
		_box(self, Vector3(0.16, 0.82, 0.16), Vector3(-28.0 + side * 1.28, ground_y + 4.80, -55.0), ladder_wood, true)
		_box(self, Vector3(0.16, 0.82, 0.16), Vector3(-28.0 + side * 1.28, ground_y + 4.80, -54.0), ladder_wood, true)
		_box(self, Vector3(0.16, 0.82, 0.16), Vector3(-28.0 + side * 1.28, ground_y + 4.80, -56.0), ladder_wood, true)
	_box(self, Vector3(2.45, 0.14, 0.14), Vector3(-28.0, ground_y + 5.18, -54.0), ladder_wood, true)
	_box(self, Vector3(2.45, 0.14, 0.14), Vector3(-28.0, ground_y + 5.18, -56.0), ladder_wood, false)
	# This is a separate return anchor so E can descend from the upper landing.
	var descent_anchor := Area3D.new()
	descent_anchor.name = "Blackpine Ladder Landing"
	descent_anchor.add_to_group("player_interaction_targets")
	descent_anchor.position = upper_rung
	descent_anchor.set_meta("interactable", "traversal_route")
	descent_anchor.set_meta("traversal_start", upper_rung)
	descent_anchor.set_meta("traversal_destination", lower_rung)
	descent_anchor.set_meta("traversal_label", "BLACKPINE LADDER")
	descent_anchor.set_meta("traversal_facing", Vector3(0.0, 0.0, 1.0))
	var descent_shape := CollisionShape3D.new()
	var descent_sphere := SphereShape3D.new()
	descent_sphere.radius = 0.62
	descent_shape.shape = descent_sphere
	descent_shape.position.y = 1.12
	descent_anchor.add_child(descent_shape)
	add_child(descent_anchor)
	# The blue sealing ribbon is a readable clue at the rope's upper splice.
	_make_interactable("Upper Signal Splice", Vector3(-26.8, 4.10, -55.05), "watch_high_rope", "The rope's upper splice is cut cleanly. A strip of blue Crown sealing cloth has been caught beneath the knot.")
	var splice_target := get_node_or_null("Upper Signal Splice") as Area3D
	if splice_target != null:
		for child in splice_target.get_children():
			if child is MeshInstance3D:
				child.visible = false
			elif child is CollisionShape3D and child.shape is SphereShape3D:
				# Keep the clue's ray target tight so the nearby return anchor can
				# still be selected from the platform when the player looks aside.
				(child.shape as SphereShape3D).radius = 0.62
				(child as CollisionShape3D).position.y = 1.0
		_box(splice_target, Vector3(0.56, 0.12, 0.055), Vector3(-0.30, 1.20, -0.24), Color(0.21, 0.38, 0.51), false)
		_box(splice_target, Vector3(0.12, 0.20, 0.055), Vector3(-0.48, 1.05, -0.24), Color(0.18, 0.30, 0.42), false)


func _v130_add_mechanism(node_name: String, scene_path: String, ground_pos: Vector3, action_clip: String, parent: Node3D = null) -> Node3D:
	var packed := load(scene_path) as PackedScene
	if packed == null:
		push_warning("Regional mechanism scene could not be loaded: " + scene_path)
		return null
	var mechanism := packed.instantiate() as Node3D
	if mechanism == null:
		push_warning("Regional mechanism root is not Node3D: " + scene_path)
		return null
	mechanism.name = node_name
	if parent == null:
		add_child(mechanism)
		mechanism.global_position = ground_pos
	else:
		parent.add_child(mechanism)
		mechanism.position = ground_pos - parent.global_position
	mechanism.set_meta("regional_action_clip", action_clip)
	mechanism.set_meta("regional_mechanism_art_only", true)
	var animation_player := mechanism.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if animation_player != null and animation_player.has_animation("idle"):
		var idle_animation := animation_player.get_animation("idle")
		idle_animation.loop_mode = Animation.LOOP_LINEAR
		animation_player.play("idle")
	else:
		push_warning("Regional mechanism has no idle animation: " + scene_path)
	return mechanism


func _v130_play_mechanism_action(mechanism_path: String, action_override: String = "") -> void:
	var mechanism := get_node_or_null(NodePath(mechanism_path)) as Node3D
	if mechanism == null:
		push_warning("Regional mechanism node not found for action: " + mechanism_path)
		return
	var animation_player := mechanism.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if animation_player == null:
		push_warning("Regional mechanism has no AnimationPlayer: " + mechanism_path)
		return
	var action_clip := action_override
	if action_clip.is_empty():
		action_clip = str(mechanism.get_meta("regional_action_clip", ""))
	if action_clip.is_empty() or not animation_player.has_animation(action_clip):
		push_warning("Regional mechanism action clip is missing: " + mechanism_path + " / " + action_clip)
		return
	if animation_player.current_animation == action_clip and animation_player.is_playing():
		return
	animation_player.play(action_clip)


func _v130_apply_saved_mechanism_state() -> void:
	# Replaying one-shot clips from the beginning restores their authored final
	# poses after a load without adding another saved variable or physics body.
	if quest_stage >= 3:
		_v130_play_mechanism_action("ValdrisMillWaterwheel_Authored", "turn_wheel")
	if drowned_ledger_state >= 2 or world_flags.has("greyfen_ledger_choice_made"):
		_v130_play_mechanism_action("GreyfenSluiceGate_Authored", "sluice_open")
	if world_flags.has("cinder_lift_first") or world_flags.has("cinder_guild_vote"):
		_v130_play_mechanism_action("CinderwatchQuarryLift_Authored", "lift_operate")
	var signal_light := get_node_or_null("Watchpost Signal Rope/WatchBeaconLight") as OmniLight3D
	if world_flags.has("blackpine_watch_rung"):
		_v130_play_mechanism_action("Watchpost Signal Rope/BlackpineSignalBeacon_Authored", "signal_open")
		if signal_light != null:
			signal_light.light_energy = 1.35
		var lit_lens := get_node_or_null("Watchpost Signal Rope/WatchBeaconLens") as MeshInstance3D
		if lit_lens != null and lit_lens.material_override is StandardMaterial3D:
			var lit_material := lit_lens.material_override as StandardMaterial3D
			lit_material.albedo_color = Color(0.24, 0.18, 0.10)
			lit_material.emission_energy_multiplier = 1.35
	elif world_flags.has("blackpine_watch_silent"):
		_v130_play_mechanism_action("Watchpost Signal Rope/BlackpineSignalBeacon_Authored", "signal_close")
		if signal_light != null:
			signal_light.light_energy = 0.0
		var dark_lens := get_node_or_null("Watchpost Signal Rope/WatchBeaconLens") as MeshInstance3D
		if dark_lens != null and dark_lens.material_override is StandardMaterial3D:
			var dark_material := dark_lens.material_override as StandardMaterial3D
			dark_material.albedo_color = Color(0.15, 0.11, 0.08)
			dark_material.emission_energy_multiplier = 0.0
	else:
		_reset_blackpine_watch_aftermath()


func _reset_blackpine_watch_aftermath() -> void:
	_v130_play_mechanism_action("Watchpost Signal Rope/BlackpineSignalBeacon_Authored", "signal_close")
	var signal_light := get_node_or_null("Watchpost Signal Rope/WatchBeaconLight") as OmniLight3D
	if signal_light != null:
		signal_light.light_energy = 0.0
	var signal_lens := get_node_or_null("Watchpost Signal Rope/WatchBeaconLens") as MeshInstance3D
	if signal_lens != null and signal_lens.material_override is StandardMaterial3D:
		var material := signal_lens.material_override as StandardMaterial3D
		material.albedo_color = Color(0.24, 0.18, 0.10)
		material.emission_energy_multiplier = 0.18


func _v130_hide_static_box(target_position: Vector3, target_size: Vector3) -> void:
	# These three legacy watch-post boxes were decorative and non-colliding.
	# Match both world transform and dimensions so unrelated map geometry survives.
	for child in get_children():
		if child is MeshInstance3D and child.mesh is BoxMesh:
			var mesh_node := child as MeshInstance3D
			var box := mesh_node.mesh as BoxMesh
			if mesh_node.position.distance_to(target_position) < 0.015 and box.size.distance_to(target_size) < 0.015:
				mesh_node.visible = false
