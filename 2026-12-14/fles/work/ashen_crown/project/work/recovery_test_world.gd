extends "res://scripts/world.gd"

var requested_load_slot := -999
var last_test_message := ""

func _ready() -> void:
	# Skip the production world's full scene construction for this isolated save test.
	pass

func show_message(message_text: String) -> void:
	last_test_message = message_text

func load_game(slot: int = -1) -> void:
	requested_load_slot = slot
