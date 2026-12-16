extends SceneTree

const WorldMap := preload("res://scripts/world_map.gd")

class FakeWorld extends Node:
	var player: Node3D
	var world_flags: Array[String] = ["region_discovered_valdris", "region_discovered_blackpine"]
	var current_region := "valdris"
	var position_queries := 0
	var opening_cinematic_running := false
	var dialogue_choice_active := false
	var inventory_panel: Control
	var retro_ui: Control
	var crownscar_unlocked := false
	var final_arena_active := false

	func _region_context_position() -> Vector3:
		position_queries += 1
		return player.global_position

	func _region_id_at(_position: Vector3) -> String:
		return current_region


class MarkerChart extends Control:
	var updates: Array[Vector2] = []

	func set_player_position(position: Vector2) -> void:
		updates.append(position)


func _initialize() -> void:
	call_deferred("_verify")


func _verify() -> void:
	var fake_world := FakeWorld.new()
	var player := Node3D.new()
	fake_world.player = player
	fake_world.add_child(player)
	root.add_child(fake_world)

	var world_map := WorldMap.new()
	root.add_child(world_map)
	world_map.game = fake_world
	world_map.chart = MarkerChart.new()
	root.add_child(world_map.chart)
	world_map.discovery_check = 100.0
	var marker_chart := world_map.chart as MarkerChart

	world_map.call("_open_map")
	var valdris := Vector2(0.48, 0.50)
	var blackpine := Vector2(0.47, 0.32)
	var invalid := Vector2(-1, -1)
	assert(world_map.is_open, "the map should open for a valid player.")
	assert(marker_chart.updates == [valdris], "opening should immediately set the initial marker.")
	assert(fake_world.position_queries == 1, "opening should calculate the marker only once.")

	fake_world.current_region = "blackpine"
	world_map.call("_process", 0.1)
	assert(fake_world.position_queries == 1, "ordinary frames should not recalculate the region position.")
	assert(marker_chart.updates.size() == 1, "ordinary frames should not redraw an unchanged marker.")
	world_map.call("_process", 0.5)
	assert(fake_world.position_queries == 2, "the low-frequency check should detect a moving player.")
	assert(marker_chart.updates.back() == blackpine, "a region transition should update the marker.")

	fake_world.player = null
	world_map.call("_process", 0.5)
	assert(marker_chart.updates.back() == invalid, "a missing player should hide the marker.")
	var updates_before_idle := marker_chart.updates.size()
	world_map.call("_process", 0.01)
	assert(marker_chart.updates.size() == updates_before_idle, "repeated invalid frames should be skipped.")

	world_map.call("_close_map")
	fake_world.player = player
	fake_world.current_region = "valdris"
	world_map.call("_open_map")
	assert(marker_chart.updates.back() == valdris, "reopening should refresh the marker immediately.")
	assert(fake_world.position_queries == 3, "reopening should refresh once rather than waiting for the poll.")

	print("WORLD_MAP_MARKER_UPDATES_V153_PASS: open, low-frequency transition check, invalid player, reopen, and skipped frames")
	world_map.free()
	marker_chart.free()
	fake_world.free()
	quit(0)
