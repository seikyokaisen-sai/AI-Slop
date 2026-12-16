extends SceneTree

const TestWorldScene := preload("res://scenes/main.tscn")
const SAVE_PREFIX := "user://qa_v142_campaign_cine_slot_"
const SAVE_STATE := "user://qa_v142_campaign_cine_state.cfg"
const RECOVERY_PATH := "user://qa_v142_campaign_cine_recovery.cfg"

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var world := TestWorldScene.instantiate()
	root.add_child(world)
	current_scene = world
	for _frame in range(5):
		await process_frame
	world.set("save_slot_prefix", SAVE_PREFIX)
	world.set("save_slot_state_path", SAVE_STATE)
	world.set("recovery_save_path", RECOVERY_PATH)

	var director: Node = world.get("campaign_director")
	assert(is_instance_valid(director), "The campaign sequence director must be initialized.")
	(world.get("message") as Control).visible = false
	world.set("dialogue_choice_active", false)
	var caption := director.get("caption") as Label
	var panel := director.get("panel") as PanelContainer
	assert(caption != null and panel != null, "Campaign sequences need their UI controls.")

	# Every authored sequence path uses the same line advance and skip contract.
	_play(director, ["FIRST SHOT", "SECOND SHOT", "FINAL SHOT"])
	assert(bool(director.get("active")) and caption.text.begins_with("FIRST SHOT"), "A sequence starts on its opening line.")
	for expected_line in range(3):
		assert(int(director.get("line_index")) == expected_line, "Each normal advance should reveal exactly one next line.")
		var advance := InputEventAction.new()
		advance.action = "ui_accept"
		advance.pressed = true
		director.call("_unhandled_input", advance)
	assert(not bool(director.get("active")) and not panel.visible, "Normal advance should close after the final line.")

	for line_to_skip in range(3):
		_play(director, ["SKIP A", "SKIP B", "SKIP C"])
		for _step in range(line_to_skip):
			var advance_line := InputEventAction.new()
			advance_line.action = "ui_accept"
			advance_line.pressed = true
			director.call("_unhandled_input", advance_line)
		assert(int(director.get("line_index")) == line_to_skip, "Skip test must begin at each line in turn.")
		var skip := InputEventAction.new()
		skip.action = "ui_cancel"
		skip.pressed = true
		director.call("_unhandled_input", skip)
		assert(not bool(director.get("active")) and not panel.visible, "Skip must close from every authored line.")

	# Auto-advance is retained for hands-free presentation.
	_play(director, ["TIMED LINE", "TIMED NEXT"])
	director.set("remaining", 0.01)
	director.call("_process", 0.02)
	assert(int(director.get("line_index")) == 1, "The timed line should advance after its display interval.")
	director.call("_finish_sequence")

	# Modal choices and normal dialogue own the screen and freeze sequence time.
	world.set("dialogue_choice_active", true)
	_play(director, ["WAIT FOR THE CHOICE"])
	assert(not panel.visible, "A cinematic card must stay behind an active choice.")
	var frozen_time := float(director.get("remaining"))
	await process_frame
	assert(is_equal_approx(float(director.get("remaining")), frozen_time), "A hidden card should not consume its reading time.")
	var choice_input := InputEventAction.new()
	choice_input.action = "ui_accept"
	choice_input.pressed = true
	director.call("_unhandled_input", choice_input)
	assert(bool(director.get("active")), "Choice input must not dismiss the hidden campaign card.")
	world.set("dialogue_choice_active", false)
	director.call("_process", 0.02)
	assert(panel.visible, "The paused campaign card should return after the choice closes.")
	var dialogue_label := world.get("message") as Control
	dialogue_label.visible = true
	director.call("_process", 0.02)
	assert(not panel.visible, "Normal dialogue subtitles should take priority over campaign cards.")
	dialogue_label.visible = false
	director.call("_process", 0.02)
	assert(panel.visible, "The card should resume after subtitle dialogue ends.")
	director.call("_finish_sequence")

	# The in-game subtitle calibration is also the campaign card's font size.
	world.set("subtitle_font_size", 14)
	_play(director, ["SMALL TYPE"])
	assert(int(caption.get_theme_font_size("font_size")) == 14, "Minimum subtitle calibration must reach the campaign card.")
	world.set("subtitle_font_size", 28)
	_play(director, ["LARGE TYPE"])
	assert(int(caption.get_theme_font_size("font_size")) == 28, "Maximum subtitle calibration must reach the campaign card.")
	director.call("_finish_sequence")

	# Actor hold timing and the authored opening scene's camera/control restore.
	var mira := world.get_node_or_null("Mira")
	assert(is_instance_valid(mira), "Opening cast actor Mira should exist in the scene.")
	world.call("trigger_actor_animation", mira, "gesture", 0.4)
	var held_until := int(mira.get_meta("action_animation_until_ms", 0))
	assert(held_until >= Time.get_ticks_msec() + 300, "Story actor gestures should honor their authored hold duration.")
	print("CAMPAIGN_CINEMATIC_RUNTIME_V142_PASS advance/skip each line/timer/modal pause/subtitle sizing/actor hold")
	world.queue_free()
	await process_frame
	_cleanup()
	quit(0)

func _cleanup() -> void:
	for path in [SAVE_PREFIX + "1.cfg", SAVE_STATE, RECOVERY_PATH]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _play(director: Node, lines: Array[String]) -> void:
	director.call("play_sequence", lines)

