extends Node3D

var world_flags: Array = []
var final_arena_active := false
var current_interior := ""
var recovering_sublevel := false
var edge_factor := 0.0
var update_hud_calls := 0
var message_calls := 0

func _terrain_height(_x: float, _z: float) -> float:
	return 3.0

func _island_edge_factor(_x: float, _z: float) -> float:
	return edge_factor

func _player_is_in_authored_sublevel() -> bool:
	return recovering_sublevel

func _update_hud() -> void:
	update_hud_calls += 1

func show_message(_text: String) -> void:
	message_calls += 1
