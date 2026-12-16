extends Node

# Lightweight, save-compatible campaign event director.
# Events are driven by existing guardian defeat records and world_flags.
var world: Node3D
var layer: CanvasLayer
var panel: PanelContainer
var caption: Label
var remaining := 0.0
var active := false
var sequence_lines: Array[String] = []
var line_index := 0

const GUARDIAN_EVENTS := {
    "The Bell-Mire Bride": ["GREYFEN — THE SILT REMEMBERS", "The drowned names rise through the marsh. Somewhere beneath the Crown, a bell answers."] ,
    "The Kiln Warden": ["CINDERWATCH — THE FURNACE FALLS QUIET", "The iron wards cool. The miners' names can be spoken aloud again."],
    "The Root-Eater": ["BLACKPINE — THE ROOTS RELEASE THEIR DEAD", "The forest keeps its song. The Crown can no longer silence every witness."],
    "The Pale Astronomer": ["HIGH CROWN — A STAR RETURNS", "One missing star burns above the pass. The old charts point toward the capital."],
    "The Drowned Admiral": ["WESTREACH — THE MANIFEST IS FREE", "The sea road's erased crews are remembered. Their route leads toward the royal heartland."],
    "The Harvest King": ["SUNMERE — THE FIELDS REMEMBER", "The harvest ledgers are exposed. The Crown's winter stores were built on stolen lives."],
    "The Saltbound Colossus": ["SOUTHWATCH — THE SALT KEEPS ITS WITNESSES", "The final coastal testimony survives. The island's seven accounts now speak as one."]
}

func initialize(owner: Node3D) -> void:
    world = owner
    layer = CanvasLayer.new()
    layer.name = "CampaignEventLayer"
    layer.layer = 18
    world.add_child(layer)
    panel = PanelContainer.new()
    panel.visible = false
    panel.anchor_left = 0.16
    panel.anchor_right = 0.84
    panel.anchor_top = 0.76
    panel.anchor_bottom = 0.94
    layer.add_child(panel)
    caption = Label.new()
    caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    caption.add_theme_font_size_override("font_size", 20)
    caption.add_theme_color_override("font_color", Color(0.91, 0.85, 0.70))
    caption.add_theme_color_override("font_shadow_color", Color(0.02, 0.02, 0.02, 1.0))
    caption.add_theme_constant_override("shadow_offset_x", 2)
    caption.add_theme_constant_override("shadow_offset_y", 2)
    panel.add_child(caption)
    set_process(true)
    set_process_unhandled_input(true)

func on_guardian_defeated(guardian_name: String) -> void:
    if not GUARDIAN_EVENTS.has(guardian_name) or world == null:
        return
    var flags: Array = world.get("world_flags")
    var event_flag := "campaign_event_" + guardian_name.to_snake_case()
    if flags.has(event_flag):
        return
    flags.append(event_flag)
    var completed := 0
    for event_name in GUARDIAN_EVENTS.keys():
        var flag := "campaign_event_" + str(event_name).to_snake_case()
        if flags.has(flag):
            completed += 1
    var chapter := 2 if completed < 3 else (3 if completed < 6 else 4)
    var chapter_flag := "campaign_chapter_%d_reached" % chapter
    if not flags.has(chapter_flag):
        flags.append(chapter_flag)
    var event_data: Array = GUARDIAN_EVENTS[guardian_name]
    play_sequence([str(event_data[0]), str(event_data[1])])
    world.call("_discover_codex_entry", str(event_data[0]) + ": " + str(event_data[1]))
    world.call("save_progress_silent")

func play_sequence(lines: Array[String]) -> void:
    sequence_lines = lines.duplicate()
    line_index = 0
    active = not sequence_lines.is_empty()
    if active:
        _show_current_line()

func _show_current_line() -> void:
    if not active or line_index >= sequence_lines.size():
        _finish_sequence()
        return
    caption.text = sequence_lines[line_index] + "\n\n[ENTER] Continue   [ESC] Skip"
    panel.visible = true
    remaining = 7.0

func _finish_sequence() -> void:
    active = false
    remaining = 0.0
    if is_instance_valid(panel):
        panel.visible = false

func _process(delta: float) -> void:
    if not active:
        return
    remaining -= delta
    if remaining <= 0.0:
        line_index += 1
        _show_current_line()

func _unhandled_input(event: InputEvent) -> void:
    if not active:
        return
    if event.is_action_pressed("ui_cancel"):
        _finish_sequence()
        get_viewport().set_input_as_handled()
    elif event.is_action_pressed("ui_accept"):
        line_index += 1
        _show_current_line()
        get_viewport().set_input_as_handled()
