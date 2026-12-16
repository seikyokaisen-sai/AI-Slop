extends CanvasLayer

const INK := Color(0.014, 0.018, 0.023, 0.98)
const PANEL := Color(0.042, 0.052, 0.063, 0.985)
const GOLD := Color(0.76, 0.61, 0.36)
const BRASS := Color(0.42, 0.36, 0.25)
const EMBER := Color(0.68, 0.31, 0.19)
const PARCHMENT := Color(0.94, 0.90, 0.80)
const MUTED := Color(0.66, 0.68, 0.68)
const ASH_BLUE := Color(0.39, 0.51, 0.56)
const TITLE_GOLD := Color(0.93, 0.79, 0.53)
const HELP_PAGES := [
    {"id":"first_steps", "title":"FIRST STEPS", "body":"Move with W A S D and look with the mouse, or use the left and right sticks. Shift runs; Space jumps. On a controller, press A to jump and X to interact. Approach a person, marked object, or doorway and press E. The current story objective and its direction are shown on the HUD.\n\nMira's first request points you toward the village well. Listen to what people say: their testimony can change what Kael learns and who trusts him."},
    {"id":"traversal", "title":"LADDERS & HIGH ROUTES", "body":"Some landmarks have authored climbing routes. Face a marked ladder and press E; at the upper or lower landing, use E again to climb back. Routes lead only to designed platforms, overlooks, shortcuts, or clues, so not every wall can be scaled.\n\nThe Last Watch's upper-splice evidence is above the Blackpine beacon. You can descend from the same platform when you are done."},
    {"id":"combat", "title":"COMBAT", "body":"Left mouse attacks with your equipped weapon. F makes a heavy attack, R guards, and Q dodges. Right mouse casts your selected Aether art. Tab locks on to a nearby threat.\n\nController: RB attacks, Y makes a heavy attack, LB guards, B dodges, RT casts, and R3 locks on.\n\nRead enemy wind-ups, keep moving, and choose an opening. Weapons differ in reach, speed, and special effects."},
    {"id":"aether", "title":"AETHER ARTS", "body":"Right mouse casts the attuned spell. Press C to cycle through arts you have learned. Casting spends Aether; the HUD shows your reserve. Some arts deal damage, while others protect, heal, bind, or change how you move.\n\nController: RT casts; D-pad right cycles learned arts.\n\nNew spells enter the Field Manual when the story or exploration teaches them. Try an art when it is introduced to see its effect."},
    {"id":"growth", "title":"GROWTH & GEAR", "body":"Earn experience from story milestones, discoveries, and dangerous encounters. Leveling grants skill and attribute points. Open the Field Journal with I, then visit Skills or Character to review your growth.\n\nDifferent disciplines reward different weapons and tactics. Armor and relics add defenses or special effects; compare their descriptions before equipping them."},
    {"id":"regional_forging", "title":"REGIONAL FORGING", "body":"After Cinderwatch settles its missing miners' debt, Orin can forge class-bound weapons from specific regional materials. Each weapon needs a different combination: inspect the forge choices to see the exact recipe.\n\nMaterials are consumed only when a forge succeeds. If a recipe is missing pieces, the journal's Supplies page shows what you carry. Materials come from exploration, regional creatures, and dangerous places; a forge is a reward for seeing more of the island, not a requirement for the main story."},
    {"id":"exploration", "title":"EXPLORATION", "body":"M or controller View opens the regional chart. Marked doors lead into interiors; search rooms for records, supplies, and clues. Press E or controller X at the marked inside exit to return outside. The journal tracks discovered stories and lore in the Field Codex.\n\nH or Left Trigger mounts or dismounts a nearby ride. A mount will shy away while danger is close. Wildlife belongs to its biome, and tracks or unusual behavior can point toward a quest. Most of the island is open from the start; four regional testimonies open the ash road to Crownscar."},
    {"id":"field_needs", "title":"PROVISIONS & WEATHER", "body":"Provisions and Exposure ease down slowly while you travel outdoors. Provisions represent food and clean water; Exposure represents protection from severe weather. They do not drain while you stand still or explore indoors. High Crown overcast and rain, Blackpine rain, and Southwatch rain are the harshest conditions.\n\nAt zero, recovery of stamina and Aether slows a little; your health never drains from these meters. Use Roadkeeper's Waybread, a Sealed Spring Flask, Hearthside Broth, or an Oiled Windbreak Wrap from the Supplies page of the Field Journal. Choose Relaxed Field Needs in Settings to make both meters change more slowly."},
    {"id":"wildlife", "title":"FIELD SIGNS & HUNTING", "body":"Watch an animal before approaching. Some flee; territorial creatures warn or defend themselves when you crowd or injure them; dangerous wildlife may attack without warning. In the current build, no fauna are marked as quest-protected; future story quests can designate protected animals.\n\nPress E near an animal to read its field sign, not to harvest it. Use a weapon if you choose to hunt. A defeated animal yields a small amount of regional material and experience, and that individual stays hunted. Wildlife is an optional source of supplies, not a required grind."},
    {"id":"interface", "title":"JOURNAL & SAVING", "body":"I opens the Field Journal, with pages for character, equipment, supplies, quests, lore, skills, relics, bestiary, and milestones. Esc opens the pause menu. On a controller, Start pauses; A selects a focused menu option and B returns. Use the D-pad or left stick to move menu focus. Manual saves are made at the Chronicle stand inside a safe refuge; choose from eight numbered records and review a slot before replacing it. The pause menu offers a convenience shortcut to the same archive.\n\nA separate recovery checkpoint may help restore recent progress after an interruption. It is kept apart from your manual records. Tutorial cards are brief and contextual. Press F1 to dismiss one; return here through Help / Field Manual from the title or pause menu to read any lesson again."}
]
var game: Node
var pause_panel: PanelContainer
var status_line: Label
var is_open := false
var large_text_enabled := false
var compact_layout := false
var shared_theme: Theme
var display_font: SystemFont
var body_font: SystemFont
var inscription_font: SystemFont
var title_shade: ColorRect
var settings_shade: ColorRect
var help_shade: ColorRect
var help_body: Label
var help_page_title: Label
var help_page_index: Label
var help_topic_buttons: Array[Button] = []
var title_status: Label
var title_continue: Button
var title_begin: Button
var title_primary: Button
var pause_primary: Button
var settings_return_focus: Control
var help_return_focus: Control
var save_slots_return_focus: Control
var key_binding_selector: OptionButton
var key_binding_readout: Label
var key_binding_notice: Label
var key_remap_action := ""
var text_scale_button: Button
var settings_notice: Label
var settings_load_notice := ""
var settings_save_warning_active := false
var settings_return_to_title := false
var help_return_to_title := false
var reduce_menu_motion := false
var settings_path := "user://ashen_crown_settings.cfg"
var settings_config := ConfigFile.new()
var loading_shade: ColorRect
var loading_caption: Label
var loading_base_caption := ""
var loading_clock := 0.0
var save_slots_shade: ColorRect
var save_slots_panel: PanelContainer
var save_slots_list: VBoxContainer
var save_slots_notice: Label
var save_slots_confirm: PanelContainer
var save_slots_confirm_text: Label
var save_slots_confirm_button: Button
var save_slots_back_button: Button
var save_slots_mode := "load"
var save_slots_return_to := "world"
var save_slots_was_paused := false
var save_slots_pending_slot := 0

func initialize(owner: Node) -> void:
    game = owner
    layer = 20
    process_mode = Node.PROCESS_MODE_ALWAYS
    _configure_gamepad_input()
    var viewport_size: Vector2 = get_viewport().get_visible_rect().size
    compact_layout = viewport_size.x < 1150.0 or viewport_size.y < 650.0
    _apply_global_theme()
    _apply_shared_focus_navigation(game)
    if not get_tree().node_added.is_connected(_on_shared_ui_node_added):
        get_tree().node_added.connect(_on_shared_ui_node_added)
    _load_settings_file()
    _apply_saved_key_bindings()
    _build_pause_menu()
    _build_title_screen()
    _build_settings_screen()
    _build_help_screen()
    _build_loading_screen()
    _build_save_slots_screen()
    _load_settings()
    _apply_hud_skin()
    _apply_shared_focus_navigation(self)

func _configure_gamepad_input() -> void:
    # Keep bindings in Godot's shared InputMap so gameplay and focused Controls
    # receive the same physical pad events, including while the tree is paused.
    var movement_deadzone := clampf(float(ProjectSettings.get_setting("ashen_crown_controller/movement_deadzone", 0.22)), 0.12, 0.38)
    var look_deadzone := clampf(float(ProjectSettings.get_setting("ashen_crown_controller/look_deadzone", 0.18)), 0.10, 0.35)
    var button_map := {
        "jump": JOY_BUTTON_A,
        "interact": JOY_BUTTON_X,
        "attack": JOY_BUTTON_RIGHT_SHOULDER,
        "heavy_attack": JOY_BUTTON_Y,
        "guard": JOY_BUTTON_LEFT_SHOULDER,
        "dodge": JOY_BUTTON_B,
        "sprint": JOY_BUTTON_LEFT_STICK,
        "lock_on": JOY_BUTTON_RIGHT_STICK,
        "pause": JOY_BUTTON_START,
        "world_map": JOY_BUTTON_BACK,
        "ui_accept": JOY_BUTTON_A,
        "ui_cancel": JOY_BUTTON_B,
        "ui_up": JOY_BUTTON_DPAD_UP,
        "ui_down": JOY_BUTTON_DPAD_DOWN,
        "ui_left": JOY_BUTTON_DPAD_LEFT,
        "ui_right": JOY_BUTTON_DPAD_RIGHT,
        "cycle_spell": JOY_BUTTON_DPAD_RIGHT,
        "cycle_weapon": JOY_BUTTON_DPAD_LEFT,
        "use_health_potion": JOY_BUTTON_DPAD_UP,
        "use_mana_potion": JOY_BUTTON_DPAD_DOWN,
    }
    for action in button_map:
        _ensure_action(action)
        _add_pad_button(action, int(button_map[action]))
    # Reserve View for the regional chart; B remains the controller back action.
    var view_event := InputEventJoypadButton.new()
    view_event.device = -1
    view_event.button_index = JOY_BUTTON_BACK
    if InputMap.has_action("ui_cancel") and InputMap.action_has_event("ui_cancel", view_event):
        InputMap.action_erase_event("ui_cancel", view_event)
    _ensure_action("spell")
    _add_pad_axis("spell", JOY_AXIS_TRIGGER_RIGHT, 1.0)
    _ensure_action("mount")
    InputMap.action_set_deadzone("mount", movement_deadzone)
    _add_key("mount", KEY_H)
    _add_pad_axis("mount", JOY_AXIS_TRIGGER_LEFT, 1.0)

    var move_actions := ["move_left", "move_right", "move_forward", "move_back"]
    for action in move_actions:
        _ensure_action(action)
        InputMap.action_set_deadzone(action, movement_deadzone)
    _add_pad_axis("move_left", JOY_AXIS_LEFT_X, -1.0)
    _add_pad_axis("move_right", JOY_AXIS_LEFT_X, 1.0)
    _add_pad_axis("move_forward", JOY_AXIS_LEFT_Y, -1.0)
    _add_pad_axis("move_back", JOY_AXIS_LEFT_Y, 1.0)

    var look_actions := ["look_left", "look_right", "look_up", "look_down"]
    for action in look_actions:
        _ensure_action(action, look_deadzone)
        InputMap.action_set_deadzone(action, look_deadzone)
    _add_pad_axis("look_left", JOY_AXIS_RIGHT_X, -1.0)
    _add_pad_axis("look_right", JOY_AXIS_RIGHT_X, 1.0)
    _add_pad_axis("look_up", JOY_AXIS_RIGHT_Y, -1.0)
    _add_pad_axis("look_down", JOY_AXIS_RIGHT_Y, 1.0)

    # UI focus navigation also responds to the left stick. D-pad bindings are
    # explicit so menus remain usable when a pad has no analog stick.
    _add_pad_axis("ui_left", JOY_AXIS_LEFT_X, -1.0)
    _add_pad_axis("ui_right", JOY_AXIS_LEFT_X, 1.0)
    _add_pad_axis("ui_up", JOY_AXIS_LEFT_Y, -1.0)
    _add_pad_axis("ui_down", JOY_AXIS_LEFT_Y, 1.0)
    for action in ["ui_left", "ui_right", "ui_up", "ui_down"]:
        InputMap.action_set_deadzone(action, movement_deadzone)

func _apply_shared_focus_navigation(node: Node) -> void:
    if node is Control:
        var control := node as Control
        if control is BaseButton or control is Slider or control is OptionButton or control is LineEdit or control is TextEdit or control is ItemList or control is Tree or control is TabBar:
            control.focus_mode = Control.FOCUS_ALL
    for child in node.get_children():
        _apply_shared_focus_navigation(child)

func _on_shared_ui_node_added(node: Node) -> void:
    _apply_shared_focus_navigation(node)

func _ensure_action(action: StringName, deadzone: float = 0.2) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action, deadzone)

func _add_pad_button(action: StringName, button: int) -> void:
    var event := InputEventJoypadButton.new()
    event.device = -1
    event.button_index = button
    if not InputMap.action_has_event(action, event):
        InputMap.action_add_event(action, event)

func _add_pad_axis(action: StringName, axis: int, direction: float) -> void:
    var event := InputEventJoypadMotion.new()
    event.device = -1
    event.axis = axis
    event.axis_value = direction
    if not InputMap.action_has_event(action, event):
        InputMap.action_add_event(action, event)

func _add_key(action: StringName, keycode: int) -> void:
    var event := InputEventKey.new()
    event.keycode = keycode
    if not InputMap.action_has_event(action, event):
        InputMap.action_add_event(action, event)

func _centered_panel_size(maximum: Vector2, margins: Vector2, viewport_size: Vector2) -> Vector2:
    return Vector2(
        minf(maximum.x, maxf(0.0, viewport_size.x - margins.x * 2.0)),
        minf(maximum.y, maxf(0.0, viewport_size.y - margins.y * 2.0))
    )

func _fit_centered_panel(panel: Control, maximum: Vector2, margins: Vector2, viewport_size: Vector2) -> void:
    var panel_size := _centered_panel_size(maximum, margins, viewport_size)
    panel.set_anchors_preset(Control.PRESET_CENTER)
    panel.position = -panel_size * 0.5
    panel.custom_minimum_size = panel_size

func _build_loading_screen() -> void:
    loading_shade = ColorRect.new()
    loading_shade.name = "LoadingShade"
    loading_shade.color = Color(0.008, 0.011, 0.016, 1.0)
    loading_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    loading_shade.mouse_filter = Control.MOUSE_FILTER_STOP
    loading_shade.visible = false
    add_child(loading_shade)
    var panel := PanelContainer.new()
    panel.set_anchors_preset(Control.PRESET_CENTER)
    var viewport_size: Vector2 = get_viewport().get_visible_rect().size
    _fit_centered_panel(panel, Vector2(560, 208), Vector2(20, 16), viewport_size)
    panel.add_theme_stylebox_override("panel", _panel_style())
    loading_shade.add_child(panel)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 12)
    panel.add_child(column)
    _add_crown_sigil(column, Vector2(42, 36))
    var title := Label.new()
    title.text = "THE ASHEN CROWN"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_color_override("font_color", TITLE_GOLD)
    title.add_theme_font_size_override("font_size", 23)
    apply_display_font(title)
    column.add_child(title)
    loading_caption = Label.new()
    loading_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    loading_caption.add_theme_color_override("font_color", PARCHMENT)
    column.add_child(loading_caption)
    var hint := Label.new()
    hint.text = "The road remembers."
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint.add_theme_color_override("font_color", MUTED)
    hint.add_theme_font_size_override("font_size", 12)
    apply_inscription_font(hint)
    column.add_child(hint)

func _process(delta: float) -> void:
    if loading_shade == null or not loading_shade.visible:
        return
    loading_clock += delta
    var dots := int(loading_clock * 2.2) % 4
    loading_caption.text = loading_base_caption + ".".repeat(dots)

func show_loading_screen(caption: String) -> void:
    loading_base_caption = caption.strip_edges().trim_suffix(".")
    loading_clock = 0.0
    loading_caption.text = loading_base_caption
    loading_shade.color.a = 1.0
    loading_shade.visible = true
    await get_tree().process_frame

func _build_save_slots_screen() -> void:
    save_slots_shade = ColorRect.new()
    save_slots_shade.name = "SaveSlotsShade"
    save_slots_shade.color = Color(0.006, 0.009, 0.014, 0.88)
    save_slots_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    save_slots_shade.mouse_filter = Control.MOUSE_FILTER_STOP
    save_slots_shade.process_mode = Node.PROCESS_MODE_ALWAYS
    save_slots_shade.visible = false
    add_child(save_slots_shade)

    var viewport_size := get_viewport().get_visible_rect().size
    save_slots_panel = PanelContainer.new()
    save_slots_panel.name = "ChronicleArchivePanel"
    _fit_centered_panel(save_slots_panel, Vector2(800, 590), Vector2(16, 14), viewport_size)
    save_slots_panel.add_theme_stylebox_override("panel", _panel_style())
    save_slots_shade.add_child(save_slots_panel)

    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 8 if compact_layout else 12)
    save_slots_panel.add_child(column)
    var eyebrow := Label.new()
    eyebrow.text = "THE ARCHIVE OF VALDRIS   /   %02d CHRONICLES" % _save_slot_count()
    eyebrow.add_theme_color_override("font_color", GOLD)
    eyebrow.add_theme_font_size_override("font_size", 10 if compact_layout else 11)
    apply_inscription_font(eyebrow)
    column.add_child(eyebrow)
    var heading := Label.new()
    heading.name = "ChronicleArchiveHeading"
    heading.text = "Choose a Chronicle"
    heading.add_theme_color_override("font_color", PARCHMENT)
    apply_display_font(heading, 24 if compact_layout else 29)
    column.add_child(heading)
    var intro := Label.new()
    intro.name = "ChronicleArchiveIntro"
    intro.text = "Review each journey before you continue or replace a record."
    intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    intro.add_theme_color_override("font_color", MUTED)
    intro.add_theme_font_size_override("font_size", 12)
    column.add_child(intro)
    save_slots_notice = Label.new()
    save_slots_notice.name = "ChronicleArchiveNotice"
    save_slots_notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    save_slots_notice.add_theme_color_override("font_color", Color(0.94, 0.60, 0.48))
    save_slots_notice.add_theme_font_size_override("font_size", 11)
    apply_inscription_font(save_slots_notice)
    save_slots_notice.visible = false
    column.add_child(save_slots_notice)
    column.add_child(HSeparator.new())

    var scroll := ScrollContainer.new()
    scroll.name = "ChronicleSlotScroll"
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    column.add_child(scroll)
    save_slots_list = VBoxContainer.new()
    save_slots_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    save_slots_list.add_theme_constant_override("separation", 8)
    scroll.add_child(save_slots_list)

    var footer_row := HBoxContainer.new()
    footer_row.add_theme_constant_override("separation", 12)
    column.add_child(footer_row)
    var footer := Label.new()
    footer.text = "ESC   /   BACK TO THE ROAD"
    footer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    footer.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    footer.add_theme_color_override("font_color", MUTED)
    footer.add_theme_font_size_override("font_size", 10)
    apply_inscription_font(footer)
    footer_row.add_child(footer)
    save_slots_back_button = _add_menu_button(footer_row, "BACK", _close_save_slots)
    save_slots_back_button.custom_minimum_size.x = 112

    var confirm_shade := ColorRect.new()
    confirm_shade.name = "OverwriteConfirmShade"
    confirm_shade.color = Color(0.004, 0.006, 0.009, 0.82)
    confirm_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    confirm_shade.mouse_filter = Control.MOUSE_FILTER_STOP
    confirm_shade.visible = false
    save_slots_shade.add_child(confirm_shade)
    save_slots_confirm = PanelContainer.new()
    save_slots_confirm.name = "OverwriteConfirmPanel"
    save_slots_confirm.set_anchors_preset(Control.PRESET_CENTER)
    _fit_centered_panel(save_slots_confirm, Vector2(520, 310), Vector2(20, 16), viewport_size)
    save_slots_confirm.add_theme_stylebox_override("panel", _panel_style())
    confirm_shade.add_child(save_slots_confirm)
    var confirm_column := VBoxContainer.new()
    confirm_column.add_theme_constant_override("separation", 12)
    save_slots_confirm.add_child(confirm_column)
    var confirm_eyebrow := Label.new()
    confirm_eyebrow.text = "RECORD REPLACEMENT"
    confirm_eyebrow.add_theme_color_override("font_color", GOLD)
    confirm_eyebrow.add_theme_font_size_override("font_size", 10)
    apply_inscription_font(confirm_eyebrow)
    confirm_column.add_child(confirm_eyebrow)
    var confirm_title := Label.new()
    confirm_title.text = "Replace this chronicle?"
    apply_display_font(confirm_title, 22 if compact_layout else 25)
    confirm_title.add_theme_color_override("font_color", PARCHMENT)
    confirm_column.add_child(confirm_title)
    save_slots_confirm_text = Label.new()
    save_slots_confirm_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    save_slots_confirm_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
    save_slots_confirm_text.add_theme_color_override("font_color", MUTED)
    confirm_column.add_child(save_slots_confirm_text)
    var confirm_buttons := HBoxContainer.new()
    confirm_buttons.add_theme_constant_override("separation", 10)
    confirm_column.add_child(confirm_buttons)
    var keep_button := _add_menu_button(confirm_buttons, "KEEP OLD RECORD", _cancel_slot_overwrite)
    keep_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    save_slots_confirm_button = _add_menu_button(confirm_buttons, "REPLACE RECORD", _confirm_slot_overwrite)
    save_slots_confirm_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    confirm_shade.visible = false

func open_save_slots(mode: String) -> void:
    if not is_instance_valid(save_slots_shade):
        return
    save_slots_mode = "save" if mode.to_lower() == "save" else "load"
    save_slots_return_to = "title" if title_shade.visible else ("pause" if _shade().visible else "world")
    save_slots_return_focus = get_viewport().gui_get_focus_owner()
    save_slots_was_paused = get_tree().paused
    save_slots_pending_slot = 0
    save_slots_confirm.get_parent().visible = false
    save_slots_notice.text = ""
    save_slots_notice.visible = false
    var heading := save_slots_panel.find_child("ChronicleArchiveHeading", true, false) as Label
    var intro := save_slots_panel.find_child("ChronicleArchiveIntro", true, false) as Label
    if heading != null:
        heading.text = "Save a Chronicle" if save_slots_mode == "save" else "Choose a Chronicle"
    if intro != null:
        intro.text = "Choose where this journey will be recorded." if save_slots_mode == "save" else "Review each journey before you continue."
    _refresh_save_slot_cards()
    save_slots_shade.visible = true
    get_tree().paused = true
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    call_deferred("_focus_first_save_action")

func _focus_first_save_action() -> void:
    for card in save_slots_list.get_children():
        var action := card.find_child("SlotAction", true, false) as Button
        if action != null and not action.disabled:
            _focus_control(action)
            return
    _focus_control(save_slots_back_button)

func _refresh_save_slot_cards() -> void:
    for child in save_slots_list.get_children():
        child.queue_free()
    if save_slots_mode == "load" and game.has_method("has_recovery_save") and bool(game.call("has_recovery_save")) and game.has_method("get_recovery_preview"):
        var recovery_preview: Dictionary = game.call("get_recovery_preview")
        if bool(recovery_preview.get("exists", false)):
            _add_recovery_card(recovery_preview)
    var previews: Array = []
    if game.has_method("get_save_slots"):
        previews = game.call("get_save_slots")
    if previews.is_empty():
        var slot_count := _save_slot_count()
        for slot in range(1, slot_count + 1):
            var fallback: Dictionary = game.call("get_save_slot_preview", slot) if game.has_method("get_save_slot_preview") else {}
            previews.append(fallback)
    for index in range(previews.size()):
        var preview: Dictionary = previews[index]
        var slot := int(preview.get("slot", index + 1))
        _add_save_slot_card(slot, preview)

    _wire_save_slot_focus_order()

func _wire_save_slot_focus_order() -> void:
    if not is_instance_valid(save_slots_list) or not is_instance_valid(save_slots_back_button):
        return
    var actions: Array[Button] = []
    for card in save_slots_list.get_children():
        var action := card.find_child("SlotAction", true, false) as Button
        if action != null:
            actions.append(action)
    for index in range(actions.size()):
        var action := actions[index]
        var above: Control = save_slots_back_button if index == 0 else actions[index - 1]
        var below: Control = save_slots_back_button if index == actions.size() - 1 else actions[index + 1]
        action.focus_neighbor_top = action.get_path_to(above)
        action.focus_neighbor_bottom = action.get_path_to(below)
        if not action.focus_entered.is_connected(_reveal_save_action.bind(action)):
            action.focus_entered.connect(_reveal_save_action.bind(action))
    save_slots_back_button.focus_neighbor_top = save_slots_back_button.get_path_to(actions.back()) if not actions.is_empty() else NodePath("")
    save_slots_back_button.focus_neighbor_bottom = save_slots_back_button.get_path_to(actions.front()) if not actions.is_empty() else NodePath("")

func _reveal_save_action(action: Control) -> void:
    var scroll := save_slots_panel.find_child("ChronicleSlotScroll", true, false) as ScrollContainer
    if is_instance_valid(scroll) and is_instance_valid(action):
        call_deferred("_ensure_save_action_visible", scroll, action)

func _ensure_save_action_visible(scroll: ScrollContainer, action: Control) -> void:
    if is_instance_valid(scroll) and is_instance_valid(action):
        scroll.ensure_control_visible(action)

func _add_recovery_card(preview: Dictionary) -> void:
    var card := PanelContainer.new()
    card.name = "LastRecoveryCard"
    card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.080, 0.070, 0.052, 0.98)
    style.border_color = Color(GOLD, 0.92)
    style.border_width_left = 3
    style.border_width_top = 1
    style.border_width_right = 1
    style.border_width_bottom = 2
    style.set_corner_radius_all(0)
    style.content_margin_left = 12
    style.content_margin_right = 12
    style.content_margin_top = 10
    style.content_margin_bottom = 10
    card.add_theme_stylebox_override("panel", style)
    save_slots_list.add_child(card)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 12)
    card.add_child(row)
    var info := VBoxContainer.new()
    info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    info.add_theme_constant_override("separation", 3)
    row.add_child(info)
    var eyebrow := Label.new()
    eyebrow.text = "LAST RECOVERY   /   AUTOMATIC CHECKPOINT"
    eyebrow.add_theme_color_override("font_color", GOLD)
    eyebrow.add_theme_font_size_override("font_size", 10)
    apply_inscription_font(eyebrow)
    info.add_child(eyebrow)
    var chapter := Label.new()
    chapter.text = str(preview.get("chapter", "RECENT JOURNEY"))
    chapter.add_theme_color_override("font_color", PARCHMENT)
    chapter.add_theme_font_size_override("font_size", 14 if compact_layout else 16)
    apply_display_font(chapter)
    info.add_child(chapter)
    var detail := Label.new()
    detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    detail.add_theme_color_override("font_color", MUTED)
    detail.add_theme_font_size_override("font_size", 11)
    var region := str(preview.get("region", "UNKNOWN REGION"))
    var level := int(preview.get("level", 1))
    var saved := _format_save_timestamp(int(preview.get("saved_unix_time", 0)))
    var objective := str(preview.get("objective", "The last safe moment recorded."))
    detail.text = "%s   ·   LEVEL %d   ·   %s\n%s\nThis checkpoint is separate from your eight manual Chronicles." % [region, level, saved, objective]
    info.add_child(detail)
    var action := _add_menu_button(row, "RECOVER", _select_recovery)
    action.name = "SlotAction"
    action.custom_minimum_size.x = 142 if compact_layout else 164
    action.disabled = not bool(preview.get("loadable", true))

func _select_recovery() -> void:
    if not game.has_method("load_recovery"):
        return
    var return_to := save_slots_return_to
    _close_save_slots()
    if return_to == "title":
        hide_title_screen()
    elif return_to == "pause":
        _resume()
    else:
        get_tree().paused = false
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    await show_loading_screen("Loading recovery")
    game.call("load_recovery")
    await hide_loading_screen()

func _save_slot_count() -> int:
    if is_instance_valid(game) and game.has_method("get_save_slots"):
        var previews: Array = game.call("get_save_slots")
        if not previews.is_empty():
            return previews.size()
    if is_instance_valid(game):
        for property_info in game.get_property_list():
            if str(property_info.get("name", "")) == "SAVE_SLOT_COUNT":
                var configured_count := int(game.get("SAVE_SLOT_COUNT"))
                if configured_count > 0:
                    return configured_count
    return 3

func _add_save_slot_card(slot: int, preview: Dictionary) -> void:
    var occupied := bool(preview.get("exists", false)) or str(preview.get("chapter", "EMPTY")) not in ["EMPTY", "UNREADABLE", "NEWER VERSION"]
    var unreadable := str(preview.get("chapter", "")) in ["UNREADABLE", "NEWER VERSION"]
    if unreadable:
        occupied = true
    var card := PanelContainer.new()
    card.name = "SaveSlot%d" % slot
    card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.072, 0.067, 0.055, 0.98) if occupied else Color(0.030, 0.043, 0.052, 0.96)
    style.border_color = Color(GOLD, 0.78) if occupied else Color(ASH_BLUE, 0.58)
    style.border_width_left = 3 if occupied else 1
    style.border_width_top = 1
    style.border_width_right = 1
    style.border_width_bottom = 2
    style.set_corner_radius_all(0)
    style.content_margin_left = 12
    style.content_margin_right = 12
    style.content_margin_top = 9
    style.content_margin_bottom = 9
    card.add_theme_stylebox_override("panel", style)
    save_slots_list.add_child(card)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 12)
    card.add_child(row)
    var info := VBoxContainer.new()
    info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    info.add_theme_constant_override("separation", 3)
    row.add_child(info)
    var label := Label.new()
    label.text = "CHRONICLE  %02d   /   %s" % [slot, "RECORDED" if occupied else "EMPTY SLOT"]
    label.add_theme_color_override("font_color", GOLD if occupied else ASH_BLUE)
    label.add_theme_font_size_override("font_size", 10)
    apply_inscription_font(label)
    info.add_child(label)
    var chapter := Label.new()
    chapter.text = str(preview.get("chapter", "EMPTY CHRONICLE" if not occupied else "CHRONICLE"))
    chapter.add_theme_color_override("font_color", PARCHMENT)
    chapter.add_theme_font_size_override("font_size", 14 if compact_layout else 16)
    apply_display_font(chapter)
    info.add_child(chapter)
    var detail := Label.new()
    detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    detail.add_theme_color_override("font_color", MUTED)
    detail.add_theme_font_size_override("font_size", 11)
    if occupied:
        if unreadable:
            detail.text = str(preview.get("objective", "This chronicle cannot be read."))
        else:
            var region := str(preview.get("region", "UNKNOWN REGION"))
            var level := int(preview.get("level", 1))
            var objective := str(preview.get("objective", "The road waits for you."))
            var saved := _format_save_timestamp(int(preview.get("saved_unix_time", 0)))
            detail.text = "%s   ·   LEVEL %d   ·   %s\n%s\n%s" % [region, level, saved, objective, "LEGACY CHRONICLE" if bool(preview.get("legacy", false)) else ""]
    else:
        detail.text = "No journey recorded. This space is ready for a new save."
    info.add_child(detail)
    var action: Button
    if save_slots_mode == "save":
        action = _add_menu_button(row, "REPLACE SLOT" if occupied else "SAVE HERE", _select_save_slot.bind(slot))
        action.name = "SlotAction"
        action.custom_minimum_size.x = 142 if compact_layout else 164
        action.disabled = unreadable and not bool(preview.get("exists", false))
    else:
        action = _add_menu_button(row, "CONTINUE", _select_load_slot.bind(slot))
        action.name = "SlotAction"
        action.custom_minimum_size.x = 142 if compact_layout else 164
        action.disabled = not bool(preview.get("exists", false))

func _format_save_timestamp(unix_time: int) -> String:
    if unix_time <= 0:
        return "DATE UNRECORDED"
    var parts := Time.get_datetime_dict_from_unix_time(unix_time)
    return "%04d-%02d-%02d   %02d:%02d" % [parts.year, parts.month, parts.day, parts.hour, parts.minute]

func _select_save_slot(slot: int) -> void:
    var preview: Dictionary = game.call("get_save_slot_preview", slot) if game.has_method("get_save_slot_preview") else {}
    if str(preview.get("chapter", "")) in ["UNREADABLE", "NEWER VERSION"]:
        return
    if bool(preview.get("exists", false)) or str(preview.get("chapter", "EMPTY")) not in ["EMPTY", "UNREADABLE", "NEWER VERSION"]:
        save_slots_pending_slot = slot
        save_slots_confirm_text.text = "Chronicle %02d will be replaced by the journey currently in progress. Its recorded chapter, region, and progress will be lost." % slot
        save_slots_confirm.get_parent().visible = true
        call_deferred("_focus_control", save_slots_confirm_button)
        return
    _commit_save_slot(slot, false)

func _confirm_slot_overwrite() -> void:
    var slot := save_slots_pending_slot
    _cancel_slot_overwrite()
    if slot > 0:
        _commit_save_slot(slot, true)

func _cancel_slot_overwrite() -> void:
    save_slots_confirm.get_parent().visible = false
    save_slots_pending_slot = 0
    call_deferred("_focus_first_save_action")

func _commit_save_slot(slot: int, overwrite: bool) -> void:
    var success := false
    if game.has_method("save_to_slot"):
        success = bool(game.call("save_to_slot", slot, overwrite))
    elif game.has_method("save_game_to_slot"):
        success = bool(game.call("save_game_to_slot", slot, overwrite))
    if success:
        _close_save_slots()
        save_slots_notice.text = ""
        save_slots_notice.visible = false
        if is_instance_valid(status_line):
            status_line.text = "CHRONICLE %02d  ·  RECORDED" % slot
    else:
        save_slots_notice.text = "THE CHRONICLE COULD NOT BE RECORDED. CHECK AVAILABLE STORAGE AND TRY AGAIN."
        save_slots_notice.visible = true
        _refresh_save_slot_cards()

func _select_load_slot(slot: int) -> void:
    var preview: Dictionary = game.call("get_save_slot_preview", slot) if game.has_method("get_save_slot_preview") else {}
    if not bool(preview.get("exists", false)):
        return
    var return_to := save_slots_return_to
    _close_save_slots()
    if return_to == "title":
        hide_title_screen()
    elif return_to == "pause":
        _resume()
    else:
        get_tree().paused = false
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    await show_loading_screen("Loading chronicle")
    if game.has_method("load_from_slot"):
        game.call("load_from_slot", slot)
    elif game.has_method("load_game_from_slot"):
        game.call("load_game_from_slot", slot)
    await hide_loading_screen()

func _close_save_slots() -> void:
    if not is_instance_valid(save_slots_shade) or not save_slots_shade.visible:
        return
    save_slots_shade.visible = false
    save_slots_confirm.get_parent().visible = false
    save_slots_pending_slot = 0
    get_tree().paused = save_slots_was_paused
    if save_slots_return_to == "title":
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif save_slots_return_to == "pause":
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif save_slots_was_paused:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    else:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    if is_instance_valid(save_slots_return_focus) and save_slots_return_focus.is_visible_in_tree() and save_slots_return_focus.focus_mode != Control.FOCUS_NONE:
        call_deferred("_focus_control", save_slots_return_focus)
    elif save_slots_return_to == "title":
        call_deferred("_focus_control", title_primary)
    elif save_slots_return_to == "pause":
        call_deferred("_focus_control", pause_primary)
    save_slots_return_focus = null

func hide_loading_screen() -> void:
    if loading_shade == null or not loading_shade.visible:
        return
    if reduce_menu_motion:
        loading_shade.visible = false
        loading_shade.color.a = 1.0
        return
    var tween := create_tween()
    tween.tween_property(loading_shade, "color:a", 0.0, 0.28)
    await tween.finished
    loading_shade.visible = false
    loading_shade.color.a = 1.0

func _apply_global_theme() -> void:
    var theme := Theme.new()
    shared_theme = theme
    display_font = SystemFont.new()
    display_font.font_names = PackedStringArray(["Palatino Linotype", "Book Antiqua", "Georgia", "serif"])
    display_font.font_weight = 700
    body_font = SystemFont.new()
    body_font.font_names = PackedStringArray(["Trebuchet MS", "Segoe UI", "Arial", "sans-serif"])
    body_font.font_weight = 400
    inscription_font = SystemFont.new()
    inscription_font.font_names = PackedStringArray(["Consolas", "Lucida Console", "Courier New", "monospace"])
    inscription_font.font_weight = 500
    theme.default_font = body_font
    theme.default_font_size = 15
    theme.set_color("font_color", "Label", PARCHMENT)
    theme.set_color("font_hover_color", "Label", Color.WHITE)
    theme.set_font_size("font_size", "Button", 15)
    theme.set_color("font_color", "Button", PARCHMENT)
    theme.set_color("font_hover_color", "Button", Color(1.0, 0.95, 0.81))
    theme.set_color("font_pressed_color", "Button", TITLE_GOLD)
    theme.set_color("font_disabled_color", "Button", Color(0.43, 0.47, 0.48))
    theme.set_font("font", "Button", body_font)
    theme.set_stylebox("normal", "Button", _button_style(false))
    theme.set_stylebox("hover", "Button", _button_style(true))
    theme.set_stylebox("pressed", "Button", _button_style(true, true))
    theme.set_stylebox("hover_pressed", "Button", _button_style(true, true))
    theme.set_stylebox("focus", "Button", _focus_style())
    theme.set_stylebox("disabled", "Button", _disabled_button_style())
    theme.set_color("font_color", "OptionButton", PARCHMENT)
    theme.set_color("font_hover_color", "OptionButton", Color(1.0, 0.95, 0.81))
    theme.set_color("font_pressed_color", "OptionButton", TITLE_GOLD)
    theme.set_color("font_disabled_color", "OptionButton", Color(0.43, 0.47, 0.48))
    theme.set_stylebox("normal", "OptionButton", _button_style(false))
    theme.set_stylebox("hover", "OptionButton", _button_style(true))
    theme.set_stylebox("pressed", "OptionButton", _button_style(true, true))
    theme.set_stylebox("hover_pressed", "OptionButton", _button_style(true, true))
    theme.set_stylebox("focus", "OptionButton", _focus_style())
    theme.set_stylebox("disabled", "OptionButton", _disabled_button_style())
    theme.set_color("font_color", "CheckButton", PARCHMENT)
    theme.set_color("font_hover_color", "CheckButton", Color(1.0, 0.95, 0.81))
    theme.set_color("font_pressed_color", "CheckButton", TITLE_GOLD)
    theme.set_color("font_disabled_color", "CheckButton", Color(0.43, 0.47, 0.48))
    theme.set_stylebox("normal", "CheckButton", _button_style(false))
    theme.set_stylebox("hover", "CheckButton", _button_style(true))
    theme.set_stylebox("pressed", "CheckButton", _button_style(true, true))
    theme.set_stylebox("hover_pressed", "CheckButton", _button_style(true, true))
    theme.set_stylebox("focus", "CheckButton", _focus_style())
    theme.set_stylebox("disabled", "CheckButton", _disabled_button_style())
    theme.set_stylebox("panel", "PanelContainer", _panel_style())
    theme.set_stylebox("slider", "HSlider", _slider_track(Color(0.13, 0.14, 0.14)))
    theme.set_stylebox("grabber_area", "HSlider", _slider_track(ASH_BLUE))
    theme.set_stylebox("grabber_area_highlight", "HSlider", _slider_track(GOLD))
    theme.set_stylebox("grabber", "HSlider", _slider_grabber(GOLD))
    theme.set_stylebox("grabber_highlight", "HSlider", _slider_grabber(Color(1.0, 0.79, 0.48)))
    theme.set_stylebox("grabber_disabled", "HSlider", _slider_grabber(MUTED))
    theme.set_stylebox("focus", "HSlider", _focus_style())
    theme.set_color("font_color", "HSlider", PARCHMENT)
    theme.set_color("font_color", "ProgressBar", PARCHMENT)
    var horizontal_separator := StyleBoxLine.new()
    horizontal_separator.color = Color(BRASS.r, BRASS.g, BRASS.b, 0.82)
    horizontal_separator.thickness = 1
    horizontal_separator.vertical = false
    theme.set_stylebox("separator", "HSeparator", horizontal_separator)
    var vertical_separator := StyleBoxLine.new()
    vertical_separator.color = Color(BRASS.r, BRASS.g, BRASS.b, 0.82)
    vertical_separator.thickness = 1
    vertical_separator.vertical = true
    theme.set_stylebox("separator", "VSeparator", vertical_separator)
    get_tree().root.theme = theme

func _add_crown_sigil(parent: Container, icon_size: Vector2) -> TextureRect:
    var sigil := TextureRect.new()
    sigil.name = "AshenCrownSigil"
    sigil.texture = load("res://textures/ui_ashen_sigil.svg") as Texture2D
    sigil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    sigil.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    sigil.custom_minimum_size = icon_size
    sigil.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    sigil.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(sigil)
    return sigil

func apply_display_font(control: Control, size: int = 0) -> void:
    if not is_instance_valid(control):
        return
    control.add_theme_font_override("font", display_font)
    if size > 0:
        control.add_theme_font_size_override("font_size", size)

func apply_inscription_font(control: Control, size: int = 0) -> void:
    if not is_instance_valid(control):
        return
    control.add_theme_font_override("font", inscription_font)
    if size > 0:
        control.add_theme_font_size_override("font_size", size)

func _panel_style() -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = PANEL
    s.border_color = Color(BRASS.r, BRASS.g, BRASS.b, 0.98)
    s.border_width_left = 1
    s.border_width_top = 1
    s.border_width_right = 1
    s.border_width_bottom = 3
    s.set_corner_radius_all(0)
    s.content_margin_left = 20
    s.content_margin_right = 20
    s.content_margin_top = 16
    s.content_margin_bottom = 18
    s.shadow_color = Color(0, 0, 0, 0.76)
    s.shadow_size = 20
    return s

func _fade_in(layer_control: Control) -> void:
    if not is_instance_valid(layer_control):
        return
    layer_control.visible = true
    if reduce_menu_motion:
        layer_control.modulate.a = 1.0
        return
    layer_control.modulate.a = 0.0
    var reveal := create_tween()
    reveal.tween_property(layer_control, "modulate:a", 1.0, 0.20).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _button_style(hover: bool, pressed: bool = false) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = Color(0.25, 0.13, 0.082, 0.99) if pressed else (Color(0.14, 0.15, 0.14, 1.0) if hover else Color(0.060, 0.071, 0.080, 0.99))
    s.border_color = EMBER if pressed else (GOLD if hover else Color(BRASS, 0.84))
    s.border_width_left = 4 if hover or pressed else 2
    s.border_width_top = 1 if hover or pressed else 1
    s.border_width_right = 1 if hover or pressed else 1
    s.border_width_bottom = 2 if hover or pressed else 1
    s.set_corner_radius_all(0)
    s.content_margin_left = 15
    s.content_margin_right = 14
    s.content_margin_top = 8
    s.content_margin_bottom = 8
    return s

func _focus_style() -> StyleBoxFlat:
    var s := _button_style(true)
    s.bg_color = Color(0.19, 0.17, 0.12, 1.0)
    s.border_color = Color(0.98, 0.82, 0.52, 1.0)
    s.border_width_left = 5
    s.border_width_top = 2
    s.border_width_right = 2
    s.border_width_bottom = 2
    return s

func _disabled_button_style() -> StyleBoxFlat:
    var s := _button_style(false)
    s.bg_color = Color(0.035, 0.046, 0.054, 0.78)
    s.border_color = Color(0.24, 0.29, 0.31, 0.58)
    s.border_width_left = 1
    s.border_width_top = 1
    s.border_width_right = 1
    s.border_width_bottom = 1
    return s

func _slider_track(color: Color) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = color
    s.set_corner_radius_all(0)
    s.content_margin_top = 3
    s.content_margin_bottom = 3
    return s

func _slider_grabber(color: Color) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = color
    s.border_color = Color(0.025, 0.028, 0.030, 1.0)
    s.set_border_width_all(1)
    s.set_corner_radius_all(0)
    s.content_margin_left = 5
    s.content_margin_right = 5
    s.content_margin_top = 7
    s.content_margin_bottom = 7
    return s

func _hud_frame_style(accent: Color = GOLD, prominent: bool = false) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    var viewport_size: Vector2 = get_viewport().get_visible_rect().size
    var compact_hud := viewport_size.x < 1150.0 or viewport_size.y < 650.0
    s.bg_color = Color(INK.r, INK.g, INK.b, 0.97 if prominent else 0.94)
    s.border_color = Color(accent.r, accent.g, accent.b, 0.92)
    s.border_width_left = 4 if prominent else 3
    s.border_width_top = 1
    s.border_width_right = 1
    s.border_width_bottom = 3 if prominent else 2
    s.set_corner_radius_all(0)
    s.shadow_color = Color(0.0, 0.0, 0.0, 0.54)
    s.shadow_size = 8 if prominent else 6
    s.content_margin_left = 8 if compact_hud else 10
    s.content_margin_right = 8 if compact_hud else 10
    s.content_margin_top = 5 if compact_hud else 7
    s.content_margin_bottom = 5 if compact_hud else 7
    return s

func _apply_hud_skin() -> void:
    if not is_instance_valid(game):
        return
    var hud := game.get_node_or_null("HUD") as CanvasLayer
    if hud == null:
        return
    for child in hud.get_children():
        if child is PanelContainer:
            var plate := child as PanelContainer
            var accent := GOLD
            var prominent := false
            match plate.name:
                "PrimaryStatusPlate":
                    prominent = true
                "LocationPlate":
                    accent = ASH_BLUE
                "InteractionPrompt":
                    accent = EMBER
                "ObjectiveNavigationPlate":
                    accent = GOLD
                "AchievementToast":
                    accent = BRASS
                "InventoryPanel":
                    continue
            plate.add_theme_stylebox_override("panel", _hud_frame_style(accent, prominent))
    var navigation_plate := hud.get_node_or_null("LocationPlate/LocationStack/ObjectiveNavigationPlate") as PanelContainer
    if navigation_plate != null:
        navigation_plate.add_theme_stylebox_override("panel", _hud_frame_style(GOLD))
    var achievement_toast := hud.get_node_or_null("LocationPlate/LocationStack/AchievementToast") as PanelContainer
    if achievement_toast != null:
        achievement_toast.add_theme_stylebox_override("panel", _hud_frame_style(BRASS))
    for bar_node in hud.find_children("*", "ProgressBar", true, false):
        var bar := bar_node as ProgressBar
        var background := StyleBoxFlat.new()
        background.bg_color = Color(0.012, 0.016, 0.020, 1.0)
        background.border_color = Color(0.72, 0.63, 0.46, 0.90)
        background.set_border_width_all(1)
        background.set_corner_radius_all(0)
        bar.add_theme_stylebox_override("background", background)
        var existing_fill := bar.get_theme_stylebox("fill")
        var fill := StyleBoxFlat.new()
        if existing_fill is StyleBoxFlat:
            fill = existing_fill.duplicate() as StyleBoxFlat
        else:
            fill.bg_color = GOLD
        fill.set_corner_radius_all(0)
        fill.border_color = Color(0.94, 0.82, 0.58, 0.28)
        fill.set_border_width_all(1)
        bar.add_theme_stylebox_override("fill", fill)
        bar.add_theme_color_override("font_color", PARCHMENT)
        bar.add_theme_color_override("font_outline_color", INK)
        bar.add_theme_constant_override("outline_size", 2)
        bar.custom_minimum_size.y = maxf(bar.custom_minimum_size.y, 18.0)
    for label_node in hud.find_children("*", "Label", true, false):
        var label := label_node as Label
        label.add_theme_color_override("font_shadow_color", Color(0.008, 0.010, 0.012, 0.96))
        label.add_theme_constant_override("shadow_offset_x", 1)
        label.add_theme_constant_override("shadow_offset_y", 1)

func _build_pause_menu() -> void:
    var shade := ColorRect.new()
    shade.name = "PauseShade"
    shade.color = Color(0.008, 0.010, 0.014, 0.78)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.mouse_filter = Control.MOUSE_FILTER_STOP
    add_child(shade)
    pause_panel = PanelContainer.new()
    pause_panel.name = "PauseMenu"
    pause_panel.set_anchors_preset(Control.PRESET_CENTER)
    var viewport_size: Vector2 = get_viewport().get_visible_rect().size
    _fit_centered_panel(pause_panel, Vector2(760, 560), Vector2(20, 16), viewport_size)
    pause_panel.add_theme_stylebox_override("panel", _panel_style())
    shade.add_child(pause_panel)
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 16 if compact_layout else 28)
    pause_panel.add_child(row)
    var sigil_rail := VBoxContainer.new()
    sigil_rail.custom_minimum_size.x = minf(176.0, maxf(100.0, viewport_size.x * 0.28)) if compact_layout else 230
    sigil_rail.add_theme_constant_override("separation", 7)
    row.add_child(sigil_rail)
    var sigil := _add_crown_sigil(sigil_rail, Vector2(68, 58) if compact_layout else Vector2(82, 70))
    sigil.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    var eyebrow := Label.new()
    eyebrow.text = "VALDRIS  /  FIELD CHRONICLE"
    eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    eyebrow.add_theme_color_override("font_color", MUTED)
    eyebrow.add_theme_font_size_override("font_size", 10)
    apply_inscription_font(eyebrow)
    sigil_rail.add_child(eyebrow)
    var title := Label.new()
    title.text = "THE ROAD\nHOLDS STILL"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_color_override("font_color", TITLE_GOLD)
    apply_display_font(title, 25 if compact_layout else 29)
    sigil_rail.add_child(title)
    var pause_note := Label.new()
    pause_note.text = "A moment to take\nthe measure of the dark."
    pause_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    pause_note.add_theme_color_override("font_color", PARCHMENT)
    pause_note.add_theme_font_size_override("font_size", 13 if compact_layout else 14)
    sigil_rail.add_child(pause_note)
    var rail_gap := Control.new()
    rail_gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
    sigil_rail.add_child(rail_gap)
    var region_caption := Label.new()
    region_caption.text = "YOU STAND IN"
    region_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    region_caption.add_theme_color_override("font_color", MUTED)
    region_caption.add_theme_font_size_override("font_size", 10)
    apply_inscription_font(region_caption)
    sigil_rail.add_child(region_caption)
    status_line = Label.new()
    status_line.text = "VALDRIS  ·  THE ASHEN VALE"
    status_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    status_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    status_line.custom_minimum_size.x = 200
    status_line.add_theme_color_override("font_color", GOLD)
    status_line.add_theme_font_size_override("font_size", 12)
    apply_inscription_font(status_line)
    sigil_rail.add_child(status_line)
    var divider := VSeparator.new()
    row.add_child(divider)
    var col := VBoxContainer.new()
    col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    col.add_theme_constant_override("separation", 5 if compact_layout else 8)
    row.add_child(col)
    var menu_top_gap := Control.new()
    menu_top_gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
    col.add_child(menu_top_gap)
    var menu_heading := Label.new()
    menu_heading.text = "CHRONICLE OPTIONS"
    menu_heading.add_theme_color_override("font_color", GOLD)
    menu_heading.add_theme_font_size_override("font_size", 11)
    apply_inscription_font(menu_heading)
    col.add_child(menu_heading)
    var rule := HSeparator.new()
    col.add_child(rule)
    var action_scroll := ScrollContainer.new()
    action_scroll.name = "PauseActionScroll"
    action_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    action_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    action_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    col.add_child(action_scroll)
    var actions := VBoxContainer.new()
    actions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    actions.add_theme_constant_override("separation", 4 if compact_layout else 7)
    action_scroll.add_child(actions)
    pause_primary = _add_menu_button(actions, "RETURN TO THE ROAD", _resume)
    _add_menu_button(actions, "SAVE CHECKPOINT", _save)
    _add_menu_button(actions, "LOAD A CHRONICLE", _load)
    _add_menu_button(actions, "FIELD JOURNAL / INVENTORY", _journal)
    _add_menu_button(actions, "HELP / FIELD MANUAL", _open_help_from_pause)
    _add_menu_button(actions, "SETTINGS / CALIBRATION", _open_settings_from_pause)
    text_scale_button = _add_menu_button(actions, "TEXT SCALE: STANDARD", _toggle_text_scale)
    var footer := Label.new()
    footer.text = "A / ENTER  SELECT     ·     B / ESC  RETURN"
    footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    footer.add_theme_color_override("font_color", MUTED)
    footer.add_theme_font_size_override("font_size", 10)
    apply_inscription_font(footer)
    col.add_child(footer)
    shade.visible = false

func _build_title_screen() -> void:
    title_shade = ColorRect.new()
    title_shade.name = "TitleShade"
    # Let the opening world remain visible behind the chronicle menu. The
    # centered panel carries the contrast; the shade should preserve mood,
    # not turn the title screen into a blank black canvas.
    title_shade.color = Color(0.012, 0.016, 0.022, 0.48)
    title_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    title_shade.mouse_filter = Control.MOUSE_FILTER_STOP
    add_child(title_shade)
    var panel := PanelContainer.new()
    panel.name = "TitlePanel"
    panel.set_anchors_preset(Control.PRESET_CENTER)
    var viewport_size: Vector2 = get_viewport().get_visible_rect().size
    _fit_centered_panel(panel, Vector2(940, 530), Vector2(20, 14), viewport_size)
    title_shade.add_child(panel)
    var composition := HBoxContainer.new()
    composition.add_theme_constant_override("separation", 24 if compact_layout else 34)
    panel.add_child(composition)
    var identity := VBoxContainer.new()
    identity.custom_minimum_size.x = minf(300.0, maxf(120.0, viewport_size.x * 0.34)) if compact_layout else 330
    identity.size_flags_vertical = Control.SIZE_EXPAND_FILL
    identity.add_theme_constant_override("separation", 6 if compact_layout else 10)
    composition.add_child(identity)
    var sigil := _add_crown_sigil(identity, Vector2(76, 64) if compact_layout else Vector2(96, 82))
    sigil.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    var eyebrow := Label.new()
    eyebrow.text = "VALDRIS  ·  THE ASHEN ISLES"
    eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    eyebrow.add_theme_color_override("font_color", GOLD)
    eyebrow.add_theme_font_size_override("font_size", 11)
    apply_inscription_font(eyebrow)
    identity.add_child(eyebrow)
    var title := Label.new()
    title.text = "THE ASHEN\nCROWN"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_color_override("font_color", TITLE_GOLD)
    title.add_theme_font_size_override("font_size", 32 if compact_layout else 36)
    apply_display_font(title, 32 if compact_layout else 36)
    identity.add_child(title)
    var premise := Label.new()
    premise.text = "THE CROWN REMEMBERS EVERY NAME\nEXCEPT THE ONES IT SPENT."
    premise.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    premise.add_theme_color_override("font_color", PARCHMENT)
    premise.add_theme_font_size_override("font_size", 13 if compact_layout else 14)
    identity.add_child(premise)
    var epigraph := Label.new()
    epigraph.text = "A bell rings where no hand is raised."
    epigraph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    epigraph.add_theme_color_override("font_color", MUTED)
    epigraph.add_theme_font_size_override("font_size", 12)
    apply_display_font(epigraph)
    identity.add_child(epigraph)
    var identity_spacer := Control.new()
    identity_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
    identity.add_child(identity_spacer)
    var volume := Label.new()
    volume.text = "VOLUME I   /   A CHRONICLE OF ASH"
    volume.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    volume.add_theme_color_override("font_color", MUTED)
    volume.add_theme_font_size_override("font_size", 10)
    apply_inscription_font(volume)
    identity.add_child(volume)
    composition.add_child(VSeparator.new())
    var column := VBoxContainer.new()
    column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    column.size_flags_vertical = Control.SIZE_EXPAND_FILL
    column.add_theme_constant_override("separation", 5 if compact_layout else 8)
    composition.add_child(column)
    var menu_top_gap := Control.new()
    menu_top_gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
    column.add_child(menu_top_gap)
    var menu_heading := Label.new()
    menu_heading.text = "BEGIN YOUR CHRONICLE"
    menu_heading.add_theme_color_override("font_color", GOLD)
    menu_heading.add_theme_font_size_override("font_size", 11)
    apply_inscription_font(menu_heading)
    column.add_child(menu_heading)
    column.add_child(HSeparator.new())
    title_continue = Button.new()
    title_continue.text = "CONTINUE"
    title_continue.custom_minimum_size = Vector2(0, 45 if compact_layout else 50)
    title_continue.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    title_continue.focus_mode = Control.FOCUS_ALL
    title_continue.alignment = HORIZONTAL_ALIGNMENT_LEFT
    apply_inscription_font(title_continue, 13 if compact_layout else 14)
    title_continue.pressed.connect(_continue_game)
    column.add_child(title_continue)
    title_begin = _add_menu_button(column, "BEGIN A NEW JOURNEY", _begin_new_journey)
    _add_menu_button(column, "FIELD MANUAL", _open_help_from_title)
    _add_menu_button(column, "SETTINGS / CALIBRATION", _open_settings_from_title)
    _add_menu_button(column, "LEAVE THE ISLES", _quit_game)
    var menu_gap := Control.new()
    menu_gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
    column.add_child(menu_gap)
    title_status = Label.new()
    title_status.text = "ARROWS / D-PAD SELECT   ·   ENTER / A OPEN"
    title_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    title_status.add_theme_color_override("font_color", MUTED)
    title_status.add_theme_font_size_override("font_size", 10)
    apply_inscription_font(title_status)
    column.add_child(title_status)
    title_shade.visible = false

func _build_settings_screen() -> void:
    settings_shade = ColorRect.new()
    settings_shade.name = "SettingsShade"
    settings_shade.color = Color(0.008, 0.010, 0.014, 0.92)
    settings_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    settings_shade.mouse_filter = Control.MOUSE_FILTER_STOP
    add_child(settings_shade)
    var panel := PanelContainer.new()
    panel.set_anchors_preset(Control.PRESET_CENTER)
    var viewport_size: Vector2 = get_viewport().get_visible_rect().size
    var panel_height := 420.0 if compact_layout else 480.0
    _fit_centered_panel(panel, Vector2(920, panel_height), Vector2(20, 14), viewport_size)
    panel.name = "SettingsPanel"
    settings_shade.add_child(panel)
    var column := VBoxContainer.new()
    column.name = "SettingsStack"
    column.add_theme_constant_override("separation", 5 if compact_layout else 9)
    panel.add_child(column)
    var masthead := HBoxContainer.new()
    masthead.add_theme_constant_override("separation", 14)
    column.add_child(masthead)
    _add_crown_sigil(masthead, Vector2(38, 32))
    var title_block := VBoxContainer.new()
    title_block.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    title_block.add_theme_constant_override("separation", 0)
    masthead.add_child(title_block)
    var eyebrow := Label.new()
    eyebrow.text = "FIELD CONFIGURATION  /  VALDRIS"
    eyebrow.add_theme_color_override("font_color", MUTED)
    eyebrow.add_theme_font_size_override("font_size", 10)
    apply_inscription_font(eyebrow)
    title_block.add_child(eyebrow)
    var title := Label.new()
    title.text = "CALIBRATION"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    title.add_theme_color_override("font_color", TITLE_GOLD)
    apply_display_font(title, 23 if compact_layout else 27)
    title_block.add_child(title)
    column.add_child(HSeparator.new())
    # Keep the fixed calibration header and Back action visible on short
    # laptop windows; the control groups can scroll when their natural height
    # exceeds the available center panel.
    var groups_scroll := ScrollContainer.new()
    groups_scroll.name = "SettingsControlsScroll"
    groups_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    groups_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    groups_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    column.add_child(groups_scroll)
    var groups := HBoxContainer.new()
    groups.add_theme_constant_override("separation", 28 if compact_layout else 44)
    groups_scroll.add_child(groups)
    var camera_group := VBoxContainer.new()
    camera_group.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    camera_group.add_theme_constant_override("separation", 8 if compact_layout else 13)
    groups.add_child(camera_group)
    _add_settings_group_heading(camera_group, "CAMERA & CONTROLS")
    _add_slider(camera_group, "LOOK SENSITIVITY", "sensitivity", 0.001, 0.008, 0.0005, 0.003)
    _add_slider(camera_group, "FOLLOW DISTANCE", "camera_distance", 3.0, 7.0, 0.1, 4.1)
    _add_slider(camera_group, "FIELD OF VIEW", "camera_fov", 58.0, 82.0, 1.0, 68.0)
    var invert := CheckButton.new()
    invert.name = "InvertLookY"
    invert.text = "INVERT VERTICAL LOOK"
    invert.button_pressed = false
    invert.focus_mode = Control.FOCUS_ALL
    invert.toggled.connect(_set_setting.bind("invert_y"))
    apply_inscription_font(invert, 10 if compact_layout else 11)
    camera_group.add_child(invert)
    _build_key_binding_controls(camera_group)
    var audio_group := VBoxContainer.new()
    audio_group.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    audio_group.add_theme_constant_override("separation", 6 if compact_layout else 10)
    groups.add_child(audio_group)
    _add_settings_group_heading(audio_group, "SOUND & DISPLAY")
    _add_slider(audio_group, "MUSIC", "music_volume", 0.0, 1.0, 0.02, 0.72)
    _add_slider(audio_group, "WORLD / WEATHER", "ambience_volume", 0.0, 1.0, 0.02, 0.72)
    _add_slider(audio_group, "EFFECTS / VOICE", "effects_volume", 0.0, 1.0, 0.02, 0.82)
    _add_slider(audio_group, "SUBTITLES", "subtitle_size", 14.0, 28.0, 1.0, 18.0)
    var subtitle_contrast := CheckButton.new()
    subtitle_contrast.name = "SubtitleHighContrast"
    subtitle_contrast.text = "HIGH-CONTRAST SUBTITLES"
    subtitle_contrast.tooltip_text = "Add a dark outline and shadow to subtitle text for clearer reading."
    subtitle_contrast.focus_mode = Control.FOCUS_ALL
    subtitle_contrast.button_pressed = bool(settings_config.get_value("settings", "subtitle_high_contrast", false))
    subtitle_contrast.toggled.connect(_set_setting.bind("subtitle_high_contrast"))
    apply_inscription_font(subtitle_contrast, 10 if compact_layout else 11)
    audio_group.add_child(subtitle_contrast)
    var reduced_motion := CheckButton.new()
    reduced_motion.name = "ReduceMenuMotion"
    reduced_motion.text = "REDUCE MENU / LOADING FADES"
    reduced_motion.tooltip_text = "Show menu and loading-screen transitions without fades. Gameplay camera motion is unchanged."
    reduced_motion.focus_mode = Control.FOCUS_ALL
    reduced_motion.button_pressed = bool(settings_config.get_value("settings", "reduce_menu_motion", false))
    reduced_motion.toggled.connect(_set_setting.bind("reduce_menu_motion"))
    apply_inscription_font(reduced_motion, 10 if compact_layout else 11)
    audio_group.add_child(reduced_motion)
    var relaxed_needs := CheckButton.new()
    relaxed_needs.name = "RelaxedFieldNeeds"
    relaxed_needs.text = "RELAXED FIELD NEEDS"
    relaxed_needs.tooltip_text = "Food and weather meters change much more slowly. Their effects remain mild and recoverable."
    relaxed_needs.focus_mode = Control.FOCUS_ALL
    relaxed_needs.button_pressed = bool(settings_config.get_value("settings", "relaxed_survival", false))
    relaxed_needs.toggled.connect(_set_setting.bind("relaxed_survival"))
    apply_inscription_font(relaxed_needs, 10 if compact_layout else 11)
    audio_group.add_child(relaxed_needs)
    var fullscreen := CheckButton.new()
    fullscreen.name = "Fullscreen"
    fullscreen.text = "FULLSCREEN DISPLAY"
    fullscreen.focus_mode = Control.FOCUS_ALL
    fullscreen.toggled.connect(_set_fullscreen)
    apply_inscription_font(fullscreen, 10 if compact_layout else 11)
    audio_group.add_child(fullscreen)
    var footer_note := Label.new()
    footer_note.text = "SCROLL FOR MORE   ·   ← / → ADJUST   ·   ENTER TO TOGGLE   ·   ESC TO RETURN"
    footer_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    footer_note.add_theme_color_override("font_color", MUTED)
    footer_note.add_theme_font_size_override("font_size", 10)
    apply_inscription_font(footer_note)
    column.add_child(footer_note)
    settings_notice = Label.new()
    settings_notice.name = "SettingsPersistenceNotice"
    settings_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    settings_notice.add_theme_color_override("font_color", Color(0.94, 0.60, 0.48))
    settings_notice.add_theme_font_size_override("font_size", 10)
    apply_inscription_font(settings_notice)
    settings_notice.visible = false
    column.add_child(settings_notice)
    var back := Button.new()
    back.text = "BACK"
    back.custom_minimum_size.y = 36 if compact_layout else 40
    back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    back.focus_mode = Control.FOCUS_ALL
    back.pressed.connect(_close_settings)
    column.add_child(back)
    settings_shade.visible = false

func _build_key_binding_controls(parent: VBoxContainer) -> void:
    _add_settings_group_heading(parent, "KEY BINDINGS")
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 6)
    parent.add_child(row)
    key_binding_selector = OptionButton.new()
    key_binding_selector.name = "KeyBindingAction"
    key_binding_selector.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    key_binding_selector.focus_mode = Control.FOCUS_ALL
    var actions := [
        ["Forward", "move_forward"], ["Back", "move_back"], ["Left", "move_left"], ["Right", "move_right"],
        ["Interact", "interact"], ["Jump", "jump"], ["Run", "sprint"], ["Attack", "attack"],
        ["Heavy attack", "heavy_attack"], ["Guard", "guard"], ["Dodge", "dodge"], ["Cast", "spell"],
        ["Lock on", "lock_on"], ["Pause", "pause"], ["Field Journal", "inventory"], ["Regional chart", "world_map"],
    ]
    for action_entry in actions:
        key_binding_selector.add_item(str(action_entry[0]))
        key_binding_selector.set_item_metadata(key_binding_selector.item_count - 1, str(action_entry[1]))
    key_binding_selector.item_selected.connect(_update_key_binding_readout)
    apply_inscription_font(key_binding_selector, 10 if compact_layout else 11)
    row.add_child(key_binding_selector)
    var remap := _add_menu_button(row, "REMAP", _begin_selected_key_remap)
    remap.name = "RemapSelectedKey"
    remap.custom_minimum_size.x = 104 if compact_layout else 126
    remap.add_theme_font_size_override("font_size", 10 if compact_layout else 11)
    key_binding_readout = Label.new()
    key_binding_readout.name = "KeyBindingReadout"
    key_binding_readout.add_theme_color_override("font_color", GOLD)
    key_binding_readout.add_theme_font_size_override("font_size", 11)
    apply_inscription_font(key_binding_readout)
    parent.add_child(key_binding_readout)
    key_binding_notice = Label.new()
    key_binding_notice.name = "KeyBindingNotice"
    key_binding_notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    key_binding_notice.add_theme_color_override("font_color", MUTED)
    key_binding_notice.add_theme_font_size_override("font_size", 10)
    apply_inscription_font(key_binding_notice)
    parent.add_child(key_binding_notice)
    _update_key_binding_readout(0)

func _apply_saved_key_bindings() -> void:
    for action in _remappable_actions():
        var saved_key := int(settings_config.get_value("bindings", str(action), 0))
        if saved_key > 0 and not _binding_key_conflicts(action, saved_key):
            _replace_action_key(action, saved_key)

func _remappable_actions() -> Array[StringName]:
    return [
        &"move_forward", &"move_back", &"move_left", &"move_right", &"interact", &"jump", &"sprint",
        &"attack", &"heavy_attack", &"guard", &"dodge", &"spell", &"lock_on", &"pause", &"inventory", &"world_map",
    ]

func _action_keycode(action: StringName) -> int:
    if not InputMap.has_action(action):
        return 0
    for event in InputMap.action_get_events(action):
        if event is InputEventKey:
            var key_event := event as InputEventKey
            return int(key_event.physical_keycode if key_event.physical_keycode != KEY_NONE else key_event.keycode)
    return 0

func _replace_action_key(action: StringName, keycode: int) -> void:
    if not InputMap.has_action(action) or keycode <= 0:
        return
    for event in InputMap.action_get_events(action):
        if event is InputEventKey:
            InputMap.action_erase_event(action, event)
    var key_event := InputEventKey.new()
    key_event.device = -1
    key_event.physical_keycode = keycode
    InputMap.action_add_event(action, key_event)

func _binding_key_conflicts(action: StringName, keycode: int) -> bool:
    for other_action in _remappable_actions():
        if other_action != action and _action_keycode(other_action) == keycode:
            return true
    return false

func _update_key_binding_readout(index: int) -> void:
    if not is_instance_valid(key_binding_selector) or not is_instance_valid(key_binding_readout):
        return
    var action := StringName(str(key_binding_selector.get_item_metadata(index)))
    var keycode := _action_keycode(action)
    key_binding_readout.text = "CURRENT: %s" % (OS.get_keycode_string(keycode) if keycode > 0 else "UNBOUND")

func _begin_selected_key_remap() -> void:
    if not is_instance_valid(key_binding_selector):
        return
    key_remap_action = str(key_binding_selector.get_item_metadata(key_binding_selector.selected))
    key_binding_notice.text = "PRESS A KEY TO BIND %s  ·  ESC CANCELS" % key_binding_selector.get_item_text(key_binding_selector.selected).to_upper()
    _focus_control(key_binding_selector)

func _finish_key_remap(keycode: int) -> void:
    var action := StringName(key_remap_action)
    key_remap_action = ""
    if keycode == KEY_ESCAPE:
        key_binding_notice.text = "KEY REMAPPING CANCELLED."
        return
    if keycode <= 0 or _binding_key_conflicts(action, keycode):
        key_binding_notice.text = "THAT KEY IS ALREADY ASSIGNED. CHOOSE ANOTHER KEY."
        return
    _replace_action_key(action, keycode)
    settings_config.set_value("bindings", str(action), keycode)
    _persist_settings()
    key_binding_notice.text = "%s IS NOW %s." % [str(action).replace("_", " ").to_upper(), OS.get_keycode_string(keycode).to_upper()]
    _update_key_binding_readout(key_binding_selector.selected)

func _add_settings_group_heading(parent: VBoxContainer, caption: String) -> void:
    var heading := Label.new()
    heading.text = caption
    heading.add_theme_color_override("font_color", GOLD)
    heading.add_theme_font_size_override("font_size", 11)
    apply_inscription_font(heading)
    parent.add_child(heading)
    var rule := ColorRect.new()
    rule.color = Color(GOLD.r, GOLD.g, GOLD.b, 0.48)
    rule.custom_minimum_size.y = 1
    rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(rule)

func _build_help_screen() -> void:
    help_shade = ColorRect.new()
    help_shade.name = "HelpShade"
    help_shade.color = Color(0.008, 0.010, 0.014, 0.96)
    help_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    help_shade.mouse_filter = Control.MOUSE_FILTER_STOP
    add_child(help_shade)
    var panel := PanelContainer.new()
    panel.name = "HelpPanel"
    panel.set_anchors_preset(Control.PRESET_CENTER)
    var viewport_size: Vector2 = get_viewport().get_visible_rect().size
    _fit_centered_panel(panel, Vector2(960, 620), Vector2(16, 12), viewport_size)
    help_shade.add_child(panel)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 5 if compact_layout else 9)
    panel.add_child(column)
    var masthead := HBoxContainer.new()
    masthead.add_theme_constant_override("separation", 12)
    column.add_child(masthead)
    _add_crown_sigil(masthead, Vector2(40, 34))
    var title_block := VBoxContainer.new()
    title_block.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    title_block.add_theme_constant_override("separation", 0)
    masthead.add_child(title_block)
    var eyebrow := Label.new()
    eyebrow.text = "VALDRIS  /  FIELD CHRONICLE"
    eyebrow.add_theme_font_size_override("font_size", 11)
    eyebrow.add_theme_color_override("font_color", GOLD)
    apply_inscription_font(eyebrow)
    title_block.add_child(eyebrow)
    var title := Label.new()
    title.text = "LESSONS FROM THE ROAD"
    title.add_theme_font_size_override("font_size", 23 if compact_layout else 27)
    title.add_theme_color_override("font_color", TITLE_GOLD)
    apply_display_font(title)
    title_block.add_child(title)
    column.add_child(HSeparator.new())
    # A single horizontal strip forced all topic labels to their minimum widths,
    # expanding the Help panel beyond the viewport. Keep a three-column topic grid
    # at every resolution so long lesson names wrap into a bounded panel.
    var topics := GridContainer.new()
    topics.columns = 3
    topics.add_theme_constant_override("h_separation", 5)
    topics.add_theme_constant_override("v_separation", 5)
    column.add_child(topics)
    for entry in HELP_PAGES:
        var topic_button := Button.new()
        topic_button.name = "HelpTopic_" + str(entry["id"])
        topic_button.text = str(entry["title"])
        topic_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        topic_button.custom_minimum_size.y = 33 if compact_layout else 40
        topic_button.focus_mode = Control.FOCUS_ALL
        topic_button.pressed.connect(_show_help_page.bind(str(entry["id"])))
        apply_inscription_font(topic_button, 9 if compact_layout else 10)
        topics.add_child(topic_button)
        help_topic_buttons.append(topic_button)
    var page_heading := HBoxContainer.new()
    page_heading.add_theme_constant_override("separation", 8)
    column.add_child(page_heading)
    help_page_title = Label.new()
    help_page_title.add_theme_font_size_override("font_size", 20)
    help_page_title.add_theme_color_override("font_color", GOLD)
    apply_display_font(help_page_title)
    help_page_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    page_heading.add_child(help_page_title)
    help_page_index = Label.new()
    help_page_index.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    help_page_index.add_theme_font_size_override("font_size", 10)
    help_page_index.add_theme_color_override("font_color", MUTED)
    apply_inscription_font(help_page_index)
    page_heading.add_child(help_page_index)
    var scroll := ScrollContainer.new()
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    column.add_child(scroll)
    help_body = Label.new()
    help_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    help_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    help_body.add_theme_font_size_override("font_size", 15 if compact_layout else 17)
    help_body.add_theme_color_override("font_color", PARCHMENT)
    scroll.add_child(help_body)
    var footer_note := Label.new()
    footer_note.text = "ARROWS / D-PAD CHOOSE   ·   ENTER OPEN   ·   ESC RETURN"
    footer_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    footer_note.add_theme_font_size_override("font_size", 10)
    footer_note.add_theme_color_override("font_color", MUTED)
    apply_inscription_font(footer_note)
    column.add_child(footer_note)
    var back := Button.new()
    back.text = "RETURN TO THE CHRONICLE"
    back.custom_minimum_size.y = 36 if compact_layout else 40
    back.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    back.focus_mode = Control.FOCUS_ALL
    back.pressed.connect(_close_help)
    column.add_child(back)
    _show_help_page("first_steps")
    help_shade.visible = false

func _show_help_page(page_id: String) -> void:
    if not is_instance_valid(help_body):
        return
    for index in range(HELP_PAGES.size()):
        var entry: Dictionary = HELP_PAGES[index]
        if str(entry["id"]) == page_id:
            help_page_title.text = str(entry["title"])
            help_body.text = str(entry["body"])
            help_page_index.text = "LESSON %02d  /  %02d" % [index + 1, HELP_PAGES.size()]
        if index < help_topic_buttons.size():
            var selected := str(entry["id"]) == page_id
            help_topic_buttons[index].add_theme_stylebox_override("normal", _button_style(selected))

func _open_help_from_title() -> void:
    help_return_to_title = true
    help_return_focus = get_viewport().gui_get_focus_owner()
    title_shade.visible = false
    _fade_in(help_shade)
    call_deferred("_focus_first_help_topic")

func _open_help_from_pause() -> void:
    help_return_to_title = false
    help_return_focus = get_viewport().gui_get_focus_owner()
    _shade().visible = false
    _fade_in(help_shade)
    call_deferred("_focus_first_help_topic")

func _focus_first_help_topic() -> void:
    if not is_instance_valid(help_shade):
        return
    var buttons := help_shade.find_children("*", "Button", true, false)
    if not buttons.is_empty():
        _focus_control(buttons[0] as Control)

func _close_help() -> void:
    help_shade.visible = false
    if help_return_to_title:
        _fade_in(title_shade)
    else:
        _fade_in(_shade())
    if is_instance_valid(help_return_focus) and help_return_focus.focus_mode != Control.FOCUS_NONE:
        call_deferred("_focus_control", help_return_focus)
    elif help_return_to_title:
        call_deferred("_focus_control", title_primary)
    else:
        call_deferred("_focus_control", pause_primary)
    help_return_focus = null

func _add_slider(parent: VBoxContainer, caption: String, setting_id: String, minimum: float, maximum: float, step: float, default_value: float) -> void:
    var row := VBoxContainer.new()
    row.add_theme_constant_override("separation", 1 if compact_layout else 2)
    parent.add_child(row)
    var heading := HBoxContainer.new()
    row.add_child(heading)
    var label := Label.new()
    label.text = caption
    label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    label.add_theme_color_override("font_color", MUTED)
    label.add_theme_font_size_override("font_size", 11 if compact_layout else 13)
    apply_inscription_font(label)
    heading.add_child(label)
    var readout := Label.new()
    readout.name = "SettingValue_" + setting_id
    readout.custom_minimum_size.x = 80 if compact_layout else 104
    readout.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    readout.add_theme_color_override("font_color", Color(0.91, 0.77, 0.53))
    readout.add_theme_font_size_override("font_size", 11 if compact_layout else 13)
    apply_inscription_font(readout)
    heading.add_child(readout)
    var slider := HSlider.new()
    slider.name = "Setting_" + setting_id
    slider.min_value = minimum
    slider.max_value = maximum
    slider.step = step
    slider.value = float(settings_config.get_value("settings", setting_id, default_value))
    slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    slider.focus_mode = Control.FOCUS_ALL
    slider.custom_minimum_size.y = 18 if compact_layout else 22
    slider.value_changed.connect(_set_setting.bind(setting_id))
    slider.value_changed.connect(_update_slider_readout.bind(readout, setting_id))
    row.add_child(slider)
    _update_slider_readout(slider.value, readout, setting_id)

func _update_slider_readout(value: float, readout: Label, setting_id: String) -> void:
    if not is_instance_valid(readout):
        return
    match setting_id:
        "sensitivity": readout.text = "%.4f" % value
        "camera_distance": readout.text = "%.1f m" % value
        "camera_fov": readout.text = "%.0f°" % value
        "music_volume", "ambience_volume", "effects_volume": readout.text = "%d%%" % roundi(value * 100.0)
        "subtitle_size": readout.text = "%d px" % roundi(value)
        _: readout.text = "%.2f" % value

func _load_settings() -> void:
    var invert := settings_shade.find_child("InvertLookY", true, false) as CheckButton
    var fullscreen := settings_shade.find_child("Fullscreen", true, false) as CheckButton
    var reduced_motion := settings_shade.find_child("ReduceMenuMotion", true, false) as CheckButton
    var relaxed_needs := settings_shade.find_child("RelaxedFieldNeeds", true, false) as CheckButton
    var subtitle_contrast := settings_shade.find_child("SubtitleHighContrast", true, false) as CheckButton
    if invert != null:
        invert.button_pressed = bool(settings_config.get_value("settings", "invert_y", false))
    if fullscreen != null:
        fullscreen.button_pressed = bool(settings_config.get_value("settings", "fullscreen", false))
        _apply_fullscreen(fullscreen.button_pressed)
    if reduced_motion != null:
        reduced_motion.button_pressed = bool(settings_config.get_value("settings", "reduce_menu_motion", false))
    if relaxed_needs != null:
        relaxed_needs.button_pressed = bool(settings_config.get_value("settings", "relaxed_survival", false))
    if subtitle_contrast != null:
        subtitle_contrast.button_pressed = bool(settings_config.get_value("settings", "subtitle_high_contrast", false))
    _apply_settings()
    if not settings_load_notice.is_empty():
        settings_notice.text = settings_load_notice
        settings_notice.visible = true

func _load_settings_file() -> Error:
    var error := settings_config.load(settings_path)
    if error != OK and error != ERR_FILE_NOT_FOUND:
        settings_config.clear()
        settings_load_notice = "SETTINGS COULD NOT BE READ; SESSION DEFAULTS ARE ACTIVE."
        push_warning("Could not load settings from %s: %s" % [settings_path, error_string(error)])
    return error

func _apply_settings() -> void:
    reduce_menu_motion = bool(settings_config.get_value("settings", "reduce_menu_motion", false))
    if not is_instance_valid(game):
        return
    var player := game.get("player") as Node
    if player != null:
        player.set("camera_sensitivity", float(settings_config.get_value("settings", "sensitivity", 0.003)))
        player.set("camera_distance", float(settings_config.get_value("settings", "camera_distance", 4.1)))
        player.set("camera_fov", float(settings_config.get_value("settings", "camera_fov", 68.0)))
        player.set("inverted_look_y", bool(settings_config.get_value("settings", "invert_y", false)))
    game.call("set_audio_mix", float(settings_config.get_value("settings", "music_volume", 0.72)), float(settings_config.get_value("settings", "effects_volume", 0.82)), float(settings_config.get_value("settings", "ambience_volume", 0.72)))
    if game.has_method("set_survival_pressure"):
        game.call("set_survival_pressure", "relaxed" if bool(settings_config.get_value("settings", "relaxed_survival", false)) else "standard")
    var subtitle_size := int(settings_config.get_value("settings", "subtitle_size", 18))
    game.set("subtitle_font_size", subtitle_size)
    var message := game.get("message") as Label
    if message != null:
        message.add_theme_font_size_override("font_size", subtitle_size)
        _apply_subtitle_contrast(message, bool(settings_config.get_value("settings", "subtitle_high_contrast", false)))

func _apply_subtitle_contrast(message: Label, enabled: bool) -> void:
    if enabled:
        message.add_theme_color_override("font_outline_color", Color(0.005, 0.008, 0.012, 1.0))
        message.add_theme_constant_override("outline_size", 3)
        message.add_theme_color_override("font_shadow_color", Color(0.005, 0.008, 0.012, 0.95))
        message.add_theme_constant_override("shadow_offset_x", 2)
        message.add_theme_constant_override("shadow_offset_y", 2)
        return
    message.remove_theme_color_override("font_outline_color")
    message.remove_theme_constant_override("outline_size")
    message.remove_theme_color_override("font_shadow_color")
    message.remove_theme_constant_override("shadow_offset_x")
    message.remove_theme_constant_override("shadow_offset_y")

func _set_setting(value: Variant, setting_id: String) -> void:
    settings_config.set_value("settings", setting_id, value)
    _persist_settings()
    _apply_settings()

func _set_fullscreen(enabled: bool) -> void:
    settings_config.set_value("settings", "fullscreen", enabled)
    _persist_settings()
    _apply_fullscreen(enabled)

func _apply_fullscreen(enabled: bool) -> void:
    DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_WINDOWED)

func _persist_settings() -> bool:
    var error := settings_config.save(settings_path)
    if error != OK:
        settings_notice.text = "SETTINGS COULD NOT BE SAVED — CHANGES LAST ONLY UNTIL YOU EXIT."
        settings_notice.visible = true
        if not settings_save_warning_active:
            push_warning("Could not save settings to %s: %s" % [settings_path, error_string(error)])
        settings_save_warning_active = true
        return false
    settings_notice.text = ""
    settings_notice.visible = false
    settings_load_notice = ""
    settings_save_warning_active = false
    return true

func _open_settings_from_title() -> void:
    settings_return_to_title = true
    settings_return_focus = get_viewport().gui_get_focus_owner()
    _fade_in(settings_shade)
    title_shade.visible = false
    call_deferred("_focus_settings_first")

func _open_settings_from_pause() -> void:
    settings_return_to_title = false
    settings_return_focus = get_viewport().gui_get_focus_owner()
    _fade_in(settings_shade)
    _shade().visible = false
    call_deferred("_focus_settings_first")

func _focus_settings_first() -> void:
    if is_instance_valid(settings_shade):
        _focus_control(settings_shade.find_child("Setting_sensitivity", true, false) as Control)

func _focus_control(control: Control) -> void:
    if is_instance_valid(control) and control.is_visible_in_tree() and control.focus_mode != Control.FOCUS_NONE:
        control.grab_focus()

func _close_settings() -> void:
    settings_shade.visible = false
    if settings_return_to_title:
        _fade_in(title_shade)
    else:
        _fade_in(_shade())
    if is_instance_valid(settings_return_focus) and settings_return_focus.focus_mode != Control.FOCUS_NONE:
        call_deferred("_focus_control", settings_return_focus)
    elif settings_return_to_title:
        call_deferred("_focus_control", title_primary)
    else:
        call_deferred("_focus_control", pause_primary)
    settings_return_focus = null

func show_title_screen(has_save: bool) -> void:
    title_continue.disabled = not has_save
    title_continue.text = "CONTINUE JOURNEY" if has_save else "NO JOURNEY RECORDED"
    var gameplay_hud := game.get_node_or_null("HUD") as CanvasLayer
    if gameplay_hud != null:
        gameplay_hud.visible = false
    _fade_in(title_shade)
    _shade().visible = false
    get_tree().paused = true
    if is_instance_valid(game.get("player")):
        game.get("player").set_physics_process(false)
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    title_primary = title_continue if not title_continue.disabled else title_begin
    call_deferred("_focus_control", title_primary)

func hide_title_screen() -> void:
    title_shade.visible = false
    settings_shade.visible = false
    var gameplay_hud := game.get_node_or_null("HUD") as CanvasLayer
    if gameplay_hud != null:
        gameplay_hud.visible = true
    get_tree().paused = false
    if is_instance_valid(game.get("player")):
        game.get("player").set_physics_process(true)
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _begin_new_journey() -> void:
    hide_title_screen()
    game.call_deferred("start_new_journey")

func _continue_game() -> void:
    open_save_slots("load")

func _quit_game() -> void:
    get_tree().quit()

func _add_menu_button(parent: Container, caption: String, action: Callable) -> Button:
    var b := Button.new()
    b.text = caption
    b.custom_minimum_size = Vector2(0, 41 if compact_layout else 46)
    b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    b.focus_mode = Control.FOCUS_ALL
    b.alignment = HORIZONTAL_ALIGNMENT_LEFT
    apply_inscription_font(b, 12 if compact_layout else 13)
    b.pressed.connect(action)
    parent.add_child(b)
    return b

func _shade() -> Control:
    return get_node("PauseShade")

func toggle_pause() -> void:
    if is_open:
        _resume()
    else:
        is_open = true
        var expansion := game.get_node_or_null("V40OpenWorldExpansion") as Node
        if expansion != null and is_instance_valid(status_line):
            status_line.text = str(expansion.call("_current_region")).to_upper()
        _fade_in(_shade())
        get_tree().paused = true
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
        call_deferred("_focus_control", pause_primary)

func _input(event: InputEvent) -> void:
    if not key_remap_action.is_empty():
        if event.is_action_pressed("ui_cancel"):
            _finish_key_remap(KEY_ESCAPE)
            get_viewport().set_input_as_handled()
            return
        if event is InputEventKey and event.pressed and not event.echo:
            var key_event := event as InputEventKey
            var keycode := int(key_event.physical_keycode if key_event.physical_keycode != KEY_NONE else key_event.keycode)
            _finish_key_remap(keycode)
            get_viewport().set_input_as_handled()
            return
    if save_slots_shade != null and save_slots_shade.visible:
        if event.is_action_pressed("ui_cancel"):
            if save_slots_confirm != null and save_slots_confirm.get_parent().visible:
                _cancel_slot_overwrite()
            else:
                _close_save_slots()
            get_viewport().set_input_as_handled()
        return
    if help_shade != null and help_shade.visible:
        if event.is_action_pressed("ui_cancel"):
            _close_help()
            get_viewport().set_input_as_handled()
        return
    if settings_shade != null and settings_shade.visible:
        if event.is_action_pressed("ui_cancel"):
            _close_settings()
            get_viewport().set_input_as_handled()
        return
    if title_shade != null and title_shade.visible:
        return
    # The authoritative Field Chart owns View/M and closes itself while paused.
    # Keep RetroUI from changing pause state underneath that overlay.
    var field_map := game.get_node_or_null("WorldMap") as Node
    if field_map != null and bool(field_map.get("is_open")) and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
        return
    if is_open and event.is_action_pressed("ui_cancel"):
        _resume()
        get_viewport().set_input_as_handled()
        return
    if event.is_action_pressed("pause") and get_tree().paused:
        toggle_pause()
        get_viewport().set_input_as_handled()

func _resume() -> void:
    is_open = false
    _shade().visible = false
    get_tree().paused = false
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _save() -> void:
    open_save_slots("save")

func _load() -> void:
    open_save_slots("load")

func _journal() -> void:
    _resume()
    game.call_deferred("toggle_inventory")

func _toggle_text_scale() -> void:
    large_text_enabled = not large_text_enabled
    _apply_user_text_scale(self, 1.18 if large_text_enabled else 1.0)
    if is_instance_valid(text_scale_button):
        text_scale_button.text = "TEXT SCALE: LARGE" if large_text_enabled else "TEXT SCALE: STANDARD"

func _apply_user_text_scale(root: Node, scale_factor: float) -> void:
    for child in root.get_children():
        if child is Control:
            var control := child as Control
            if not control.has_meta("user_text_base_size"):
                control.set_meta("user_text_base_size", control.get_theme_font_size("font_size"))
            var base_size := int(control.get_meta("user_text_base_size"))
            control.add_theme_font_size_override("font_size", roundi(float(base_size) * scale_factor))
        _apply_user_text_scale(child, scale_factor)
