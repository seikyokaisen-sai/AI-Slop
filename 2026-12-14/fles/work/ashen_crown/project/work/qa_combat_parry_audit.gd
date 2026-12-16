extends SceneTree
const Main := preload("res://scenes/main.tscn")
const SAVE := "user://qa_combat_parry_audit.cfg"
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	var w := Main.instantiate(); root.add_child(w); current_scene = w
	for _i in 8: await process_frame
	w.set("recovery_save_path", SAVE); w.get_node("RetroUI").call("hide_title_screen"); w.set("opening_cinematic_running", false)
	var p := w.get("player") as CharacterBody3D; p.set_physics_process(false)
	p.global_position=Vector3(3,float(w.call("_terrain_height",3.0,-5.0))+0.08,-5); p.global_rotation.y=0; p.set("yaw",0)
	var cam:=p.find_child("Camera3D",true,false) as Camera3D; cam.make_current(); await process_frame; p.call("_interact"); w.call("_resolve_dialogue_choice","mira_trust")
	var e:=w.get_node("Hollowborn") as Area3D; p.global_position=Vector3(0,float(w.call("_terrain_height",0.0,25.0))+0.08,25); p.global_rotation.y=PI; p.set("yaw",PI); e.global_position=Vector3(0,float(w.call("_terrain_height",0.0,27.0)),27); p.set_physics_process(true)
	var id:=e.get_instance_id(); var hp0:int=p.get("health"); var attempted:=false
	for i in 180:
		await physics_frame
		var rem:float=float(w.get("enemy_windup_timers").get(id,0.0))
		if bool(e.get_meta("attack_winding_up",false)) and rem <= 0.16 and rem > 0.0 and not attempted:
			attempted=true
			print("PARRY_PRESS frame=",i," remaining=",rem," facingdot=",(-p.global_transform.basis.z).dot((e.global_position-p.global_position).normalized())," warning_path=",e.get_node("CharacterModel").get_path_to(e.get_node("CharacterModel").find_child("AttackWarning",true,false)))
			Input.action_press("guard")
			for _j in 12: await physics_frame
			Input.action_release("guard")
			print("PARRY_RESULT hp=",hp0,"->",p.get("health")," parry_timer=",p.get("parry_timer")," stamina=",p.get("stamina")," enemy_timer=",w.get("enemy_attack_timers").get(id)," windup=",w.get("enemy_windup_timers").get(id))
			break
	if not attempted: print("PARRY_NOT_REACHED hp=",p.get("health"))
	w.queue_free(); await process_frame; if FileAccess.file_exists(SAVE): DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE)); quit(0)
