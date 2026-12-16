extends SceneTree
const Main := preload("res://scenes/main.tscn")
const SAVE := "user://qa_combat_combo_audit.cfg"
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	var w:=Main.instantiate(); root.add_child(w); current_scene=w
	for _i in 8: await process_frame
	w.set("recovery_save_path",SAVE); w.get_node("RetroUI").call("hide_title_screen"); w.set("opening_cinematic_running",false)
	var p:=w.get("player") as CharacterBody3D; p.set_physics_process(false); p.global_position=Vector3(3,float(w.call("_terrain_height",3.0,-5.0))+0.08,-5); p.global_rotation.y=0; p.set("yaw",0)
	var cam:=p.find_child("Camera3D",true,false) as Camera3D; cam.make_current(); await process_frame; p.call("_interact"); w.call("_resolve_dialogue_choice","mira_trust")
	var e:=w.get_node("Hollowborn") as Area3D; p.global_position=Vector3(4,float(w.call("_terrain_height",4.0,24.0))+0.08,24); p.global_rotation.y=PI; p.set("yaw",PI); e.global_position=Vector3(4,float(w.call("_terrain_height",4.0,27.0)),27)
	w.set_physics_process(false); p.set_physics_process(true)
	var hp:=int(e.get_meta("health")); print("COMBO_START hp=",hp," stamina=",p.get("stamina"))
	for index in 3:
		print("PRE",index+1," cooldown=",p.get("attack_cooldown")); Input.action_press("attack"); await process_frame; print("PROC",index+1," just=",Input.is_action_just_pressed("attack")," pressed=",Input.is_action_pressed("attack")); await physics_frame; Input.action_release("attack")
		print("COMBO_HIT",index+1," hp=",e.get_meta("health")," combo_step=",p.get("combo_step")," stamina=",p.get("stamina")," cooldown=",p.get("attack_cooldown"))
		await create_timer(0.5).timeout; print("WAIT_END",index+1," cooldown=",p.get("attack_cooldown")," pressed=",Input.is_action_pressed("attack"))
	print("COMBO_SUMMARY hp=",hp,"->",e.get_meta("health")," defeated=",e.get_meta("defeated"))
	w.queue_free(); await process_frame; if FileAccess.file_exists(SAVE): DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE)); quit(0)

