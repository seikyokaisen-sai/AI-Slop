extends SceneTree

const ExpansionScript := preload("res://scripts/expansion_v40.gd")

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var parent := Node3D.new()
	parent.position = Vector3(3.0, 0.0, 5.0)
	root.add_child(parent)
	var actor := Node3D.new()
	actor.position = Vector3(1.0, 0.0, 1.0)
	parent.add_child(actor)
	var expansion := ExpansionScript.new()

	var original_rotation := actor.global_rotation
	expansion.call("_face_actor_toward_target", actor, actor.global_position)
	_expect(actor.global_rotation.is_equal_approx(original_rotation), "a coincident target should preserve the actor's current facing")
	expansion.call("_face_actor_toward_target", actor, actor.global_position + Vector3.RIGHT)
	_expect(not actor.global_rotation.is_equal_approx(original_rotation), "a valid target should still turn the actor")

	expansion.free()
	parent.queue_free()
	await process_frame
	if failures.is_empty():
		print("FAUNA_FACING_GUARD_V149_PASS coincident_target=safe valid_target=turns")
		quit(0)
	else:
		push_error("FAUNA_FACING_GUARD_V149_FAIL count=%d" % failures.size())
		quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error(message)
