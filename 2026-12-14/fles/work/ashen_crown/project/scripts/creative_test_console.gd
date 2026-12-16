extends CanvasLayer
## Optional, session-only creative/test console. Cheats are never accepted until F8 opens it.

const REGION_ANCHORS := {
	"VALDRIS": Vector2(-4.0, 15.0),
	"WESTREACH": Vector2(-285.0, -38.0),
	"GREYFEN": Vector2(-145.0, 12.0),
	"THATCHMERE": Vector2(-1100.0, -300.0),
	"BRIAR": Vector2(-1100.0, -300.0),
	"BLACKPINE": Vector2(-24.0, -89.0),
	"CINDERWATCH": Vector2(145.0, 16.0),
	"HIGHCROWN": Vector2(16.0, -250.0),
	"SUNMERE": Vector2(280.0, -44.0),
	"SOUTHWATCH": Vector2(42.0, 244.0),
	"CROWNSCAR": Vector2(478.0, -55.0),
	"VESPER": Vector2(174.0, -480.0),
}
const FLIGHT_SPEED := 20.0
const BOOST_SPEED := 55.0

var host: Node
var player: CharacterBody3D
var overlay: Control
var line_edit: LineEdit
var output_label: Label
var flight_enabled := false
var was_paused_before_console := false
var mouse_mode_before_console := Input.MOUSE_MODE_CAPTURED
var old_collision_layer := 1
var old_collision_mask := 1
var old_physics_enabled := true

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_overlay()
	call_deferred("_bind_world")

func _bind_world() -> void:
	host = get_parent()
	if is_instance_valid(host):
		player = host.get("player") as CharacterBody3D

func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	var key := event as InputEventKey
	if key.physical_keycode == KEY_F8:
		if overlay.visible: _close_console()
		else: _open_console()
		get_viewport().set_input_as_handled()
		return
	if overlay.visible and key.keycode == KEY_ESCAPE:
		_close_console()
		get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if not flight_enabled or get_tree().paused or not is_instance_valid(player):
		return
	var camera := player.find_child("Camera3D", true, false) as Camera3D
	if camera == null:
		return
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var basis := camera.global_transform.basis
	var movement := basis.x * input_dir.x + (-basis.z) * (-input_dir.y)
	var vertical := (1.0 if Input.is_action_pressed("jump") else 0.0) - (1.0 if Input.is_action_pressed("guard") else 0.0)
	movement += Vector3.UP * vertical
	if movement.length_squared() <= 0.0001:
		return
	var speed := BOOST_SPEED if Input.is_action_pressed("sprint") else FLIGHT_SPEED
	player.global_position += movement.normalized() * speed * delta

func _build_overlay() -> void:
	overlay = Control.new()
	overlay.name = "CreativeConsoleOverlay"
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false
	add_child(overlay)
	var shade := ColorRect.new()
	shade.color = Color(0.025, 0.035, 0.05, 0.82)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(590, 370)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.075, 0.085, 0.09, 0.98)
	panel_style.border_color = Color(0.62, 0.48, 0.25, 0.95)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(5)
	panel_style.set_content_margin_all(22)
	panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	panel.add_child(column)
	var heading := Label.new()
	heading.text = "ASHEN CROWN  /  CREATIVE TEST SESSION"
	heading.add_theme_color_override("font_color", Color(0.89, 0.72, 0.40))
	heading.add_theme_font_size_override("font_size", 20)
	column.add_child(heading)
	var note := Label.new()
	note.text = "F8 opens this console. Any cheat marks this session as sandboxed; save suppression is wired by the main project integration."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_color_override("font_color", Color(0.78, 0.77, 0.70))
	column.add_child(note)
	var codes := Label.new()
	codes.text = "FLIGHT  ·  Toggle free flight / no collision\nRESTORE  ·  Refill health, aether, stamina, provisions, exposure\nWARP <region>  ·  Valdris, Greyfen, Thatchmere, Blackpine, Cinderwatch, Highcrown, Sunmere, Southwatch, Crownscar, Vesper\nGIVE <item_id> [count]  ·  Add a stable catalog item ID\nSKIP PARISH  ·  Resolve The Parish Road (community record)\nSKIP SPARE  ·  Resolve Sella's ferry-watch follow-up (resident-call outcome)"
	codes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	codes.add_theme_color_override("font_color", Color(0.83, 0.82, 0.75))
	codes.add_theme_font_size_override("font_size", 14)
	column.add_child(codes)
	line_edit = LineEdit.new()
	line_edit.placeholder_text = "Type a code, then press Enter"
	line_edit.clear_button_enabled = true
	line_edit.add_theme_color_override("font_color", Color(0.95, 0.93, 0.84))
	line_edit.add_theme_color_override("font_placeholder_color", Color(0.58, 0.57, 0.52))
	line_edit.text_submitted.connect(_on_command_submitted)
	column.add_child(line_edit)
	output_label = Label.new()
	output_label.text = "Session-only commands; press Esc or F8 to return."
	output_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	output_label.add_theme_color_override("font_color", Color(0.73, 0.67, 0.51))
	column.add_child(output_label)

func _open_console() -> void:
	if not is_instance_valid(host): _bind_world()
	was_paused_before_console = get_tree().paused
	mouse_mode_before_console = Input.mouse_mode
	overlay.visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	line_edit.grab_focus()

func _close_console() -> void:
	overlay.visible = false
	get_tree().paused = was_paused_before_console
	Input.mouse_mode = mouse_mode_before_console

func _on_command_submitted(raw_command: String) -> void:
	var result := execute_command(raw_command)
	output_label.text = result
	line_edit.clear()
	line_edit.grab_focus()

func execute_command(raw_command: String) -> String:
	if not is_instance_valid(host) or not is_instance_valid(player):
		_bind_world()
	if not is_instance_valid(host) or not is_instance_valid(player):
		return "The playable world is not ready. Start a journey, then reopen F8."
	var normalized := raw_command.strip_edges().to_upper()
	if normalized.is_empty(): return "Enter a code. Type HELP to list the available codes."
	if normalized == "HELP": return "Codes: FLIGHT, RESTORE, WARP <region>, GIVE <item_id> [count], SKIP PARISH, SKIP SPARE."
	if normalized == "FLIGHT":
		_activate_sandbox()
		_toggle_flight()
		return "Free flight %s. WASD moves, Space rises, Guard descends, Shift boosts. F8/Esc returns." % ("enabled" if flight_enabled else "disabled")
	if normalized == "RESTORE":
		_activate_sandbox()
		player.set("health", int(player.call("get_max_health")))
		player.set("mana", int(player.call("get_max_mana")))
		player.set("stamina", 100.0)
		player.set("provisions", 100.0)
		player.set("exposure", 100.0)
		if host.has_method("_update_hud"): host.call("_update_hud")
		return "Health, aether, stamina, provisions and exposure restored."
	if normalized.begins_with("WARP "):
		return _warp_to(normalized.substr(5).strip_edges())
	if normalized.begins_with("GIVE "):
		return _give_item(normalized.substr(5).strip_edges())
	if normalized == "SKIP PARISH":
		return _skip_parish()
	if normalized == "SKIP SPARE":
		return _skip_spare_seat()
	return "Unknown code. Type HELP for available commands."

func _activate_sandbox() -> void:
	if "creative_test_mode" in host:
		host.set("creative_test_mode",true)
	host.set_meta("creative_test_mode",true)

func _toggle_flight() -> void:
	if not flight_enabled:
		old_collision_layer = player.collision_layer
		old_collision_mask = player.collision_mask
		old_physics_enabled = player.is_physics_processing()
		player.collision_layer = 0
		player.collision_mask = 0
		player.velocity = Vector3.ZERO
		player.set_physics_process(false)
		flight_enabled = true
	else:
		flight_enabled = false
		player.collision_layer = old_collision_layer
		player.collision_mask = old_collision_mask
		player.set_physics_process(old_physics_enabled)
		player.velocity = Vector3.ZERO

func _warp_to(region: String) -> String:
	if not REGION_ANCHORS.has(region):
		return "Unknown region. Use a named region from the F8 list."
	_activate_sandbox()
	var point: Vector2 = REGION_ANCHORS[region]
	var height := float(host.call("_streamed_terrain_height",point.x,point.y)) if host.has_method("_streamed_terrain_height") else float(host.call("_terrain_height",point.x,point.y))
	player.global_position = Vector3(point.x,height+1.2,point.y)
	player.velocity = Vector3.ZERO
	if flight_enabled: _toggle_flight()
	return "Warped to %s. This test-only jump does not unlock or discover the region." % region.capitalize()

func _give_item(arguments: String) -> String:
	var parts := arguments.split(" ",false)
	if parts.is_empty(): return "Usage: GIVE <item_id> [count]"
	var item_id := parts[0].to_lower()
	var count := 1
	if parts.size() > 1:
		if not parts[1].is_valid_int(): return "Count must be a positive whole number."
		count = clampi(parts[1].to_int(),1,99)
	var record: Dictionary = player.call("get_item_record",item_id)
	if record.is_empty(): return "Unknown item ID: %s" % item_id
	_activate_sandbox()
	if not bool(player.call("grant_catalog_item",item_id,count,false)):
		return "The catalog item was not granted: %s" % item_id
	if host.has_method("_update_hud"): host.call("_update_hud")
	return "Granted %d × %s (%s)." % [count,str(record.get("name",item_id)),item_id]

func _skip_parish() -> String:
	var corridor := host.get_node_or_null("ThatchmereCorridor")
	if corridor == null or not corridor.has_method("interact"):
		return "The Parish Road is not installed in this scene."
	if corridor.has_method("_flag") and str(corridor.call("_flag","thatchmere_parish_choice","")) != "":
		return "The Parish Road already has a resolved outcome."
	_activate_sandbox()
	for marker_id in ["parish_toll_ledger","parish_lintel_tally","parish_ferry_manifest","parish_bell_signal","parish_noticeboard"]:
		var markers: Dictionary = corridor.get("areas")
		if not markers.has(marker_id): return "Missing Parish Road marker: %s" % marker_id
		corridor.call("interact",markers[marker_id])
	if bool(host.get("dialogue_choice_active")):
		host.call("_resolve_dialogue_choice","thatchmere_record_community")
	return "Skipped The Parish Road using the community-held record outcome. Test-session changes are not saved."

func _skip_spare_seat() -> String:
	var corridor := host.get_node_or_null("ThatchmereCorridor")
	if corridor == null or not corridor.has_method("interact"):
		return "Sella's ferry-watch story is not installed in this scene."
	if corridor.has_method("_flag") and not bool(corridor.call("_spare_seat_unlocked")):
		var parish_result := _skip_parish()
		if not parish_result.begins_with("Skipped") and not parish_result.contains("already has a resolved outcome"):
			return "Could not settle The Parish Road first: " + parish_result
	var areas: Dictionary = corridor.get("areas")
	var actors: Dictionary = corridor.get("actors")
	for marker_id in ["parish_spare_tide", "parish_spare_oil", "parish_spare_rope", "parish_spare_schedule"]:
		if not areas.has(marker_id):
			return "Missing ferry-watch marker: %s" % marker_id
	if not actors.has("Sella Morn"):
		return "Sella Morn is not present in the Thatchmere scene."
	_activate_sandbox()
	for marker_id in ["parish_spare_tide", "parish_spare_oil", "parish_spare_rope"]:
		corridor.call("interact", areas[marker_id])
	corridor.call("interact", actors["Sella Morn"])
	corridor.call("interact", areas["parish_spare_schedule"])
	if bool(host.get("dialogue_choice_active")):
		host.call("_resolve_dialogue_choice", "thatchmere_ferry_watch_resident_call")
	if corridor.has_method("_flag") and str(corridor.call("_flag", "thatchmere_ferry_watch_choice", "")) != "resident_call":
		return "The follow-up did not resolve; check its evidence and testimony gates."
	return "Resolved Sella's ferry-watch story with the resident-call rule. Test-session changes are not saved."
