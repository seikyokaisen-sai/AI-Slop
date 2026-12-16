extends SceneTree

const Main := preload("res://scenes/main.tscn")

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var world := Main.instantiate()
	root.add_child(world)
	for _frame in range(8):
		await process_frame
	var ui := world.get_node("RetroUI")
	var title_shade := ui.get_node("TitleShade") as Control
	var save_slots_shade := ui.get_node("SaveSlotsShade") as Control
	var loading_shade := ui.get_node("LoadingShade") as Control

	ui.call("show_title_screen", false)
	await process_frame
	ui.call("open_save_slots", "load")
	await process_frame
	_expect(save_slots_shade.visible, "the title archive opens over the title menu")
	ui.call("_close_save_slots")
	await process_frame
	_expect(not save_slots_shade.visible, "closing the archive hides its panel")
	_expect(title_shade.visible, "closing the title archive returns to the title menu")
	_expect(not loading_shade.visible, "canceling the archive must not leave the loading veil on screen")

	await ui.call("show_loading_screen", "Loading QA scene")
	_expect(loading_shade.visible, "an explicit loading request displays its veil")
	_expect(str(ui.get("loading_caption").text).begins_with("Loading QA scene"), "the loading caption is visible")
	await ui.call("hide_loading_screen")
	_expect(not loading_shade.visible, "finishing a loading request removes its veil")

	world.queue_free()
	await process_frame
	if failures.is_empty():
		print("LOADING_OVERLAY_V152_PASS archive_cancel=clear explicit_loading=visible_and_cleared")
		quit(0)
	else:
		push_error("LOADING_OVERLAY_V152_FAIL count=%d" % failures.size())
		quit(1)


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error(message)
