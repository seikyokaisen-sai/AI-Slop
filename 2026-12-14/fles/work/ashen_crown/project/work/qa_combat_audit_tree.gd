extends SceneTree
const Main := preload("res://scenes/main.tscn")
const SAVE := "user://qa_combat_audit_tree.cfg"
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	var w := Main.instantiate(); root.add_child(w); current_scene = w
	for _i in 8: await process_frame
	w.set("recovery_save_path", SAVE); w.get_node("RetroUI").call("hide_title_screen"); w.set("opening_cinematic_running", false)
	var p := w.get("player") as CharacterBody3D; p.set_physics_process(false)
	p.global_position = Vector3(3, float(w.call("_terrain_height", 3.0,-5.0))+0.08,-5); p.global_rotation.y=0; p.set("yaw",0)
	var cam := p.find_child("Camera3D", true, false) as Camera3D; cam.make_current(); await process_frame; p.call("_interact"); w.call("_resolve_dialogue_choice","mira_trust")
	var e := w.get_node("Hollowborn") as Area3D
	print("enemy path=",e.get_path()," child_count=",e.get_child_count()," meta_profile=",e.get_meta("creature_profile"))
	for c in e.get_children(): print("enemy child ",c.name," type=",c.get_class()," childnames=",c.get_children().map(func(n): return n.name))
	var rig := e.get_node_or_null("CharacterModel") as Node3D
	print("rig=",rig," visible=",rig.visible if rig else false," warning found=",rig.find_child("AttackWarning",true,false) if rig else null," q=",e.get_node_or_null("CharacterModel/AttackWarning"))
	p.global_position=Vector3(0,float(w.call("_terrain_height",0.0,25.0))+0.08,25); p.global_rotation.y=PI; p.set("yaw",PI); e.global_position=Vector3(0,float(w.call("_terrain_height",0.0,27.0)),27); p.set_physics_process(true)
	for i in 55:
		await physics_frame
		if i%5==0: print("frame=",i," hp=",p.get("health")," timer=",w.get("enemy_attack_timers").get(e.get_instance_id())," wind=",w.get("enemy_windup_timers").get(e.get_instance_id())," meta=",e.get_meta("attack_winding_up")," warning_vis=",(rig.find_child("AttackWarning",true,false) as MeshInstance3D).visible if rig.find_child("AttackWarning",true,false) else "NULL")
	w.queue_free(); await process_frame; if FileAccess.file_exists(SAVE): DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE)); quit(0)
