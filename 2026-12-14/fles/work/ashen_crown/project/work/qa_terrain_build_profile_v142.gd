extends SceneTree

const MAIN := preload("res://scenes/main.tscn")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	for sample in range(4):
		var world := MAIN.instantiate()
		var start := Time.get_ticks_usec()
		world.call("_build_ground")
		var elapsed_ms := float(Time.get_ticks_usec() - start) / 1000.0
		print("TERRAIN_BUILD_MS sample=", sample, " ms=", snappedf(elapsed_ms, 0.01))
		world.free()
	print("TERRAIN_BUILD_PROFILE_COMPLETE")
	quit()
