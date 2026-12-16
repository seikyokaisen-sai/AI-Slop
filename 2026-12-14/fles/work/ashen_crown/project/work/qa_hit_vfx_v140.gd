extends SceneTree

func _initialize() -> void:
	call_deferred("_run_probe")

func _run_probe() -> void:
	var world := load("res://scenes/main.tscn").instantiate() as Node3D
	root.add_child(world)
	await process_frame
	paused = false
	var actor := Area3D.new()
	actor.name = "ProbeBoss"
	actor.set_meta("boss", true)
	world.add_child(actor)
	world.call("_spawn_combat_hit_vfx", actor, "stagger")
	var effect := world.get_node_or_null("HitCrownFlash")
	if effect == null:
		push_error("hit impact should create the crown flash")
		quit(1)
		return
	var burst := effect.get_child(0) as MultiMeshInstance3D
	if burst == null or burst.multimesh.instance_count != 5:
		push_error("effect should use one five-shard 3D MultiMesh")
		quit(1)
		return
	world.call("_spawn_spell_sigil")
	var sigil := world.get_node_or_null("WitnessSigilFlash") as MeshInstance3D
	if sigil == null or not (sigil.material_override as StandardMaterial3D).albedo_texture.resource_path.ends_with("magic_01.png"):
		push_error("cast feedback should use the selected Kenney magic sigil mask")
		quit(1)
		return
	await create_timer(0.55).timeout
	if world.get_node_or_null("HitCrownFlash") != null or world.get_node_or_null("WitnessSigilFlash") != null:
		push_error("short hit and cast effects should self-clean")
		quit(1)
		return
	print("PASS: hit flash instancing, cast glyph texture, and short-lived cleanup.")
	quit(0)
