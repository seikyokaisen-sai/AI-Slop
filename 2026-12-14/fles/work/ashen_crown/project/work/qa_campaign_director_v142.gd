extends SceneTree

const MAIN_SCENE := preload("res://scenes/main.tscn")
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var world := MAIN_SCENE.instantiate()
	root.add_child(world)
	for _frame in range(8):
		await process_frame
	paused = false
	world.get_node("RetroUI").call("hide_title_screen")
	world.set("opening_cinematic_running", false)
	world.set("dialogue_choice_active", false)
	var message := world.get("message") as Control
	if message != null:
		message.hide()
	var director := world.get("campaign_director") as Node
	_expect(director != null, "campaign director must be initialized in the live world")
	if director == null:
		quit(1)
		return

	var flags: Array = world.get("world_flags")
	flags.clear()
	var default_lines: Array[String] = director.call("event_lines_for_guardian", "The Bell-Mire Bride")
	_expect(default_lines.size() == 2 and default_lines[0].begins_with("GREYFEN"), "guardian event must retain its authored heading and two-line aftermath")
	flags.append("greyfen_names_public")
	var choice_lines: Array[String] = director.call("event_lines_for_guardian", "The Bell-Mire Bride")
	_expect(choice_lines[1].contains("open air"), "choice-specific aftermath must reflect the player's saved public names outcome")
	flags.clear()

	var first: Array[String] = ["FIRST AFTERMATH", "First line"]
	var second: Array[String] = ["SECOND AFTERMATH", "Second line"]
	director.call("play_sequence", first)
	await process_frame
	_expect(bool(director.get("active")), "first aftermath sequence must become active")
	var panel := director.get("panel") as Control
	_expect(panel != null and panel.visible, "aftermath card must be visible without a dialogue overlay")
	director.call("play_sequence", second)
	var queue: Array = director.get("queued_sequences")
	_expect(queue.size() == 1, "a new aftermath must queue instead of replacing an active story card")
	var current_lines: Array = director.get("sequence_lines")
	_expect(current_lines == first, "the current story card must not be overwritten by a queued event")

	paused = true
	var time_before_pause := float(director.get("remaining"))
	for _frame in range(5):
		await process_frame
	_expect(is_equal_approx(float(director.get("remaining")), time_before_pause), "aftermath timing must remain frozen while the game is paused")
	paused = false

	world.set("dialogue_choice_active", true)
	director.call("_process", 0.1)
	_expect(not panel.visible, "story card must yield to an active dialogue choice")
	var time_during_dialogue := float(director.get("remaining"))
	world.set("dialogue_choice_active", false)
	director.call("_process", 0.1)
	_expect(panel.visible, "story card must return after dialogue choice closes")
	_expect(float(director.get("remaining")) < time_during_dialogue, "aftermath timer must resume only after dialogue closes")

	director.call("_finish_sequence")
	await process_frame
	_expect(bool(director.get("active")), "the next queued aftermath must start when the current card finishes")
	current_lines = director.get("sequence_lines")
	_expect(current_lines == second, "queued aftermath order must be preserved")
	_expect(director.has_method("cancel_sequence"), "higher-priority cinematic handoff must be able to cancel aftermath cards")
	director.call("cancel_sequence")
	_expect(not bool(director.get("active")), "cancel must stop active aftermath presentation")
	_expect((director.get("queued_sequences") as Array).is_empty(), "cancel must clear pending aftermaths before a higher-priority cinematic")
	_expect(not panel.visible and is_zero_approx(panel.modulate.a), "cancel must hide the card immediately without a stale fade")

	world.queue_free()
	await process_frame
	if failures.is_empty():
		print("CAMPAIGN_DIRECTOR_V142_PASS branch aftermath, queued events, dialogue/pause timing, cinematic cancel, and card visibility")
		quit(0)
	else:
		push_error("CAMPAIGN_DIRECTOR_V142_FAIL " + " | ".join(failures))
		quit(1)

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error(message)
