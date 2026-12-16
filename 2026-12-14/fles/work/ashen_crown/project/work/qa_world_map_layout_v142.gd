extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const SAVE_PATH := "user://qa_world_map_layout_v142_save.cfg"
const RECOVERY_PATH := "user://qa_world_map_layout_v142_recovery.cfg"
const VIEWPORTS := [Vector2i(640,480), Vector2i(800,600), Vector2i(960,540), Vector2i(1280,720)]

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	_remove_file(SAVE_PATH)
	_remove_file(RECOVERY_PATH)
	root.size = VIEWPORTS[0]
	var world := MainScene.instantiate()
	world.set("save_path", SAVE_PATH)
	world.set("recovery_save_path", RECOVERY_PATH)
	root.add_child(world)
	current_scene = world
	for _frame in range(8):
		await process_frame
	var ui := world.get_node("RetroUI")
	ui.call("hide_title_screen")
	paused = false
	var player: CharacterBody3D = world.get("player")
	var starting_position := player.global_position
	var flags: Array = world.get("world_flags").duplicate()
	flags.append("region_scouted_crownscar")
	world.set("world_flags", flags)
	var map := world.get_node("WorldMap")
	map.call("_refresh_region_rows")
	map.set("selected_region", "crownscar")
	map.call("_refresh_selection")
	var briar_entry: Dictionary = {}
	for entry in map.call("_all_regions"):
		if str(entry.get("id", "")) == "briar_march":
			briar_entry = entry
	_expect(not briar_entry.is_empty(), "The field chart should include the named Briar March transition region.")
	_expect(str(briar_entry.get("name", "")) == "Briar March" and str(briar_entry.get("subtitle", "")) == "BRACKEN FERRYLAND", "Briar March should have its own regional identity.")
	var briar_routes: Array = map.call("_all_routes").filter(func(route: Array) -> bool: return route.has("briar_march"))
	_expect(briar_routes.size() >= 2, "Briar March should connect the Greyfen/Blackpine road graph.")
	map.call("_open_map")
	if not _expect(bool(map.get("is_open")) and paused, "The live field chart should open and pause play for layout checks."):
		await _finish(world, 1)
		return
	for viewport_size: Vector2i in VIEWPORTS:
		root.size = viewport_size
		map.call("_apply_responsive_layout")
		for _frame in range(3):
			await process_frame
		if not _check_viewport(map, viewport_size):
			await _finish(world, 1)
			return
		if not _expect(player.global_position.is_equal_approx(starting_position), "The map must remain an information view and never teleport the player."):
			await _finish(world, 1)
			return
		print("WORLD_MAP_LAYOUT_OK viewport=", viewport_size, " panel=", (map.get("panel") as Control).get_global_rect())
	var briar_row := (map.get("region_list") as Control).find_child("RegionButton_briar_march", true, false) as Button
	if not _expect(briar_row != null and briar_row.disabled, "Unvisited Briar March should remain unmapped on the chart."):
		await _finish(world, 1)
		return
	map.call("rumor_region", "briar_march")
	await process_frame
	# Rumor updates rebuild the list, so reacquire its row instead of holding a freed Control.
	briar_row = (map.get("region_list") as Control).find_child("RegionButton_briar_march", true, false) as Button
	if not _expect(briar_row != null, "Rumor refresh should retain the Briar March row."):
		await _finish(world, 1)
		return
	_expect(not briar_row.disabled and briar_row.text.contains("RUMOR"), "A credible rumor should reveal Briar March as a rumor without marking it discovered.")
	_expect(not world.get("world_flags").has("region_discovered_briar_march"), "A rumor must not falsely count as physical exploration.")
	_expect(player.global_position.is_equal_approx(starting_position), "Rumoring the corridor must never move the player.")
	map.call("_close_map")
	if not _expect(not bool(map.get("is_open")) and not paused, "Closing the chart should restore the unpaused state."):
		await _finish(world, 1)
		return
	await _finish(world, 0)

func _check_viewport(map: Node, viewport_size: Vector2i) -> bool:
	var panel := map.get("panel") as Control
	var chart := map.get("chart") as Control
	var side := map.get("chart_side") as Control
	var scroll := map.get("chart_scroll") as Control
	var details := map.get("detail_panel") as Control
	var detail_name := map.get("detail_name") as Label
	var detail_state := map.get("detail_state") as Label
	var detail_body := map.get("detail_body") as Label
	var title := map.get("title_label") as Label
	var close_button := map.get("close_button") as Button
	var footer := map.get("footer_label") as Label
	var overlay := map.get("overlay") as Control
	var bounds := Rect2(Vector2.ZERO, Vector2(viewport_size))
	if not _expect(overlay.visible, "The authoritative field-chart overlay must be visible."):
		return false
	if not _inside(overlay, bounds):
		return _expect(false, "FieldChartOverlay is outside the viewport: " + str(overlay.get_global_rect()))
	if not _inside(panel, bounds):
		return _expect(false, "FieldChartPanel is outside the viewport: " + str(panel.get_global_rect()))
	for control in [chart, side, scroll, details, detail_name, detail_state, detail_body, title, close_button, footer]:
		if not _inside(control, panel.get_global_rect()):
			return _expect(false, str(control.name) + " overflows the chart panel: " + str(control.get_global_rect()))
	if not _expect(chart.size.x > 240.0 and chart.size.y > 110.0, "Regional illustration shrank below a usable size."):
		return false
	if not _expect(scroll.size.y >= 54.0 and details.size.y >= 76.0, "Compact chart must retain region-list and detail space."):
		return false
	if not _expect(str(detail_state.text).contains("FOUR REGIONAL TESTIMONIES"), "The Crownscar gate condition must remain readable."):
		return false
	if not _expect(not title.get_global_rect().intersects(close_button.get_global_rect()), "Title and close action overlap."):
		return false
	if not _expect(not chart.get_global_rect().intersects(side.get_global_rect()), "Chart and region-detail column overlap."):
		return false
	var focus := get_root().gui_get_focus_owner()
	if not _expect(focus != null and str(focus.name).begins_with("RegionButton_"), "Opening the chart should focus a region row."):
		return false
	if not _expect(scroll.get_global_rect().encloses(focus.get_global_rect()), "Focused region selection is not visible inside the scroll area: " + str(focus.get_global_rect()) + " scroll=" + str(scroll.get_global_rect())):
		return false
	if not _expect(detail_body.size.y + 2.0 >= detail_body.get_combined_minimum_size().y, "Regional description text is clipped."):
		return false
	if not _expect(detail_state.size.y + 2.0 >= detail_state.get_combined_minimum_size().y, "Regional gate state text is clipped."):
		return false
	if not _expect(footer.size.y + 2.0 >= footer.get_combined_minimum_size().y, "Chart footer text is clipped."):
		return false
	if not _expect(close_button.size.x + 2.0 >= close_button.get_combined_minimum_size().x, "Close-map cue is clipped."):
		return false
	return true

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error(message)
	return false

func _inside(control: Control, outer: Rect2) -> bool:
	var rect := control.get_global_rect()
	return rect.position.x >= outer.position.x - 1.0 and rect.position.y >= outer.position.y - 1.0 and rect.end.x <= outer.end.x + 1.0 and rect.end.y <= outer.end.y + 1.0

func _finish(world: Node, result: int) -> void:
	if is_instance_valid(world):
		world.queue_free()
		await process_frame
	_remove_file(SAVE_PATH)
	_remove_file(RECOVERY_PATH)
	if result == 0:
		print("WORLD_MAP_LAYOUT_V142_PASS 640x480/800x600/960x540/1280x720 modern chart bounds, detail, and focus")
	quit(result)

func _remove_file(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
