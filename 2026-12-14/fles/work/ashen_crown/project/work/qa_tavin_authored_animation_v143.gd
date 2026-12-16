extends SceneTree

const MAIN_SCENE := preload("res://scenes/main.tscn")
const TEST_RECOVERY_PATH := "user://qa_tavin_authored_animation_v143.cfg"

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("TAVIN ANIMATION QA: " + message)

func _run() -> void:
	var world := MAIN_SCENE.instantiate()
	world.set("recovery_save_path", TEST_RECOVERY_PATH)
	root.add_child(world)
	current_scene = world
	for _frame in range(8):
		await process_frame
	world.get_node("RetroUI").call("hide_title_screen")
	world.set("quest_stage", 4)
	var flags: Array = world.get("world_flags")
	flags.append("tavin_arc_started")
	flags.append("tavin_watermark_read")
	var expansion := world.get_node("V40OpenWorldExpansion")
	expansion.call("_ensure_tavin_actor")
	await process_frame
	var actor := world.get_node_or_null("Tavin") as Area3D
	_expect(actor != null, "Tavin actor is created through the production actor helper")
	if actor == null:
		world.queue_free()
		quit(1)
		return
	_expect(bool(actor.get_meta("tavin_model_attached", false)), "production helper does not attach a duplicate model later")
	var rig := actor.get_node_or_null("CharacterModel") as Node3D
	var authored := rig.get_node_or_null("AuthoredStoryModel") as Node3D if rig != null else null
	var animation := rig.find_child("RigAnimationPlayer", true, false) as AnimationPlayer if rig != null else null
	_expect(rig != null and rig.visible, "authored model is in the visible character hierarchy")
	_expect(authored != null, "Tavin's imported model replaces the generic procedural visuals")
	_expect(animation != null, "animation controller is reachable through the standard story actor rig")
	if animation != null:
		for clip in ["idle", "walk", "run", "talk", "gesture", "inspect_case"]:
			_expect(animation.has_animation(clip), "Tavin runtime rig contains " + clip)
	var initial_line: String = world.call("advance_quest", "Tavin")
	_expect(initial_line.contains("I did leave") or initial_line.contains("copying the docket"), "real Tavin story dialogue path is reached")
	_expect(flags.has("tavin_arc_complete"), "the authored story response advances its existing persisted arc")
	_expect(animation != null and animation.current_animation == "talk", "real dialogue plays Tavin's authored talk clip")
	if animation != null:
		# The story action lock is allowed to expire normally; the nearby actor
		# update should then select the authored idle loop again.
		await create_timer(3.6).timeout
		await physics_frame
		_expect(animation.current_animation == "idle", "Tavin returns to authored idle after his dialogue hold expires")
		world.call("trigger_actor_animation", actor, "gesture", 0.05)
		_expect(animation.current_animation == "gesture", "shared actor animation routing can play Tavin's authored gesture")
		await create_timer(1.5).timeout
		await physics_frame
		_expect(animation.current_animation == "idle", "Tavin returns to idle after the gesture action")
	world.queue_free()
	await process_frame
	if FileAccess.file_exists(TEST_RECOVERY_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_RECOVERY_PATH))
	if failures.is_empty():
		print("TAVIN_AUTHORED_ANIMATION_V143_PASS production actor, talk/gesture clips, and idle restoration")
		quit(0)
	else:
		print("TAVIN_AUTHORED_ANIMATION_V143_FAIL count=%d" % failures.size())
		quit(1)
