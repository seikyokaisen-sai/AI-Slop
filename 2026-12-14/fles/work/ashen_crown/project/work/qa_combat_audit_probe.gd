extends SceneTree
const Main := preload("res://scenes/main.tscn")
const SAVE := "user://qa_combat_audit_2026_12_16.cfg"
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var w := Main.instantiate()
	root.add_child(w)
	current_scene = w
	for _i in 8: await process_frame
	w.set("recovery_save_path", SAVE)
	w.get_node("RetroUI").call("hide_title_screen")
	w.set("opening_cinematic_running", false)
	var p := w.get("player") as CharacterBody3D
	p.set_physics_process(false)
	p.global_position = Vector3(3.0, float(w.call("_terrain_height", 3.0, -5.0)) + 0.08, -5.0)
	p.global_rotation.y = 0.0
	p.set("yaw", 0.0)
	var cam := p.find_child("Camera3D", true, false) as Camera3D
	cam.make_current()
	await process_frame
	p.call("_interact")
	w.call("_resolve_dialogue_choice", "mira_trust")
	var e := w.get_node("Hollowborn") as Area3D
	var warn := e.get_node_or_null("CharacterModel/AttackWarning") as MeshInstance3D
	print("PROFILE=",e.get_meta("creature_profile")," HP=",e.get_meta("health")," warning=",warn)
	p.global_position = Vector3(0, float(w.call("_terrain_height", 0.0, 25.0)) + 0.08, 25.0)
	p.global_rotation.y = PI
	p.set("yaw", PI)
	e.global_position = Vector3(0, float(w.call("_terrain_height", 0.0, 27.0)), 27.0)
	p.set_physics_process(true)
	var start_hp: int = p.get("health")
	var observed := false
	for i in 160:
		await physics_frame
		if warn != null and warn.visible:
			observed = true
			print("TELEGRAPH_FRAME=",i," windup=",w.get("enemy_windup_timers").get(e.get_instance_id())," player_hp=",p.get("health"))
			break
	print("TELEGRAPH_OBSERVED=",observed)
	Input.action_press("guard")
	for _i in 18: await physics_frame
	Input.action_release("guard")
	print("PARRY_PROBE start_hp=",start_hp," end_hp=",p.get("health")," parry_timer=",p.get("parry_timer")," guarded=",p.get("guarding")," windup=",w.get("enemy_windup_timers").get(e.get_instance_id())," enemy_winding=",e.get_meta("attack_winding_up"))
	# Let the recovery finish; trigger the next attack and dodge during the visible tell.
	var next_obs := false
	for i in 180:
		await physics_frame
		if warn != null and warn.visible:
			next_obs = true
			break
	var before_dodge: int = p.get("health")
	Input.action_press("dodge")
	await process_frame
	await physics_frame
	Input.action_release("dodge")
	for _i in 12: await physics_frame
	print("DODGE_PROBE telegraph=",next_obs," before=",before_dodge," after=",p.get("health")," invuln=",p.get("invulnerability_timer")," dodge_timer=",p.get("dodge_timer"))
	print("END_POSITION player=",p.global_position," enemy=",e.global_position)
	w.queue_free()
	await process_frame
	if FileAccess.file_exists(SAVE): DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	quit(0)
