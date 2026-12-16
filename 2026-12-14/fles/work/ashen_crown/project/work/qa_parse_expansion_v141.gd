extends SceneTree

func _initialize() -> void:
	var story_script := load("res://scripts/expansion_v40.gd") as Script
	assert(story_script != null, "regional expansion script should parse")
	print("EXPANSION_V141_PARSE_PASS")
	quit(0)
