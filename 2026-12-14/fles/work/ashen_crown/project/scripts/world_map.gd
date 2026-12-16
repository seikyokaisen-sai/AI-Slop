extends CanvasLayer

const CHART_SCENE := preload("res://scripts/region_chart.gd")
# Player-bound traversal tweens can continue while the map pauses the tree.
const PLAYER_MARKER_POLL_INTERVAL := 0.25
const REGIONS: Array[Dictionary] = [
	{"id":"westreach", "name":"Westreach", "subtitle":"BROKEN COAST", "position":Vector2(0.15,0.50), "description":"Salt roads and harbor wards. A missing ferry list has become a dangerous public record."},
	{"id":"greyfen", "name":"Greyfen", "subtitle":"DROWNED MARSH", "position":Vector2(0.31,0.58), "description":"Raised walks cross the peatwater. Its archive asks who has the right to preserve a name."},
	{"id":"briar_march", "name":"Briar March", "subtitle":"BRACKEN FERRYLAND", "position":Vector2(0.35,0.43), "description":"A working transition country between Greyfen and Blackpine. Thatchmere's ferry, toll road, and winter path carry competing accounts of who crossed before the flood."},
	{"id":"valdris", "name":"Valdris", "subtitle":"ASHEN VALE", "position":Vector2(0.48,0.50), "description":"A village bell rang without a hand. Kael's first road begins among people who remember him differently."},
	{"id":"cinderwatch", "name":"Cinderwatch", "subtitle":"IRON MARCH", "position":Vector2(0.67,0.52), "description":"Quarry lifts and soot-brick streets hide a debt the shift books cannot explain."},
	{"id":"sunmere", "name":"Sunmere", "subtitle":"THE FARMLANDS", "position":Vector2(0.83,0.48), "description":"Terraced fields depend on an old water right. The harvest map has a column measured in candles."},
	{"id":"blackpine", "name":"Blackpine", "subtitle":"NORTHERN WILDS", "position":Vector2(0.47,0.32), "description":"Fir roads and old signal towers carry a warning that can protect one valley while exposing another."},
	{"id":"highcrown", "name":"High Crown", "subtitle":"FROSTSPINE", "position":Vector2(0.55,0.16), "description":"The royal star chart was changed around a real absence in the winter sky."},
	{"id":"southwatch", "name":"Southwatch", "subtitle":"SALT COAST", "position":Vector2(0.49,0.83), "description":"Tide caves shelter survivors from a transport whose passenger roll was altered."},
	{"id":"crownscar", "name":"Crownscar", "subtitle":"ASHEN REACH", "position":Vector2(0.88,0.34), "description":"The old administrative road is visible beyond the eastern fog. Four regional testimonies must answer before it opens.", "gate":"crownscar", "gate_hint":"THE FOUR REGIONAL TESTIMONIES MUST ANSWER BEFORE THE ASH ROAD OPENS."},
	{"id":"vesper", "name":"Vesper Strand", "subtitle":"SALTGLASS COAST", "position":Vector2(0.77,0.12), "description":"A distant listening coast waits beyond the First Door and the turning tide.", "gate":"vesper", "gate_hint":"THE FIRST DOOR MUST TURN THE TIDE BEFORE THE LISTENING COAST IS REACHABLE."},
	{"id":"heartfire", "name":"The Heartfire", "subtitle":"CROWN'S CORE", "position":Vector2(0.62,0.70), "description":"No ordinary road reaches the Crown's core. The final witness rite decides whether this place can be entered.", "gate":"heartfire", "gate_hint":"THE FINAL WITNESS RITE MUST OPEN A WAY TO THE CROWN'S CORE."}
]

const ROUTES: Array[Array] = [
	["westreach","greyfen"],["greyfen","briar_march"],["briar_march","blackpine"],["greyfen","valdris"],["valdris","cinderwatch"],["cinderwatch","sunmere"],
	["valdris","blackpine"],["blackpine","highcrown"],["valdris","southwatch"],["sunmere","crownscar"],
	["highcrown","vesper"],["southwatch","heartfire"]
]

var game: Node
var extension_regions: Array[Dictionary] = []
var extension_routes: Array[Array] = []
var overlay: Control
var panel: PanelContainer
var chart: Control
var content_layout: BoxContainer
var chart_side: VBoxContainer
var chart_scroll: ScrollContainer
var detail_panel: PanelContainer
var intro_label: Label
var footer_label: Label
var close_button: Button
var title_label: Label
var detail_name: Label
var detail_body: Label
var detail_state: Label
var region_list: VBoxContainer
var selected_region := "valdris"
var is_open := false
var discovery_check := 0.0
var was_paused_before_open := false
var has_cached_player_position := false
var cached_player_position := Vector2(-1,-1)
var player_marker_check := 0.0

func _ready() -> void:
	layer = 55
	process_mode = Node.PROCESS_MODE_ALWAYS
	game = get_parent()
	_build_chart_ui()
	get_viewport().size_changed.connect(_apply_responsive_layout)
	_refresh_discovery()

func _process(delta: float) -> void:
	if not is_instance_valid(game):
		return
	discovery_check -= delta
	if discovery_check <= 0.0:
		discovery_check = 0.45
		_refresh_discovery()
	if is_open and is_instance_valid(chart):
		player_marker_check -= delta
		if player_marker_check <= 0.0:
			player_marker_check = PLAYER_MARKER_POLL_INTERVAL
			_update_player_marker(_player_map_position())

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("world_map"):
		if not is_open and not _can_open_map():
			return
		_toggle_map()
		get_viewport().set_input_as_handled()
		return
	if is_open and (event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel")):
		_close_map()
		get_viewport().set_input_as_handled()
		return

func _can_open_map() -> bool:
	if not is_instance_valid(game) or not is_instance_valid(game.get("player")):
		return false
	if bool(game.get("opening_cinematic_running")) or bool(game.get("dialogue_choice_active")):
		return false
	if is_instance_valid(game.get("inventory_panel")) and game.inventory_panel.visible:
		return false
	var ui = game.get("retro_ui")
	if is_instance_valid(ui) and is_instance_valid(ui.get("title_shade")) and ui.title_shade.visible:
		return false
	return true

func _toggle_map() -> void:
	if is_open:
		_close_map()
	else:
		_open_map()

func _open_map() -> void:
	if not _can_open_map():
		return
	was_paused_before_open = get_tree().paused
	get_tree().paused = true
	is_open = true
	overlay.visible = true
	_reset_player_position_cache()
	_refresh_discovery()
	_update_player_marker(_player_map_position())
	player_marker_check = PLAYER_MARKER_POLL_INTERVAL
	_refresh_selection()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if region_list.get_child_count() > 0:
		var selected_button := region_list.find_child("RegionButton_" + selected_region, true, false) as Button
		if selected_button != null:
			selected_button.grab_focus()
			call_deferred("_ensure_region_focus_visible", selected_button)

func _close_map() -> void:
	if not is_open:
		return
	is_open = false
	overlay.visible = false
	get_tree().paused = was_paused_before_open
	if not get_tree().paused:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_chart_ui() -> void:
	overlay = Control.new()
	overlay.name = "FieldChartOverlay"
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.visible = false
	add_child(overlay)
	var shade := ColorRect.new()
	shade.color = Color(0.012,0.016,0.021,0.94)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(shade)
	panel = PanelContainer.new()
	panel.name = "FieldChartPanel"
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.055,0.052,0.045,0.99)
	panel_style.border_color = Color(0.71,0.55,0.33,0.94)
	panel_style.set_border_width_all(2)
	panel_style.content_margin_left = 20
	panel_style.content_margin_right = 20
	panel_style.content_margin_top = 15
	panel_style.content_margin_bottom = 15
	panel.add_theme_stylebox_override("panel",panel_style)
	overlay.add_child(panel)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	var heading := HBoxContainer.new()
	stack.add_child(heading)
	title_label = Label.new()
	title_label.text = "THE FIELD CHART"
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.add_theme_font_size_override("font_size",23)
	title_label.add_theme_color_override("font_color",Color(0.91,0.76,0.49))
	heading.add_child(title_label)
	close_button = Button.new()
	close_button.text = "CLOSE  ·  VIEW / M / B"
	close_button.pressed.connect(_close_map)
	heading.add_child(close_button)
	intro_label = Label.new()
	intro_label.text = "A regional road chart, not to scale. Rumors, distant sightings and walked routes are recorded separately; sealed roads name the condition that will open them."
	intro_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro_label.add_theme_font_size_override("font_size",12)
	intro_label.add_theme_color_override("font_color",Color(0.72,0.69,0.60))
	stack.add_child(intro_label)
	var rule := HSeparator.new()
	stack.add_child(rule)
	content_layout = BoxContainer.new()
	content_layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_layout.add_theme_constant_override("separation",18)
	stack.add_child(content_layout)
	chart = CHART_SCENE.new()
	chart.name = "RegionalChart"
	chart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chart.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_layout.add_child(chart)
	chart_side = VBoxContainer.new()
	chart_side.size_flags_vertical = Control.SIZE_EXPAND_FILL
	chart_side.add_theme_constant_override("separation",7)
	content_layout.add_child(chart_side)
	var region_heading := Label.new()
	region_heading.text = "RECORDED PLACES"
	region_heading.add_theme_font_size_override("font_size",12)
	region_heading.add_theme_color_override("font_color",Color(0.72,0.55,0.32))
	chart_side.add_child(region_heading)
	chart_scroll = ScrollContainer.new()
	chart_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	chart_scroll.follow_focus = true
	chart_side.add_child(chart_scroll)
	region_list = VBoxContainer.new()
	region_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	region_list.add_theme_constant_override("separation",4)
	chart_scroll.add_child(region_list)
	detail_panel = PanelContainer.new()
	var detail_style := StyleBoxFlat.new()
	detail_style.bg_color = Color(0.025,0.031,0.035,0.93)
	detail_style.border_color = Color(0.38,0.34,0.26,0.85)
	detail_style.set_border_width_all(1)
	detail_style.content_margin_left = 11
	detail_style.content_margin_right = 11
	detail_style.content_margin_top = 9
	detail_style.content_margin_bottom = 9
	detail_panel.add_theme_stylebox_override("panel",detail_style)
	chart_side.add_child(detail_panel)
	var details := VBoxContainer.new()
	details.add_theme_constant_override("separation",5)
	detail_panel.add_child(details)
	detail_name = Label.new()
	detail_name.text = "VALDRIS"
	detail_name.add_theme_font_size_override("font_size",17)
	detail_name.add_theme_color_override("font_color",Color(0.91,0.76,0.49))
	details.add_child(detail_name)
	detail_state = Label.new()
	detail_state.add_theme_font_size_override("font_size",10)
	detail_state.add_theme_color_override("font_color",Color(0.56,0.71,0.64))
	details.add_child(detail_state)
	detail_body = Label.new()
	detail_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	detail_body.add_theme_font_size_override("font_size",12)
	detail_body.add_theme_color_override("font_color",Color(0.80,0.78,0.70))
	details.add_child(detail_body)
	footer_label = Label.new()
	footer_label.text = "DISCOVERIES SAVE TO THE JOURNAL  ·  FOG MAY HIDE A ROAD, A PASS, OR A REASON TO TURN BACK"
	footer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	footer_label.add_theme_font_size_override("font_size",10)
	footer_label.add_theme_color_override("font_color",Color(0.60,0.57,0.49))
	stack.add_child(footer_label)
	_refresh_region_rows()
	_apply_responsive_layout()
	chart.call("set_regions",_all_regions(),_discovered_ids(),selected_region,_all_routes(),_rumored_ids(),_scouted_ids())

func _apply_responsive_layout() -> void:
	if not is_instance_valid(panel) or not is_instance_valid(content_layout):
		return
	var viewport_size := get_viewport().get_visible_rect().size
	var compact := viewport_size.x < 1050.0 or viewport_size.y < 620.0
	var stacked := viewport_size.x < 900.0
	var panel_width := minf(1160.0, viewport_size.x - 16.0)
	var panel_height := minf(650.0, viewport_size.y - 16.0)
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -panel_width * 0.5
	panel.offset_top = -panel_height * 0.5
	panel.offset_right = panel_width * 0.5
	panel.offset_bottom = panel_height * 0.5
	var panel_style := panel.get_theme_stylebox("panel") as StyleBoxFlat
	if panel_style != null:
		var margin := 8.0 if compact else 20.0
		for side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
			panel_style.set_content_margin(side, margin)
		panel.add_theme_stylebox_override("panel", panel_style)
	var stack := panel.get_child(0) as VBoxContainer
	stack.add_theme_constant_override("separation", 5 if compact else 10)
	content_layout.vertical = stacked
	content_layout.add_theme_constant_override("separation", 7 if compact else 18)
	var chart_min_height := 128.0 if stacked else (250.0 if compact else 330.0)
	var chart_min_width := 0.0 if stacked else (350.0 if compact else 500.0)
	chart.custom_minimum_size = Vector2(chart_min_width, chart_min_height)
	chart_side.custom_minimum_size.x = 0.0 if stacked else (218.0 if compact else 280.0)
	chart_scroll.custom_minimum_size.y = 64.0 if stacked else (92.0 if compact else 150.0)
	detail_panel.custom_minimum_size.y = 96.0 if stacked else (112.0 if compact else 0.0)
	chart_side.add_theme_constant_override("separation", 4 if compact else 7)
	region_list.add_theme_constant_override("separation", 2 if compact else 4)
	for button in region_list.get_children():
		if button is Button:
			button.custom_minimum_size.y = 25 if compact else 31
			button.add_theme_font_size_override("font_size", 10 if compact else 11)
	intro_label.add_theme_font_size_override("font_size", 10 if compact else 12)
	footer_label.add_theme_font_size_override("font_size", 9 if compact else 10)
	title_label.add_theme_font_size_override("font_size", 18 if compact else 23)
	detail_name.add_theme_font_size_override("font_size", 15 if compact else 17)
	detail_state.add_theme_font_size_override("font_size", 9 if compact else 10)
	detail_body.add_theme_font_size_override("font_size", 10 if compact else 12)
	close_button.custom_minimum_size = Vector2(138.0 if compact else 150.0, 30.0 if compact else 34.0)
	close_button.add_theme_font_size_override("font_size", 10 if compact else 12)

func _refresh_discovery() -> void:
	if not is_instance_valid(game) or not is_instance_valid(game.get("player")):
		return
	if bool(game.get("opening_cinematic_running")):
		return
	var ui = game.get("retro_ui")
	if is_instance_valid(ui) and is_instance_valid(ui.get("title_shade")) and ui.title_shade.visible:
		return
	var position: Vector3 = game.player.global_position
	var expansion := game.get_node_or_null("V40OpenWorldExpansion")
	if expansion != null and str(expansion.get("current_interior")) != "":
		return
	var region_id := str(game.call("_region_id_at",position))
	if region_id in ["crownscar","vesper","heartfire"]:
		if region_id == "crownscar" and position.distance_to(Vector3(414,0,-55)) > 34.0:
			region_id = ""
		elif region_id == "vesper" and position.distance_to(Vector3(174,0,-396)) > 35.0:
			region_id = ""
		elif region_id == "heartfire" and not bool(game.get("final_arena_active")):
			region_id = ""
	if region_id != "":
		_mark_region(region_id,false)
	if position.distance_to(Vector3(414,0,-55)) < 36.0:
		_mark_region("crownscar",true)
	var vesper_gate := position.distance_to(Vector3(174,0,-396)) < 34.0
	if vesper_gate:
		_mark_region("vesper",true)

func _mark_region(region_id: String, scouted: bool) -> void:
	var flag := ("region_scouted_" if scouted else "region_discovered_") + region_id
	var flags: Array = game.get("world_flags")
	if flags.has("region_discovered_" + region_id) or flags.has(flag):
		return
	flags.append(flag)
	game.set("world_flags",flags)
	game.call("_record_quest_event","Charted region: " + _display_name(region_id) + (" (route sealed)" if scouted else ""))
	if not scouted:
		game.call("show_message","REGION DISCOVERED  /  " + _display_name(region_id).to_upper())
	game.call("save_progress_silent")
	var required_regions := ["westreach","greyfen","briar_march","valdris","cinderwatch","sunmere","blackpine","highcrown","southwatch","crownscar","vesper"]
	var chart_complete := true
	for required_id in required_regions:
		if not _flag("region_discovered_" + required_id):
			chart_complete = false
			break
	if chart_complete:
		game.call("unlock_achievement","all_regions")
	if is_open:
		_refresh_region_rows()
		_refresh_selection()
		chart.call("set_regions",_all_regions(),_discovered_ids(),selected_region,_all_routes(),_rumored_ids(),_scouted_ids())

func _flag(flag_name: String) -> bool:
	var flags = game.get("world_flags")
	return flags is Array and flags.has(flag_name)

func _discovered_ids() -> Array[String]:
	var result: Array[String] = []
	for entry in _all_regions():
		if _flag("region_discovered_" + str(entry.id)):
			result.append(str(entry.id))
	return result

func _scouted_ids() -> Array[String]:
	var result: Array[String] = []
	for entry in _all_regions():
		var region_id := str(entry.get("id",""))
		if _flag("region_scouted_" + region_id) and not _flag("region_discovered_" + region_id):
			result.append(region_id)
	return result

func _is_known(region_id: String) -> bool:
	return _flag("region_discovered_" + region_id) or _flag("region_scouted_" + region_id)

func _rumored_ids() -> Array[String]:
	var result: Array[String] = []
	for entry in _all_regions():
		var region_id := str(entry.get("id",""))
		if _flag("region_rumored_" + region_id) and not _is_known(region_id):
			result.append(region_id)
	return result

func _all_regions() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry in REGIONS:
		result.append(entry)
	for entry in extension_regions:
		result.append(entry)
	return result

func _all_routes() -> Array[Array]:
	var result: Array[Array] = []
	for route in ROUTES:
		result.append(route)
	for route in extension_routes:
		result.append(route)
	return result

func register_region(entry: Dictionary) -> bool:
	# Expansion chapters can append an island without changing base discovery,
	# save, or selection logic. A caller may provide landmass_outline points.
	var region_id := str(entry.get("id",""))
	if region_id.is_empty() or str(entry.get("name","")).is_empty() or not (entry.get("position",Vector2.ZERO) is Vector2):
		return false
	for existing in _all_regions():
		if str(existing.get("id","")) == region_id:
			return false
	var extension := entry.duplicate(true)
	extension_regions.append(extension)
	var destinations = extension.get("routes_to",[])
	if destinations is Array:
		for destination in destinations:
			var target := str(destination)
			if not target.is_empty():
				extension_routes.append([region_id,target])
	if is_open:
		_refresh_region_rows()
		chart.call("set_regions",_all_regions(),_discovered_ids(),selected_region,_all_routes(),_rumored_ids(),_scouted_ids())
	return true

func reveal_region(region_id: String, scouted: bool = false) -> void:
	for entry in _all_regions():
		if str(entry.get("id","")) == region_id:
			_mark_region(region_id,scouted)
			return

func rumor_region(region_id: String) -> void:
	for entry in _all_regions():
		if str(entry.get("id","")) != region_id or _is_known(region_id):
			continue
		var flags: Array = game.get("world_flags")
		var rumor_flag := "region_rumored_" + region_id
		if not flags.has(rumor_flag):
			flags.append(rumor_flag)
			game.call("_record_quest_event","Heard a credible road rumor: " + _display_name(region_id) + ".")
			game.call("save_progress_silent")
		if is_open:
			_refresh_region_rows()
			chart.call("set_regions",_all_regions(),_discovered_ids(),selected_region,_all_routes(),_rumored_ids(),_scouted_ids())
		return

func _refresh_region_rows() -> void:
	if not is_instance_valid(region_list):
		return
	for old in region_list.get_children():
		region_list.remove_child(old)
		old.queue_free()
	for entry in _all_regions():
		var id := str(entry.id)
		var discovered := _is_known(id)
		var button := Button.new()
		button.name = "RegionButton_" + id
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 31
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_font_size_override("font_size",11)
		var rumored := _flag("region_rumored_" + id)
		button.text = str(entry.name) + "  /  " + str(entry.subtitle) if discovered else ("?  " + str(entry.name) + "  /  RUMOR" if rumored else "— UNMAPPED —")
		if discovered and _flag("region_scouted_" + id) and not _flag("region_discovered_" + id):
			button.text += "  ·  SEEN"
		button.disabled = not discovered and not rumored
		button.pressed.connect(_select_region.bind(id))
		region_list.add_child(button)

func _select_region(region_id: String) -> void:
	if not _is_known(region_id) and not _flag("region_rumored_" + region_id):
		return
	selected_region = region_id
	_refresh_selection()
	chart.call("set_regions",_all_regions(),_discovered_ids(),selected_region,_all_routes(),_rumored_ids(),_scouted_ids())
	var selected_button := region_list.find_child("RegionButton_" + selected_region, true, false) as Button
	if selected_button != null:
		selected_button.grab_focus()
		call_deferred("_ensure_region_focus_visible", selected_button)

func _ensure_region_focus_visible(control: Control) -> void:
	# Wait for ScrollContainer to calculate its page/range after a resize or
	# newly selected row, then scroll the focused region into the visible page.
	await get_tree().process_frame
	if is_instance_valid(chart_scroll) and is_instance_valid(control):
		chart_scroll.ensure_control_visible(control)
	await get_tree().process_frame
	if is_instance_valid(chart_scroll) and is_instance_valid(control):
		chart_scroll.ensure_control_visible(control)

func _refresh_selection() -> void:
	if not is_instance_valid(detail_name):
		return
	var entry: Dictionary = {}
	for candidate in _all_regions():
		if str(candidate.id) == selected_region:
			entry = candidate
			break
	if entry.is_empty():
		return
	var discovered := _is_known(selected_region)
	if not discovered:
		if _flag("region_rumored_" + selected_region):
			detail_name.text = str(entry.name).to_upper()
			detail_state.text = "RUMOR ONLY  ·  NO VERIFIED ROUTE"
			detail_body.text = str(entry.get("rumor","A traveler named this place, but no reliable route has been recorded. Follow the clue or find a vantage point before setting out."))
		else:
			detail_name.text = "UNMAPPED TERRITORY"
			detail_state.text = "NO VERIFIED ROUTE"
			detail_body.text = "The ink stops here. Explore a marked road, follow a local rumor, or finish a story that opens a new passage."
		return
	detail_name.text = str(entry.name).to_upper()
	detail_body.text = str(entry.description)
	var gate := str(entry.get("gate",""))
	var locked := _gate_locked(gate,entry)
	if _flag("region_scouted_" + selected_region) and not _flag("region_discovered_" + selected_region):
		detail_state.text = "SEEN FROM AFAR  ·  " + str(entry.get("gate_hint","PASSAGE NOT YET WALKED")) if locked else "SEEN FROM AFAR  ·  PASSAGE NOT YET WALKED"
	elif locked:
		detail_state.text = "DISCOVERED  ·  " + str(entry.get("gate_hint","A required story, side story, ability, or guardian remains."))
	else:
		detail_state.text = "CHARTED  ·  ROUTE OPEN"

func _gate_locked(gate: String, entry: Dictionary = {}) -> bool:
	var requirement = entry.get("gate_requirement",{})
	if requirement is Dictionary and not requirement.is_empty():
		var flag_name := str(requirement.get("flag",""))
		var property_name := str(requirement.get("property",""))
		if not property_name.is_empty() and bool(game.get(property_name)):
			return false
		if not flag_name.is_empty() and _flag(flag_name):
			return false
		return true
	match gate:
		"crownscar": return not bool(game.get("crownscar_unlocked"))
		"vesper": return not _flag("vesper_route_open")
		"heartfire": return not bool(game.get("final_arena_active"))
	return false

func _display_name(region_id: String) -> String:
	for entry in _all_regions():
		if str(entry.id) == region_id:
			return str(entry.name)
	return region_id.capitalize()

func _player_map_position() -> Vector2:
	if not is_instance_valid(game) or not is_instance_valid(game.get("player")):
		return Vector2(-1,-1)
	var player_pos: Vector3 = game.call("_region_context_position")
	var region_id := str(game.call("_region_id_at",player_pos))
	for entry in _all_regions():
		if str(entry.id) == region_id:
			return entry.position
	return Vector2(-1,-1)

func _update_player_marker(position: Vector2) -> bool:
	if not is_instance_valid(chart):
		return false
	if has_cached_player_position and position == cached_player_position:
		return false
	chart.call("set_player_position", position)
	cached_player_position = position
	has_cached_player_position = true
	return true

func _reset_player_position_cache() -> void:
	has_cached_player_position = false
