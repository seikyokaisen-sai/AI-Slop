extends SceneTree
const Main := preload("res://scenes/main.tscn")
const SAVE := "user://qa_combat_parry_dodge_audit.cfg"
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	var w := Main.instantiate(); root.add_child(w); current_scene = w
	for _i in 8: await process_frame
	w.set("recovery_save_path", SAVE); w.get_node("RetroUI").call("hide_title_screen"); w.set("opening_cinematic_running", false)
	var p := w.get("player") as CharacterBody3D; p.set_physics_process(false)
	p.global_position = Vector3(3.0, float(w.call("_terrain_height", 3.0, -5.0)) + 0.08, -5.0); p.global_rotation.y = 0.0; p.set("yaw", 0.0)
	var cam := p.find_child("Camera3D", true, false) as Camera3D; cam.make_current(); await process_frame; p.call("_interact"); w.call("_resolve_dialogue_choice", "mira_trust")
	var enemy := w.get_node("Hollowborn") as Area3D; var id := enemy.get_instance_id()
	p.global_position = Vector3(0.0, float(w.call("_terrain_height", 0.0, 25.0)) + 0.08, 25.0); p.global_rotation.y = PI; p.set("yaw", PI)
	enemy.global_position = Vector3(0.0, float(w.call("_terrain_height", 0.0, 27.0)), 27.0); p.set_physics_process(true)
	var warning := enemy.get_node_or_null("CharacterModel/AttackWarning") as MeshInstance3D
	assert(warning != null, "The opening enemy needs a resolvable warning node.")
	# Parry the first wind-up by pressing guard during its final 0.15s.
	var hp_before_parry: int = p.get("health"); var parry_started := false
	for _i in 180:
		await physics_frame
		var remaining := float(w.get("enemy_windup_timers").get(id, 0.0))
		if bool(enemy.get_meta("attack_winding_up", false)) and warning.visible and remaining <= 0.16 and remaining > 0.0:
			parry_started = true
			Input.action_press("guard"); await process_frame
			var parry_resolved := false
			for _j in 12:
				await physics_frame
				if not bool(enemy.get_meta("attack_winding_up", false)) and float(w.get("enemy_attack_timers").get(id, 0.0)) >= 0.6:
					parry_resolved = true
					break
			Input.action_release("guard"); await process_frame
			assert(parry_resolved, "The frontal guard input should resolve as a parry.")
			assert(not bool(enemy.get_meta("attack_winding_up", false)), "Parry should clear the attack wind-up immediately.")
			assert(is_zero_approx(float(w.get("enemy_windup_timers").get(id, -1.0))), "Parry should clear the stored wind-up timer immediately.")
			assert(not warning.visible, "Parry should hide the attack warning immediately.")
			assert(float(w.get("enemy_attack_timers").get(id, 0.0)) >= 0.6, "Parry should grant a brief attacker recovery window.")
			for _j in 12: await physics_frame
			assert(not bool(enemy.get_meta("attack_winding_up", false)), "Attacker should remain out of wind-up across later AI frames.")
			assert(is_zero_approx(float(w.get("enemy_windup_timers").get(id, -1.0))), "Stored wind-up should stay cleared across later AI frames.")
			assert(not warning.visible, "Attack warning should stay hidden during parry recovery.")
			assert(float(w.get("enemy_attack_timers").get(id, 0.0)) > 0.0, "Attacker recovery should still be active after several AI frames.")
			break
	assert(parry_started, "The Hollowborn should telegraph an incoming attack.")
	assert(int(p.get("health")) == hp_before_parry, "A correctly timed frontal guard should parry without taking damage.")
	assert(float(w.get("enemy_attack_timers").get(id, 0.0)) > 0.0, "A successful parry should interrupt and reset the attacker.")
	# On the next telegraph, neutral dodge must move away from the facing enemy and avoid the strike.
	var dodge_started := false
	for _i in 240:
		await physics_frame
		var remaining := float(w.get("enemy_windup_timers").get(id, 0.0))
		if bool(enemy.get_meta("attack_winding_up", false)) and warning.visible and remaining <= 0.16 and remaining > 0.0:
			dodge_started = true; break
	assert(dodge_started, "The next Hollowborn attack should reach its telegraphed wind-up.")
	var position_before: Vector3 = p.global_position
	var facing_to_enemy := (enemy.global_position - p.global_position).normalized()
	var hp_before_dodge: int = p.get("health")
	Input.action_press("dodge"); await process_frame; await physics_frame; Input.action_release("dodge"); await process_frame
	for _j in 18: await physics_frame
	var dodge_delta: Vector3 = p.global_position - position_before
	var away_distance := -dodge_delta.dot(facing_to_enemy)
	print("NEUTRAL_DODGE before=", position_before, " after=", p.global_position, " delta=", dodge_delta, " away_distance=", away_distance, " hp=", hp_before_dodge, "->", p.get("health"))
	assert(away_distance > 0.5, "A neutral dodge should retreat from the facing threat.")
	assert(int(p.get("health")) == hp_before_dodge, "A timed dodge should evade the attack.")
	print("PARRY_DODGE_AUDIT_PASS")
	w.queue_free(); await process_frame
	if FileAccess.file_exists(SAVE): DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	quit(0)




