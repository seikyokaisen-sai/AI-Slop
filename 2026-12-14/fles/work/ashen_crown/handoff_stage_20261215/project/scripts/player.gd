extends CharacterBody3D

const SPEED := 5.0
const SPRINT_SPEED := 8.0
const JUMP_VELOCITY := 4.8
const MAX_HEALTH := 100
const MAX_MANA := 60
const MAX_STAMINA := 100.0
var gravity := 18.0
var yaw := 0.0
var pitch := -0.12
var camera_sensitivity := 0.003
var health := MAX_HEALTH
var mana := MAX_MANA
var stamina := MAX_STAMINA
var dodge_timer := 0.0
var dodge_cooldown := 0.0
var dodge_direction := Vector3.ZERO
var health_potions := 2
var mana_vials := 1
var equipped_weapon := "Worn Sword"
var weapon_bonus := 0
var equipped_armor := "Traveler's Coat"
var armor_defense := 0
var attack_cooldown := 0.0
var heavy_attack_cooldown := 0.0
var guarding := false
var parry_timer := 0.0
var combo_step := 0
var combo_window := 0.0
var spell_cooldown := 0.0
var selected_spell := 0
var selected_spell_name := "Heartfire Bolt"
var archetype := "Vanguard"
var equipped_weapon_id := "worn_sword"
var equipped_weapon_type := "sword"
var skill_points := 0
var player_level := 1
var experience := 0
var attribute_points := 0
var inverted_look_y := false
var camera_distance := 4.1
var camera_fov := 68.0
var equipped_armor_id := "traveler_coat"
var equipped_relics: Array[String] = ["", ""]
var dynamic_gear_catalog: Dictionary = {}
var item_stacks: Dictionary = {}
var health_ward := 0
var health_ward_timer := 0.0
var passive_regen_clock := 0.0
const WEAPON_CATALOG := [
    {"id":"millwarden_blade", "name":"Millwarden Blade", "type":"sword", "class":"Vanguard", "bonus":1, "lore":"A working sword, kept sharp because the mill road never stayed quiet."},
    {"id":"veyron_heirloom", "name":"Veyron Heirloom", "type":"greatsword", "class":"Vanguard", "bonus":3, "lore":"Its edge was hidden beneath Valdris before the first purge."},
    {"id":"oath_forged_edge", "name":"Oath-forged Edge", "type":"sword", "class":"Vanguard", "bonus":3, "lore":"Orin reforged it from iron owed to the missing miners."},
    {"id":"cinderfall_maul", "name":"Cinderfall Maul", "type":"mace", "class":"Vanguard", "bonus":2, "lore":"A smelter hammer balanced for the hand that carries it."},
    {"id":"saltwarden_axe", "name":"Saltwarden Axe", "type":"axe", "class":"Vanguard", "bonus":2, "lore":"Its handle is polished by generations of coastal watchkeepers."},
    {"id":"kings_last_saber", "name":"The King's Last Saber", "type":"sword", "class":"Vanguard", "bonus":3, "lore":"A royal officer left it in the ash rather than obey one more sealed order."},
    {"id":"emberglass_staff", "name":"Emberglass Staff", "type":"staff", "class":"Spellweaver", "bonus":1, "lore":"Warm to the touch; cold at its center."},
    {"id":"elowens_branch", "name":"Elowen's Branch", "type":"staff", "class":"Spellweaver", "bonus":2, "lore":"A living branch given freely, and therefore safe to carry."},
    {"id":"starfall_scepter", "name":"Starfall Scepter", "type":"staff", "class":"Spellweaver", "bonus":3, "lore":"The observatory's missing star is set into its crown."},
    {"id":"bellmire_fork", "name":"Bell-Mire Tuning Fork", "type":"spear", "class":"Spellweaver", "bonus":1, "lore":"It rings only when someone speaks a drowned name."},
    {"id":"pale_oracle_staff", "name":"Pale Oracle Staff", "type":"staff", "class":"Spellweaver", "bonus":2, "lore":"A splinter from the Astronomer's broken halo."},
    {"id":"heartfire_focus", "name":"Heartfire Focus", "type":"staff", "class":"Spellweaver", "bonus":3, "lore":"A safer channel for a dangerous inheritance."},
    {"id":"greyfen_reedknife", "name":"Greyfen Reedknife", "type":"dagger", "class":"Wayfarer", "bonus":1, "lore":"Made for cutting reeds, rope and the occasional lie."},
    {"id":"gullwing_bow", "name":"Gullwing Bow", "type":"bow", "class":"Wayfarer", "bonus":2, "lore":"A coast bow built to hold steady in crosswinds."},
    {"id":"hunters_pike", "name":"Blackpine Hunter's Pike", "type":"spear", "class":"Wayfarer", "bonus":2, "lore":"The tracker who left it marked a trail home in the shaft."},
    {"id":"rootshade_shortbow", "name":"Rootshade Shortbow", "type":"bow", "class":"Wayfarer", "bonus":3, "lore":"Its dark wood came from a tree that grew around a watchman's name."},
    {"id":"tidehook_spear", "name":"Tidehook Spear", "type":"spear", "class":"Wayfarer", "bonus":3, "lore":"The hook is for catching nets. The point is for keeping people alive."},
    {"id":"sunmere_slingbow", "name":"Sunmere Slingbow", "type":"bow", "class":"Wayfarer", "bonus":1, "lore":"A farmer's clever answer to wolves and tax collectors."},
    {"id":"watchkeepers_spear", "name":"Watchkeeper's Spear", "type":"spear", "class":"Oathkeeper", "bonus":2, "lore":"Cael set the names of three sentries along its socket."},
    {"id":"rootbound_halberd", "name":"Rootbound Halberd", "type":"axe", "class":"Oathkeeper", "bonus":3, "lore":"The Root-Eater's antler was reforged only after the forest was asked."},
    {"id":"lantern_mace", "name":"Lantern Mace", "type":"mace", "class":"Oathkeeper", "bonus":1, "lore":"Its head holds a small amber light for the road home."},
    {"id":"salt_mothers_trident", "name":"Salt Mother's Trident", "type":"spear", "class":"Oathkeeper", "bonus":3, "lore":"Three prongs mark the three tides that sheltered the witnesses."},
    {"id":"ferryguard_cutlass", "name":"Ferryguard Cutlass", "type":"sword", "class":"Oathkeeper", "bonus":2, "lore":"A Greyfen ferryman carried it to keep the crossings open."},
    {"id":"causeway_glaive", "name":"Causeway Glaive", "type":"greatsword", "class":"Oathkeeper", "bonus":3, "lore":"Its broad blade bears the family marks hidden in the old causeway."},
    {"id":"ashwarden_falchion", "name":"Ashwarden Falchion", "type":"sword", "class":"Rune Knight", "bonus":2, "lore":"A ridge-forged blade whose maker left the runes unfinished for its bearer."},
    {"id":"deepbell_hammer", "name":"Deepbell Hammer", "type":"mace", "class":"Rune Knight", "bonus":3, "lore":"Its iron head rings with the name of every hand that shaped it."},
    {"id":"wardstone_pike", "name":"Wardstone Pike", "type":"spear", "class":"Rune Knight", "bonus":2, "lore":"The haft carries a small fragment of the first road-marker."},
    {"id":"crownless_greatblade", "name":"Crownless Greatblade", "type":"greatsword", "class":"Rune Knight", "bonus":4, "lore":"Vaelor's guard surrendered it after refusing the final order."},
    {"id":"mothglass_twinblade", "name":"Mothglass Twinblade", "type":"dagger", "class":"Veil Dancer", "bonus":2, "lore":"Two pale edges move like the wings of a marsh moth."},
    {"id":"quietstep_knife", "name":"Quietstep Knife", "type":"dagger", "class":"Veil Dancer", "bonus":3, "lore":"Made for a courier who crossed the palace without waking its guards."},
    {"id":"gullshadow_bow", "name":"Gullshadow Bow", "type":"bow", "class":"Veil Dancer", "bonus":3, "lore":"A dark-limbed bow that leaves no bright line across the dusk."},
    {"id":"mercy_hook", "name":"Mercy's Hook", "type":"spear", "class":"Veil Dancer", "bonus":2, "lore":"Its hook was made to pull a drowning person to shore."}
]
const SKILL_TREE := [
    {"id":"vanguard_heavy_hand", "name":"Heavy Hand", "class":"Vanguard", "desc":"Heavy attacks hit harder and stagger more reliably."},
    {"id":"vanguard_opening_guard", "name":"Opening Guard", "class":"Vanguard", "desc":"A perfect parry restores extra stamina."},
    {"id":"vanguard_follow_through", "name":"Follow Through", "class":"Vanguard", "desc":"The third light strike gains a larger damage bonus."},
    {"id":"spellweaver_deep_reserve", "name":"Deep Reserve", "class":"Spellweaver", "desc":"Aether capacity and regeneration improve."},
    {"id":"spellweaver_quick_incantation", "name":"Quick Incantation", "class":"Spellweaver", "desc":"Aether arts cost less to cast."},
    {"id":"spellweaver_focused_impact", "name":"Focused Impact", "class":"Spellweaver", "desc":"Heartfire spells deal increased damage."},
    {"id":"wayfarer_light_step", "name":"Light Step", "class":"Wayfarer", "desc":"Sprinting is faster and dodges recover sooner."},
    {"id":"wayfarer_longshot", "name":"Longshot", "class":"Wayfarer", "desc":"Bow shots reach farther and strike harder."},
    {"id":"wayfarer_fieldcraft", "name":"Fieldcraft", "class":"Wayfarer", "desc":"Health draughts restore more vitality."},
    {"id":"oathkeeper_steadfast", "name":"Steadfast", "class":"Oathkeeper", "desc":"Guarding absorbs more frontal damage."},
    {"id":"oathkeeper_riposte", "name":"Riposte", "class":"Oathkeeper", "desc":"Perfect parries briefly expose the attacker."},
    {"id":"oathkeeper_witness_ward", "name":"Witness Ward", "class":"Oathkeeper", "desc":"Restoration magic also strengthens stamina."},
    {"id":"runeknight_bastion_mark", "name":"Bastion Mark", "class":"Rune Knight", "desc":"A charged guard stores a little force and releases it in a short shockwave."},
    {"id":"runeknight_etching", "name":"Living Etching", "class":"Rune Knight", "desc":"Heavy attacks carve a brief wound that continues to trouble the target."},
    {"id":"runeknight_iron_breath", "name":"Iron Breath", "class":"Rune Knight", "desc":"Recover stamina faster after landing a heavy blow."},
    {"id":"veildancer_afterimage", "name":"Afterimage", "class":"Veil Dancer", "desc":"A perfect dodge leaves a false trail that disrupts nearby attackers."},
    {"id":"veildancer_open_vein", "name":"Open Vein", "class":"Veil Dancer", "desc":"The third strike in a chain applies a short bleed."},
    {"id":"veildancer_second_wind", "name":"Second Wind", "class":"Veil Dancer", "desc":"A defeated foe restores a small amount of stamina."}
]
const SPELLS := [
    {"name": "Heartfire Bolt", "cost": 16, "cooldown": 0.9, "unlock_flag": ""},
    {"name": "Winterbind", "cost": 12, "cooldown": 1.15, "unlock_flag": ""},
    {"name": "Heartward", "cost": 18, "cooldown": 2.0, "unlock_flag": ""},
    {"name": "Rootsnare", "cost": 20, "cooldown": 2.4, "unlock_flag": "spell_unlocked_rootsnare"},
    {"name": "Tidecall", "cost": 22, "cooldown": 3.6, "unlock_flag": "spell_unlocked_tidecall"},
    {"name": "Starfall", "cost": 28, "cooldown": 4.8, "unlock_flag": "spell_unlocked_starfall"},
    {"name": "Eightfold Chorus", "cost": 30, "cooldown": 7.0, "unlock_flag": "spell_unlocked_eightfold_chorus"},
    {"name": "Cinderwake", "cost": 23, "cooldown": 3.2, "unlock_flag": "spell_unlocked_cinderwake"},
    {"name": "Mirror Veil", "cost": 20, "cooldown": 5.0, "unlock_flag": "spell_unlocked_mirror_veil"},
    {"name": "Stonewake", "cost": 25, "cooldown": 4.2, "unlock_flag": "spell_unlocked_stonewake"},
    {"name": "Ashen Step", "cost": 18, "cooldown": 3.4, "unlock_flag": "spell_unlocked_ashen_step"},
    {"name": "Thread of Mercy", "cost": 26, "cooldown": 5.6, "unlock_flag": "spell_unlocked_thread_of_mercy"}
]
const ARMOR_CATALOG := [
    {"id":"traveler_coat", "name":"Traveler's Coat", "defense":0, "perk":"No defense. It is the coat Kael kept when the Crown removed his name."},
    {"id":"ashguard_mantle", "name":"Ashguard Mantle", "defense":1, "perk":"Ashfall reduces the first hit after a rest."},
    {"id":"reedweaver_mantle", "name":"Reedweaver Mantle", "defense":1, "perk":"Aether returns a little faster near water."},
    {"id":"watchkeepers_mantle", "name":"Watchkeeper's Mantle", "defense":2, "perk":"Perfect parries restore extra stamina."},
    {"id":"elowens_ward", "name":"Elowen's Ward", "defense":2, "perk":"Heartward restores a little more vitality."},
    {"id":"oath_forged_brigandine", "name":"Oath-Forged Brigandine", "defense":3, "perk":"Heavy attacks stagger more reliably."},
    {"id":"underfurnace_plate", "name":"Underfurnace Plate", "defense":3, "perk":"Burning effects last longer on nearby foes."},
    {"id":"rootbound_raiment", "name":"Rootbound Raiment", "defense":2, "perk":"Slowly restores health while out of combat."},
    {"id":"starless_archivist_coat", "name":"Starless Archivist Coat", "defense":2, "perk":"Aether arts cost slightly less."},
    {"id":"gullwatch_corsair_coat", "name":"Gullwatch Corsair Coat", "defense":2, "perk":"Dodges travel farther."},
    {"id":"sunmere_harvest_vest", "name":"Sunmere Harvest Vest", "defense":1, "perk":"Potions restore more vitality."},
    {"id":"saltmothers_scale", "name":"Salt Mother's Scale", "defense":3, "perk":"Knockback and interruption effects are stronger."},
    {"id":"vaelors_shard_mantle", "name":"Vaelor's Shard Mantle", "defense":4, "perk":"A dangerous royal ward stores a small part of spell damage."}
]
const MEMORY_RELICS := [
    {"id":"valdris_bell_thread", "name":"Bellkeeper's Thread", "perk":"Extends the perfect-parry window."},
    {"id":"greyfen_drowned_button", "name":"The Drowned Button", "perk":"Restores a little health when a marked enemy falls."},
    {"id":"cinderwatch_coal_eye", "name":"Coal-Eye Bead", "perk":"Heartfire and Cinderwake burn more brightly."},
    {"id":"blackpine_root_knot", "name":"Root-Knot Charm", "perk":"Slowly restores health outside combat."},
    {"id":"highcrown_glass_star", "name":"Glass Star", "perk":"Reduces the cost of Aether arts."},
    {"id":"westreach_salt_coin", "name":"Salt-Worn Coin", "perk":"Dodges briefly turn aside a strike."},
    {"id":"sunmere_seed_spool", "name":"Seed-Spool", "perk":"Potions restore a little extra health."},
    {"id":"southwatch_tide_knot", "name":"Tide-Knot", "perk":"Restoration also returns aether."}
]
const WEAPON_EFFECTS := {
    "veyron_heirloom":"royal_breaker", "oath_forged_edge":"iron_resolve", "cinderfall_maul":"stagger", "saltwarden_axe":"cleave", "kings_last_saber":"riposte",
    "emberglass_staff":"cinder", "elowens_branch":"mercy", "starfall_scepter":"starburst", "bellmire_fork":"interrupt", "pale_oracle_staff":"aether_return", "heartfire_focus":"heartfire",
    "greyfen_reedknife":"bleed", "gullwing_bow":"windshot", "hunters_pike":"snare", "rootshade_shortbow":"rootbind", "tidehook_spear":"tide_push", "sunmere_slingbow":"harvest",
    "watchkeepers_spear":"guard_restore", "rootbound_halberd":"rootburst", "lantern_mace":"lantern_heal", "salt_mothers_trident":"salt_surge", "ferryguard_cutlass":"ferry_guard", "causeway_glaive":"family_echo",
    "ashwarden_falchion":"rune_mark", "deepbell_hammer":"bell_stun", "wardstone_pike":"ward_return", "crownless_greatblade":"crown_breaker", "mothglass_twinblade":"mothstep", "quietstep_knife":"quiet_crit", "gullshadow_bow":"shadowshot", "mercy_hook":"pull_and_mend"
}
const GEAR_AFFIXES := [
    {"id":"emberbound", "name":"Emberbound", "bonus":1, "effect":"cinder", "lore":"A hairline warmth marks the metal; it burns only when a name is spoken."},
    {"id":"floodmarked", "name":"Floodmarked", "bonus":1, "effect":"tide_push", "lore":"The salt in its grain remembers a tide that never reached shore."},
    {"id":"rootsong", "name":"Rootsung", "bonus":1, "effect":"rootbind", "lore":"A living thread crosses the surface without splitting the material."},
    {"id":"staretched", "name":"Star-Etched", "bonus":2, "effect":"starburst", "lore":"Its marks align with a constellation missing from the royal charts."},
    {"id":"oathkept", "name":"Oathkept", "bonus":1, "effect":"interrupt", "lore":"The maker left a place for the bearer's promise, not a crest."},
    {"id":"namewoven", "name":"Name-Woven", "bonus":1, "effect":"mercy", "lore":"A recovered name is worked into the binding in tiny, careful letters."},
    {"id":"veilkissed", "name":"Veil-Kissed", "bonus":2, "effect":"mothstep", "lore":"Its outline seems to soften when seen at the edge of the eye."},
    {"id":"ashenwake", "name":"Ashenwake", "bonus":2, "effect":"bleed", "lore":"Ash gathered around it after the furnace went dark; nobody swept it away."}
]
var mana_regen_timer := 0.0
var invulnerability_timer := 0.0
var pause_layer: CanvasLayer
var spawn_position := Vector3(0, 0.08, 15)
var sword_rig: Node3D
var player_visual: MeshInstance3D
var sfx_player: AudioStreamPlayer
var parry_sfx_player: AudioStreamPlayer
var view_animation_clock := 0.0
var is_mounted := false
var is_gliding_mount := false
var glide_charge := 100.0
var locked_target: Node3D
var lock_marker: MeshInstance3D
var lock_scan_timer := 0.0

@onready var pivot: Node3D = get_node_or_null("CameraPivot") as Node3D

func _unhandled_input(event):
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        yaw -= event.relative.x * camera_sensitivity
        var look_sign := -1.0 if inverted_look_y else 1.0
        pitch = clamp(pitch - event.relative.y * camera_sensitivity * look_sign * 0.833333, -0.7, 0.35)
        rotation.y = yaw
        if is_instance_valid(pivot):
            pivot.rotation.x = pitch
    if event.is_action_pressed("lock_on") and not get_tree().paused:
        _toggle_lock_on()
        get_viewport().set_input_as_handled()
        return
    if event.is_action_pressed("cycle_spell") and not get_tree().paused:
        var next_spell := selected_spell
        for _step in range(SPELLS.size()):
            next_spell = (next_spell + 1) % SPELLS.size()
            if _is_spell_unlocked(next_spell):
                break
        selected_spell = next_spell
        selected_spell_name = str(SPELLS[selected_spell]["name"])
        var spell_world = get_tree().current_scene
        if is_instance_valid(spell_world):
            spell_world.call("_update_hud")
            spell_world.call("show_message", "Attunement: " + str(SPELLS[selected_spell]["name"]))
        get_viewport().set_input_as_handled()
        return
    if event.is_action_pressed("cycle_weapon") and not get_tree().paused:
        cycle_weapon()
        get_viewport().set_input_as_handled()
        return
    if event.is_action_pressed("cycle_relic_one") and not get_tree().paused:
        cycle_relic(0)
        get_viewport().set_input_as_handled()
        return
    if event.is_action_pressed("cycle_relic_two") and not get_tree().paused:
        cycle_relic(1)
        get_viewport().set_input_as_handled()
        return
    if event.is_action_pressed("inventory") and not get_tree().paused:
        get_tree().current_scene.toggle_inventory()
        get_viewport().set_input_as_handled()
        return
    if event.is_action_pressed("pause"):
        var world = get_tree().current_scene
        if is_instance_valid(world) and world.get("inventory_panel") != null and world.inventory_panel.visible:
            world.toggle_inventory()
        elif is_instance_valid(world) and is_instance_valid(world.get("retro_ui")):
            world.retro_ui.call("toggle_pause")
        else:
            if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
                Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
                get_tree().paused = true
                _pause_panel()
            else:
                get_tree().paused = false
                Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
                if is_instance_valid(pause_layer):
                    pause_layer.queue_free()
                pause_layer = null
        get_viewport().set_input_as_handled()
        return
    if event.is_action_pressed("save_game") and not get_tree().paused:
        get_tree().current_scene.save_game()
    if event.is_action_pressed("load_game") and not get_tree().paused:
        get_tree().current_scene.load_game()

func _ready():
    # Resolve defensively as well as through @onready. The world builder now
    # creates this node before adding Player to the active scene tree.
    if not is_instance_valid(pivot):
        pivot = get_node_or_null("CameraPivot") as Node3D
    _build_dynamic_gear_catalog()
    var starter_flags := _world_flags()
    if not starter_flags.has("owned_armor_traveler_coat"):
        starter_flags.append("owned_armor_traveler_coat")
    _update_armor_visual()
    # v83 traversal tuning: keep the early-2000s responsive movement while
    # making the island's long ridges and rolling slopes reliably walkable.
    motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
    floor_max_angle = deg_to_rad(50.0)
    floor_snap_length = 0.62
    floor_constant_speed = true
    floor_stop_on_slope = true
    floor_block_on_wall = true
    safe_margin = 0.035
    max_slides = 8
    _build_sword_visual()
    sfx_player = AudioStreamPlayer.new()
    sfx_player.name = "CombatSFX"
    sfx_player.volume_db = -8.0
    sfx_player.stream = load("res://audio/sword_swing.wav")
    add_child(sfx_player)
    parry_sfx_player = AudioStreamPlayer.new()
    parry_sfx_player.name = "ParrySFX"
    parry_sfx_player.volume_db = -5.0
    parry_sfx_player.stream = load("res://audio/parry_clang.wav")
    add_child(parry_sfx_player)

func _process(delta: float) -> void:
    if get_tree().paused:
        return
    view_animation_clock += delta
    var planar_speed := Vector2(velocity.x, velocity.z).length()
    var moving := planar_speed > 0.35
    var bob := sin(view_animation_clock * 10.0) * 0.018 if moving else sin(view_animation_clock * 1.4) * 0.006
    if is_instance_valid(pivot):
        pivot.position.y = lerpf(pivot.position.y, 1.58 + absf(bob), minf(1.0, delta * 8.0))
        var camera := pivot.find_child("Camera3D", true, false) as Camera3D
        if camera != null:
            camera.fov = lerpf(camera.fov, camera_fov + (4.0 if planar_speed > 6.5 else 0.0), minf(1.0, delta * 3.5))
        var camera_arm := pivot.find_child("CameraSpringArm", true, false) as SpringArm3D
        if camera_arm != null:
            camera_arm.spring_length = lerpf(camera_arm.spring_length, camera_distance, minf(1.0, delta * 5.0))
    if is_instance_valid(lock_marker):
        var marker_pulse := 1.0 + sin(view_animation_clock * 5.0) * 0.07
        lock_marker.scale = Vector3.ONE * marker_pulse
    if is_instance_valid(sword_rig) and attack_cooldown <= 0.0:
        var sway := sin(view_animation_clock * (8.0 if moving else 1.8))
        sword_rig.position.y = lerpf(sword_rig.position.y, -1.10 + (sway * 0.012 if moving else 0.0), minf(1.0, delta * 7.0))
        sword_rig.rotation_degrees.z = lerpf(sword_rig.rotation_degrees.z, -8.0 + sway * (2.4 if moving else 0.8), minf(1.0, delta * 7.0))

func _build_sword_visual():
    if is_instance_valid(sword_rig):
        sword_rig.queue_free()
    sword_rig = Node3D.new()
    sword_rig.name = "WeaponRig"
    # Mount the weapon to the articulated right-hand pivot so sword swings,
    # casts and hit reactions move the weapon with the character instead of
    # leaving it floating beside the torso.
    sword_rig.position = Vector3(0.0, -1.10, -0.16)
    sword_rig.rotation_degrees = Vector3(8, 0, -8)
    # The articulated rig reparents the arm under RigSkeleton. Mount the weapon
    # to the actual hand attachment first; the old KaelModel/ArmRight path no
    # longer exists after rig construction and silently fell back to the body.
    var hand_mount := get_node_or_null("KaelModel/RigSkeleton/Attach_HandRight/HandPivot_Right") as Node3D
    if hand_mount == null:
        hand_mount = get_node_or_null("KaelModel/RigSkeleton/Attach_ArmRight/ArmRight") as Node3D
    if hand_mount != null:
        hand_mount.add_child(sword_rig)
        sword_rig.position = Vector3(0.0, -0.035, -0.12)
    else:
        # Keep the weapon visible if a future character variant omits the rig.
        add_child(sword_rig)
        sword_rig.position = Vector3(0.42, 1.05, -0.28)
    var grip_mat := StandardMaterial3D.new()
    grip_mat.albedo_color = Color(0.20, 0.11, 0.07)
    var iron := StandardMaterial3D.new()
    iron.albedo_color = Color(0.66, 0.70, 0.72) if weapon_bonus < 2 else Color(0.78, 0.68, 0.43)
    iron.metallic = 0.62
    iron.roughness = 0.30
    var accent := StandardMaterial3D.new()
    accent.albedo_color = Color(0.18, 0.48, 0.58) if archetype == "Spellweaver" else (Color(0.42, 0.54, 0.30) if archetype == "Wayfarer" else (Color(0.68, 0.22, 0.15) if archetype == "Vanguard" else Color(0.70, 0.55, 0.28)))
    accent.emission_enabled = equipped_weapon_type == "staff"
    accent.emission = accent.albedo_color * 0.24
    _weapon_piece("WeaponGrip", BoxMesh.new(), Vector3(0.12,0.26,0.10), Vector3(0,0.04,0), grip_mat)
    match equipped_weapon_type:
        "bow":
            _weapon_piece("BowLimbUpper", CylinderMesh.new(), Vector3(0.055,0.62,0.055), Vector3(0,0.67,0), accent, Vector3(0,0,0.34))
            _weapon_piece("BowLimbLower", CylinderMesh.new(), Vector3(0.055,0.62,0.055), Vector3(0,0.67,0), accent, Vector3(0,0,-0.34))
            _weapon_piece("BowString", BoxMesh.new(), Vector3(0.025,1.16,0.025), Vector3(0,0.67,0.02), iron)
            _weapon_piece("BowGrip", BoxMesh.new(), Vector3(0.13,0.28,0.12), Vector3(0,0.04,0), grip_mat)
        "spear":
            var shaft := CylinderMesh.new()
            shaft.top_radius = 0.045
            shaft.bottom_radius = 0.07
            shaft.height = 1.42
            _weapon_piece("SpearShaft", shaft, Vector3.ONE, Vector3(0,0.65,0), grip_mat)
            var spearhead := PrismMesh.new()
            _weapon_piece("Spearhead", spearhead, Vector3(0.28,0.50,0.12), Vector3(0,1.47,0), iron)
        "staff":
            var staff := CylinderMesh.new()
            staff.top_radius = 0.055
            staff.bottom_radius = 0.085
            staff.height = 1.55
            _weapon_piece("AetherStaff", staff, Vector3.ONE, Vector3(0,0.64,0), grip_mat)
            var focus := SphereMesh.new()
            focus.radius = 0.22
            focus.height = 0.38
            _weapon_piece("StaffFocus", focus, Vector3.ONE, Vector3(0,1.48,0), accent)
        "axe", "mace":
            var haft := CylinderMesh.new()
            haft.top_radius = 0.045
            haft.bottom_radius = 0.065
            haft.height = 1.15
            _weapon_piece("AxeHaft", haft, Vector3.ONE, Vector3(0,0.52,0), grip_mat)
            if equipped_weapon_type == "axe":
                var axe_head := PrismMesh.new()
                _weapon_piece("AxeHead", axe_head, Vector3(0.48,0.56,0.16), Vector3(0.17,1.05,0), iron, Vector3(0,0,deg_to_rad(90)))
            else:
                var mace_head := SphereMesh.new()
                mace_head.radius = 0.24
                mace_head.height = 0.42
                _weapon_piece("MaceHead", mace_head, Vector3.ONE, Vector3(0,1.13,0), iron)
        "greatsword":
            var broad_blade := PrismMesh.new()
            _weapon_piece("Greatblade", broad_blade, Vector3(0.38,0.92,0.09), Vector3(0,0.68,0), iron)
            _weapon_piece("GreatGuard", BoxMesh.new(), Vector3(0.55,0.09,0.12), Vector3(0,0.20,0), accent)
        "dagger":
            _weapon_piece("ReedDagger", PrismMesh.new(), Vector3(0.18,0.52,0.07), Vector3(0,0.40,0), iron)
            _weapon_piece("DaggerGuard", BoxMesh.new(), Vector3(0.32,0.08,0.12), Vector3(0,0.12,0), accent)
        _:
            _weapon_piece("SwordBlade", PrismMesh.new(), Vector3(0.22,0.84,0.07), Vector3(0,0.54,0), iron)
            _weapon_piece("SwordGuard", BoxMesh.new(), Vector3(0.38,0.08,0.12), Vector3(0,0.12,0), accent)

func _weapon_piece(piece_name: String, mesh: Mesh, dimensions: Vector3, at: Vector3, material: Material, rotation_value: Vector3 = Vector3.ZERO) -> MeshInstance3D:
    if mesh is BoxMesh:
        var box := mesh as BoxMesh
        box.size = dimensions
    elif mesh is PrismMesh:
        var prism := mesh as PrismMesh
        prism.size = dimensions
    elif mesh is CylinderMesh:
        var cylinder := mesh as CylinderMesh
        cylinder.top_radius = dimensions.x * 0.5
        cylinder.bottom_radius = dimensions.x * 0.5
        cylinder.height = dimensions.y
    var part := MeshInstance3D.new()
    part.name = piece_name
    part.mesh = mesh
    part.position = at
    part.rotation = rotation_value
    part.material_override = material
    sword_rig.add_child(part)
    return part

func get_weapon_catalog() -> Array:
    return WEAPON_CATALOG.duplicate(true)

func get_skill_tree() -> Array:
    return SKILL_TREE.duplicate(true)

func get_armor_catalog() -> Array:
    return ARMOR_CATALOG.duplicate(true)

func get_relic_catalog() -> Array:
    return MEMORY_RELICS.duplicate(true)

func get_armor_info(armor_id: String) -> Dictionary:
    for piece in ARMOR_CATALOG:
        if str(piece["id"]) == armor_id:
            return piece.duplicate(true)
    return dynamic_gear_catalog.get(armor_id, {}).duplicate(true)

func unlock_armor(armor_id: String, auto_equip: bool = false) -> void:
    var info := get_armor_info(armor_id)
    if info.is_empty():
        return
    var flags := _world_flags()
    var flag := "owned_armor_" + armor_id
    if not flags.has(flag):
        flags.append(flag)
        var world := get_tree().current_scene
        if is_instance_valid(world):
            world.call("show_message", "ARMOR DISCOVERED — " + str(info.get("name", armor_id)))
            world.call("_record_quest_event", "Armor discovered: " + str(info.get("name", armor_id)))
    if auto_equip:
        equip_armor(armor_id)

func equip_armor(armor_id: String) -> bool:
    var info := get_armor_info(armor_id)
    if info.is_empty():
        return false
    var flags := _world_flags()
    var owned_flag := "owned_armor_" + armor_id
    if not flags.has(owned_flag):
        flags.append(owned_flag)
    equipped_armor_id = armor_id
    equipped_armor = str(info.get("name", "Traveler's Coat"))
    armor_defense = clampi(int(info.get("defense", 0)), 0, 4)
    _update_armor_visual()
    var world := get_tree().current_scene
    if is_instance_valid(world):
        world.call("_update_hud")
        world.call("save_progress_silent")
    return true

func _update_armor_visual() -> void:
    var model := get_node_or_null("KaelModel") as Node3D
    if model == null:
        return
    var palette := {
        "traveler_coat":Color(0.16,0.17,0.19), "ashguard_mantle":Color(0.105,0.13,0.20), "reedweaver_mantle":Color(0.17,0.25,0.22),
        "watchkeepers_mantle":Color(0.19,0.24,0.31), "elowens_ward":Color(0.31,0.22,0.32),
        "oath_forged_brigandine":Color(0.33,0.22,0.13), "underfurnace_plate":Color(0.25,0.13,0.10),
        "rootbound_raiment":Color(0.16,0.25,0.15), "starless_archivist_coat":Color(0.12,0.18,0.26),
        "gullwatch_corsair_coat":Color(0.22,0.25,0.24), "sunmere_harvest_vest":Color(0.39,0.28,0.14),
        "saltmothers_scale":Color(0.28,0.34,0.37), "vaelors_shard_mantle":Color(0.32,0.12,0.22)
    }
    var tint: Color = palette.get(equipped_armor_id, Color(0.14,0.16,0.20))
    for part_name in ["Torso", "ChestHarness", "ShoulderCloth"]:
        var part := model.find_child(part_name, true, false) as MeshInstance3D
        if part != null:
            var material := part.material_override as StandardMaterial3D
            if material != null:
                var adjusted := material.duplicate() as StandardMaterial3D
                adjusted.albedo_color = tint if part_name == "Torso" else tint.lightened(0.10)
                part.material_override = adjusted

func equip_relic(slot_index: int, relic_id: String) -> bool:
    if slot_index < 0 or slot_index >= equipped_relics.size():
        return false
    var available := get_owned_relic_ids()
    if not relic_id.is_empty() and not available.has(relic_id):
        return false
    equipped_relics[slot_index] = relic_id
    var world := get_tree().current_scene
    if is_instance_valid(world):
        world.call("show_message", "Memory relic %s: %s" % [slot_index + 1, str(get_relic_info(relic_id).get("name", "empty"))])
        world.call("save_progress_silent")
        world.call("_update_hud")
    return true

func get_relic_info(relic_id: String) -> Dictionary:
    for relic in MEMORY_RELICS:
        if str(relic["id"]) == relic_id:
            return relic.duplicate(true)
    return dynamic_gear_catalog.get(relic_id, {}).duplicate(true)

func get_owned_relic_ids() -> Array[String]:
    var result: Array[String] = []
    var flags := _world_flags()
    for relic in MEMORY_RELICS:
        var relic_id := str(relic["id"])
        if flags.has("owned_relic_" + relic_id):
            result.append(relic_id)
    for item_id in dynamic_gear_catalog.keys():
        var item: Dictionary = dynamic_gear_catalog[item_id]
        if str(item.get("category", "")) == "accessory" and flags.has("owned_relic_" + str(item_id)):
            result.append(str(item_id))
    return result

func cycle_relic(slot_index: int) -> void:
    var owned := get_owned_relic_ids()
    if owned.is_empty():
        return
    var current := equipped_relics[slot_index]
    var index := owned.find(current)
    equipped_relics[slot_index] = owned[(index + 1) % owned.size()]
    var world := get_tree().current_scene
    if is_instance_valid(world):
        world.call("show_message", "Equipped memory relic: " + str(get_relic_info(equipped_relics[slot_index]).get("name", "")))
        world.call("save_progress_silent")

func _has_relic(relic_id: String) -> bool:
    return equipped_relics.has(relic_id)

func _build_dynamic_gear_catalog() -> void:
    dynamic_gear_catalog.clear()
    for base in WEAPON_CATALOG:
        for affix in GEAR_AFFIXES:
            var weapon_id := "weapon_%s_%s" % [str(base["id"]), str(affix["id"])]
            dynamic_gear_catalog[weapon_id] = {
                "id":weapon_id, "name":str(affix["name"]) + " " + str(base["name"]), "category":"weapon",
                "type":str(base["type"]), "class":str(base["class"]), "bonus":mini(5, int(base["bonus"]) + int(affix["bonus"])),
                "effect":str(affix["effect"]), "rarity":"Relic" if int(affix["bonus"]) >= 2 else "Fine",
                "lore":str(base["lore"]) + " " + str(affix["lore"])
            }
    for base in ARMOR_CATALOG:
        for affix in GEAR_AFFIXES:
            var armor_id := "armor_%s_%s" % [str(base["id"]), str(affix["id"])]
            dynamic_gear_catalog[armor_id] = {
                "id":armor_id, "name":str(affix["name"]) + " " + str(base["name"]), "category":"armor",
                "defense":mini(4, int(base["defense"]) + (1 if int(affix["bonus"]) >= 2 else 0)),
                "effect":str(affix["effect"]), "rarity":"Relic" if int(affix["bonus"]) >= 2 else "Fine",
                "perk":str(base["perk"]) + " " + str(affix["lore"])
            }
    for base in MEMORY_RELICS:
        for affix in GEAR_AFFIXES:
            var relic_id := "relic_%s_%s" % [str(base["id"]), str(affix["id"])]
            dynamic_gear_catalog[relic_id] = {
                "id":relic_id, "name":str(affix["name"]) + " " + str(base["name"]), "category":"accessory",
                "effect":str(affix["effect"]), "rarity":"Relic", "perk":str(base["perk"]) + " " + str(affix["lore"])
            }
    var consumables := [
        ["valdris_honeycake","Honeycake of Valdris","consumable","Restores 20 health and 8 stamina.","heal_small"],
        ["emberleaf_tonic","Emberleaf Tonic","consumable","Restores 22 aether; warms the throat for one minute.","mana_small"],
        ["fen_mint_broth","Fen-Mint Broth","consumable","Restores 30 health and briefly steadies the hands.","heal_medium"],
        ["coalheart_draught","Coalheart Draught","consumable","Restores 32 aether. Do not drink it near the furnace vents.","mana_large"],
        ["saltroad_jerky","Saltroad Jerky","consumable","Restores 18 health and 18 stamina.","heal_small"],
        ["nightwatch_tea","Nightwatch Tea","consumable","Restores 12 aether and lengthens the next parry window.","mana_small"],
        ["winterpear_preserve","Winterpear Preserve","consumable","Restores 26 health and resists the next frost hit.","heal_medium"],
        ["sunmere_saffron_cake","Saffron Harvest Cake","consumable","Restores 35 health; made for the first table after winter.","heal_medium"],
        ["gullwatch_smoked_eel","Gullwatch Smoked Eel","consumable","Restores 24 stamina and 10 health.","stamina"],
        ["blackpine_barktea","Blackpine Bark Tea","consumable","Restores 18 aether and quiets hostile attention briefly.","mana_small"],
        ["bellkeepers_salve","Bellkeeper's Salve","consumable","Restores 40 health. The scent recalls a warm kitchen.","heal_large"],
        ["tideglass_vial","Tideglass Vial","consumable","Restores 28 aether and 12 stamina.","mana_large"],
        ["ashen_waybread","Ashen Waybread","consumable","Restores 16 health, 16 stamina and 8 aether.","balanced"],
        ["mothmilk_cordial","Mothmilk Cordial","consumable","Restores 20 health and briefly reduces incoming damage.","heal_small"],
        ["starfall_bitter","Starfall Bitter","consumable","Restores 35 aether; its aftertaste is a clear winter sky.","mana_large"],
        ["mothers_saltbroth","Mother's Saltbroth","consumable","Restores 28 health and prevents one interruption.","heal_medium"]
    ]
    for item in consumables:
        dynamic_gear_catalog[str(item[0])] = {"id":str(item[0]), "name":str(item[1]), "category":str(item[2]), "description":str(item[3]), "effect":str(item[4]), "rarity":"Common"}
    var material_names := [
        "Mireglass Shard", "Cinderheart Ore", "Blackpine Resin", "Starless Silver", "Gull King's Brass", "Sunmere Saffron", "Southwatch Salt Crystal",
        "Valdris Bell Wire", "Drowned Ledger Pulp", "Root-Eater Bark", "Kiln Warden Slag", "Astronomer's Lens", "Tideworn Pearl", "Hush-Coast Flint",
        "Mothwing Silk", "Old Veyron Wax", "Frostspine Quartz", "Ferry Rope Fiber", "Ashen Iron Sand", "Hollowborn Glass", "Lighthouse Oilcake",
        "Rain-Black Cedar", "Crownscar Amber", "Silt Cathedral Clay", "Warden's Cinder", "Tallow Thread", "Harvest Goldleaf", "Uncounted Seed"
    ]
    for index in range(material_names.size()):
        var material_id := "material_%02d" % index
        var material_name := str(material_names[index])
        dynamic_gear_catalog[material_id] = {"id":material_id, "name":material_name, "category":"material", "rarity":"Common" if index % 4 != 0 else "Uncommon", "description":"A region-specific material used by smiths, herbalists and keepers of old craft.", "lore":"Its value comes from where it was found and who remembers using it."}
    var keepsakes := [
        "Bram's Broken Bell Clapper", "Mira's Red Thread", "Tomas's Mill Token", "Nessa's Kitchen Spoon", "Elowen's First Ward",
        "Cael's Watchman Button", "Sable's Split Arrow", "Lysa's Water-Stained Bookmark", "Orin's Shift Chit", "Hesta's Coal Doll",
        "Dain's Harbor Pebble", "Pella's Pressed Fern", "Aldric's Blunted Practice Point", "Rook's Sealed Census Stamp", "Marden's Child-Sized Glove",
        "The Ninth Empty Place", "A Salt Mother's Prayer Strip", "The Ferryman's Last Fare", "A Star Chart with One Hole", "A Harvest King's Wooden Comb",
        "The Bell-Mire Bride's Veil Pin", "A Root Choir Seedpod", "A Gullwatch Deck Button", "A Small Brass Door Key", "A Nameless Grave Ribbon",
        "A Page from the First Winter", "A Bowl with Two Names", "A Candle Stub from the Archive", "The Last Ferry Manifest", "A Child's Paper Gull",
        "A Miner’s Unpaid Mark", "A Watch Bell's Quiet Tongue", "The Crownless Diadem Shard", "A Moth Folded from Linen", "A Map of a Road That Moved",
        "A Letter Never Sent"
    ]
    for index in range(keepsakes.size()):
        var keepsake_id := "keepsake_%02d" % index
        dynamic_gear_catalog[keepsake_id] = {"id":keepsake_id, "name":str(keepsakes[index]), "category":"keepsake", "rarity":"Story", "description":"A small object carried through the old years. It has no price at a market; its place is in the Chronicle.", "lore":"The object outlasted an official record. Someone chose to keep it."}

func get_item_record(item_id: String) -> Dictionary:
    if dynamic_gear_catalog.has(item_id):
        return (dynamic_gear_catalog[item_id] as Dictionary).duplicate(true)
    for catalog in [WEAPON_CATALOG, ARMOR_CATALOG, MEMORY_RELICS]:
        for item in catalog:
            if str(item.get("id", "")) == item_id:
                var record: Dictionary = item.duplicate(true)
                if catalog == WEAPON_CATALOG:
                    record["category"] = "weapon"
                elif catalog == ARMOR_CATALOG:
                    record["category"] = "armor"
                else:
                    record["category"] = "accessory"
                return record
    if item_id == "worn_sword":
        return get_weapon_info(item_id)
    return {}

func get_item_catalog() -> Array:
    var result: Array = []
    for item in dynamic_gear_catalog.values():
        result.append(item.duplicate(true))
    return result

func get_catalog_size() -> int:
    return dynamic_gear_catalog.size() + WEAPON_CATALOG.size() + ARMOR_CATALOG.size() + MEMORY_RELICS.size() + 1

func get_max_health() -> int:
    return 100 + floori(float(maxi(0, player_level - 1)) / 5.0) * 5

func get_max_mana() -> int:
    return 60 + floori(float(maxi(0, player_level - 1)) / 5.0) * 4

func get_xp_to_next() -> int:
    if player_level >= 40:
        return 0
    return 100 + player_level * 52 + player_level * player_level * 2

func grant_experience(amount: int, source: String = "") -> void:
    if amount <= 0 or player_level >= 40:
        return
    var before_level := player_level
    experience += amount
    while player_level < 40 and experience >= get_xp_to_next():
        experience -= get_xp_to_next()
        player_level += 1
        skill_points += 1
        health = get_max_health()
        mana = get_max_mana()
        stamina = MAX_STAMINA
        if player_level % 5 == 0:
            attribute_points += 1
    if player_level != before_level:
        var world := get_tree().current_scene
        if is_instance_valid(world):
            world.call("play_world_sfx", "level_up")
            world.call("show_message", "LEVEL %02d — a new skill point and full breath return to you." % player_level)
            world.call("_record_quest_event", "Reached level %d%s." % [player_level, (" after " + source) if source != "" else ""])
            world.call("unlock_achievement", "first_level")
            world.call("save_progress_silent")
    var current_world := get_tree().current_scene
    if is_instance_valid(current_world):
        current_world.call("_update_hud")

func spend_attribute(attribute_id: String) -> bool:
    if attribute_points <= 0:
        return false
    match attribute_id:
        "vitality":
            attribute_points -= 1
            health += 8
        "aether":
            attribute_points -= 1
            mana += 8
        "stamina":
            attribute_points -= 1
            stamina = minf(MAX_STAMINA, stamina + 25.0)
        _:
            return false
    var world := get_tree().current_scene
    if is_instance_valid(world):
        world.call("save_progress_silent")
        world.call("_update_hud")
    return true

func get_owned_catalog_items() -> Array:
    var result: Array = []
    var flags := _world_flags()
    for item_id in dynamic_gear_catalog.keys():
        var item: Dictionary = dynamic_gear_catalog[item_id]
        var category := str(item.get("category", ""))
        var is_owned := false
        if category == "weapon": is_owned = flags.has("owned_weapon_" + str(item_id))
        elif category == "armor": is_owned = flags.has("owned_armor_" + str(item_id))
        elif category == "accessory": is_owned = flags.has("owned_relic_" + str(item_id))
        elif category == "keepsake": is_owned = flags.has("owned_item_" + str(item_id))
        else: is_owned = int(item_stacks.get(str(item_id), 0)) > 0
        if is_owned:
            result.append(item.duplicate(true))
    for catalog in [WEAPON_CATALOG, ARMOR_CATALOG, MEMORY_RELICS]:
        var category := "weapon" if catalog == WEAPON_CATALOG else ("armor" if catalog == ARMOR_CATALOG else "accessory")
        for item in catalog:
            var item_id := str(item.get("id", ""))
            var owned_flag := "owned_weapon_" + item_id if category == "weapon" else ("owned_armor_" + item_id if category == "armor" else "owned_relic_" + item_id)
            if flags.has(owned_flag):
                result.append(item.duplicate(true))
    return result

func grant_catalog_item(item_id: String, count: int = 1, announce: bool = true) -> bool:
    var item := get_item_record(item_id)
    if item.is_empty():
        return false
    var category := str(item.get("category", ""))
    var is_new := true
    var flags := _world_flags()
    match category:
        "weapon":
            var flag := "owned_weapon_" + item_id
            is_new = not flags.has(flag)
            if is_new: flags.append(flag)
        "armor":
            var flag := "owned_armor_" + item_id
            is_new = not flags.has(flag)
            if is_new: flags.append(flag)
        "accessory":
            var flag := "owned_relic_" + item_id
            is_new = not flags.has(flag)
            if is_new: flags.append(flag)
        "keepsake":
            var flag := "owned_item_" + item_id
            is_new = not flags.has(flag)
            if is_new: flags.append(flag)
        _:
            is_new = int(item_stacks.get(item_id, 0)) <= 0
            item_stacks[item_id] = int(item_stacks.get(item_id, 0)) + maxi(1, count)
    if is_new and announce:
        var world := get_tree().current_scene
        if is_instance_valid(world):
            world.call("show_message", "DISCOVERED — " + str(item.get("name", item_id)))
            world.call("_record_quest_event", "Item discovered: " + str(item.get("name", item_id)))
            world.call("save_progress_silent")
            world.call("_update_hud")
    return is_new

func roll_equipment_drop() -> String:
    var flags := _world_flags()
    var candidates: Array[String] = []
    for item_id in dynamic_gear_catalog.keys():
        var item: Dictionary = dynamic_gear_catalog[item_id]
        var category := str(item.get("category", ""))
        if category == "weapon" and not flags.has("owned_weapon_" + str(item_id)):
            candidates.append(str(item_id))
        elif category == "armor" and not flags.has("owned_armor_" + str(item_id)):
            candidates.append(str(item_id))
        elif category == "accessory" and not flags.has("owned_relic_" + str(item_id)):
            candidates.append(str(item_id))
    if candidates.is_empty():
        return ""
    return candidates[randi_range(0, candidates.size() - 1)]

func _world_flags() -> Array:
    var world := get_tree().current_scene
    if not is_instance_valid(world):
        return []
    return world.get("world_flags")

func owns_weapon(weapon_id: String) -> bool:
    return weapon_id == "worn_sword" or _world_flags().has("owned_weapon_" + weapon_id)

func owned_weapon_ids() -> Array[String]:
    var result: Array[String] = ["worn_sword"]
    var flags := _world_flags()
    for item in WEAPON_CATALOG:
        var weapon_id := str(item["id"])
        if flags.has("owned_weapon_" + weapon_id):
            result.append(weapon_id)
    for item_id in dynamic_gear_catalog.keys():
        var item: Dictionary = dynamic_gear_catalog[item_id]
        if str(item.get("category", "")) == "weapon" and flags.has("owned_weapon_" + str(item_id)):
            result.append(str(item_id))
    return result

func get_weapon_info(weapon_id: String) -> Dictionary:
    if weapon_id == "worn_sword":
        return {"id":"worn_sword", "name":"Worn Sword", "type":"sword", "class":"Vanguard", "bonus":0, "lore":"Kael's service blade, worn smooth by courier work."}
    for item in WEAPON_CATALOG:
        if str(item["id"]) == weapon_id:
            return item.duplicate(true)
    if dynamic_gear_catalog.has(weapon_id) and str(dynamic_gear_catalog[weapon_id].get("category", "")) == "weapon":
        return (dynamic_gear_catalog[weapon_id] as Dictionary).duplicate(true)
    return {}

func equip_weapon(weapon_id: String, should_save: bool = true) -> bool:
    var info := get_weapon_info(weapon_id)
    if info.is_empty():
        return false
    var flags := _world_flags()
    if weapon_id != "worn_sword" and not flags.has("owned_weapon_" + weapon_id):
        flags.append("owned_weapon_" + weapon_id)
    equipped_weapon_id = weapon_id
    equipped_weapon = str(info["name"])
    equipped_weapon_type = str(info["type"])
    weapon_bonus = int(info["bonus"])
    _build_sword_visual()
    var world := get_tree().current_scene
    if is_instance_valid(world):
        world.call("_update_hud")
        if should_save:
            world.call("save_progress_silent")
    return true

func cycle_weapon() -> void:
    var owned := owned_weapon_ids()
    if owned.size() < 2:
        var world := get_tree().current_scene
        if is_instance_valid(world):
            world.call("show_message", "The field journal has no other weapon recorded yet.")
        return
    var index := owned.find(equipped_weapon_id)
    index = (index + 1) % owned.size()
    equip_weapon(owned[index])
    var world := get_tree().current_scene
    if is_instance_valid(world):
        world.call("show_message", "Equipped: " + equipped_weapon + "  ·  G changes weapon")

func select_archetype(class_name_value: String) -> void:
    if not get_available_classes().has(class_name_value):
        var locked_world := get_tree().current_scene
        if is_instance_valid(locked_world):
            locked_world.call("show_message", "That discipline is still sealed. Find the people who kept its teaching alive.")
        return
    archetype = class_name_value
    if not _is_weapon_affinity(equipped_weapon_type, archetype):
        var owned := owned_weapon_ids()
        for weapon_id in owned:
            var info := get_weapon_info(weapon_id)
            if str(info.get("class", "")) == archetype:
                equipped_weapon_id = weapon_id
                equipped_weapon = str(info["name"])
                equipped_weapon_type = str(info["type"])
                weapon_bonus = int(info["bonus"])
                break
    _build_sword_visual()
    var world := get_tree().current_scene
    if is_instance_valid(world):
        world.call("_record_quest_event", "Kael chose the " + archetype + " discipline.")
        world.call("save_progress_silent")
        world.call("_update_hud")

func _is_weapon_affinity(weapon_kind: String, class_name_value: String) -> bool:
    if class_name_value == "Vanguard":
        return weapon_kind in ["sword", "greatsword", "axe", "mace"]
    if class_name_value == "Spellweaver":
        return weapon_kind in ["staff", "spear", "sword"]
    if class_name_value == "Wayfarer":
        return weapon_kind in ["bow", "dagger", "spear", "sword"]
    if class_name_value == "Rune Knight":
        return weapon_kind in ["sword", "greatsword", "mace", "spear", "axe"]
    if class_name_value == "Veil Dancer":
        return weapon_kind in ["dagger", "bow", "sword", "spear"]
    return weapon_kind in ["spear", "axe", "mace", "sword", "greatsword"]

func get_available_classes() -> Array[String]:
    var result: Array[String] = ["Vanguard"]
    var flags := _world_flags()
    for class_name_value in ["Spellweaver", "Wayfarer", "Oathkeeper", "Rune Knight", "Veil Dancer"]:
        if flags.has("class_unlocked_" + class_name_value.to_snake_case()):
            result.append(class_name_value)
    return result

func unlock_archetype(class_name_value: String, reason: String = "") -> void:
    if class_name_value == "Vanguard":
        return
    var flag := "class_unlocked_" + class_name_value.to_snake_case()
    var flags := _world_flags()
    if flags.has(flag):
        return
    flags.append(flag)
    var world := get_tree().current_scene
    if is_instance_valid(world):
        world.call("_record_quest_event", "Discipline opened: " + class_name_value + (" — " + reason if reason != "" else "."))
        world.call("show_message", "DISCIPLINE UNLOCKED — " + class_name_value + (" · " + reason if reason != "" else ""))
        world.call("save_progress_silent")

func has_skill(skill_id: String) -> bool:
    return _world_flags().has("skill_learned_" + skill_id)

func learn_skill(skill_id: String) -> bool:
    var flags := _world_flags()
    var flag := "skill_learned_" + skill_id
    if skill_points <= 0 or flags.has(flag):
        return false
    for skill in SKILL_TREE:
        if str(skill["id"]) == skill_id and str(skill["class"]) == archetype:
            skill_points -= 1
            flags.append(flag)
            var world := get_tree().current_scene
            if is_instance_valid(world):
                world.call("_record_quest_event", "Skill learned: " + str(skill["name"]) + ".")
                world.call("save_progress_silent")
                world.call("_update_hud")
            return true
    return false

func award_skill_point(source_id: String, reason: String = "") -> void:
    var world := get_tree().current_scene
    if not is_instance_valid(world):
        return
    var flags: Array = world.get("world_flags")
    var flag := "skill_point_" + source_id
    if flags.has(flag):
        return
    flags.append(flag)
    skill_points += 1
    world.call("_record_quest_event", "Discipline point earned" + (": " + reason if reason != "" else "."))
    world.call("show_message", "A skill point is ready. Speak with Aldric at the Valdris training yard.")
    world.call("save_progress_silent")

func unlocked_skill_names() -> Array[String]:
    var names: Array[String] = []
    for skill in SKILL_TREE:
        if str(skill["class"]) == archetype and has_skill(str(skill["id"])):
            names.append(str(skill["name"]))
    return names

func _physics_process(delta):
    if get_tree().paused:
        return
    var world = get_tree().current_scene
    if is_instance_valid(world) and world.get("inventory_panel") != null and world.inventory_panel.visible:
        velocity = Vector3.ZERO
        return
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    lock_scan_timer -= delta
    if lock_scan_timer <= 0.0:
        lock_scan_timer = 0.18
        _validate_locked_target()
    dodge_cooldown = maxf(0.0, dodge_cooldown - delta)
    dodge_timer = maxf(0.0, dodge_timer - delta)
    heavy_attack_cooldown = maxf(0.0, heavy_attack_cooldown - delta)
    parry_timer = maxf(0.0, parry_timer - delta)
    health_ward_timer = maxf(0.0, health_ward_timer - delta)
    if health_ward_timer <= 0.0:
        health_ward = 0
    var was_guarding := guarding
    guarding = not is_mounted and Input.is_action_pressed("guard") and dodge_timer <= 0.0 and stamina > 0.0
    if guarding:
        stamina = maxf(0.0, stamina - 10.0 * delta)
        if Input.is_action_just_pressed("guard"):
            parry_timer = 0.22 + (0.06 if _has_relic("valdris_bell_thread") else 0.0)
            if is_instance_valid(world):
                world.call("trigger_player_animation", "block")
    elif was_guarding and is_instance_valid(world):
        world.call("show_message", "Guard lowered.")
    combo_window = maxf(0.0, combo_window - delta)
    if combo_window <= 0.0:
        combo_step = 0
    spell_cooldown = maxf(0.0, spell_cooldown - delta)
    invulnerability_timer = maxf(0.0, invulnerability_timer - delta)
    if equipped_armor_id == "rootbound_raiment" or _has_relic("blackpine_root_knot"):
        passive_regen_clock += delta
        if passive_regen_clock >= 4.0 and health < get_max_health():
            var near_enemy := false
            for hostile in get_tree().get_nodes_in_group("hostiles"):
                if is_instance_valid(hostile) and hostile.global_position.distance_to(global_position) < 14.0:
                    near_enemy = true
                    break
            if not near_enemy:
                health = mini(get_max_health(), health + 1)
                passive_regen_clock = 0.0
    mana_regen_timer += delta
    if mana_regen_timer >= 1.0:
        mana = mini(get_max_mana(), mana + (3 if has_skill("spellweaver_deep_reserve") else 2))
        mana_regen_timer = 0.0
    if is_gliding_mount:
        if is_on_floor():
            glide_charge = minf(100.0, glide_charge + 28.0 * delta)
            if Input.is_action_just_pressed("jump"):
                velocity.y = JUMP_VELOCITY * 0.64
        elif glide_charge > 0.0:
            glide_charge = maxf(0.0, glide_charge - 8.0 * delta)
            velocity.y = maxf(velocity.y - gravity * 0.20 * delta, -4.8)
        else:
            velocity.y = maxf(velocity.y - gravity * delta, -32.0)
    elif not is_on_floor():
        velocity.y = maxf(velocity.y - gravity * delta, -32.0)
    elif not is_mounted and Input.is_action_just_pressed("jump"):
        velocity.y = JUMP_VELOCITY
    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
    if is_instance_valid(locked_target):
        var to_target := locked_target.global_position - global_position
        to_target.y = 0.0
        if to_target.length_squared() > 0.01:
            yaw = lerp_angle(yaw, atan2(-to_target.x, -to_target.z), minf(1.0, delta * 7.0))
            rotation.y = yaw
    if not is_mounted and Input.is_action_just_pressed("dodge") and dodge_cooldown <= 0.0 and stamina >= 25.0:
        dodge_direction = direction if direction.length_squared() > 0.01 else -global_transform.basis.z
        dodge_direction.y = 0.0
        dodge_direction = dodge_direction.normalized()
        stamina -= 25.0
        dodge_timer = 0.28
        dodge_cooldown = 0.58 if has_skill("wayfarer_light_step") else 0.75
        invulnerability_timer = maxf(invulnerability_timer, 0.32 + (0.10 if archetype == "Veil Dancer" or _has_relic("westreach_salt_coin") else 0.0))
        var action_world := get_tree().current_scene
        if is_instance_valid(action_world):
            action_world.call("trigger_player_animation", "dodge")
    if dodge_timer > 0.0:
        velocity.x = dodge_direction.x * 12.0
        velocity.z = dodge_direction.z * 12.0
        move_and_slide()
        return
    var sprinting := Input.is_action_pressed("sprint") and stamina > 0.0 and direction.length_squared() > 0.01
    var wayfarer_speed := 1.15 if archetype == "Wayfarer" or has_skill("wayfarer_light_step") else (1.08 if archetype == "Veil Dancer" else 1.0)
    var speed := (15.5 if sprinting else 10.0) if is_mounted else ((SPRINT_SPEED if sprinting else SPEED) * wayfarer_speed * (0.48 if guarding else 1.0))
    if guarding:
        sprinting = false
    if sprinting and not is_mounted:
        stamina = maxf(0.0, stamina - 30.0 * delta)
    elif dodge_timer <= 0.0 and not guarding:
        stamina = minf(MAX_STAMINA, stamina + 24.0 * delta)
    # Deliberate early-2000s action-RPG handling: quick response, readable
    # acceleration, and a little momentum without modern floaty inertia.
    var acceleration := 28.0 if direction.length_squared() > 0.01 else 22.0
    if not is_on_floor():
        acceleration *= 0.42
    if direction.length_squared() > 0.01:
        velocity.x = move_toward(velocity.x, direction.x * speed, acceleration * delta)
        velocity.z = move_toward(velocity.z, direction.z * speed, acceleration * delta)
    else:
        velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
        velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
    move_and_slide()
    if Input.is_action_just_pressed("interact"):
        _interact()
    if Input.is_action_just_pressed("use_health_potion"):
        use_health_potion()
    if Input.is_action_just_pressed("use_mana_potion"):
        use_mana_vial()
    var heavy_cost := 22.0 if archetype == "Vanguard" or archetype == "Rune Knight" or has_skill("vanguard_heavy_hand") else 28.0
    if not is_mounted and not guarding and Input.is_action_just_pressed("heavy_attack") and heavy_attack_cooldown <= 0.0 and stamina >= heavy_cost:
        stamina -= heavy_cost
        heavy_attack_cooldown = 0.92
        attack_cooldown = maxf(attack_cooldown, 0.72)
        combo_step = 3
        combo_window = 0.0
        _attack(true)
    elif not is_mounted and not guarding and Input.is_action_just_pressed("attack") and attack_cooldown <= 0.0 and stamina >= 8.0:
        var attack_cost := 6.0 if archetype == "Vanguard" else 8.0
        stamina -= attack_cost
        attack_cooldown = 0.55 if equipped_weapon_type == "bow" else (0.48 if equipped_weapon_type in ["greatsword", "axe", "mace"] else 0.43)
        if combo_window <= 0.0:
            combo_step = 0
        combo_step = (combo_step % 3) + 1
        combo_window = 0.92
        _attack(false)
    if not is_mounted and Input.is_action_just_pressed("spell") and spell_cooldown <= 0.0:
        var spell_cost := int(SPELLS[selected_spell]["cost"])
        if archetype == "Spellweaver":
            spell_cost = maxi(1, int(round(float(spell_cost) * 0.88)))
        if has_skill("spellweaver_quick_incantation") or _has_relic("highcrown_glass_star") or equipped_armor_id == "starless_archivist_coat":
            spell_cost = maxi(1, spell_cost - 3)
        if mana >= spell_cost:
            spell_cooldown = float(SPELLS[selected_spell]["cooldown"]) * (0.82 if has_skill("spellweaver_quick_incantation") else 1.0)
            mana -= spell_cost
            _cast_spell()
            if is_instance_valid(world):
                world.call("_update_hud")
        else:
            if is_instance_valid(world):
                world.call("show_message", "Not enough Aether for " + str(SPELLS[selected_spell]["name"]) + ".")

func take_damage(amount: int):
    if amount <= 0 or invulnerability_timer > 0.0 or health <= 0:
        return
    var incoming_direction := Vector3.ZERO
    var nearest_hostile: Node3D
    var nearest_distance := 4.0
    for hostile in get_tree().get_nodes_in_group("hostiles"):
        if not is_instance_valid(hostile) or not (hostile is Node3D):
            continue
        var offset: Vector3 = hostile.global_position - global_position
        if offset.length() < nearest_distance:
            nearest_distance = offset.length()
            nearest_hostile = hostile
            incoming_direction = offset.normalized()
    var facing := -global_transform.basis.z
    var frontal_hit := incoming_direction.length_squared() > 0.01 and facing.dot(incoming_direction) > 0.20
    if guarding and frontal_hit:
        if parry_timer > 0.0:
            parry_timer = 0.0
            stamina = minf(MAX_STAMINA, stamina + (20.0 if has_skill("vanguard_opening_guard") else 12.0))
            if is_instance_valid(nearest_hostile):
                nearest_hostile.set_meta("frost_slow_timer", 1.15)
                nearest_hostile.set_meta("attack_winding_up", false)
            var parry_world := get_tree().current_scene
            if is_instance_valid(parry_world):
                parry_world.call("show_message", "Perfect parry! The Hollowborn staggers.")
                parry_world.call("trigger_player_animation", "block")
            if is_instance_valid(parry_sfx_player):
                parry_sfx_player.play()
            invulnerability_timer = 0.18
            return
        if stamina >= 18.0:
            stamina -= 18.0
            var guard_multiplier := 0.22 if has_skill("oathkeeper_steadfast") else (0.24 if archetype == "Oathkeeper" else 0.30)
            amount = maxi(1, int(round(float(amount) * guard_multiplier)))
            var block_world := get_tree().current_scene
            if is_instance_valid(block_world):
                block_world.call("show_message", "Guard absorbs most of the blow.")
                block_world.call("trigger_player_animation", "block")
        else:
            guarding = false
            var break_world := get_tree().current_scene
            if is_instance_valid(break_world):
                break_world.call("show_message", "Your guard breaks!")
    if health_ward > 0:
        var absorbed := mini(health_ward, amount)
        health_ward -= absorbed
        amount -= absorbed
        var ward_world := get_tree().current_scene
        if is_instance_valid(ward_world):
            ward_world.call("show_message", "The Mirror Veil takes the blow.")
        if amount <= 0:
            invulnerability_timer = 0.12
            return
    health = clampi(health - amount, 0, get_max_health())
    invulnerability_timer = 0.85
    var hit_tween := create_tween()
    hit_tween.tween_property(self, "position:y", position.y + 0.08, 0.06)
    hit_tween.tween_property(self, "position:y", position.y, 0.10)
    var action_world := get_tree().current_scene
    if is_instance_valid(action_world):
        action_world.call("trigger_player_animation", "hit")
    if health <= 0:
        _die_and_respawn()
    get_tree().current_scene._update_hud()

func _die_and_respawn():
    var death_world := get_tree().current_scene
    if is_instance_valid(death_world):
        death_world.call("trigger_player_animation", "death")
        death_world.call("show_message", "Kael falls beneath the ash... returning to the village.")
    # Let the authored fall read before restoring the player at the safe spawn.
    await get_tree().create_timer(1.12).timeout
    if not is_inside_tree():
        return
    global_position = spawn_position
    var world_for_spawn := get_tree().current_scene
    if is_instance_valid(world_for_spawn) and world_for_spawn.has_method("_terrain_height"):
        global_position.y = float(world_for_spawn.call("_terrain_height", global_position.x, global_position.z)) + 0.045
    velocity = Vector3.ZERO
    health = get_max_health()
    mana = get_max_mana()
    stamina = MAX_STAMINA
    invulnerability_timer = 1.5
    get_tree().current_scene._update_hud()
    get_tree().current_scene.show_message("You awaken near the village well. Your quest progress remains.")

func _interact():
    var active_world := get_tree().current_scene
    if active_world != null and bool(active_world.get("dialogue_choice_active")):
        return
    if not is_instance_valid(pivot):
        return
    var camera := pivot.find_child("Camera3D", true, false) as Camera3D
    if camera == null:
        return
    var from := camera.global_position
    var to := from + (-camera.global_transform.basis.z) * 5.0
    var query := PhysicsRayQueryParameters3D.create(from, to)
    query.collide_with_areas = true
    query.exclude = [get_rid()]
    var result: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
    if result and result.collider is Area3D:
        var target := result.collider as Area3D
        if target.has_meta("pickup_type"):
            _collect_pickup(target)
            return
        if target.has_meta("interactable"):
            var response: String = str(get_tree().current_scene.call("interact_with", target))
            get_tree().current_scene.show_message(response)
            return
        var npc_name := str(target.get_meta("npc_name", ""))
        var line: String = str(get_tree().current_scene.call("advance_quest", npc_name))
        get_tree().current_scene.show_message(line)

func _toggle_lock_on() -> void:
    if is_instance_valid(locked_target):
        _clear_lock_marker()
        locked_target = null
        get_tree().current_scene.call("show_message", "Target lock released.")
        return
    var best: Node3D
    var best_distance := 20.0
    var forward := -global_transform.basis.z
    for candidate in get_tree().get_nodes_in_group("hostiles"):
        if not is_instance_valid(candidate) or not (candidate is Node3D):
            continue
        var offset: Vector3 = candidate.global_position - global_position
        var distance := offset.length()
        if distance > best_distance or distance < 0.1:
            continue
        var facing_score := forward.dot(offset.normalized())
        if facing_score < -0.15:
            continue
        best = candidate
        best_distance = distance
    if is_instance_valid(best):
        locked_target = best
        _create_lock_marker(best)
        var target_offset := best.global_position - global_position
        target_offset.y = 0.0
        yaw = atan2(-target_offset.x, -target_offset.z)
        rotation.y = yaw
        get_tree().current_scene.call("show_message", "Locked: " + str(best.get_meta("npc_name", "Hollowborn")))
    else:
        get_tree().current_scene.call("show_message", "No hostile target in range.")

func _create_lock_marker(target: Node3D) -> void:
    _clear_lock_marker()
    var marker := MeshInstance3D.new()
    marker.name = "LockOnMarker"
    var ring := TorusMesh.new()
    ring.inner_radius = 0.38
    ring.outer_radius = 0.47
    ring.rings = 16
    ring.ring_segments = 24
    marker.mesh = ring
    marker.position = Vector3(0.0, 0.12, 0.0)
    var material := StandardMaterial3D.new()
    var marker_color := Color(1.0, 0.62, 0.25) if bool(target.get_meta("boss", false)) else Color(0.36, 0.82, 0.92)
    material.albedo_color = Color(marker_color.r, marker_color.g, marker_color.b, 0.82)
    material.emission_enabled = true
    material.emission = marker_color
    material.emission_energy_multiplier = 0.65
    material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    marker.material_override = material
    target.add_child(marker)
    lock_marker = marker

func _clear_lock_marker() -> void:
    if is_instance_valid(lock_marker):
        lock_marker.queue_free()
    lock_marker = null

func _validate_locked_target() -> void:
    if not is_instance_valid(locked_target):
        _clear_lock_marker()
        locked_target = null
        return
    if not bool(locked_target.get_meta("hostile", false)) or locked_target.is_queued_for_deletion():
        _clear_lock_marker()
        locked_target = null
        return
    if global_position.distance_to(locked_target.global_position) > 24.0:
        _clear_lock_marker()
        locked_target = null

func _attack(is_heavy: bool = false):
    var action_world := get_tree().current_scene
    if is_instance_valid(action_world):
        action_world.call("trigger_player_animation", "heavy_attack" if is_heavy else "attack")
    if is_instance_valid(sfx_player) and sfx_player.stream != null:
        sfx_player.play()
    if is_instance_valid(sword_rig):
        var swing := create_tween()
        swing.tween_property(sword_rig, "rotation_degrees", Vector3(-52 if is_heavy else -38, 0, 76 if is_heavy else 62), 0.14 if is_heavy else 0.10)
        swing.tween_property(sword_rig, "rotation_degrees", Vector3(18, 0, -24), 0.24 if is_heavy else 0.18)
    if equipped_weapon_type == "bow":
        _fire_arrow(is_heavy)
        return
    var target: Area3D
    var melee_reach := 5.0 if equipped_weapon_type in ["spear", "greatsword"] else 3.9
    if is_instance_valid(locked_target) and global_position.distance_to(locked_target.global_position) <= melee_reach:
        target = locked_target as Area3D
    else:
        # A compact spherical melee query is more forgiving than a single
        # centerline ray, while still requiring a target in front of Kael.
        var forward := -global_transform.basis.z
        var center := global_position + Vector3.UP * 1.0 + forward * (2.0 if equipped_weapon_type in ["spear", "greatsword"] else 1.45)
        var hit_shape := SphereShape3D.new()
        hit_shape.radius = 1.28 if equipped_weapon_type in ["spear", "greatsword", "axe"] else 1.05
        var query := PhysicsShapeQueryParameters3D.new()
        query.shape = hit_shape
        query.transform = Transform3D(Basis.IDENTITY, center)
        query.collision_mask = 1
        query.collide_with_areas = true
        query.collide_with_bodies = false
        query.exclude = [get_rid()]
        var hits := get_world_3d().direct_space_state.intersect_shape(query, 12)
        var nearest_distance := 999.0
        for hit_data in hits:
            var collider = hit_data.get("collider")
            if not (collider is Area3D) or not bool(collider.get_meta("hostile", false)):
                continue
            var offset: Vector3 = collider.global_position - global_position
            var distance := offset.length()
            if distance < nearest_distance and forward.dot(offset.normalized()) > 0.05:
                target = collider as Area3D
                nearest_distance = distance
    if is_instance_valid(target):
        var combo_damage: int = (4 if is_heavy else int([1, 2, 3][clampi(combo_step - 1, 0, 2)]))
        var class_affinity := 1 if _is_weapon_affinity(equipped_weapon_type, archetype) else 0
        var discipline_bonus := 1 if archetype == "Vanguard" or has_skill("vanguard_heavy_hand") else 0
        if combo_step == 3 and has_skill("vanguard_follow_through"):
            discipline_bonus += 1
        _damage_hostile(target, combo_damage + weapon_bonus + class_affinity + discipline_bonus)
        _apply_weapon_effect(target, is_heavy)
        if is_heavy:
            target.set_meta("frost_slow_timer", maxf(0.45, float(target.get_meta("frost_slow_timer", 0.0))))

func _apply_weapon_effect(target: Area3D, is_heavy: bool = false) -> void:
    if not is_instance_valid(target) or bool(target.get_meta("defeated", false)):
        return
    var info := get_weapon_info(equipped_weapon_id)
    var effect := str(info.get("effect", WEAPON_EFFECTS.get(equipped_weapon_id, "")))
    var world := get_tree().current_scene
    match effect:
        "cinder", "heartfire":
            target.set_meta("burn_timer", 4.2)
            target.set_meta("burn_damage", 1 if effect == "cinder" else 2)
            _show_target_effect(target, Color(1.0,0.33,0.10))
        "bleed", "rune_mark", "rootsong":
            target.set_meta("bleed_timer", 4.5)
            target.set_meta("bleed_damage", 1 + (1 if has_skill("runeknight_etching") else 0))
            _show_target_effect(target, Color(0.66,0.12,0.20))
        "interrupt", "stagger", "bell_stun", "royal_breaker", "crown_breaker":
            target.set_meta("attack_winding_up", false)
            target.set_meta("frost_slow_timer", maxf(0.8, float(target.get_meta("frost_slow_timer", 0.0))))
            if is_instance_valid(world):
                world.enemy_windup_timers[target.get_instance_id()] = 0.0
            _show_target_effect(target, Color(0.86,0.75,0.44))
        "tide_push":
            var away := target.global_position - global_position
            target.global_position += Vector3(away.x,0.0,away.z).normalized() * (1.0 if is_heavy else 0.55)
        "rootbind", "snare", "hunters_pike":
            target.set_meta("frost_slow_timer", maxf(2.2, float(target.get_meta("frost_slow_timer", 0.0))))
            _show_target_effect(target, Color(0.31,0.68,0.30))
        "mercy", "lantern_heal", "pull_and_mend":
            health = mini(get_max_health(), health + (5 if is_heavy else 3))
            if effect == "pull_and_mend":
                var pull := global_position - target.global_position
                target.global_position += Vector3(pull.x,0.0,pull.z).normalized() * 0.7
        "aether_return", "ward_return":
            mana = mini(get_max_mana(), mana + 4)
        "starburst", "salt_surge", "rootburst", "shock":
            for nearby in get_tree().get_nodes_in_group("hostiles"):
                if nearby == target or not is_instance_valid(nearby):
                    continue
                if nearby.global_position.distance_to(target.global_position) < (4.0 if is_heavy else 2.8):
                    _damage_hostile(nearby as Area3D, 1 + int(player_level / 12))
                    _show_target_effect(nearby as Area3D, Color(0.76,0.62,0.40))
        "mothstep", "quiet_crit":
            if is_heavy or combo_step == 3:
                _damage_hostile(target, 2 + int(player_level / 10))
        "guard_restore", "ferry_guard", "harvest", "windshot", "family_echo":
            stamina = minf(MAX_STAMINA, stamina + (8.0 if is_heavy else 4.0))
            if effect == "family_echo" and bool(target.get_meta("boss", false)):
                _damage_hostile(target, 2)

func _show_target_effect(target: Node3D, tint: Color) -> void:
    if not is_instance_valid(target):
        return
    var ring := MeshInstance3D.new()
    var ring_mesh := TorusMesh.new()
    ring_mesh.inner_radius = 0.38
    ring_mesh.outer_radius = 0.58
    ring_mesh.rings = 6
    ring_mesh.ring_segments = 14
    ring.mesh = ring_mesh
    ring.rotation_degrees.x = 90.0
    var material := StandardMaterial3D.new()
    material.albedo_color = tint
    material.emission_enabled = true
    material.emission = tint
    material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    material.albedo_color.a = 0.72
    ring.material_override = material
    get_tree().current_scene.add_child(ring)
    ring.global_position = target.global_position + Vector3.UP * 0.2
    var tween := create_tween()
    tween.tween_property(ring, "scale", Vector3.ONE * 2.2, 0.35)
    tween.parallel().tween_property(material, "albedo_color:a", 0.0, 0.35)
    tween.tween_callback(ring.queue_free)

func _fire_arrow(is_heavy: bool) -> void:
    var forward := -global_transform.basis.z
    var origin := global_position + Vector3.UP * 1.35 + forward * 0.45
    var max_distance := 30.0 if has_skill("wayfarer_longshot") else 23.0
    var query := PhysicsRayQueryParameters3D.create(origin, origin + forward * max_distance)
    query.collide_with_areas = true
    query.exclude = [get_rid()]
    var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
    var travel := max_distance
    if hit:
        travel = origin.distance_to(hit.position)
    var arrow := MeshInstance3D.new()
    var arrow_mesh := BoxMesh.new()
    arrow_mesh.size = Vector3(0.055, 0.055, 0.72)
    arrow.mesh = arrow_mesh
    var arrow_mat := StandardMaterial3D.new()
    arrow_mat.albedo_color = Color(0.42,0.29,0.17)
    arrow.material_override = arrow_mat
    get_tree().current_scene.add_child(arrow)
    arrow.global_position = origin
    arrow.look_at(origin + forward, Vector3.UP)
    if hit and hit.collider is Area3D and bool(hit.collider.get_meta("hostile", false)):
        var bow_damage := (4 if is_heavy else 3) + weapon_bonus
        if archetype == "Wayfarer" or has_skill("wayfarer_longshot"):
            bow_damage += 1
        _damage_hostile(hit.collider as Area3D, bow_damage)
        _apply_weapon_effect(hit.collider as Area3D, is_heavy)
        if has_skill("wayfarer_longshot"):
            hit.collider.set_meta("frost_slow_timer", maxf(0.55, float(hit.collider.get_meta("frost_slow_timer", 0.0))))
    var tween := create_tween()
    tween.tween_property(arrow, "global_position", origin + forward * travel, 0.16 + travel * 0.009)
    tween.tween_callback(arrow.queue_free)

func _damage_hostile(target: Area3D, amount: int):
    if bool(target.get_meta("defeated", false)):
        return
    var discipline_damage := int((player_level - 1) / 6)
    if archetype == "Spellweaver" and selected_spell >= 0:
        discipline_damage += 1
    if has_skill("spellweaver_focused_impact") and selected_spell >= 0:
        discipline_damage += 1
    amount += discipline_damage
    var remaining := int(target.get_meta("health", 1)) - amount
    target.set_meta("health", remaining)
    var combat_world := get_tree().current_scene
    if is_instance_valid(combat_world):
        combat_world.call("trigger_actor_animation", target, "hit" if amount < 3 else "stagger")
    var push_direction := -global_transform.basis.z
    push_direction.y = 0.0
    if amount >= 3:
        target.global_position += push_direction.normalized() * 0.28
    else:
        target.global_position += push_direction.normalized() * 0.10
    if remaining > 0 and bool(target.get_meta("boss", false)) and remaining <= 5 and not bool(target.get_meta("boss_phase_two", false)):
        target.set_meta("boss_phase_two", true)
        if is_instance_valid(combat_world):
            combat_world.call("trigger_actor_animation", target, "heavy_attack")
        target.set_meta("boss_damage", int(target.get_meta("boss_damage", 18)) + 5)
        target.set_meta("boss_cooldown", 0.82)
        var boss_model := target.get_node_or_null("CharacterModel") as Node3D
        if boss_model != null:
            boss_model.modulate = Color(1.0, 0.72, 0.58)
        get_tree().current_scene.show_message(str(target.get_meta("phase_message", "The guardian enters its final phase! Its seal flares — keep moving.")))
    if remaining <= 0:
        var enemy_name := str(target.get_meta("npc_name", "Enemy"))
        if bool(target.get_meta("defeated", false)):
            return
        target.set_meta("defeated", true)
        target.remove_from_group("hostiles")
        target.set_meta("health", 0)
        target.set_meta("attack_winding_up", false)
        target.set_deferred("monitoring", false)
        target.set_deferred("monitorable", false)
        var collision := target.get_node_or_null("CollisionShape3D") as CollisionShape3D
        if collision != null:
            collision.set_deferred("disabled", true)
        var loot_position := target.global_position
        var enemy_id := target.get_instance_id()
        if is_instance_valid(combat_world):
            combat_world.enemy_attack_timers.erase(enemy_id)
            combat_world.enemy_windup_timers.erase(enemy_id)
            combat_world.call("trigger_actor_animation", target, "death")
        if locked_target == target:
            _clear_lock_marker()
            locked_target = null
        _complete_hostile_defeat(target, enemy_name, loot_position)
    else:
        get_tree().current_scene.show_message(str(target.get_meta("npc_name", "The enemy")) + " recoils. " + str(remaining) + " strength remains.")

func _complete_hostile_defeat(target: Area3D, enemy_name: String, loot_position: Vector3) -> void:
    # Keep the defeated rig visible long enough for its one-shot death pose.
    await get_tree().create_timer(0.96).timeout
    if is_instance_valid(target):
        target.queue_free()
    var world := get_tree().current_scene
    if is_instance_valid(world):
        world.call("drop_loot", loot_position)
        world.call("on_hostile_defeated", enemy_name, str(target.get_meta("loot_item_id", "")) if is_instance_valid(target) else "")

func get_selected_spell_name() -> String:
    return selected_spell_name

func get_spell_name(spell_index: int) -> String:
    if spell_index < 0 or spell_index >= SPELLS.size():
        return str(SPELLS[0]["name"])
    return str(SPELLS[spell_index]["name"])

func _is_spell_unlocked(spell_index: int) -> bool:
    if spell_index < 0 or spell_index >= SPELLS.size():
        return false
    var flag := str(SPELLS[spell_index].get("unlock_flag", ""))
    if flag.is_empty():
        return true
    var spell_world := get_tree().current_scene
    if not is_instance_valid(spell_world):
        return false
    var flags: Array = spell_world.get("world_flags")
    return flags.has(flag)

func get_unlocked_spell_names() -> Array[String]:
    var names: Array[String] = []
    for index in range(SPELLS.size()):
        if _is_spell_unlocked(index):
            names.append(str(SPELLS[index]["name"]))
    return names

func unlock_spell(flag: String) -> void:
    var spell_names := {
        "spell_unlocked_rootsnare": "Rootsnare",
        "spell_unlocked_tidecall": "Tidecall",
        "spell_unlocked_starfall": "Starfall",
        "spell_unlocked_eightfold_chorus": "Eightfold Chorus",
        "spell_unlocked_cinderwake": "Cinderwake",
        "spell_unlocked_mirror_veil": "Mirror Veil",
        "spell_unlocked_stonewake": "Stonewake",
        "spell_unlocked_ashen_step": "Ashen Step",
        "spell_unlocked_thread_of_mercy": "Thread of Mercy"
    }
    if not spell_names.has(flag):
        return
    var unlock_world := get_tree().current_scene
    if not is_instance_valid(unlock_world):
        return
    var flags: Array = unlock_world.get("world_flags")
    if flags.has(flag):
        return
    flags.append(flag)
    unlock_world.call("_record_quest_event", "Aether art learned: " + str(spell_names[flag]) + ".")
    unlock_world.call("show_message", "NEW AETHER ART — %s. Press C to change attunement." % str(spell_names[flag]))
    unlock_world.call("save_progress_silent")
    unlock_world.call("_update_hud")

func _cast_spell():
    var action_world := get_tree().current_scene
    if is_instance_valid(action_world):
        action_world.call("trigger_player_animation", "cast")
        var spell_sounds := ["spell_heartfire", "spell_winterbind", "spell_heartward", "spell_rootsnare", "spell_tidecall", "spell_starfall", "ending_resolve", "spell_cinderwake", "spell_mirrorveil", "spell_stonewake", "spell_ashenstep", "spell_threadmercy"]
        action_world.call("play_world_sfx", spell_sounds[selected_spell])
    match selected_spell:
        0:
            _cast_projectile_spell(Color(1.0, 0.34, 0.12), Color(1.0, 0.12, 0.025), 2, false)
            if is_instance_valid(action_world):
                action_world.call("show_message", "Heartfire Bolt — the old flame answers.")
        1:
            _cast_projectile_spell(Color(0.40, 0.83, 1.0), Color(0.12, 0.52, 1.0), 1, true)
            if is_instance_valid(action_world):
                action_world.call("show_message", "Winterbind — the target's movement falters.")
        2:
            var restored := mini(28, get_max_health() - health)
            health = mini(get_max_health(), health + 28 + (4 if equipped_armor_id == "elowens_ward" else 0))
            _spawn_self_aura(Color(0.95, 0.68, 0.28))
            if is_instance_valid(action_world):
                action_world.call("show_message", "Heartward restores %d vitality." % restored if restored > 0 else "Heartward surrounds you with a brief golden ward.")
        3:
            _cast_projectile_spell(Color(0.40, 0.72, 0.30), Color(0.19, 0.62, 0.24), 3, true, 0.28)
            if is_instance_valid(action_world):
                action_world.call("show_message", "Rootsnare — the ground catches what the Crown tried to bury.")
        4:
            _cast_tidecall()
        5:
            _cast_projectile_spell(Color(0.78, 0.88, 1.0), Color(0.40, 0.62, 1.0), 6, false, 0.42, 2.8, 1.25)
            if is_instance_valid(action_world):
                action_world.call("show_message", "Starfall — a piece of the lost sky answers.")
        6:
            _cast_eightfold_chorus()
        7:
            _cast_cinderwake()
        8:
            health_ward = mini(42, health_ward + 28)
            health_ward_timer = 8.0
            _spawn_self_aura(Color(0.52,0.79,0.87))
            if is_instance_valid(action_world):
                action_world.call("show_message", "Mirror Veil — the next blow meets your reflection.")
        9:
            _cast_stonewake()
        10:
            _cast_ashen_step()
        11:
            _cast_thread_of_mercy()

func _cast_cinderwake() -> void:
    var forward := -global_transform.basis.z
    var world := get_tree().current_scene
    _spawn_spell_ring(global_position + Vector3.UP * 0.10, Color(0.97,0.33,0.11), 6.2)
    for hostile in get_tree().get_nodes_in_group("hostiles"):
        if not is_instance_valid(hostile):
            continue
        var offset: Vector3 = hostile.global_position - global_position
        var flat := Vector3(offset.x,0.0,offset.z)
        if flat.length() > 6.2 or (flat.length() > 0.1 and forward.dot(flat.normalized()) < -0.15):
            continue
        _damage_hostile(hostile as Area3D, 4)
        hostile.set_meta("burn_timer", 4.5)
        hostile.set_meta("burn_damage", 2)
        _show_target_effect(hostile as Area3D, Color(1.0,0.30,0.07))
    if is_instance_valid(world):
        world.call("show_message", "Cinderwake — the ash remembers how to burn.")

func _cast_stonewake() -> void:
    var world := get_tree().current_scene
    _spawn_spell_ring(global_position + Vector3.UP * 0.1, Color(0.63,0.55,0.39), 6.0)
    for hostile in get_tree().get_nodes_in_group("hostiles"):
        if not is_instance_valid(hostile) or hostile.global_position.distance_to(global_position) > 6.0:
            continue
        _damage_hostile(hostile as Area3D, 3)
        hostile.set_meta("frost_slow_timer", maxf(2.0, float(hostile.get_meta("frost_slow_timer", 0.0))))
        hostile.set_meta("attack_winding_up", false)
        if is_instance_valid(world):
            world.enemy_windup_timers[hostile.get_instance_id()] = 0.0
        _show_target_effect(hostile as Area3D, Color(0.72,0.62,0.42))
    if is_instance_valid(world):
        world.call("show_message", "Stonewake — the old road rises around you.")

func _cast_ashen_step() -> void:
    var forward := -global_transform.basis.z
    var start := global_position + Vector3.UP * 0.9
    var destination := global_position + forward * 4.6
    var query := PhysicsRayQueryParameters3D.create(start, destination + Vector3.UP * 0.9)
    query.exclude = [get_rid()]
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    if hit:
        destination = hit.position - forward * 0.7
    var previous := global_position
    global_position = destination
    if global_position.y > -5.0:
        global_position.y = float(get_tree().current_scene.call("_terrain_height", destination.x, destination.z)) + 0.12
    else:
        global_position.y = destination.y
    velocity = Vector3.ZERO
    invulnerability_timer = maxf(invulnerability_timer, 0.65)
    _spawn_spell_ring(previous + Vector3.UP * 0.1, Color(0.44,0.62,0.66), 2.8)
    _spawn_spell_ring(global_position + Vector3.UP * 0.1, Color(0.44,0.62,0.66), 2.8)
    var world := get_tree().current_scene
    if is_instance_valid(world):
        world.call("show_message", "Ashen Step — the road opens for one breath.")

func _cast_thread_of_mercy() -> void:
    var world := get_tree().current_scene
    var forward := -global_transform.basis.z
    var nearest: Area3D
    var nearest_dist := 14.0
    for hostile in get_tree().get_nodes_in_group("hostiles"):
        if not is_instance_valid(hostile):
            continue
        var offset: Vector3 = hostile.global_position - global_position
        var flat := Vector3(offset.x,0.0,offset.z)
        if flat.length() < nearest_dist and (flat.length() < 0.1 or forward.dot(flat.normalized()) > 0.35):
            nearest = hostile as Area3D
            nearest_dist = flat.length()
    if is_instance_valid(nearest):
        _damage_hostile(nearest, 6)
        nearest.set_meta("attack_winding_up", false)
        nearest.set_meta("frost_slow_timer", maxf(1.2, float(nearest.get_meta("frost_slow_timer", 0.0))))
        _show_target_effect(nearest, Color(0.91,0.75,0.51))
        health = mini(get_max_health(), health + 14)
        mana = mini(get_max_mana(), mana + 8)
    else:
        health = mini(get_max_health(), health + 18)
        mana = mini(get_max_mana(), mana + 10)
    if is_instance_valid(world):
        world.call("show_message", "Thread of Mercy — strength taken only from what still threatens you.")

func _cast_projectile_spell(core_color: Color, glow_color: Color, damage: int, applies_slow: bool, projectile_radius: float = -1.0, impact_radius: float = 0.0, knockback: float = 0.0) -> void:
    var direction := -global_transform.basis.z
    var origin := global_position + Vector3.UP * 1.3 + direction * 0.8
    var orb := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = projectile_radius if projectile_radius > 0.0 else (0.22 if not applies_slow else 0.25)
    sphere.height = sphere.radius * 2.0
    orb.mesh = sphere
    var material := StandardMaterial3D.new()
    material.albedo_color = core_color
    material.emission_enabled = true
    material.emission = glow_color
    material.emission_energy_multiplier = 1.8
    orb.material_override = material
    get_tree().current_scene.add_child(orb)
    orb.global_position = origin
    var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * 18.0)
    query.collide_with_areas = true
    query.exclude = [get_rid()]
    var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
    var travel_distance := 18.0
    if hit:
        travel_distance = origin.distance_to(hit.position)
        if hit.collider is Area3D and hit.collider.get_meta("hostile", false):
            var target := hit.collider as Area3D
            _damage_hostile(target, damage)
            if knockback > 0.0 and is_instance_valid(target):
                var push: Vector3 = (target.global_position - global_position).normalized()
                target.global_position += Vector3(push.x, 0.0, push.z) * knockback
            if applies_slow and is_instance_valid(target):
                target.set_meta("frost_slow_timer", 4.25 if selected_spell == 3 else 3.5)
                _show_target_effect(target, Color(0.25, 0.64, 0.22) if selected_spell == 3 else Color(0.28, 0.72, 1.0))
                if bool(target.get_meta("boss", false)):
                    # Winterbind is the deliberate boss-interrupt tool: it can
                    # break a telegraphed lunge, rewarding spell timing.
                    target.set_meta("attack_winding_up", false)
                    var warning := target.get_node_or_null("CharacterModel/AttackWarning") as MeshInstance3D
                    if warning != null:
                        warning.visible = false
                    var boss_world := get_tree().current_scene
                    if is_instance_valid(boss_world):
                        boss_world.enemy_windup_timers[target.get_instance_id()] = 0.0
                        boss_world.call("show_message", "WINTERBIND INTERRUPTS — the guardian's assault is broken!")
            if impact_radius > 0.0:
                _apply_spell_burst(hit.position, impact_radius, damage, knockback, glow_color)
        elif impact_radius > 0.0:
            _apply_spell_burst(hit.position, impact_radius, damage, knockback, glow_color)
    var tween := create_tween()
    tween.tween_property(orb, "global_position", origin + direction * travel_distance, 0.35)
    tween.tween_callback(orb.queue_free)

func _cast_tidecall() -> void:
    var origin := global_position + Vector3.UP * 0.12
    _spawn_spell_ring(origin, Color(0.22, 0.68, 0.86), 7.0)
    var world := get_tree().current_scene
    if is_instance_valid(world):
        world.call("play_world_sfx", "spell_tidecall")
    for hostile in get_tree().get_nodes_in_group("hostiles"):
        if not is_instance_valid(hostile):
            continue
        var offset: Vector3 = hostile.global_position - global_position
        var distance := Vector2(offset.x, offset.z).length()
        if distance > 7.0:
            continue
        if distance > 0.1:
            hostile.global_position += Vector3(offset.x, 0.0, offset.z).normalized() * 3.0
        _damage_hostile(hostile as Area3D, 2)
        hostile.set_meta("attack_winding_up", false)
        hostile.set_meta("frost_slow_timer", maxf(0.6, float(hostile.get_meta("frost_slow_timer", 0.0))))
        if is_instance_valid(world):
            world.enemy_windup_timers[hostile.get_instance_id()] = 0.0
        _show_target_effect(hostile, Color(0.25, 0.74, 0.94))
    if is_instance_valid(world):
        world.call("show_message", "Tidecall — the old sea gives you room to breathe.")

func _cast_eightfold_chorus() -> void:
    var restored := mini(22, get_max_health() - health)
    health = mini(get_max_health(), health + 22)
    mana = mini(get_max_mana(), mana + 12)
    stamina = minf(MAX_STAMINA, stamina + 32.0)
    _spawn_spell_ring(global_position + Vector3.UP * 0.12, Color(0.86, 0.73, 0.40), 8.0)
    var world := get_tree().current_scene
    for hostile in get_tree().get_nodes_in_group("hostiles"):
        if not is_instance_valid(hostile) or hostile.global_position.distance_to(global_position) > 6.0:
            continue
        hostile.set_meta("attack_winding_up", false)
        if is_instance_valid(world):
            world.enemy_windup_timers[hostile.get_instance_id()] = 0.0
        _damage_hostile(hostile as Area3D, 2)
        _show_target_effect(hostile, Color(0.89, 0.76, 0.44))
    if is_instance_valid(world):
        world.call("play_world_sfx", "ending_resolve")
        world.call("show_message", "Eightfold Chorus — eight witnesses answer. You recover %d vitality, aether and stamina." % restored)

func _spawn_spell_ring(at: Vector3, tint: Color, radius: float) -> void:
    var ring := MeshInstance3D.new()
    var mesh := CylinderMesh.new()
    mesh.top_radius = 0.44
    mesh.bottom_radius = 0.44
    mesh.height = 0.08
    ring.mesh = mesh
    var material := StandardMaterial3D.new()
    material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    material.albedo_color = Color(tint.r, tint.g, tint.b, 0.36)
    material.emission_enabled = true
    material.emission = tint * 0.72
    ring.material_override = material
    get_tree().current_scene.add_child(ring)
    ring.global_position = at
    ring.scale = Vector3.ONE * 0.25
    var tween := create_tween()
    tween.tween_property(ring, "scale", Vector3(radius * 2.0, 1.0, radius * 2.0), 0.34).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
    tween.parallel().tween_property(material, "albedo_color:a", 0.0, 0.55)
    tween.tween_callback(ring.queue_free)

func _apply_spell_burst(center: Vector3, radius: float, damage: int, knockback: float, tint: Color) -> void:
    _spawn_spell_ring(center, tint, radius)
    for hostile in get_tree().get_nodes_in_group("hostiles"):
        if not is_instance_valid(hostile) or hostile.global_position.distance_to(center) > radius:
            continue
        var away: Vector3 = hostile.global_position - center
        if away.length_squared() > 0.01:
            hostile.global_position += away.normalized() * knockback
        _damage_hostile(hostile as Area3D, damage)
        _show_target_effect(hostile, tint)

func _spawn_self_aura(tint: Color) -> void:
    var aura := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.85
    sphere.height = 1.7
    aura.mesh = sphere
    var material := StandardMaterial3D.new()
    material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    material.albedo_color = Color(tint.r, tint.g, tint.b, 0.22)
    material.emission_enabled = true
    material.emission = tint * 0.55
    aura.material_override = material
    get_tree().current_scene.add_child(aura)
    aura.global_position = global_position + Vector3.UP * 0.85
    var tween := create_tween()
    tween.tween_property(aura, "scale", Vector3(1.65, 1.65, 1.65), 0.35)
    tween.parallel().tween_property(material, "albedo_color:a", 0.0, 0.4)
    tween.tween_callback(aura.queue_free)

func _collect_pickup(pickup: Area3D):
    var pickup_type := str(pickup.get_meta("pickup_type", ""))
    if pickup_type == "health_potion":
        if health_potions >= 9:
            get_tree().current_scene.show_message("Your health-potion pouch is full.")
            return
        health_potions += 1
        get_tree().current_scene.show_message("Collected a health potion.")
    elif pickup_type == "mana_vial":
        if mana_vials >= 9:
            get_tree().current_scene.show_message("Your aether-vial pouch is full.")
            return
        mana_vials += 1
        get_tree().current_scene.show_message("Collected an aether vial.")
    elif pickup_type == "iron_sword":
        if weapon_bonus >= 2:
            get_tree().current_scene.show_message("You already carry a weapon of equal quality.")
            return
        equipped_weapon = "Millwarden Blade"
        weapon_bonus = 2
        get_tree().current_scene.show_message("Equipped: Millwarden Blade. Sword damage increased.")
    elif pickup_type == "ashguard":
        if armor_defense >= 3:
            get_tree().current_scene.show_message("Your armor is already as strong.")
            return
        equipped_armor = "Ashguard Mantle"
        armor_defense = 3
        get_tree().current_scene.show_message("Equipped: Ashguard Mantle. Incoming damage reduced.")
    elif pickup_type == "memory_shard":
        var current_world = get_tree().current_scene
        current_world.set("memory_fragments", mini(3, int(current_world.get("memory_fragments")) + 1))
        get_tree().current_scene.show_message("Memory fragment recovered. It carries the sound of someone laughing.")
    elif pickup_type == "reliquary":
        equipped_weapon = "Veyron Heirloom"
        weapon_bonus = maxi(weapon_bonus, 3)
        var relic_world = get_tree().current_scene
        if int(relic_world.get("buried_chime_state")) == 2:
            relic_world.set("buried_chime_state", 3)
            relic_world.set("objective", "A Bell Without a Hand — complete. The Veyron Heirloom is yours.")
            relic_world.call("show_message", "You found the Veyron Heirloom. The blade remembers its first owner. A memory opens with it: a woman placing the sword beneath the village before the Crown's first purge.")
            relic_world.call("_update_hud")
        else:
            get_tree().current_scene.show_message("You found the Veyron Heirloom. The blade remembers its first owner.")
    else:
        return
    var world = get_tree().current_scene
    var collected: Array = world.get("collected_pickups")
    if not collected.has(pickup.name):
        collected.append(pickup.name)
        world.set("collected_pickups", collected)
    if pickup.name == "Hollowborn_Loot":
        world.set("loot_spawned", true)
    pickup.queue_free()
    get_tree().current_scene._update_hud()
    get_tree().current_scene.save_progress_silent()


func use_health_potion():
    if health_potions <= 0:
        get_tree().current_scene.show_message("No health potions remain.")
        return
    if health >= get_max_health():
        get_tree().current_scene.show_message("Your vitality is already full.")
        return
    health_potions -= 1
    var healing := 45 + (12 if has_skill("wayfarer_fieldcraft") or equipped_armor_id == "sunmere_harvest_vest" or _has_relic("sunmere_seed_spool") else 0)
    health = mini(get_max_health(), health + healing)
    get_tree().current_scene.show_message("Health restored.")
    get_tree().current_scene._update_hud()
    get_tree().current_scene.save_progress_silent()


func use_mana_vial():
    if mana_vials <= 0:
        get_tree().current_scene.show_message("No aether vials remain.")
        return
    if mana >= get_max_mana():
        get_tree().current_scene.show_message("Your aether is already full.")
        return
    mana_vials -= 1
    mana = mini(get_max_mana(), mana + 30)
    get_tree().current_scene.show_message("Aether restored.")
    get_tree().current_scene._update_hud()
    get_tree().current_scene.save_progress_silent()


func _pause_panel():
    if is_instance_valid(pause_layer):
        pause_layer.queue_free()
    pause_layer = CanvasLayer.new()
    pause_layer.process_mode = Node.PROCESS_MODE_ALWAYS
    get_tree().current_scene.add_child(pause_layer)
    var panel := ColorRect.new()
    panel.color = Color(0, 0, 0, 0.72)
    panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    pause_layer.add_child(panel)
    var label := Label.new()
    label.text = "PAUSED\nPress ESC to resume"
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    label.add_theme_font_size_override("font_size", 32)
    panel.add_child(label)
