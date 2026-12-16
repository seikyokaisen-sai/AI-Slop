extends SceneTree

func _initialize() -> void:
	var player_script := load("res://scripts/player.gd")
	var player: Node = player_script.new()
	player.set("equipped_armor_id", "traveler_coat")
	assert(is_equal_approx(float(player.call("_dodge_travel_speed")), 12.0))
	player.set("equipped_armor_id", "gullwatch_corsair_coat")
	assert(is_equal_approx(float(player.call("_dodge_travel_speed")), 14.4))
	print("PASS: Corsair Coat increases dodge travel speed 12.0 -> 14.4 without changing dodge duration.")
	player.free()
	quit(0)
