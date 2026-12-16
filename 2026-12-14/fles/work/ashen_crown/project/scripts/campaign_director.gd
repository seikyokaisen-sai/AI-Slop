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
var suspended_by_dialogue := false
var queued_sequences: Array = []
var presentation_tween: Tween

const PRESENTATION_FADE_SECONDS := 0.22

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
    panel.modulate.a = 0.0
    panel.anchor_left = 0.05
    panel.anchor_right = 0.95
    panel.anchor_top = 0.69
    panel.anchor_bottom = 0.97
    layer.add_child(panel)
    caption = Label.new()
    caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    caption.add_theme_font_size_override("font_size", _subtitle_size())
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
    var event_lines := event_lines_for_guardian(guardian_name)
    play_sequence(event_lines)
    world.call("_discover_codex_entry", str(event_lines[0]) + ": " + str(event_lines[1]))
    world.call("save_progress_silent")


func event_lines_for_guardian(guardian_name: String) -> Array[String]:
    """Compose the aftermath from the region's existing saved choice flags."""
    if not GUARDIAN_EVENTS.has(guardian_name):
        return []
    var event_data: Array = GUARDIAN_EVENTS[guardian_name]
    var lines: Array[String] = [str(event_data[0]), str(event_data[1])]
    if world == null:
        return lines
    var flags: Array = world.get("world_flags")
    match guardian_name:
        "The Bell-Mire Bride":
            if flags.has("greyfen_names_consented"):
                lines[1] = "The families choose which names may rise from the water. The Crown's record cannot make that choice for them."
            elif flags.has("greyfen_names_public"):
                lines[1] = "The names rise into open air, carried beyond the marsh. The Crown can no longer claim the ledger was empty."
            elif flags.has("greyfen_names_sheltered"):
                lines[1] = "The names remain protected with the families who carry them. The Crown's silence does not get the final word."
        "The Kiln Warden":
            if flags.has("cinder_debt_paid_first"):
                lines[1] = "The families are paid before the lift is rebuilt. The dead are counted as workers, not fuel."
            elif flags.has("cinder_lift_first"):
                lines[1] = "The lift stays closed until it is safe. No new shift will be asked to descend into the Warden's old bargain."
            elif flags.has("cinder_guild_vote"):
                lines[1] = "The workers divide the fund by vote. No foreman, steward, or old Crown ledger speaks in their place."
        "The Root-Eater":
            if flags.has("blackpine_watch_rung"):
                lines[1] = "The beacon carries the sentries' warning again. The forest releases their names into a living signal."
            elif flags.has("blackpine_watch_silent"):
                lines[1] = "The beacon remains dark by choice. The sentries' names survive without becoming another warning used by the Crown."
        "The Drowned Admiral":
            if flags.has("census_exposed"):
                lines[1] = "The erased crews are named in the open record. Every harbor now knows what the Crown took from the passenger rolls."
            elif flags.has("census_sheltered"):
                lines[1] = "The erased crews are remembered, while the living families keep control of their names and routes."
    return lines

func play_sequence(lines: Array[String]) -> void:
    if lines.is_empty():
        return
    if active:
        queued_sequences.append(lines.duplicate())
        return
    sequence_lines = lines.duplicate()
    line_index = 0
    active = not sequence_lines.is_empty()
    if active:
        _show_current_line()

func _show_current_line() -> void:
    if not active or line_index >= sequence_lines.size():
        _finish_sequence()
        return
    caption.add_theme_font_size_override("font_size", _subtitle_size())
    caption.text = sequence_lines[line_index] + "\n\n[ENTER] Continue   [ESC] Skip"
    suspended_by_dialogue = _dialogue_has_priority()
    panel.visible = not suspended_by_dialogue
    if panel.visible and panel.modulate.a < 0.99:
        if is_instance_valid(presentation_tween) and presentation_tween.is_running():
            presentation_tween.kill()
        presentation_tween = create_tween()
        presentation_tween.tween_property(panel, "modulate:a", 1.0, PRESENTATION_FADE_SECONDS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
    remaining = 7.0

func _subtitle_size() -> int:
    if world != null and world.get("subtitle_font_size") != null:
        return clampi(int(world.get("subtitle_font_size")), 14, 28)
    return 20

func _dialogue_has_priority() -> bool:
    if world == null or not is_instance_valid(world):
        return false
    if bool(world.get("dialogue_choice_active")):
        return true
    var dialogue_message := world.get("message") as Control
    return dialogue_message != null and is_instance_valid(dialogue_message) and dialogue_message.visible

func _finish_sequence() -> void:
    active = false
    suspended_by_dialogue = false
    remaining = 0.0
    if is_instance_valid(panel):
        panel.visible = false
        panel.modulate.a = 0.0
    if not queued_sequences.is_empty():
        var next_lines: Array[String] = queued_sequences.pop_front()
        call_deferred("play_sequence", next_lines)

func cancel_sequence() -> void:
    """Immediately clear current and queued cards before a higher-priority cinematic."""
    active = false
    suspended_by_dialogue = false
    remaining = 0.0
    line_index = 0
    sequence_lines.clear()
    queued_sequences.clear()
    if is_instance_valid(presentation_tween) and presentation_tween.is_running():
        presentation_tween.kill()
    if is_instance_valid(panel):
        panel.visible = false
        panel.modulate.a = 0.0

func _process(delta: float) -> void:
    if not active:
        return
    var should_suspend := _dialogue_has_priority()
    if should_suspend:
        suspended_by_dialogue = true
        panel.visible = false
        return
    if suspended_by_dialogue:
        suspended_by_dialogue = false
        panel.visible = true
    remaining -= delta
    if remaining <= 0.0:
        line_index += 1
        _show_current_line()

func _unhandled_input(event: InputEvent) -> void:
    if not active or _dialogue_has_priority():
        return
    if event.is_action_pressed("ui_cancel"):
        _finish_sequence()
        get_viewport().set_input_as_handled()
    elif event.is_action_pressed("ui_accept"):
        line_index += 1
        _show_current_line()
        get_viewport().set_input_as_handled()
