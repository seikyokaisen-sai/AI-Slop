extends CanvasLayer

const INK := Color(0.025, 0.030, 0.035, 0.96)
const PANEL := Color(0.075, 0.070, 0.060, 0.97)
const GOLD := Color(0.72, 0.55, 0.30)
const PARCHMENT := Color(0.90, 0.85, 0.72)
const MUTED := Color(0.63, 0.61, 0.55)
const HELP_PAGES := [
    {"id":"first_steps", "title":"FIRST STEPS", "body":"Move with W A S D and look with the mouse. Shift runs; Space jumps. Approach a person, marked object, or doorway and press E. The current story objective and its direction are shown on the HUD.\n\nMira's first request points you toward the village well. Listen to what people say: their testimony can change what Kael learns and who trusts him."},
    {"id":"combat", "title":"COMBAT", "body":"Left mouse attacks with your equipped weapon. F makes a heavy attack, R guards, and Q dodges. Right mouse casts your selected Aether art. Tab locks on to a nearby threat.\n\nRead enemy wind-ups, keep moving, and choose an opening. Weapons differ in reach, speed, and special effects."},
    {"id":"aether", "title":"AETHER ARTS", "body":"Right mouse casts the attuned spell. Press C to cycle through arts you have learned. Casting spends Aether; the HUD shows your reserve. Some arts deal damage, while others protect, heal, bind, or change how you move.\n\nNew spells enter the Field Manual when the story or exploration teaches them. Try an art when it is introduced to see its effect."},
    {"id":"growth", "title":"GROWTH & GEAR", "body":"Earn experience from story milestones, discoveries, and dangerous encounters. Leveling grants skill and attribute points. Open the Field Journal with I, then visit Skills or Character to review your growth.\n\nDifferent disciplines reward different weapons and tactics. Armor and relics add defenses or special effects; compare their descriptions before equipping them."},
    {"id":"exploration", "title":"EXPLORATION", "body":"M opens the regional chart. Marked doors lead into interiors; search rooms for records, supplies, and clues. The journal tracks discovered stories and lore in the Field Codex.\n\nH mounts or dismounts a nearby ride. Wildlife belongs to its biome, and tracks or unusual behavior can point toward a quest. New regions open as the story earns access to them."},
    {"id":"interface", "title":"JOURNAL & SAVING", "body":"I opens the Field Journal, with pages for character, equipment, supplies, quests, lore, skills, relics, bestiary, and milestones. Esc opens the pause menu. Use Save Game there or F5 for a quick save.\n\nTutorial cards are brief and contextual. Press F1 to dismiss one; return here through Help / Field Manual from the title or pause menu to read any lesson again."}
]
var game: Node
var pause_panel: PanelContainer
var status_line: Label
var is_open := false
var compact := false
var shared_theme: Theme
var display_font: SystemFont
var body_font: SystemFont
var inscription_font: SystemFont
var title_shade: ColorRect
var settings_shade: ColorRect
var help_shade: ColorRect
var help_body: Label
var help_page_title: Label
var title_status: Label
var title_continue: Button
var settings_return_to_title := false
var help_return_to_title := false
var settings_path := "user://ashen_crown_settings.cfg"
var settings_config := ConfigFile.new()
var loading_shade: ColorRect
var loading_caption: Label
var loading_base_caption := ""
var loading_clock := 0.0

func initialize(owner: Node) -> void:
    game = owner
    layer = 20
    process_mode = Node.PROCESS_MODE_ALWAYS
    _apply_global_theme()
    settings_config.load(settings_path)
    _build_pause_menu()
    _build_title_screen()
    _build_settings_screen()
    _build_help_screen()
    _build_loading_screen()
    _load_settings()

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
    panel.position = Vector2(-240, -92)
    panel.custom_minimum_size = Vector2(480, 184)
    loading_shade.add_child(panel)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 12)
    panel.add_child(column)
    var title := Label.new()
    title.text = "THE ASHEN CROWN"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_color_override("font_color", Color(0.91, 0.76, 0.49))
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

func hide_loading_screen() -> void:
    if loading_shade == null or not loading_shade.visible:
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
    theme.set_color("font_hover_color", "Button", Color(1.0, 0.91, 0.70))
    theme.set_color("font_pressed_color", "Button", GOLD)
    theme.set_font("font", "Button", body_font)
    theme.set_stylebox("normal", "Button", _button_style(false))
    theme.set_stylebox("hover", "Button", _button_style(true))
    theme.set_stylebox("pressed", "Button", _button_style(true, true))
    theme.set_stylebox("focus", "Button", _button_style(true))
    theme.set_stylebox("panel", "PanelContainer", _panel_style())
    get_tree().root.theme = theme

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
    s.border_color = Color(GOLD.r, GOLD.g, GOLD.b, 0.9)
    s.set_border_width_all(2)
    s.set_corner_radius_all(2)
    s.content_margin_left = 26
    s.content_margin_right = 26
    s.content_margin_top = 22
    s.content_margin_bottom = 22
    s.shadow_color = Color(0, 0, 0, 0.55)
    s.shadow_size = 12
    return s

func _button_style(hover: bool, pressed: bool = false) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = Color(0.25, 0.19, 0.12, 0.96) if pressed else (Color(0.20, 0.17, 0.12, 0.98) if hover else Color(0.11, 0.105, 0.09, 0.92))
    s.border_color = GOLD if hover or pressed else Color(0.34, 0.29, 0.21, 0.9)
    s.set_border_width_all(1)
    s.set_corner_radius_all(2)
    s.content_margin_left = 16
    s.content_margin_right = 16
    s.content_margin_top = 9
    s.content_margin_bottom = 9
    return s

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
    pause_panel.position = Vector2(-215, -300)
    pause_panel.custom_minimum_size = Vector2(430, 600)
    pause_panel.add_theme_stylebox_override("panel", _panel_style())
    shade.add_child(pause_panel)
    var col := VBoxContainer.new()
    col.add_theme_constant_override("separation", 10)
    pause_panel.add_child(col)
    var eyebrow := Label.new()
    eyebrow.text = "A CHRONICLE OF THE ASHEN ISLES"
    eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    eyebrow.add_theme_color_override("font_color", MUTED)
    eyebrow.add_theme_font_size_override("font_size", 11)
    apply_inscription_font(eyebrow)
    col.add_child(eyebrow)
    var title := Label.new()
    title.text = "THE ASHEN CROWN"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_color_override("font_color", Color(0.91, 0.76, 0.49))
    title.add_theme_font_size_override("font_size", 27)
    apply_display_font(title)
    col.add_child(title)
    var rule := HSeparator.new()
    col.add_child(rule)
    _add_menu_button(col, "RESUME", _resume)
    _add_menu_button(col, "SAVE GAME", _save)
    _add_menu_button(col, "LOAD GAME", _load)
    _add_menu_button(col, "FIELD JOURNAL / INVENTORY", _journal)
    _add_menu_button(col, "HELP / FIELD MANUAL", _open_help_from_pause)
    _add_menu_button(col, "SETTINGS / CALIBRATION", _open_settings_from_pause)
    _add_menu_button(col, "DISPLAY: CLASSIC  /  COMPACT", _toggle_compact)
    var spacer := Control.new()
    spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
    col.add_child(spacer)
    status_line = Label.new()
    status_line.text = "VALDRIS  ·  THE ASHEN VALE"
    status_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    status_line.add_theme_color_override("font_color", MUTED)
    status_line.add_theme_font_size_override("font_size", 11)
    apply_inscription_font(status_line)
    col.add_child(status_line)
    var footer := Label.new()
    footer.text = "ESC  —  RETURN TO THE WORLD"
    footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    footer.add_theme_color_override("font_color", GOLD)
    footer.add_theme_font_size_override("font_size", 12)
    apply_inscription_font(footer)
    col.add_child(footer)
    shade.visible = false

func _build_title_screen() -> void:
    title_shade = ColorRect.new()
    title_shade.name = "TitleShade"
    title_shade.color = Color(0.012, 0.016, 0.022, 0.97)
    title_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    title_shade.mouse_filter = Control.MOUSE_FILTER_STOP
    add_child(title_shade)
    var panel := PanelContainer.new()
    panel.set_anchors_preset(Control.PRESET_CENTER)
    panel.position = Vector2(-250, -285)
    panel.custom_minimum_size = Vector2(500, 570)
    title_shade.add_child(panel)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 12)
    panel.add_child(column)
    var eyebrow := Label.new()
    eyebrow.text = "A DARK FANTASY CHRONICLE"
    eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    eyebrow.add_theme_color_override("font_color", MUTED)
    eyebrow.add_theme_font_size_override("font_size", 12)
    apply_inscription_font(eyebrow)
    column.add_child(eyebrow)
    var title := Label.new()
    title.text = "THE ASHEN\nCROWN"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_color_override("font_color", Color(0.91, 0.76, 0.49))
    title.add_theme_font_size_override("font_size", 34)
    apply_display_font(title, 34)
    column.add_child(title)
    var premise := Label.new()
    premise.text = "THE CROWN REMEMBERS EVERY NAME\nEXCEPT THE ONES IT SPENT."
    premise.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    premise.add_theme_color_override("font_color", PARCHMENT)
    premise.add_theme_font_size_override("font_size", 14)
    column.add_child(premise)
    column.add_child(HSeparator.new())
    title_continue = Button.new()
    title_continue.text = "CONTINUE"
    title_continue.custom_minimum_size.y = 48
    title_continue.pressed.connect(_continue_game)
    column.add_child(title_continue)
    _add_menu_button(column, "BEGIN THE CHRONICLE", _begin_new_journey)
    _add_menu_button(column, "HELP / FIELD MANUAL", _open_help_from_title)
    _add_menu_button(column, "SETTINGS / CALIBRATION", _open_settings_from_title)
    _add_menu_button(column, "QUIT", _quit_game)
    title_status = Label.new()
    title_status.text = "A bell rings where no hand is raised."
    title_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    title_status.add_theme_color_override("font_color", MUTED)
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
    panel.position = Vector2(-300, -310)
    panel.custom_minimum_size = Vector2(600, 620)
    settings_shade.add_child(panel)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 8)
    panel.add_child(column)
    var title := Label.new()
    title.text = "SETTINGS  /  CALIBRATION"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_color_override("font_color", Color(0.91, 0.76, 0.49))
    title.add_theme_font_size_override("font_size", 24)
    apply_display_font(title)
    column.add_child(title)
    column.add_child(HSeparator.new())
    _add_slider(column, "LOOK SENSITIVITY", "sensitivity", 0.001, 0.008, 0.0005, 0.003)
    _add_slider(column, "CAMERA DISTANCE", "camera_distance", 3.0, 7.0, 0.1, 4.1)
    _add_slider(column, "CAMERA FIELD OF VIEW", "camera_fov", 58.0, 82.0, 1.0, 68.0)
    _add_slider(column, "MUSIC LEVEL", "music_volume", 0.0, 1.0, 0.02, 0.72)
    _add_slider(column, "SOUND EFFECTS LEVEL", "effects_volume", 0.0, 1.0, 0.02, 0.82)
    _add_slider(column, "SUBTITLE SIZE", "subtitle_size", 14.0, 28.0, 1.0, 18.0)
    var invert := CheckButton.new()
    invert.name = "InvertLookY"
    invert.text = "INVERT VERTICAL LOOK"
    invert.button_pressed = false
    invert.toggled.connect(_set_setting.bind("invert_y"))
    column.add_child(invert)
    var fullscreen := CheckButton.new()
    fullscreen.name = "Fullscreen"
    fullscreen.text = "FULLSCREEN"
    fullscreen.toggled.connect(_set_fullscreen)
    column.add_child(fullscreen)
    var back := Button.new()
    back.text = "BACK"
    back.custom_minimum_size.y = 44
    back.pressed.connect(_close_settings)
    column.add_child(back)
    settings_shade.visible = false

func _build_help_screen() -> void:
    help_shade = ColorRect.new()
    help_shade.name = "HelpShade"
    help_shade.color = Color(0.008, 0.010, 0.014, 0.96)
    help_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    help_shade.mouse_filter = Control.MOUSE_FILTER_STOP
    add_child(help_shade)
    var panel := PanelContainer.new()
    panel.set_anchors_preset(Control.PRESET_CENTER)
    panel.position = Vector2(-500, -320)
    panel.custom_minimum_size = Vector2(1000, 640)
    help_shade.add_child(panel)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 12)
    panel.add_child(column)
    var eyebrow := Label.new()
    eyebrow.text = "A TRAVELLER'S FIELD MANUAL"
    eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    eyebrow.add_theme_font_size_override("font_size", 11)
    eyebrow.add_theme_color_override("font_color", MUTED)
    apply_inscription_font(eyebrow)
    column.add_child(eyebrow)
    var title := Label.new()
    title.text = "HELP  /  LESSONS FROM THE ROAD"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 27)
    title.add_theme_color_override("font_color", Color(0.91, 0.76, 0.49))
    apply_display_font(title)
    column.add_child(title)
    column.add_child(HSeparator.new())
    var topics := HBoxContainer.new()
    topics.add_theme_constant_override("separation", 6)
    column.add_child(topics)
    for entry in HELP_PAGES:
        var topic_button := Button.new()
        topic_button.text = str(entry["title"])
        topic_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        topic_button.custom_minimum_size.y = 42
        topic_button.pressed.connect(_show_help_page.bind(str(entry["id"])))
        apply_inscription_font(topic_button, 10)
        topics.add_child(topic_button)
    help_page_title = Label.new()
    help_page_title.add_theme_font_size_override("font_size", 20)
    help_page_title.add_theme_color_override("font_color", GOLD)
    apply_display_font(help_page_title)
    column.add_child(help_page_title)
    var scroll := ScrollContainer.new()
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    column.add_child(scroll)
    help_body = Label.new()
    help_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    help_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    help_body.add_theme_font_size_override("font_size", 17)
    help_body.add_theme_color_override("font_color", PARCHMENT)
    scroll.add_child(help_body)
    var back := Button.new()
    back.text = "BACK TO THE CHRONICLE"
    back.custom_minimum_size.y = 44
    back.pressed.connect(_close_help)
    column.add_child(back)
    _show_help_page("first_steps")
    help_shade.visible = false

func _show_help_page(page_id: String) -> void:
    if not is_instance_valid(help_body):
        return
    for entry in HELP_PAGES:
        if str(entry["id"]) == page_id:
            help_page_title.text = str(entry["title"])
            help_body.text = str(entry["body"])
            return

func _open_help_from_title() -> void:
    help_return_to_title = true
    title_shade.visible = false
    help_shade.visible = true

func _open_help_from_pause() -> void:
    help_return_to_title = false
    _shade().visible = false
    help_shade.visible = true

func _close_help() -> void:
    help_shade.visible = false
    if help_return_to_title:
        title_shade.visible = true
    else:
        _shade().visible = true

func _add_slider(parent: VBoxContainer, caption: String, setting_id: String, minimum: float, maximum: float, step: float, default_value: float) -> void:
    var row := VBoxContainer.new()
    row.add_theme_constant_override("separation", 2)
    parent.add_child(row)
    var label := Label.new()
    label.text = caption
    label.add_theme_color_override("font_color", MUTED)
    label.add_theme_font_size_override("font_size", 11)
    apply_inscription_font(label)
    row.add_child(label)
    var slider := HSlider.new()
    slider.name = "Setting_" + setting_id
    slider.min_value = minimum
    slider.max_value = maximum
    slider.step = step
    slider.value = float(settings_config.get_value("settings", setting_id, default_value))
    slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    slider.value_changed.connect(_set_setting.bind(setting_id))
    row.add_child(slider)

func _load_settings() -> void:
    var invert := settings_shade.get_node_or_null("PanelContainer/VBoxContainer/InvertLookY") as CheckButton
    var fullscreen := settings_shade.get_node_or_null("PanelContainer/VBoxContainer/Fullscreen") as CheckButton
    if invert != null:
        invert.button_pressed = bool(settings_config.get_value("settings", "invert_y", false))
    if fullscreen != null:
        fullscreen.button_pressed = bool(settings_config.get_value("settings", "fullscreen", false))
        _set_fullscreen(fullscreen.button_pressed)
    _apply_settings()

func _apply_settings() -> void:
    if not is_instance_valid(game):
        return
    var player := game.get("player") as Node
    if player != null:
        player.set("camera_sensitivity", float(settings_config.get_value("settings", "sensitivity", 0.003)))
        player.set("camera_distance", float(settings_config.get_value("settings", "camera_distance", 4.1)))
        player.set("camera_fov", float(settings_config.get_value("settings", "camera_fov", 68.0)))
        player.set("inverted_look_y", bool(settings_config.get_value("settings", "invert_y", false)))
    game.call("set_audio_mix", float(settings_config.get_value("settings", "music_volume", 0.72)), float(settings_config.get_value("settings", "effects_volume", 0.82)))
    var subtitle_size := int(settings_config.get_value("settings", "subtitle_size", 18))
    game.set("subtitle_font_size", subtitle_size)
    var message := game.get("message") as Label
    if message != null:
        message.add_theme_font_size_override("font_size", subtitle_size)

func _set_setting(value: Variant, setting_id: String) -> void:
    settings_config.set_value("settings", setting_id, value)
    settings_config.save(settings_path)
    _apply_settings()

func _set_fullscreen(enabled: bool) -> void:
    settings_config.set_value("settings", "fullscreen", enabled)
    settings_config.save(settings_path)
    DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_WINDOWED)

func _open_settings_from_title() -> void:
    settings_return_to_title = true
    settings_shade.visible = true
    title_shade.visible = false

func _open_settings_from_pause() -> void:
    settings_return_to_title = false
    settings_shade.visible = true
    _shade().visible = false

func _close_settings() -> void:
    settings_shade.visible = false
    if settings_return_to_title:
        title_shade.visible = true
    else:
        _shade().visible = true

func show_title_screen(has_save: bool) -> void:
    title_continue.disabled = not has_save
    title_continue.text = "CONTINUE JOURNEY" if has_save else "NO JOURNEY RECORDED"
    title_shade.visible = true
    _shade().visible = false
    get_tree().paused = true
    if is_instance_valid(game.get("player")):
        game.get("player").set_physics_process(false)
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func hide_title_screen() -> void:
    title_shade.visible = false
    settings_shade.visible = false
    get_tree().paused = false
    if is_instance_valid(game.get("player")):
        game.get("player").set_physics_process(true)
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _begin_new_journey() -> void:
    hide_title_screen()
    game.call_deferred("start_new_journey")

func _continue_game() -> void:
    hide_title_screen()
    game.call_deferred("load_game")

func _quit_game() -> void:
    get_tree().quit()

func _add_menu_button(parent: VBoxContainer, caption: String, action: Callable) -> void:
    var b := Button.new()
    b.text = caption
    b.custom_minimum_size = Vector2(0, 43)
    b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    b.focus_mode = Control.FOCUS_ALL
    b.pressed.connect(action)
    parent.add_child(b)

func _shade() -> Control:
    return get_node("PauseShade")

func toggle_pause() -> void:
    if is_open:
        _resume()
    else:
        is_open = true
        _shade().visible = true
        get_tree().paused = true
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _input(event: InputEvent) -> void:
    if title_shade != null and title_shade.visible:
        return
    if settings_shade != null and settings_shade.visible:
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
    game.call_deferred("save_game")
    status_line.text = "GAME SAVED  ·  CHECKPOINT RECORDED"

func _load() -> void:
    _resume()
    game.call_deferred("load_game")

func _journal() -> void:
    _resume()
    game.call_deferred("toggle_inventory")

func _toggle_compact() -> void:
    compact = not compact
    shared_theme.default_font_size = 13 if compact else 15
    status_line.text = "TEXT SIZE: COMPACT" if compact else "TEXT SIZE: CLASSIC"
