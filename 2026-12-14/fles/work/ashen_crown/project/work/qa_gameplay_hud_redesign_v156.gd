extends SceneTree

const VIEWPORTS := [
	Vector2i(1280, 720),
	Vector2i(960, 540),
	Vector2i(800, 600),
	Vector2i(640, 480),
]

var failures: PackedStringArray = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var main_scene := load("res://scenes/main.tscn") as PackedScene
	_check(main_scene != null, "The gameplay scene must load for the HUD layout check.")
	if main_scene == null:
		_finish()
		return
	for viewport_size in VIEWPORTS:
		root.size = viewport_size
		var main := main_scene.instantiate()
		root.add_child(main)
		for _frame in range(4):
			await process_frame
		await _verify_viewport(main, viewport_size)
		main.queue_free()
		for _frame in range(2):
			await process_frame
	if failures.is_empty():
		print("GAMEPLAY_HUD_REDESIGN_V156_PASS: 1280x720, 960x540, 800x600, 640x480")
		quit(0)
	else:
		_finish()

func _verify_viewport(main: Node, viewport_size: Vector2i) -> void:
	var hud := main.get_node("HUD") as CanvasLayer
	var retro_ui := main.get_node("RetroUI")
	retro_ui.get_node("TitleShade").visible = false
	hud.visible = true
	main.get_tree().paused = false
	await process_frame

	var status := hud.get_node("PrimaryStatusPlate") as PanelContainer
	var status_stack := status.get_node("StatusStack") as VBoxContainer
	var location := hud.get_node("LocationPlate") as PanelContainer
	var location_stack := location.get_node("LocationStack") as VBoxContainer
	var nav := location_stack.get_node("ObjectiveNavigationPlate") as PanelContainer
	var map_plate := hud.get_node("MinimapPlate") as PanelContainer
	var minimap := map_plate.get_child(0) as Control
	var currency := status_stack.get_node("CurrencyLabel") as Label
	var objective := main.get("objective_label") as Label
	var direction := main.get("navigation_label") as Label
	var region := main.get("location_label") as Label
	var tutorial := main.get("tutorial_panel") as Control
	var prompt_panel := main.get("interaction_prompt_panel") as Control
	var subtitle := main.get("message") as Control
	var toast := location_stack.get_node("AchievementToast") as Control
	var health := main.get("health_bar") as ProgressBar
	var aether := main.get("mana_bar") as ProgressBar
	var stamina := main.get("stamina_bar") as ProgressBar
	var provisions := main.get("provisions_bar") as ProgressBar
	var exposure := main.get("exposure_bar") as ProgressBar
	var player := main.get("player") as CharacterBody3D

	player.set("provisions", 62.0)
	player.set("exposure", 44.0)
	main.call("_update_hud")
	await process_frame
	var capture_dir := OS.get_environment("ASHEN_HUD_CAPTURE_DIR")
	if not capture_dir.is_empty() and viewport_size.x in [1280, 960]:
		var screenshot_path := capture_dir.path_join("ashen_crown_hud_%dx%d.png" % [viewport_size.x, viewport_size.y])
		var screenshot: Image = root.get_texture().get_image()
		_check(screenshot.save_png(screenshot_path) == OK, "Could not save gameplay HUD screenshot: " + screenshot_path)
		print("HUD_SCREENSHOT ", screenshot_path)
	_check(status.is_ancestor_of(health) and status.is_ancestor_of(aether) and status.is_ancestor_of(stamina), "Core combat meters must stay grouped in the status plate.")
	_check(health.visible and aether.visible and stamina.visible, "Vitality, Aether, and Stamina must remain visible.")
	_check(provisions.get_parent().visible and exposure.get_parent().visible, "Low field meters must remain available when needed.")
	_check(objective.visible and not objective.text.is_empty(), "The active objective must remain discoverable.")
	_check(location.is_ancestor_of(objective) and location.is_ancestor_of(direction), "Objective and bearing must share the location context group.")
	_check(nav.is_ancestor_of(objective) and nav.is_ancestor_of(direction), "Objective and bearing must share one navigation treatment.")
	_check(status.is_ancestor_of(currency) and currency.visible and currency.text.contains("PURSE"), "Currency must be visible inside the named status affordance.")
	_check(map_plate.is_ancestor_of(minimap), "The existing minimap must stay inside its framed map group.")
	_check(region.visible and not region.text.is_empty(), "The current region must be visible.")
	var matching_region_labels := 0
	for label_node in hud.find_children("*", "Label", true, false):
		var label := label_node as Label
		if label.is_visible_in_tree() and label.text == region.text:
			matching_region_labels += 1
		if label.is_visible_in_tree() and label.text.to_upper().contains("REGION DISCOVERED"):
			_check(not label.text.to_upper().contains(region.text.split(" / ")[0].strip_edges().to_upper()), "Region discovery feedback must not duplicate the current location name.")
		if status.is_ancestor_of(label):
			_check(not label.text.contains("THE ASHEN CROWN  /"), "The redundant decorative header must be absent.")
	_check(matching_region_labels == 1, "The region must be rendered exactly once.")

	for control in [status, location, nav, map_plate, currency, objective, direction]:
		_assert_inside(control, viewport_size)
	_assert_disjoint(status, location, "Status and location groups must not overlap.")
	_assert_disjoint(status, map_plate, "Status and map groups must not overlap.")
	_assert_disjoint(location, map_plate, "Location and map groups must not overlap.")

	prompt_panel.visible = true
	(main.get("interaction_prompt_label") as Label).text = "E  SPEAK WITH MIRA"
	subtitle.set("text", "The first road opens.")
	subtitle.visible = true
	await process_frame
	for control in [prompt_panel, subtitle]:
		_assert_inside(control, viewport_size)
	_assert_disjoint(prompt_panel, subtitle, "Interaction prompts and subtitles need separate lanes.")
	_assert_disjoint(prompt_panel, map_plate, "Interaction prompts must leave the minimap clear.")
	_assert_disjoint(subtitle, map_plate, "Subtitles must leave the minimap clear.")

	tutorial.visible = true
	toast.visible = true
	location.size.y = 250.0
	(main.get("achievement_toast") as Label).text = "THE BELL REMEMBERS\nA discovered story record."
	main.call("_refresh_tutorial_competitors")
	await process_frame
	_check(objective.visible and not objective.text.is_empty(), "A lesson must not hide the active objective.")
	_check(not prompt_panel.visible and not direction.visible, "A lesson must yield interaction and route prompts without covering them.")
	for control in [tutorial, toast]:
		_assert_inside(control, viewport_size)
	_assert_disjoint(status, tutorial, "Tutorials must not cover player status.")
	_assert_disjoint(location, tutorial, "Tutorials must not cover location or objective context.")
	_assert_disjoint(map_plate, tutorial, "Tutorials must not cover the minimap.")
	_assert_disjoint(subtitle, tutorial, "Tutorials must not cover subtitles.")
	_assert_disjoint(toast, tutorial, "Achievement messages must not cover tutorials.")
	_assert_disjoint(toast, map_plate, "Achievement messages must not cover the minimap.")
	_assert_disjoint(toast, subtitle, "Achievement messages must not cover subtitles.")

	if failures.is_empty():
		print("HUD_VIEWPORT_OK ", viewport_size, " status=", status.get_global_rect(), " context=", location.get_global_rect(), " map=", map_plate.get_global_rect())

func _assert_inside(control: Variant, viewport_size: Vector2i) -> void:
	if not is_instance_valid(control):
		_check(false, "A HUD layout control was freed before bounds verification.")
		return
	var rect: Rect2 = control.get_global_rect()
	_check(rect.position.x >= -1.0 and rect.position.y >= -1.0 and rect.end.x <= float(viewport_size.x) + 1.0 and rect.end.y <= float(viewport_size.y) + 1.0, control.name + " must stay inside the viewport: " + str(rect))

func _assert_disjoint(first: Variant, second: Variant, message: String) -> void:
	if not is_instance_valid(first) or not is_instance_valid(second):
		_check(false, message + " Controls must remain alive during layout verification.")
		return
	if first.is_visible_in_tree() and second.is_visible_in_tree():
		_check(not first.get_global_rect().intersects(second.get_global_rect()), message + " " + first.name + " " + second.name)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _finish() -> void:
	for failure in failures:
		push_error("Gameplay HUD QA: " + failure)
	quit(1)
