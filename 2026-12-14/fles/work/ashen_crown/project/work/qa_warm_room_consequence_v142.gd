extends SceneTree

class MockWorld extends Node3D:
	var world_flags: Array = []
	func _terrain_height(_x: float, _z: float) -> float:
		return 1.38

const CHOICES := {
	"tavin_warm_distributed": "THE METHOD\nHELD IN THREE HANDS\nNO FAMILY NAMES",
	"tavin_warm_key_rota": "RESIDENTS' KEY ROTA\nTHE ROOM KEEPS ITS COPY\nNO SINGLE KEEPER",
	"tavin_warm_public_method": "THE METHOD IS OPEN\nNAMES STAY WITH FAMILIES\nREAD, THEN ASK"
}

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var mock := MockWorld.new()
	root.add_child(mock)
	for choice_id in CHOICES:
		var flags: Array = ["tavin_warm_resolved", choice_id]
		var expansion := Node3D.new()
		expansion.set_script(load("res://scripts/expansion_v40.gd"))
		root.add_child(expansion)
		expansion.set_process(false)
		expansion.set("world", mock)
		expansion.call("_refresh_warm_room_choice_board", flags)
		await process_frame
		var board := expansion.get_node_or_null("WarmRoomChoiceBoard") as Node3D
		assert(board != null, "Every resolved refuge choice should create a visible board.")
		assert(str(board.get_meta("choice_id", "")) == choice_id.trim_prefix("tavin_warm_"), "The visible board should reflect the selected persistent branch.")
		var text := board.get_node("ResidentNoticeText") as Label3D
		assert(text.text == str(CHOICES[choice_id]), "The board should explain the chosen record policy.")
		var board_count := 0
		for child in expansion.get_children():
			if child.name == "WarmRoomChoiceBoard":
				board_count += 1
		assert(board_count == 1, "A restored choice must create exactly one board.")
		expansion.queue_free()
		await process_frame
		print("WARM_ROOM_CHOICE_BOARD_PASS ", choice_id)
	mock.queue_free()
	await process_frame
	quit(0)
