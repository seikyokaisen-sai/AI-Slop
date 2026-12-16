extends CharacterBody3D

const SPEED := 5.0
const SPRINT_SPEED := 8.0
const JUMP_VELOCITY := 4.8
const GROUND_MOUNT_HOP_VELOCITY := 3.1
const CONTEXTUAL_MANTLE_MIN_HEIGHT := 0.35
const CONTEXTUAL_MANTLE_MAX_HEIGHT := 1.45
const CONTEXTUAL_MANTLE_PROBE_DISTANCE := 1.2
const CONTEXTUAL_MANTLE_LANDING_OFFSET := 1.4
const MAX_HEALTH := 100
const MAX_MANA := 60
const MAX_STAMINA := 100.0
const INTERACTION_TARGET_CACHE_REFRESH_MSEC := 250
const SETTLEMENT_CENTERS := [
    Vector2(0, 15), Vector2(-110, 10), Vector2(110, 10),
    Vector2(0, -86), Vector2(12, -270), Vector2(-285, -28),
    Vector2(280, -45), Vector2(40, 245), Vector2(414, -55),
    Vector2(174, -396)
]
const SETTLEMENT_RADIUS_SQUARED := 1764.0
var gravity := 18.0
var yaw := 0.0
var pitch := -0.12
var camera_sensitivity := 0.003
var health := MAX_HEALTH
var mana := MAX_MANA
var stamina := MAX_STAMINA
var provisions := 100.0
var exposure := 100.0
var _provisions_warning_sent := false
var _exposure_warning_sent := false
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
var spell_cast_count := 0
var afterimage_triggered := false
var next_dodge_strike := false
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
var ashguard_rest_ready := false
var saltglass_departure_ready := false
var settlement_context_initialized := false
var was_near_settlement := false
var passive_regen_clock := 0.0
var hostile_status_tick_clock := 0.0
var authored_traversal_active := false
var authored_traversal_tween: Tween
var authored_traversal_save_position := Vector3.ZERO
var _interaction_target_roster: Array[WeakRef] = []
var _interaction_target_roster_refreshed_msec := 0
var _interaction_target_roster_initialized := false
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
    {"id":"vanguard_heavy_hand", "name":"Heavy Hand", "class":"Vanguard", "branch":"Break the Line", "tier":1, "desc":"Heavy attacks deal one additional damage."},
    {"id":"vanguard_opening_guard", "name":"Opening Guard", "class":"Vanguard", "branch":"Hold the Line", "tier":1, "desc":"A perfect parry restores extra stamina."},
    {"id":"vanguard_follow_through", "name":"Follow Through", "class":"Vanguard", "branch":"Break the Line", "tier":2, "requires":"vanguard_heavy_hand", "desc":"The third light strike gains a larger damage bonus."},
    {"id":"vanguard_driving_blow", "name":"Driving Blow", "class":"Vanguard", "branch":"Break the Line", "tier":3, "requires":"vanguard_follow_through", "desc":"A heavy hit breaks an enemy's wind-up and drives it farther back."},
    {"id":"vanguard_last_stand", "name":"Last Stand", "class":"Vanguard", "branch":"Hold the Line", "tier":2, "requires":"vanguard_opening_guard", "desc":"Weapon strikes hit harder while Kael is badly wounded."},
    {"id":"spellweaver_deep_reserve", "name":"Deep Reserve", "class":"Spellweaver", "branch":"Keep the Current", "tier":1, "desc":"Aether capacity and regeneration improve."},
    {"id":"spellweaver_quick_incantation", "name":"Quick Incantation", "class":"Spellweaver", "branch":"Shape the Current", "tier":1, "desc":"Aether arts cost less to cast and return sooner."},
    {"id":"spellweaver_focused_impact", "name":"Focused Impact", "class":"Spellweaver", "branch":"Shape the Current", "tier":2, "requires":"spellweaver_quick_incantation", "desc":"Aether arts deal increased damage."},
    {"id":"spellweaver_aether_siphon", "name":"Aether Siphon", "class":"Spellweaver", "branch":"Keep the Current", "tier":2, "requires":"spellweaver_deep_reserve", "desc":"Defeating a hostile returns a little Aether."},
    {"id":"spellweaver_echoing_cast", "name":"Echoing Cast", "class":"Spellweaver", "branch":"Shape the Current", "tier":3, "requires":"spellweaver_focused_impact", "desc":"Every third Aether art returns a small amount of its cost."},
    {"id":"wayfarer_light_step", "name":"Light Step", "class":"Wayfarer", "branch":"Keep Moving", "tier":1, "desc":"Sprinting is faster and dodges recover sooner."},
    {"id":"wayfarer_longshot", "name":"Longshot", "class":"Wayfarer", "branch":"Read the Trail", "tier":1, "desc":"Bow shots reach farther and strike harder."},
    {"id":"wayfarer_fieldcraft", "name":"Fieldcraft", "class":"Wayfarer", "branch":"Keep Moving", "tier":2, "requires":"wayfarer_light_step", "desc":"Health draughts restore more vitality."},
    {"id":"wayfarer_quickdraw", "name":"Quickdraw", "class":"Wayfarer", "branch":"Keep Moving", "tier":2, "requires":"wayfarer_light_step", "desc":"Bows fire sooner and cost less stamina to use."},
    {"id":"wayfarer_marked_prey", "name":"Marked Prey", "class":"Wayfarer", "branch":"Read the Trail", "tier":2, "requires":"wayfarer_longshot", "desc":"A bow hit marks its target; follow-up attacks hurt more for a short time."},
    {"id":"oathkeeper_steadfast", "name":"Steadfast", "class":"Oathkeeper", "branch":"Stand Beside Them", "tier":1, "desc":"Guarding absorbs more frontal damage."},
    {"id":"oathkeeper_riposte", "name":"Riposte", "class":"Oathkeeper", "branch":"Answer the Blow", "tier":1, "desc":"Perfect parries expose the attacker to your next strike."},
    {"id":"oathkeeper_witness_ward", "name":"Witness Ward", "class":"Oathkeeper", "branch":"Stand Beside Them", "tier":2, "requires":"oathkeeper_steadfast", "desc":"Heartward restores stamina as well as vitality."},
    {"id":"oathkeeper_bell_answer", "name":"Bell's Answer", "class":"Oathkeeper", "branch":"Answer the Blow", "tier":2, "requires":"oathkeeper_riposte", "desc":"A perfect parry sends a brief answering pulse through nearby foes."},
    {"id":"oathkeeper_shared_load", "name":"Shared Load", "class":"Oathkeeper", "branch":"Stand Beside Them", "tier":3, "requires":"oathkeeper_witness_ward", "desc":"Holding guard drains less stamina and blocks more damage."},
    {"id":"runeknight_bastion_mark", "name":"Bastion Mark", "class":"Rune Knight", "branch":"Raise the Road", "tier":1, "desc":"A perfect parry releases a short defensive shockwave."},
    {"id":"runeknight_etching", "name":"Living Etching", "class":"Rune Knight", "branch":"Carve the Oath", "tier":1, "desc":"Heavy attacks carve a brief wound that continues to trouble the target."},
    {"id":"runeknight_iron_breath", "name":"Iron Breath", "class":"Rune Knight", "branch":"Raise the Road", "tier":2, "requires":"runeknight_bastion_mark", "desc":"A heavy hit restores stamina."},
    {"id":"runeknight_resonance", "name":"Road Resonance", "class":"Rune Knight", "branch":"Carve the Oath", "tier":2, "requires":"runeknight_etching", "desc":"A heavy rune-marked target takes extra damage from the next spell."},
    {"id":"runeknight_stoneblood", "name":"Stoneblood", "class":"Rune Knight", "branch":"Raise the Road", "tier":3, "requires":"runeknight_iron_breath", "desc":"Heavy attacks cost less stamina."},
    {"id":"veildancer_afterimage", "name":"Afterimage", "class":"Veil Dancer", "branch":"Disappear", "tier":1, "desc":"A well-timed dodge leaves a false trail that disrupts nearby attackers."},
    {"id":"veildancer_open_vein", "name":"Open Vein", "class":"Veil Dancer", "branch":"Find the Seam", "tier":1, "desc":"The third strike in a chain applies a short bleed."},
    {"id":"veildancer_second_wind", "name":"Second Wind", "class":"Veil Dancer", "branch":"Disappear", "tier":2, "requires":"veildancer_afterimage", "desc":"A defeated foe restores a small amount of stamina."},
    {"id":"veildancer_mothstep", "name":"Mothstep", "class":"Veil Dancer", "branch":"Find the Seam", "tier":2, "requires":"veildancer_open_vein", "desc":"Dodging primes the next strike for extra damage."},
    {"id":"veildancer_hollow_feint", "name":"Hollow Feint", "class":"Veil Dancer", "branch":"Disappear", "tier":3, "requires":"veildancer_second_wind", "desc":"Escaping a swing during a dodge returns stamina."}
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
    {"id":"ashguard_mantle", "name":"Ashguard Mantle", "defense":1, "perk":"Ashfall guards the first hit after Kael wakes at the village well."},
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
    {"id":"saltglass_wayfarer_wrap", "name":"Saltglass Wayfarer Wrap", "defense":2, "perk":"The first spell cast after leaving a settlement costs less Aether."},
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
    {"id":"southwatch_tide_knot", "name":"Tide-Knot", "perk":"Restoration also returns aether."},
    {"id":"briar_reed_knot", "name":"Reed-Knot Charm", "perk":"Stamina recovers 8% faster. Thatchmere ferrymen tie the knot only after a safe crossing."}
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
var spawn_position := Vector3(0, 0.035, 15)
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
var ground_recovery_cooldown := 0.0
var ground_mount_hop_cooldown := 0.0

@onready var pivot: Node3D = get_node_or_null("CameraPivot") as Node3D
var _camera_cache_parent: Node3D
var _cached_camera: Camera3D
var _cached_camera_arm: SpringArm3D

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
        get_tree().current_scene.save_recovery_checkpoint()
    if event.is_action_pressed("load_game") and not get_tree().paused:
        get_tree().current_scene.load_game()

func _ready():
    # Resolve defensively as well as through @onready. The world builder now
    # creates this node before adding Player to the active scene tree.
    if not is_instance_valid(pivot):
        pivot = get_node_or_null("CameraPivot") as Node3D
    _refresh_camera_cache()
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
    sfx_player.stream = load("res://audio/combat_blade_quick.wav")
    add_child(sfx_player)
    parry_sfx_player = AudioStreamPlayer.new()
    parry_sfx_player.name = "ParrySFX"
    parry_sfx_player.volume_db = -5.0
    parry_sfx_player.stream = load("res://audio/combat_parry_shard.wav")
    add_child(parry_sfx_player)

func _refresh_camera_cache() -> void:
    if not is_instance_valid(pivot):
        _camera_cache_parent = null
        _cached_camera = null
        _cached_camera_arm = null
        return
    if _camera_cache_parent != pivot:
        _camera_cache_parent = pivot
        _cached_camera = pivot.find_child("Camera3D", true, false) as Camera3D
        _cached_camera_arm = pivot.find_child("CameraSpringArm", true, false) as SpringArm3D
        return
    if _cached_camera == null or not is_instance_valid(_cached_camera):
        _cached_camera = pivot.find_child("Camera3D", true, false) as Camera3D
    if _cached_camera_arm == null or not is_instance_valid(_cached_camera_arm):
        _cached_camera_arm = pivot.find_child("CameraSpringArm", true, false) as SpringArm3D

func reset_for_new_journey() -> void:
    # A fresh journey clears the world flags that own gear, classes, skills,
    # spell unlocks, and relics. Reset the matching player state at the same
    # boundary so a locked build or stale inventory cannot leak into the new run.
    health = MAX_HEALTH
    mana = MAX_MANA
    stamina = MAX_STAMINA
    health_potions = 2
    mana_vials = 1
    provisions = 100.0
    exposure = 100.0
    _provisions_warning_sent = false
    _exposure_warning_sent = false
    archetype = "Vanguard"
    selected_spell = 0
    selected_spell_name = str(SPELLS[0]["name"])
    player_level = 1
    experience = 0
    skill_points = 0
    attribute_points = 0
    equipped_weapon = "Worn Sword"
    equipped_weapon_id = "worn_sword"
    equipped_weapon_type = "sword"
    weapon_bonus = 0
    equipped_armor = "Traveler's Coat"
    equipped_armor_id = "traveler_coat"
    armor_defense = 0
    ashguard_rest_ready = false
    saltglass_departure_ready = false
    settlement_context_initialized = false
    was_near_settlement = false
    var starter_flags := _world_flags()
    if not starter_flags.has("owned_armor_traveler_coat"):
        starter_flags.append("owned_armor_traveler_coat")
    equipped_relics = ["", ""]
    item_stacks.clear()
    item_stacks["waybread_ration"] = 2
    item_stacks["clean_water_flask"] = 2
    item_stacks["warming_broth"] = 1
    health_ward = 0
    health_ward_timer = 0.0
    passive_regen_clock = 0.0
    hostile_status_tick_clock = 0.0
    dodge_timer = 0.0
    dodge_cooldown = 0.0
    spell_cooldown = 0.0
    attack_cooldown = 0.0
    heavy_attack_cooldown = 0.0
    combo_step = 0
    combo_window = 0.0
    spell_cast_count = 0
    afterimage_triggered = false
    next_dodge_strike = false
    guarding = false
    parry_timer = 0.0
    mana_regen_timer = 0.0
    invulnerability_timer = 0.0
    ground_recovery_cooldown = 0.0
    lock_scan_timer = 0.0
    is_mounted = false
    is_gliding_mount = false
    glide_charge = 100.0
    locked_target = null
    authored_traversal_active = false
    if is_instance_valid(authored_traversal_tween):
        authored_traversal_tween.kill()
    authored_traversal_tween = null
    velocity = Vector3.ZERO
    _build_sword_visual()
    _update_armor_visual()
    var world := get_tree().current_scene
    if is_instance_valid(world):
        world.call("_update_hud")

func _process(delta: float) -> void:
    if get_tree().paused:
        return
    var current_world := get_tree().current_scene
    var cinematic_active := is_instance_valid(current_world) and bool(current_world.get("opening_cinematic_running"))
    if not cinematic_active:
        var stick_look := Input.get_vector("look_left", "look_right", "look_up", "look_down")
        if stick_look.length_squared() > 0.0025:
            var configured_speed := float(ProjectSettings.get_setting("ashen_crown_controller/look_speed", 2.4))
            var look_rate := clampf(configured_speed, 0.6, 5.0) * (camera_sensitivity / 0.003)
            var look_sign := -1.0 if inverted_look_y else 1.0
            yaw -= stick_look.x * look_rate * delta
            pitch = clamp(pitch - stick_look.y * look_rate * delta * look_sign, -0.7, 0.35)
            rotation.y = yaw
            if is_instance_valid(pivot):
                pivot.rotation.x = pitch
    view_animation_clock += delta
    var planar_speed := Vector2(velocity.x, velocity.z).length()
    var moving := planar_speed > 0.35
    var bob := sin(view_animation_clock * 10.0) * 0.018 if moving else sin(view_animation_clock * 1.4) * 0.006
    if is_instance_valid(pivot):
        pivot.position.y = lerpf(pivot.position.y, 1.58 + absf(bob), minf(1.0, delta * 8.0))
        _refresh_camera_cache()
        var camera := _cached_camera
        if camera != null:
            camera.fov = lerpf(camera.fov, camera_fov + (4.0 if planar_speed > 6.5 else 0.0), minf(1.0, delta * 3.5))
        var camera_arm := _cached_camera_arm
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
    var result: Array = []
    for skill in SKILL_TREE:
        var entry: Dictionary = skill.duplicate(true)
        entry["description"] = str(entry.get("desc", "A practiced discipline."))
        entry["learned"] = has_skill(str(entry.get("id", "")))
        entry["available"] = can_learn_skill(str(entry.get("id", "")))
        result.append(entry)
    return result

func get_armor_catalog() -> Array:
    return ARMOR_CATALOG.duplicate(true)

func get_relic_catalog() -> Array:
    return MEMORY_RELICS.duplicate(true)

func get_armor_info(armor_id: String) -> Dictionary:
    for piece in ARMOR_CATALOG:
        if str(piece["id"]) == armor_id:
            return piece.duplicate(true)
    return dynamic_gear_catalog.get(armor_id, {}).duplicate(true)

func owned_armor_ids() -> Array[String]:
    var result: Array[String] = []
    var flags := _world_flags()
    for piece in ARMOR_CATALOG:
        var armor_id := str(piece.get("id", ""))
        if flags.has("owned_armor_" + armor_id):
            result.append(armor_id)
    for item_id in dynamic_gear_catalog.keys():
        var item: Dictionary = dynamic_gear_catalog[item_id]
        if str(item.get("category", "")) == "armor" and flags.has("owned_armor_" + str(item_id)):
            result.append(str(item_id))
    return result

func unlock_armor(armor_id: String, auto_equip: bool = false) -> void:
    var info := get_armor_info(armor_id)
    if info.is_empty():
        return
    var flags := _world_flags()
    var flag := "owned_armor_" + armor_id
    if not flags.has(flag):
        flags.append(flag)
        check_equipment_achievements()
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
        return false
    check_equipment_achievements()
    equipped_armor_id = armor_id
    equipped_armor = str(info.get("name", "Traveler's Coat"))
    armor_defense = clampi(int(info.get("defense", 0)), 0, 4)
    if armor_id != "ashguard_mantle":
        ashguard_rest_ready = false
    if armor_id != "saltglass_wayfarer_wrap":
        saltglass_departure_ready = false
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
        "saltmothers_scale":Color(0.28,0.34,0.37), "vaelors_shard_mantle":Color(0.32,0.12,0.22),
        "saltglass_wayfarer_wrap":Color(0.18,0.38,0.42)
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
    check_equipment_achievements()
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
    check_equipment_achievements()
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
    var field_flora := [
        ["ash_thyme", "Valdris Ash-thyme", "A smoke-sharp kitchen herb used in Nessa's hearth broth.", "Valdris / Ashen Vale"],
        ["fen_saffron", "Greyfen Fen Saffron", "Amber marsh threads gathered from the high roots after a flood.", "Greyfen / Reedwater"],
        ["blackpine_wintermint", "Blackpine Winter Mint", "Cold-scented leaves steeped by northern watchkeepers on sleepless nights.", "Blackpine / Firshadow"]
    ]
    for flora in field_flora:
        dynamic_gear_catalog[str(flora[0])] = {"id":str(flora[0]), "name":str(flora[1]), "category":"material", "description":str(flora[2]), "region":str(flora[3]), "rarity":"Common"}
    var field_supplies := [
        ["waybread_ration", "Roadkeeper's Waybread", "A dense, dry ration made for long roads. Restores 35 Provisions.", "provisions", 35.0],
        ["clean_water_flask", "Sealed Spring Flask", "A small flask of clean spring water. Restores 30 Provisions.", "provisions", 30.0],
        ["warming_broth", "Hearthside Broth", "A warm meal wrapped for travel. Restores 30 Provisions and 35 Exposure.", "both", 35.0],
        ["windbreak_wrap", "Oiled Windbreak Wrap", "A treated shoulder wrap for cold rain and cutting wind. Restores 55 Exposure.", "exposure", 55.0]
    ]
    for supply in field_supplies:
        dynamic_gear_catalog[str(supply[0])] = {
            "id":str(supply[0]), "name":str(supply[1]), "category":"consumable",
            "description":str(supply[2]), "effect":str(supply[3]), "amount":float(supply[4]), "rarity":"Common"
        }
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
            if before_level == 1:
                world.call("_show_tutorial", "growth_basics", "A SKILL POINT TO SPEND", "Open the Field Journal with I and choose Skills to shape Kael's discipline. Gear is in the Equipment page. The Field Manual explains experience, classes, armor, and relics.")
            world.call("_record_quest_event", "Reached level %d%s." % [player_level, (" after " + source) if source != "" else ""])
            world.call("unlock_achievement", "first_level")
            world.call("save_progress_silent")
    var current_world := get_tree().current_scene
    if is_instance_valid(current_world):
        current_world.call("_update_hud")

func grant_experience_once(amount: int, award_id: String, source: String = "") -> bool:
    if amount <= 0 or award_id.strip_edges().is_empty():
        return false
    var world := get_tree().current_scene
    if not is_instance_valid(world) or not ("world_flags" in world):
        return false
    var award_flag := "xp_award_" + award_id
    var flags: Array = world.get("world_flags")
    if flags.has(award_flag):
        return false
    # Mutate the idempotence marker and XP before any save can run. A level-up
    # checkpoint inside grant_experience() therefore serializes both together.
    flags.append(award_flag)
    world.set("world_flags", flags)
    grant_experience(amount, source)
    world.call("save_progress_silent")
    return true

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

func check_equipment_achievements() -> void:
    # Count unique wearable gear only. Keepsakes and consumables are collected
    # but are not equipment; the starter Worn Sword is still a real weapon.
    var equipment_ids: Dictionary = {}
    for item_id in owned_weapon_ids():
        equipment_ids[item_id] = true
    for item_id in owned_armor_ids():
        equipment_ids[item_id] = true
    for item_id in get_owned_relic_ids():
        equipment_ids[item_id] = true
    var world := get_tree().current_scene
    if not is_instance_valid(world):
        return
    if equipment_ids.size() >= 25:
        world.call("unlock_achievement", "armory_25")
    if equipped_relics.size() >= 2:
        var first_relic := equipped_relics[0]
        var second_relic := equipped_relics[1]
        if not first_relic.is_empty() and not second_relic.is_empty() and first_relic != second_relic:
            world.call("unlock_achievement", "relic_pair")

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
    if category in ["weapon", "armor", "accessory"]:
        check_equipment_achievements()
    if is_new and announce:
        var world := get_tree().current_scene
        if is_instance_valid(world):
            world.call("show_message", "DISCOVERED — " + str(item.get("name", item_id)))
            world.call("_record_quest_event", "Item discovered: " + str(item.get("name", item_id)))
            world.call("save_progress_silent")
            world.call("_update_hud")
    return is_new

func consume_field_supply(item_id: String) -> bool:
    var stock := int(item_stacks.get(item_id, 0))
    if stock <= 0:
        return false
    var message := ""
    match item_id:
        "waybread_ration":
            if provisions >= 100.0:
                message = "Your provisions are already full."
            else:
                provisions = minf(100.0, provisions + 35.0)
                message = "The road ration restores your strength."
        "clean_water_flask":
            if provisions >= 100.0:
                message = "Your provisions are already full."
            else:
                provisions = minf(100.0, provisions + 30.0)
                message = "Clean water steadies the journey."
        "warming_broth":
            if provisions >= 100.0 and exposure >= 100.0:
                message = "You are already warm and well supplied."
            else:
                provisions = minf(100.0, provisions + 30.0)
                exposure = minf(100.0, exposure + 35.0)
                message = "Warm broth restores provisions and eases the cold."
        "windbreak_wrap":
            if exposure >= 100.0:
                message = "You are already sheltered from the weather."
            else:
                exposure = minf(100.0, exposure + 55.0)
                message = "The oiled wrap turns the worst of the wind."
        _:
            return false
    var world := get_tree().current_scene
    if message in ["Your provisions are already full.", "You are already warm and well supplied.", "You are already sheltered from the weather."]:
        if is_instance_valid(world):
            world.call("show_message", message)
        return false
    item_stacks[item_id] = stock - 1
    if int(item_stacks[item_id]) <= 0:
        item_stacks.erase(item_id)
    if provisions >= 45.0:
        _provisions_warning_sent = false
    if exposure >= 45.0:
        _exposure_warning_sent = false
    if is_instance_valid(world):
        world.call("show_message", message)
        world.call("_update_hud")
        world.call("_refresh_field_supply_actions")
        world.call("save_progress_silent")
    return true

func _tick_field_needs(delta: float, world: Node) -> void:
    if delta <= 0.0 or not is_instance_valid(world) or get_tree().paused:
        return
    if bool(world.get("opening_cinematic_running")) or bool(world.get("dialogue_choice_active")):
        return
    if world.has_method("_player_is_in_authored_sublevel") and bool(world.call("_player_is_in_authored_sublevel")):
        exposure = minf(100.0, exposure + delta * 1.4)
        return
    var moving := Vector2(velocity.x, velocity.z).length() > 0.75
    if not moving:
        return
    var relaxed := str(world.get("survival_pressure_mode")) == "relaxed"
    var region := str(world.call("_region_id_at", world.call("_region_context_position"))) if world.has_method("_region_context_position") else "valdris"
    var weather := str(world.get("weather_state"))
    var harsh_weather := (region == "highcrown" and weather in ["Rain", "Overcast"]) or (region in ["blackpine", "southwatch"] and weather == "Rain")
    provisions = maxf(0.0, provisions - delta * (0.012 if not relaxed else 0.0024))
    if harsh_weather:
        exposure = maxf(0.0, exposure - delta * (0.11 if not relaxed else 0.022))
    else:
        exposure = minf(100.0, exposure + delta * (0.22 if not relaxed else 0.55))
    var need_messages: Array[String] = []
    if provisions < 75.0:
        world.call("_show_tutorial", "field_needs", "PROVISIONS & WEATHER", "Provisions and Exposure ease down slowly while travelling outdoors. Use waybread, clean water, broth, or a windbreak wrap from the Field Journal's Supplies page. Empty meters only slow stamina and Aether recovery; health never drains. Settings offers Relaxed Field Needs.")
    if provisions <= 25.0 and not _provisions_warning_sent:
        _provisions_warning_sent = true
        need_messages.append("Road provisions are running low. A meal or clean water will help.")
    elif provisions >= 45.0:
        _provisions_warning_sent = false
    if exposure <= 25.0 and not _exposure_warning_sent:
        _exposure_warning_sent = true
        need_messages.append("The weather is wearing through your layers. Seek shelter or use a field wrap.")
    elif exposure >= 45.0:
        _exposure_warning_sent = false
    if not need_messages.is_empty():
        world.call("show_message", " ".join(need_messages))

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
    var flags: Variant = world.get("world_flags")
    if flags is Array:
        return flags
    return []

func _as_bool(value: Variant) -> bool:
    return value == true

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
    if weapon_id != "worn_sword" and not owns_weapon(weapon_id):
        return false
    equipped_weapon_id = weapon_id
    equipped_weapon = str(info["name"])
    equipped_weapon_type = str(info["type"])
    weapon_bonus = int(info["bonus"])
    _build_sword_visual()
    if should_save:
        check_equipment_achievements()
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

func select_archetype(class_name_value: String, record_choice_and_save: bool = true) -> void:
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
        # Save restoration calls this method too. A loaded class is not a new
        # player decision, and writing during load could persist a half-restored
        # inventory before the remaining save fields have been applied.
        if record_choice_and_save:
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
    for skill in SKILL_TREE:
        if str(skill.get("id", "")) == skill_id:
            return str(skill.get("class", "")) == archetype and _world_flags().has("skill_learned_" + skill_id)
    return false

func learn_skill(skill_id: String) -> bool:
    var flags := _world_flags()
    var flag := "skill_learned_" + skill_id
    if skill_points <= 0 or flags.has(flag) or not can_learn_skill(skill_id):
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

func can_learn_skill(skill_id: String) -> bool:
    if has_skill(skill_id):
        return false
    for skill in SKILL_TREE:
        if str(skill.get("id", "")) != skill_id or str(skill.get("class", "")) != archetype:
            continue
        var requirement := str(skill.get("requires", ""))
        return requirement.is_empty() or has_skill(requirement)
    return false

func get_available_skill_tree() -> Array:
    var available: Array = []
    for skill in SKILL_TREE:
        if str(skill.get("class", "")) == archetype and can_learn_skill(str(skill.get("id", ""))):
            available.append(skill.duplicate(true))
    return available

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
    if authored_traversal_active:
        velocity = Vector3.ZERO
        return
    _tick_hostile_damage_over_time(delta)
    ground_recovery_cooldown = maxf(0.0, ground_recovery_cooldown - delta)
    ground_mount_hop_cooldown = maxf(0.0, ground_mount_hop_cooldown - delta)
    var world = get_tree().current_scene
    _update_settlement_departure_state()
    if is_instance_valid(world) and world.get("inventory_panel") != null and world.inventory_panel.visible:
        velocity = Vector3.ZERO
        return
    _tick_field_needs(delta, world)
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
        stamina = maxf(0.0, stamina - (7.0 if has_skill("oathkeeper_shared_load") else 10.0) * delta)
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
    var field_recovery_scale := 0.75 if provisions <= 0.0 or exposure <= 0.0 else 1.0
    mana_regen_timer += delta * field_recovery_scale
    if mana_regen_timer >= 1.0:
        var mana_recovery := 3 if has_skill("spellweaver_deep_reserve") else 2
        if equipped_armor_id == "reedweaver_mantle" and _is_near_water():
            mana_recovery += 1
        mana = mini(get_max_mana(), mana + mana_recovery)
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
    elif is_mounted:
        # Ground mounts can make a short, physical hop over modest trail clutter.
        # They never use the human mantle tween and cannot gain altitude from a wall.
        if is_on_floor() and Input.is_action_just_pressed("jump"):
            _try_ground_mount_hop()
        if not is_on_floor():
            velocity.y = maxf(velocity.y - gravity * delta, -32.0)
    elif not is_on_floor():
        velocity.y = maxf(velocity.y - gravity * delta, -32.0)
    elif not is_mounted and Input.is_action_just_pressed("jump"):
        if _try_contextual_mantle():
            return
        velocity.y = JUMP_VELOCITY
    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
    if is_instance_valid(locked_target):
        var to_target := locked_target.global_position - global_position
        to_target.y = 0.0
        if to_target.length_squared() > 0.01:
            yaw = lerp_angle(yaw, atan2(-to_target.x, -to_target.z), minf(1.0, delta * 7.0))
            rotation.y = yaw
    var dodge_cost := 18.0 if has_skill("veildancer_hollow_feint") else 25.0
    if not is_mounted and Input.is_action_just_pressed("dodge") and dodge_cooldown <= 0.0 and stamina >= dodge_cost:
        # With no directional input, make a neutral dodge create distance from
        # the facing threat instead of lunging into it. Explicit movement keeps
        # choosing the dodge direction as before.
        dodge_direction = direction if direction.length_squared() > 0.01 else global_transform.basis.z
        dodge_direction.y = 0.0
        dodge_direction = dodge_direction.normalized()
        stamina -= dodge_cost
        dodge_timer = 0.28
        dodge_cooldown = 0.52 if has_skill("veildancer_hollow_feint") else (0.58 if has_skill("wayfarer_light_step") else 0.75)
        invulnerability_timer = maxf(invulnerability_timer, 0.32 + (0.10 if archetype == "Veil Dancer" or _has_relic("westreach_salt_coin") else 0.0))
        afterimage_triggered = false
        if has_skill("veildancer_mothstep"):
            next_dodge_strike = true
        var action_world := get_tree().current_scene
        if is_instance_valid(action_world):
            action_world.call("trigger_player_animation", "dodge")
            action_world.call("play_world_sfx", "combat_dodge_swish")
    if dodge_timer > 0.0:
        var dodge_speed := _dodge_travel_speed()
        velocity.x = dodge_direction.x * dodge_speed
        velocity.z = dodge_direction.z * dodge_speed
        move_and_slide()
        _recover_if_below_world()
        return
    var sprinting := Input.is_action_pressed("sprint") and stamina > 0.0 and direction.length_squared() > 0.01
    var wayfarer_speed := 1.15 if archetype == "Wayfarer" or has_skill("wayfarer_light_step") else (1.08 if archetype == "Veil Dancer" else 1.0)
    var speed := (15.5 if sprinting else 10.0) if is_mounted else ((SPRINT_SPEED if sprinting else SPEED) * wayfarer_speed * (0.48 if guarding else 1.0))
    if guarding:
        sprinting = false
    if sprinting and not is_mounted:
        stamina = maxf(0.0, stamina - 30.0 * delta)
    elif dodge_timer <= 0.0 and not guarding:
        var stamina_recovery_scale := (0.75 if provisions <= 0.0 or exposure <= 0.0 else 1.0) * (1.08 if _has_relic("briar_reed_knot") else 1.0)
        stamina = minf(MAX_STAMINA, stamina + 24.0 * stamina_recovery_scale * delta)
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
    _recover_if_below_world()
    if Input.is_action_just_pressed("interact"):
        var expansion := world.get_node_or_null("V40OpenWorldExpansion") as Node
        var exit_prompt_active := expansion != null and str(expansion.get("current_interior")) != "" and bool(expansion.get("interior_exit_nearby"))
        if not exit_prompt_active:
            _interact()
    if Input.is_action_just_pressed("use_health_potion"):
        use_health_potion()
    if Input.is_action_just_pressed("use_mana_potion"):
        use_mana_vial()
    var heavy_cost := _heavy_attack_stamina_cost()
    if not is_mounted and not guarding and Input.is_action_just_pressed("heavy_attack") and heavy_attack_cooldown <= 0.0 and stamina >= heavy_cost:
        stamina -= heavy_cost
        heavy_attack_cooldown = 0.92
        attack_cooldown = maxf(attack_cooldown, 0.72)
        combo_step = 3
        combo_window = 0.0
        _attack(true)
    elif not is_mounted and not guarding and Input.is_action_just_pressed("attack") and attack_cooldown <= 0.0 and stamina >= _light_attack_stamina_cost():
        var attack_cost := _light_attack_stamina_cost()
        stamina -= attack_cost
        attack_cooldown = (0.38 if has_skill("wayfarer_quickdraw") else 0.55) if equipped_weapon_type == "bow" else (0.48 if equipped_weapon_type in ["greatsword", "axe", "mace"] else 0.43)
        if combo_window <= 0.0:
            combo_step = 0
        combo_step = (combo_step % 3) + 1
        combo_window = 0.92
        _attack(false)
    if not is_mounted and Input.is_action_just_pressed("spell") and spell_cooldown <= 0.0:
        var spell_cost := _spell_cast_cost(selected_spell)
        if mana >= spell_cost:
            spell_cooldown = float(SPELLS[selected_spell]["cooldown"]) * (0.82 if has_skill("spellweaver_quick_incantation") else 1.0)
            if has_skill("spellweaver_quick_incantation"):
                spell_cooldown *= 0.92
            mana -= spell_cost
            _consume_saltglass_departure()
            _cast_spell()
            if has_skill("spellweaver_echoing_cast"):
                spell_cast_count += 1
                if spell_cast_count % 3 == 0:
                    mana = mini(get_max_mana(), mana + 8)
                    if is_instance_valid(world):
                        world.call("show_message", "Echoing Cast returns a little Aether to the current.")
            if is_instance_valid(world):
                world.call("_update_hud")
        else:
            if is_instance_valid(world):
                world.call("show_message", "Not enough Aether for " + str(SPELLS[selected_spell]["name"]) + ".")

func _mitigate_incoming_damage(incoming_amount: int, guard_multiplier: float = 1.0) -> int:
    # Apply flat armor before percentage guard. Applying the guard first made the
    # two defenses compound: Oathkeeper at 24% incoming damage plus 4 armor could
    # reduce a 12-point hit to the 1-point floor. Sequential armor-then-guard
    # preserves both systems while keeping late-game hits consequential.
    var damage_after_armor := maxi(0, incoming_amount - armor_defense)
    var bounded_guard := clampf(guard_multiplier, 0.0, 1.0)
    return maxi(1, int(round(float(damage_after_armor) * bounded_guard)))

func _calculate_melee_hit_damage(is_heavy: bool, combo_index: int) -> int:
    var base_damage := 4 if is_heavy else int([1, 2, 3][clampi(combo_index - 1, 0, 2)])
    var class_affinity := 1 if _is_weapon_affinity(equipped_weapon_type, archetype) else 0
    var discipline_bonus := 1 if archetype == "Vanguard" else 0
    if is_heavy and has_skill("vanguard_heavy_hand"):
        discipline_bonus += 1
    # Heavy attacks set combo_step to 3 as an input marker, but are not the
    # third light strike described by Follow Through.
    if not is_heavy and combo_index == 3 and has_skill("vanguard_follow_through"):
        discipline_bonus += 1
    if has_skill("vanguard_last_stand") and health <= int(float(get_max_health()) * 0.35):
        discipline_bonus += 2
    if next_dodge_strike:
        discipline_bonus += 2
    return base_damage + weapon_bonus + class_affinity + discipline_bonus

func _calculate_bow_hit_damage(is_heavy: bool) -> int:
    var damage := (4 if is_heavy else 3) + weapon_bonus
    if archetype == "Wayfarer" or has_skill("wayfarer_longshot"):
        damage += 1
    return damage

func _light_attack_stamina_cost() -> float:
    if equipped_weapon_type == "bow" and has_skill("wayfarer_quickdraw"):
        return 4.0
    return 6.0 if archetype == "Vanguard" else 8.0

func _heavy_attack_stamina_cost() -> float:
    var cost := 22.0 if archetype in ["Vanguard", "Rune Knight"] or has_skill("vanguard_heavy_hand") else 28.0
    if has_skill("runeknight_stoneblood"):
        cost = maxf(14.0, cost - 5.0)
    return cost

func _spell_cast_cost(spell_index: int) -> int:
    if spell_index < 0 or spell_index >= SPELLS.size():
        return 0
    var cost := int(SPELLS[spell_index]["cost"])
    if archetype == "Spellweaver":
        cost = maxi(1, int(round(float(cost) * 0.88)))
    if has_skill("spellweaver_quick_incantation") or _has_relic("highcrown_glass_star") or equipped_armor_id == "starless_archivist_coat":
        cost = maxi(1, cost - 3)
    if equipped_armor_id == "saltglass_wayfarer_wrap" and saltglass_departure_ready:
        cost = maxi(1, cost - 4)
    return cost

func mark_safe_recovery_completed() -> void:
    # This short-lived guard follows the existing village-well recovery path
    # and is intentionally omitted from saves so loading cannot duplicate it.
    ashguard_rest_ready = equipped_armor_id == "ashguard_mantle"

func _consume_saltglass_departure() -> void:
    if equipped_armor_id == "saltglass_wayfarer_wrap" and saltglass_departure_ready:
        saltglass_departure_ready = false

func _update_settlement_departure_state() -> void:
    var inside_settlement := _is_near_settlement()
    if not settlement_context_initialized:
        settlement_context_initialized = true
        was_near_settlement = inside_settlement
        return
    if was_near_settlement and not inside_settlement and equipped_armor_id == "saltglass_wayfarer_wrap":
        saltglass_departure_ready = true
    was_near_settlement = inside_settlement

func _is_near_settlement() -> bool:
    for center in SETTLEMENT_CENTERS:
        var dx: float = global_position.x - center.x
        var dz: float = global_position.z - center.y
        if dx * dx + dz * dz <= SETTLEMENT_RADIUS_SQUARED:
            return true
    return false

func _is_near_water() -> bool:
    # The prototype has regional coastlines and marshes but no shared water-body
    # query yet. Use the authored water regions as the lightweight local proxy.
    var world := get_tree().current_scene
    if not is_instance_valid(world) or not world.has_method("_region_id_at"):
        return false
    var region := str(world.call("_region_id_at", global_position))
    return region in ["greyfen", "westreach", "southwatch", "vesper"]

func _interrupt_target(target: Area3D, recovery_seconds: float = 0.45) -> void:
    if not is_instance_valid(target):
        return
    target.set_meta("attack_winding_up", false)
    target.set_meta("frost_slow_timer", maxf(float(target.get_meta("frost_slow_timer", 0.0)), recovery_seconds))
    var warning := target.get_node_or_null("CharacterModel/AttackWarning") as VisualInstance3D
    if warning == null:
        warning = target.find_child("AttackWarning", true, false) as VisualInstance3D
    if is_instance_valid(warning):
        warning.visible = false
    var world := get_tree().current_scene
    if is_instance_valid(world):
        var id := target.get_instance_id()
        world.enemy_windup_timers[id] = 0.0
        world.enemy_attack_timers[id] = maxf(float(world.enemy_attack_timers.get(id, 0.0)), recovery_seconds)

func _apply_heavy_armor_stagger(target: Area3D) -> void:
    if equipped_armor_id != "oath_forged_brigandine" or not is_instance_valid(target) or _as_bool(target.get_meta("defeated", false)):
        return
    var boss_resistance := _as_bool(target.get_meta("boss", false))
    _interrupt_target(target, 0.30 if boss_resistance else 0.72)
    _show_target_effect(target, Color(0.78, 0.64, 0.39))

func _store_spell_damage_as_ward(amount: int) -> void:
    if equipped_armor_id != "vaelors_shard_mantle" or amount <= 0:
        return
    health_ward = mini(12, health_ward + maxi(1, int(ceil(float(amount) * 0.25))))
    health_ward_timer = 4.0

func _should_consume_rune_resonance(spell_hit: bool, resonance_skill: bool, expiry_msec: int, now_msec: int) -> bool:
    # Road Resonance is explicitly a next-spell bonus; a weapon hit must not consume it.
    return spell_hit and resonance_skill and expiry_msec > now_msec

func _guard_multiplier() -> float:
    if has_skill("oathkeeper_shared_load"):
        return 0.18
    if has_skill("oathkeeper_steadfast"):
        return 0.22
    return 0.24 if archetype == "Oathkeeper" else 0.30

func take_damage(amount: int):
    if amount <= 0 or health <= 0:
        return
    if invulnerability_timer > 0.0:
        if dodge_timer > 0.0 and not afterimage_triggered:
            afterimage_triggered = true
            _resolve_perfect_dodge()
        return
    if equipped_armor_id == "ashguard_mantle" and ashguard_rest_ready:
        amount = maxi(1, int(ceil(float(amount) * 0.65)))
        ashguard_rest_ready = false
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
    var guarded_hit := false
    var guard_multiplier := 1.0
    if guarding and frontal_hit:
        if parry_timer > 0.0:
            parry_timer = 0.0
            var parry_stamina := 20.0 if has_skill("vanguard_opening_guard") else 12.0
            if equipped_armor_id == "watchkeepers_mantle":
                parry_stamina += 6.0
            stamina = minf(MAX_STAMINA, stamina + parry_stamina)
            if is_instance_valid(nearest_hostile):
                var attacker_id := nearest_hostile.get_instance_id()
                nearest_hostile.set_meta("frost_slow_timer", 1.15)
                nearest_hostile.set_meta("attack_winding_up", false)
                var attacker_warning := nearest_hostile.get_node_or_null("CharacterModel/AttackWarning") as VisualInstance3D
                if attacker_warning == null:
                    attacker_warning = nearest_hostile.find_child("AttackWarning", true, false) as VisualInstance3D
                if is_instance_valid(attacker_warning):
                    attacker_warning.visible = false
                var attacker_world := get_tree().current_scene
                if is_instance_valid(attacker_world):
                    attacker_world.enemy_windup_timers[attacker_id] = 0.0
                    # A parry earns a readable recovery beat before this enemy can
                    # begin another wind-up. Frost slow alone does not interrupt
                    # the attack timer or guarantee that the warning stays clear.
                    attacker_world.enemy_attack_timers[attacker_id] = 0.75
                if has_skill("oathkeeper_riposte"):
                    nearest_hostile.set_meta("oath_exposed_until_msec", Time.get_ticks_msec() + 4500)
                if has_skill("oathkeeper_bell_answer") or has_skill("runeknight_bastion_mark"):
                    var pulse_radius := 3.4 if has_skill("oathkeeper_bell_answer") else 3.0
                    var pulse_damage := 2 if has_skill("runeknight_bastion_mark") else 1
                    _spawn_spell_ring(global_position + Vector3.UP * 0.1, Color(0.82, 0.69, 0.43), pulse_radius)
                    for nearby in get_tree().get_nodes_in_group("hostiles"):
                        if is_instance_valid(nearby) and nearby.global_position.distance_to(global_position) <= pulse_radius:
                            nearby.set_meta("attack_winding_up", false)
                            _damage_hostile(nearby as Area3D, pulse_damage)
                            _show_target_effect(nearby as Node3D, Color(0.82, 0.69, 0.43))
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
            guard_multiplier = _guard_multiplier()
            guarded_hit = true
            var block_world := get_tree().current_scene
            if is_instance_valid(block_world):
                block_world.call("show_message", "Guard absorbs most of the blow.")
                block_world.call("trigger_player_animation", "block")
        else:
            guarding = false
            var break_world := get_tree().current_scene
            if is_instance_valid(break_world):
                break_world.call("show_message", "Your guard breaks!")
    amount = _mitigate_incoming_damage(amount, guard_multiplier if guarded_hit else 1.0)
    if health_ward > 0:
        var absorbed := mini(health_ward, amount)
        health_ward -= absorbed
        amount -= absorbed
        var ward_world := get_tree().current_scene
        if is_instance_valid(ward_world):
            ward_world.call("show_message", "The stored ward takes the blow.")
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

func _dodge_travel_speed() -> float:
    # The Gullwatch Corsair Coat's perk changes travel distance without
    # extending invulnerability or shortening the existing dodge timing.
    return 14.4 if equipped_armor_id == "gullwatch_corsair_coat" else 12.0

func _resolve_perfect_dodge() -> void:
    if not has_skill("veildancer_afterimage") and not has_skill("veildancer_hollow_feint"):
        return
    var pulse_radius := 3.8 if has_skill("veildancer_afterimage") else 2.8
    if has_skill("veildancer_hollow_feint"):
        stamina = minf(MAX_STAMINA, stamina + 12.0)
    var world := get_tree().current_scene
    _spawn_spell_ring(global_position + Vector3.UP * 0.1, Color(0.44, 0.66, 0.72), pulse_radius)
    var interrupted := 0
    for hostile in get_tree().get_nodes_in_group("hostiles"):
        if not is_instance_valid(hostile) or hostile.global_position.distance_to(global_position) > pulse_radius:
            continue
        hostile.set_meta("attack_winding_up", false)
        hostile.set_meta("frost_slow_timer", maxf(1.1, float(hostile.get_meta("frost_slow_timer", 0.0))))
        if is_instance_valid(world):
            world.enemy_windup_timers[hostile.get_instance_id()] = 0.0
        _show_target_effect(hostile as Node3D, Color(0.44, 0.66, 0.72))
        interrupted += 1
    if interrupted > 0 and is_instance_valid(world):
        world.call("show_message", "The strike passes through a false trail. Nearby attackers lose their rhythm.")
    if is_instance_valid(world):
        world.call("_update_hud")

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
    mark_safe_recovery_completed()
    invulnerability_timer = 1.5
    get_tree().current_scene._update_hud()
    get_tree().current_scene.show_message("You awaken near the village well. Your quest progress remains.")

func _interact():
    var active_world := get_tree().current_scene
    if active_world != null and active_world.get("dialogue_choice_active") == true:
        return
    if not is_instance_valid(pivot):
        return
    _refresh_camera_cache()
    var camera := _cached_camera
    if camera == null:
        return
    var target := _interaction_target_for_camera(camera)
    if not is_instance_valid(target):
        get_tree().current_scene.show_message("Move closer and look toward a person, marked object, or item, then press E.")
        return
    if target.has_meta("traversal_destination"):
        _begin_authored_traversal(target)
        return
    if target.has_meta("pickup_type"):
        _collect_pickup(target)
        return
    if target.has_meta("flora_id"):
        var flora_response: String = str(active_world.call("gather_flora", target))
        active_world.call("show_message", flora_response)
        return
    if target.has_meta("interactable"):
        var response: Variant = active_world.call("interact_with", target)
        if response == null:
            return
        if _as_bool(active_world.get("dialogue_choice_active")):
            active_world.call("set_dialogue_choice_line", str(response))
        else:
            active_world.show_message(str(response))
        return
    var npc_name := str(target.get_meta("npc_name", ""))
    var line: String = str(active_world.call("advance_quest", npc_name))
    if _as_bool(active_world.get("dialogue_choice_active")):
        active_world.call("set_dialogue_choice_line", line)
    else:
        active_world.show_message(line)

func get_interaction_prompt() -> String:
    if get_tree().paused:
        return ""
    var active_world := get_tree().current_scene
    if active_world != null and _as_bool(active_world.get("dialogue_choice_active")):
        return ""
    if not is_instance_valid(pivot):
        return ""
    _refresh_camera_cache()
    var camera := _cached_camera
    if camera == null:
        return ""
    var target := _interaction_target_for_camera(camera)
    if not is_instance_valid(target):
        return ""
    if target.has_meta("traversal_destination"):
        var destination: Variant = target.get_meta("traversal_destination")
        var climb_verb := "CLIMB" if destination is Vector3 and destination.y > global_position.y + 0.4 else "DESCEND"
        var traversal_label := str(target.get_meta("traversal_label", target.get_meta("display_name", target.name)))
        return "E  " + climb_verb + "  ·  " + traversal_label.to_upper()
    if target.has_meta("pickup_type"):
        var item_name := str(target.get_meta("display_name", target.name.replace("_", " ")))
        return "E  TAKE  ·  " + item_name.to_upper()
    if target.has_meta("flora_id"):
        var flora_name := str(target.get_meta("display_name", target.name.replace("_", " ")))
        var harvested_flag := "flora_harvested_" + str(target.get_meta("flora_id"))
        return "E  GATHER  ·  " + flora_name.to_upper() if not active_world.get("world_flags").has(harvested_flag) else "GATHERED  ·  " + flora_name.to_upper()
    if target.has_meta("interactable"):
        var label := str(target.get_meta("display_name", target.name))
        var kind := str(target.get_meta("interactable", ""))
        var verb := "EXAMINE" if kind in ["inspect", "blank_census_clue", "warm_room_memory", "vesper_refrain", "ninth_witness_clue", "gullwatch_signal_evidence"] else "INTERACT"
        return "E  " + verb + "  ·  " + label.to_upper()
    var npc_name := str(target.get_meta("npc_name", target.name))
    return "E  TALK  ·  " + npc_name.to_upper()

func _begin_authored_traversal(target: Area3D) -> void:
    if authored_traversal_active or is_mounted or not is_instance_valid(target):
        return
    var destination_value: Variant = target.get_meta("traversal_destination", null)
    var start_value: Variant = target.get_meta("traversal_start", target.global_position)
    if not destination_value is Vector3 or not start_value is Vector3:
        return
    var destination: Vector3 = destination_value
    var route_start: Vector3 = start_value
    var height_change := absf(destination.y - route_start.y)
    var route_offset := destination - route_start
    var horizontal_gap := Vector2(global_position.x - route_start.x, global_position.z - route_start.z).length()
    if height_change < 0.8 or height_change > 7.0 or horizontal_gap > 4.0 or Vector2(route_offset.x, route_offset.z).length() > 2.0:
        var world := get_tree().current_scene
        if is_instance_valid(world):
            world.call("show_message", "The ladder is beyond reach. Move to its foot before climbing.")
        return
    var facing_value: Variant = target.get_meta("traversal_facing", Vector3.ZERO)
    if facing_value is Vector3 and Vector2(facing_value.x, facing_value.z).length_squared() > 0.01:
        var facing: Vector3 = facing_value
        yaw = atan2(-facing.x, -facing.z)
        rotation.y = yaw
    var world := get_tree().current_scene
    if is_instance_valid(world):
        world.call("trigger_player_animation", "climb")
        world.call("_show_tutorial", "climb_routes", "THE WATCH CLIMBS", "Look toward a marked ladder and press E to climb. The route is authored to its landing; use E at the upper rung to descend. Some high evidence and shortcuts require reaching these places on foot.")
    authored_traversal_save_position = global_position
    authored_traversal_active = true
    velocity = Vector3.ZERO
    if is_instance_valid(authored_traversal_tween):
        authored_traversal_tween.kill()
    var start_on_ground := Vector3(route_start.x, global_position.y, route_start.z)
    var climb_duration := clampf(height_change / 3.25, 0.72, 1.8)
    authored_traversal_tween = create_tween()
    authored_traversal_tween.set_pause_mode(Tween.TWEEN_PAUSE_BOUND)
    authored_traversal_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    authored_traversal_tween.tween_property(self, "global_position", start_on_ground, 0.22)
    authored_traversal_tween.tween_property(self, "global_position", destination, climb_duration)
    authored_traversal_tween.finished.connect(_finish_authored_traversal)

func _try_contextual_mantle() -> bool:
    # A forward jump can mantle only low, physically reachable obstacles. High
    # walls, story gates, moving actors, blocked landings, and overhangs keep the
    # normal jump behavior. Authored ladders remain a separate interaction.
    if authored_traversal_active or is_mounted or not is_on_floor():
        return false
    var move_input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    if move_input.y > -0.35:
        return false
    var forward := -global_transform.basis.z
    forward.y = 0.0
    if forward.length_squared() < 0.001:
        return false
    forward = forward.normalized()
    var space := get_world_3d().direct_space_state
    var chest_origin := global_position + Vector3.UP * 0.68
    var obstacle_query := PhysicsRayQueryParameters3D.create(chest_origin, chest_origin + forward * CONTEXTUAL_MANTLE_PROBE_DISTANCE)
    obstacle_query.collision_mask = collision_mask
    obstacle_query.exclude = [get_rid()]
    var obstacle_hit := space.intersect_ray(obstacle_query)
    if obstacle_hit.is_empty():
        return false
    var obstacle := obstacle_hit.get("collider") as Node
    if obstacle == null or not (obstacle is StaticBody3D or obstacle is CSGShape3D):
        return false

    # Probe the top just inside the obstacle's front edge, then a clear landing
    # beyond it. This prevents the mantle from treating a wall face as a ledge.
    var top_point := (obstacle_hit.position as Vector3) + forward * 0.22
    var top_query := PhysicsRayQueryParameters3D.create(
        Vector3(top_point.x, global_position.y + CONTEXTUAL_MANTLE_MAX_HEIGHT + 0.45, top_point.z),
        Vector3(top_point.x, global_position.y - 0.45, top_point.z)
    )
    top_query.collision_mask = collision_mask
    top_query.exclude = [get_rid()]
    var top_hit := space.intersect_ray(top_query)
    if top_hit.is_empty() or top_hit.get("collider") != obstacle:
        return false
    var obstacle_height := float(top_hit.position.y) - global_position.y
    if obstacle_height < CONTEXTUAL_MANTLE_MIN_HEIGHT or obstacle_height > CONTEXTUAL_MANTLE_MAX_HEIGHT:
        return false

    var landing_probe := top_point + forward * CONTEXTUAL_MANTLE_LANDING_OFFSET
    var landing_query := PhysicsRayQueryParameters3D.create(
        Vector3(landing_probe.x, global_position.y + CONTEXTUAL_MANTLE_MAX_HEIGHT + 0.45, landing_probe.z),
        Vector3(landing_probe.x, global_position.y - 0.28, landing_probe.z)
    )
    landing_query.collision_mask = collision_mask
    landing_query.exclude = [get_rid()]
    var landing_hit := space.intersect_ray(landing_query)
    if landing_hit.is_empty():
        return false
    var landing_height := float(landing_hit.position.y) - global_position.y
    if landing_height < -0.2 or landing_height > CONTEXTUAL_MANTLE_MAX_HEIGHT:
        return false
    var landing_position := Vector3(landing_probe.x, float(landing_hit.position.y) + 0.045, landing_probe.z)
    if not _mantle_destination_clear(landing_position):
        return false
    _begin_contextual_mantle(landing_position, obstacle_height)
    return true

func _try_ground_mount_hop() -> bool:
    if not is_mounted or is_gliding_mount or not is_on_floor() or ground_mount_hop_cooldown > 0.0:
        return false
    velocity.y = GROUND_MOUNT_HOP_VELOCITY
    ground_mount_hop_cooldown = 0.65
    var world := get_tree().current_scene
    if is_instance_valid(world) and world.has_method("trigger_player_animation"):
        world.call("trigger_player_animation", "jump")
    return true

func _mantle_destination_clear(landing_position: Vector3) -> bool:
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.37
    capsule.height = 1.8
    var query := PhysicsShapeQueryParameters3D.new()
    query.shape = capsule
    query.transform = Transform3D(Basis.IDENTITY, landing_position + Vector3.UP * 0.9)
    query.collision_mask = collision_mask
    query.exclude = [get_rid()]
    return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()

func _begin_contextual_mantle(destination: Vector3, obstacle_height: float) -> void:
    var start := global_position
    authored_traversal_save_position = start
    authored_traversal_active = true
    velocity = Vector3.ZERO
    if is_instance_valid(authored_traversal_tween):
        authored_traversal_tween.kill()
    var arc_height := maxf(obstacle_height + 0.48, 1.0)
    var midpoint := start.lerp(destination, 0.52)
    midpoint.y = maxf(start.y, destination.y) + arc_height
    authored_traversal_tween = create_tween()
    authored_traversal_tween.set_pause_mode(Tween.TWEEN_PAUSE_BOUND)
    authored_traversal_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    authored_traversal_tween.tween_property(self, "global_position", midpoint, 0.18)
    authored_traversal_tween.tween_property(self, "global_position", destination, 0.24)
    authored_traversal_tween.finished.connect(_finish_authored_traversal)
    var world := get_tree().current_scene
    if is_instance_valid(world) and world.has_method("trigger_player_animation"):
        world.call("trigger_player_animation", "climb")

func _finish_authored_traversal() -> void:
    if not authored_traversal_active:
        return
    authored_traversal_active = false
    velocity = Vector3.ZERO
    var world := get_tree().current_scene
    if is_instance_valid(world):
        world.call("_update_hud")

func _interaction_target_for_camera(camera: Camera3D) -> Area3D:
    var from := camera.global_position
    var to := from + (-camera.global_transform.basis.z) * 5.0
    var query := PhysicsRayQueryParameters3D.create(from, to)
    query.collide_with_areas = true
    query.exclude = [get_rid()]
    var result: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
    var target: Area3D
    if result and result.collider is Area3D:
        var hit_area := result.collider as Area3D
        if hit_area.has_meta("pickup_type") or hit_area.has_meta("interactable") or hit_area.has_meta("flora_id") or str(hit_area.get_meta("npc_name", "")) != "":
            return hit_area
    return _interaction_target_from_view(camera)

func _interaction_target_from_view(camera: Camera3D) -> Area3D:
    var forward := -camera.global_transform.basis.z.normalized()
    var best: Area3D
    var best_score := INF
    var now_msec := Time.get_ticks_msec()
    if not _interaction_target_roster_initialized or now_msec - _interaction_target_roster_refreshed_msec >= INTERACTION_TARGET_CACHE_REFRESH_MSEC:
        _interaction_target_roster.clear()
        for candidate in get_tree().get_nodes_in_group("player_interaction_targets"):
            if is_instance_valid(candidate) and candidate is Area3D:
                _interaction_target_roster.append(weakref(candidate))
        _interaction_target_roster_refreshed_msec = now_msec
        _interaction_target_roster_initialized = true
    for candidate_ref in _interaction_target_roster:
        var candidate := candidate_ref.get_ref() as Area3D
        if not is_instance_valid(candidate) or candidate.is_queued_for_deletion() or not candidate.is_inside_tree() or not candidate.is_in_group("player_interaction_targets"):
            continue
        var area := candidate
        if not area.is_visible_in_tree():
            continue
        var is_person := area.has_meta("npc_name") and not area.has_meta("interactable") and not area.has_meta("pickup_type") and not area.has_meta("flora_id")
        # Range is measured from Kael, not from the camera behind him. Otherwise
        # the camera arm consumes most of the interaction radius and the prompt
        # disappears while a character still looks close enough to talk to.
        var player_distance := global_position.distance_to(area.global_position)
        var interaction_reach := 5.0 if is_person else 3.7
        if player_distance > interaction_reach:
            continue
        var focus_point := area.global_position + Vector3(0.0, 1.05, 0.0)
        var offset := focus_point - camera.global_position
        var distance := offset.length()
        if distance < 0.2:
            continue
        var along_view := offset.dot(forward)
        if along_view <= 0.0:
            continue
        var side_offset := (offset - forward * along_view).length()
        var side_limit := 3.4 if is_person else 1.9
        if side_offset > side_limit:
            continue
        var score := distance + side_offset * 1.8
        if score < best_score:
            best = area
            best_score = score
    return best

func _recover_if_below_world() -> void:
    if ground_recovery_cooldown > 0.0:
        return
    var active_world := get_tree().current_scene
    if not is_instance_valid(active_world) or not active_world.has_method("_terrain_height"):
        return
    var expansion := active_world.get_node_or_null("V40OpenWorldExpansion")
    if expansion != null and str(expansion.get("current_interior")) != "":
        return
    if _as_bool(active_world.get("final_arena_active")):
        return
    # The regional boss chambers are authored below the outdoor terrain. They
    # intentionally have floors at a much lower Y coordinate, so comparing
    # them with the outdoor heightfield would incorrectly teleport a player
    # back to the surface while entering or fighting inside one.
    if active_world.has_method("_player_is_in_authored_sublevel") and _as_bool(active_world.call("_player_is_in_authored_sublevel")):
        return
    # Once terrain sectors are active, use the same sampled surface that owns
    # their collision. The legacy island sampler is invalid in streamed country;
    # comparing against it can falsely treat a causeway traveler as below-world
    # and send them back to the Valdris spawn.
    var ground_height := float(active_world.call("_terrain_height", global_position.x, global_position.z))
    if active_world.has_method("_streamed_terrain_height"):
        ground_height = float(active_world.call("_streamed_terrain_height", global_position.x, global_position.z))
    if global_position.y >= ground_height - 1.0:
        return
    var edge := float(active_world.call("_island_edge_factor", global_position.x, global_position.z)) if active_world.has_method("_island_edge_factor") else 0.0
    if edge > 1.0:
        global_position = spawn_position
        ground_height = float(active_world.call("_terrain_height", global_position.x, global_position.z))
        active_world.call("show_message", "The broken road gives way. Kael wakes on solid ground near Valdris.")
    global_position.y = ground_height + 0.035
    velocity = Vector3.ZERO
    ground_recovery_cooldown = 1.0
    active_world.call("_update_hud")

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
    var marker_color := Color(1.0, 0.62, 0.25) if _as_bool(target.get_meta("boss", false)) else Color(0.36, 0.82, 0.92)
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
    if not _as_bool(locked_target.get_meta("hostile", false)) or locked_target.is_queued_for_deletion():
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
    if is_instance_valid(sfx_player):
        var swing_path := "res://audio/combat_blade_heavy.wav" if is_heavy else "res://audio/combat_blade_quick.wav"
        if equipped_weapon_type == "bow":
            swing_path = "res://audio/combat_arrow_release.wav"
        if ResourceLoader.exists(swing_path):
            sfx_player.stream = load(swing_path) as AudioStream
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
            if not (collider is Area3D) or not _as_bool(collider.get_meta("hostile", false)):
                continue
            var offset: Vector3 = collider.global_position - global_position
            var distance := offset.length()
            if distance < nearest_distance and forward.dot(offset.normalized()) > 0.05:
                target = collider as Area3D
                nearest_distance = distance
    if is_instance_valid(target):
        var hit_damage := _calculate_melee_hit_damage(is_heavy, combo_step)
        if next_dodge_strike:
            next_dodge_strike = false
        _damage_hostile(target, hit_damage)
        _apply_weapon_effect(target, is_heavy)
        if is_heavy:
            _apply_heavy_armor_stagger(target)
        if is_heavy and has_skill("vanguard_driving_blow"):
            target.set_meta("attack_winding_up", false)
            target.set_meta("frost_slow_timer", maxf(0.9, float(target.get_meta("frost_slow_timer", 0.0))))
            target.global_position += -global_transform.basis.z * 0.75
            var driving_world := get_tree().current_scene
            if is_instance_valid(driving_world):
                driving_world.enemy_windup_timers[target.get_instance_id()] = 0.0
        if combo_step == 3 and has_skill("veildancer_open_vein"):
            _apply_damage_over_time(target, "bleed", 4.5, 2)
            _show_target_effect(target, Color(0.70, 0.16, 0.24))
        if is_heavy and has_skill("runeknight_etching"):
            _apply_damage_over_time(target, "bleed", 4.5, 2)
            _show_target_effect(target, Color(0.66, 0.12, 0.20))
        if is_heavy and has_skill("runeknight_resonance"):
            target.set_meta("rune_resonance_until_msec", Time.get_ticks_msec() + 6000)
        if is_heavy and has_skill("runeknight_iron_breath") and not _as_bool(target.get_meta("defeated", false)):
            stamina = minf(MAX_STAMINA, stamina + 10.0)
        if is_heavy:
            target.set_meta("frost_slow_timer", maxf(0.45, float(target.get_meta("frost_slow_timer", 0.0))))

func _apply_weapon_effect(target: Area3D, is_heavy: bool = false) -> void:
    if not is_instance_valid(target) or _as_bool(target.get_meta("defeated", false)):
        return
    var info := get_weapon_info(equipped_weapon_id)
    var effect := str(info.get("effect", WEAPON_EFFECTS.get(equipped_weapon_id, "")))
    var world := get_tree().current_scene
    match effect:
        "cinder", "heartfire":
            _apply_damage_over_time(target, "burn", 5.6 if equipped_armor_id == "underfurnace_plate" else 4.2, (2 if _has_relic("cinderwatch_coal_eye") else 1) if effect == "cinder" else 2)
            _show_target_effect(target, Color(1.0,0.33,0.10))
        "bleed", "rune_mark", "rootsong":
            _apply_damage_over_time(target, "bleed", 4.5, 1 + (1 if has_skill("runeknight_etching") else 0))
            _show_target_effect(target, Color(0.66,0.12,0.20))
        "interrupt", "stagger", "bell_stun", "royal_breaker", "crown_breaker":
            _interrupt_target(target, 1.0 if equipped_armor_id == "saltmothers_scale" else 0.8)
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
            if effect == "family_echo" and _as_bool(target.get_meta("boss", false)):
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

func _apply_damage_over_time(target: Area3D, effect: String, duration: float, damage: int, spell_source: bool = false) -> void:
    if not is_instance_valid(target) or _as_bool(target.get_meta("defeated", false)):
        return
    var timer_key := effect + "_timer"
    var tick_key := effect + "_tick_timer"
    var damage_key := effect + "_damage"
    var spell_source_key := effect + "_spell_source"
    var was_active := float(target.get_meta(timer_key, 0.0)) > 0.0
    target.set_meta(timer_key, maxf(float(target.get_meta(timer_key, 0.0)), duration))
    target.set_meta(damage_key, maxi(int(target.get_meta(damage_key, 0)), damage))
    target.set_meta(spell_source_key, spell_source or _as_bool(target.get_meta(spell_source_key, false)))
    if not was_active:
        target.set_meta(tick_key, 0.65)

func _tick_hostile_damage_over_time(delta: float) -> void:
    hostile_status_tick_clock += delta
    if hostile_status_tick_clock < 0.25:
        return
    var step := minf(hostile_status_tick_clock, 0.35)
    hostile_status_tick_clock = 0.0
    for hostile in get_tree().get_nodes_in_group("hostiles"):
        if not is_instance_valid(hostile) or _as_bool(hostile.get_meta("defeated", false)):
            continue
        for effect in ["burn", "bleed"]:
            var timer_key: String = str(effect) + "_timer"
            var tick_key: String = str(effect) + "_tick_timer"
            var remaining := maxf(0.0, float(hostile.get_meta(timer_key, 0.0)) - step)
            if remaining <= 0.0:
                hostile.set_meta(timer_key, 0.0)
                hostile.set_meta(tick_key, 0.0)
                hostile.set_meta(str(effect) + "_spell_source", false)
                continue
            hostile.set_meta(timer_key, remaining)
            var next_tick := float(hostile.get_meta(tick_key, 0.65)) - step
            if next_tick <= 0.0:
                var tick_damage := maxi(1, int(hostile.get_meta(effect + "_damage", 1)))
                _damage_hostile(hostile as Area3D, tick_damage, true, _as_bool(hostile.get_meta(str(effect) + "_spell_source", false)))
                if not is_instance_valid(hostile) or _as_bool(hostile.get_meta("defeated", false)):
                    break
                _show_target_effect(hostile as Area3D, Color(1.0, 0.35, 0.12) if effect == "burn" else Color(0.66, 0.12, 0.20))
                next_tick = 1.0
            hostile.set_meta(tick_key, next_tick)

func _fire_arrow(is_heavy: bool) -> void:
    var arrow_world := get_tree().current_scene
    if is_instance_valid(arrow_world):
        arrow_world.call("play_world_sfx", "combat_arrow_flight")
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
    if hit and hit.collider is Area3D and _as_bool(hit.collider.get_meta("hostile", false)):
        var bow_damage := _calculate_bow_hit_damage(is_heavy)
        _damage_hostile(hit.collider as Area3D, bow_damage)
        _apply_weapon_effect(hit.collider as Area3D, is_heavy)
        if has_skill("wayfarer_longshot"):
            hit.collider.set_meta("frost_slow_timer", maxf(0.55, float(hit.collider.get_meta("frost_slow_timer", 0.0))))
        if has_skill("wayfarer_marked_prey") and not _as_bool(hit.collider.get_meta("defeated", false)):
            hit.collider.set_meta("wayfarer_marked_until_msec", Time.get_ticks_msec() + 5000)
            _show_target_effect(hit.collider as Node3D, Color(0.72, 0.82, 0.53))
    var tween := create_tween()
    tween.tween_property(arrow, "global_position", origin + forward * travel, 0.16 + travel * 0.009)
    tween.tween_callback(arrow.queue_free)

func _damage_hostile(target: Area3D, amount: int, quiet: bool = false, spell_hit: bool = false):
    if _as_bool(target.get_meta("defeated", false)):
        return
    var impact_world := get_tree().current_scene
    if is_instance_valid(impact_world):
        var foe_name := str(target.get_meta("npc_name", "")).to_lower()
        var impact_sound := "combat_impact_flesh"
        if "colossus" in foe_name or "stone" in foe_name or "golem" in foe_name:
            impact_sound = "combat_impact_stone"
        elif "warden" in foe_name or "sentinel" in foe_name or "knight" in foe_name or "admiral" in foe_name or "armored" in foe_name:
            impact_sound = "combat_impact_armor"
        impact_world.call("play_world_sfx", impact_sound)
    var now_msec := Time.get_ticks_msec()
    if int(target.get_meta("oath_exposed_until_msec", 0)) > now_msec:
        amount += 2
        target.set_meta("oath_exposed_until_msec", 0)
        _show_target_effect(target, Color(0.92, 0.78, 0.48))
    if int(target.get_meta("wayfarer_marked_until_msec", 0)) > now_msec:
        amount += 2
        target.set_meta("wayfarer_marked_until_msec", 0)
        _show_target_effect(target, Color(0.72, 0.82, 0.53))
    if _should_consume_rune_resonance(spell_hit, has_skill("runeknight_resonance"), int(target.get_meta("rune_resonance_until_msec", 0)), now_msec):
        amount += 3
        target.set_meta("rune_resonance_until_msec", 0)
        _show_target_effect(target, Color(0.86, 0.68, 0.34))
    var discipline_damage := int((player_level - 1) / 6)
    if spell_hit and archetype == "Spellweaver":
        discipline_damage += 1
    if spell_hit and has_skill("spellweaver_focused_impact"):
        discipline_damage += 1
    amount += discipline_damage
    var remaining := int(target.get_meta("health", 1)) - amount
    target.set_meta("health", remaining)
    if spell_hit:
        _store_spell_damage_as_ward(amount)
    var combat_world := get_tree().current_scene
    if is_instance_valid(combat_world):
        combat_world.call("trigger_actor_animation", target, "hit" if amount < 3 else "stagger")
    var push_direction := -global_transform.basis.z
    push_direction.y = 0.0
    if amount >= 3:
        target.global_position += push_direction.normalized() * (0.46 if equipped_armor_id == "saltmothers_scale" else 0.28)
    else:
        target.global_position += push_direction.normalized() * (0.17 if equipped_armor_id == "saltmothers_scale" else 0.10)
    if remaining > 0 and _as_bool(target.get_meta("boss", false)) and remaining <= 5 and not _as_bool(target.get_meta("boss_phase_two", false)):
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
        if _as_bool(target.get_meta("defeated", false)):
            return
        target.set_meta("defeated", true)
        target.remove_from_group("hostiles")
        target.set_meta("health", 0)
        if has_skill("spellweaver_aether_siphon"):
            mana = mini(get_max_mana(), mana + 7)
        if has_skill("veildancer_second_wind"):
            stamina = minf(MAX_STAMINA, stamina + 16.0)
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
    elif not quiet:
        get_tree().current_scene.show_message(str(target.get_meta("npc_name", "The enemy")) + " recoils. " + str(remaining) + " strength remains.")

func _complete_hostile_defeat(target: Area3D, enemy_name: String, loot_position: Vector3) -> void:
    # Keep the defeated rig visible long enough for its one-shot death pose.
    await get_tree().create_timer(0.96).timeout
    if is_instance_valid(target):
        target.queue_free()
    var world := get_tree().current_scene
    if is_instance_valid(world):
        if _should_drop_hollowborn_cache(enemy_name):
            world.call("drop_loot", loot_position)
        world.call("on_hostile_defeated", enemy_name, str(target.get_meta("loot_item_id", "")) if is_instance_valid(target) else "")

func _should_drop_hollowborn_cache(enemy_name: String) -> bool:
    return enemy_name == "Hollowborn"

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
    unlock_world.call("_show_tutorial", "aether_basics", "AETHER ANSWERS", "Right mouse casts the attuned art. Press C to cycle learned spells; each art spends Aether. Open Help / Field Manual for the arts and their controls.")
    unlock_world.call("save_progress_silent")
    unlock_world.call("_update_hud")

func _cast_spell():
    var action_world := get_tree().current_scene
    if is_instance_valid(action_world):
        action_world.call("trigger_player_animation", "cast")
        action_world.call("_show_tutorial", "aether_basics", "AETHER ANSWERS", "Right mouse casts the attuned art. Press C to cycle learned spells; each art spends Aether. Open Help / Field Manual for the arts and their controls.")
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
            if has_skill("oathkeeper_witness_ward"):
                stamina = minf(MAX_STAMINA, stamina + 22.0)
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
    var cinder_set := equipped_armor_id == "underfurnace_plate" and _has_relic("cinderwatch_coal_eye")
    var cinder_radius := 7.2 if cinder_set else 6.2
    _spawn_spell_ring(global_position + Vector3.UP * 0.10, Color(0.97,0.33,0.11), cinder_radius)
    for hostile in get_tree().get_nodes_in_group("hostiles"):
        if not is_instance_valid(hostile):
            continue
        var offset: Vector3 = hostile.global_position - global_position
        var flat := Vector3(offset.x,0.0,offset.z)
        if flat.length() > cinder_radius or (flat.length() > 0.1 and forward.dot(flat.normalized()) < -0.15):
            continue
        _damage_hostile(hostile as Area3D, 4 + (1 if cinder_set else 0), false, true)
        _apply_damage_over_time(hostile as Area3D, "burn", 6.5 if equipped_armor_id == "underfurnace_plate" else 4.5, 3 if _has_relic("cinderwatch_coal_eye") else 2, true)
        _show_target_effect(hostile as Area3D, Color(1.0,0.30,0.07))
    if is_instance_valid(world):
        world.call("show_message", "Cinderwake — the ash remembers how to burn.")

func _cast_stonewake() -> void:
    var world := get_tree().current_scene
    _spawn_spell_ring(global_position + Vector3.UP * 0.1, Color(0.63,0.55,0.39), 6.0)
    for hostile in get_tree().get_nodes_in_group("hostiles"):
        if not is_instance_valid(hostile) or hostile.global_position.distance_to(global_position) > 6.0:
            continue
        _damage_hostile(hostile as Area3D, 3, false, true)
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
        _damage_hostile(nearest, 6, false, true)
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
            _damage_hostile(target, damage, false, true)
            if knockback > 0.0 and is_instance_valid(target):
                var push: Vector3 = (target.global_position - global_position).normalized()
                target.global_position += Vector3(push.x, 0.0, push.z) * knockback * (1.5 if equipped_armor_id == "saltmothers_scale" else 1.0)
            if applies_slow and is_instance_valid(target):
                target.set_meta("frost_slow_timer", 4.25 if selected_spell == 3 else 3.5)
                _show_target_effect(target, Color(0.25, 0.64, 0.22) if selected_spell == 3 else Color(0.28, 0.72, 1.0))
                if _as_bool(target.get_meta("boss", false)):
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
            hostile.global_position += Vector3(offset.x, 0.0, offset.z).normalized() * (4.5 if equipped_armor_id == "saltmothers_scale" else 3.0)
        _damage_hostile(hostile as Area3D, 2, false, true)
        _interrupt_target(hostile as Area3D, 0.95 if equipped_armor_id == "saltmothers_scale" else 0.6)
        _show_target_effect(hostile, Color(0.25, 0.74, 0.94))
    if is_instance_valid(world):
        world.call("show_message", "Tidecall — the old sea gives you room to breathe.")

func _cast_eightfold_chorus() -> void:
    var restored := mini(22, get_max_health() - health)
    health = mini(get_max_health(), health + 22)
    mana = mini(get_max_mana(), mana + 12)
    stamina = minf(MAX_STAMINA, stamina + 32.0)
    if has_skill("oathkeeper_witness_ward"):
        stamina = minf(MAX_STAMINA, stamina + 18.0)
    _spawn_spell_ring(global_position + Vector3.UP * 0.12, Color(0.86, 0.73, 0.40), 8.0)
    var world := get_tree().current_scene
    for hostile in get_tree().get_nodes_in_group("hostiles"):
        if not is_instance_valid(hostile) or hostile.global_position.distance_to(global_position) > 6.0:
            continue
        hostile.set_meta("attack_winding_up", false)
        if is_instance_valid(world):
            world.enemy_windup_timers[hostile.get_instance_id()] = 0.0
        _damage_hostile(hostile as Area3D, 2, false, true)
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
            hostile.global_position += away.normalized() * knockback * (1.5 if equipped_armor_id == "saltmothers_scale" else 1.0)
        _damage_hostile(hostile as Area3D, damage, false, true)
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
        grant_catalog_item("millwarden_blade", 1, true)
        get_tree().current_scene.show_message("Millwarden Blade recorded. Equip it from the Field Compendium when you are ready.")
    elif pickup_type == "ashguard":
        unlock_armor("ashguard_mantle", false)
        get_tree().current_scene.show_message("Ashguard Mantle recorded. Equip it from the Equipment page when you are ready.")
    elif pickup_type == "memory_shard":
        var current_world = get_tree().current_scene
        current_world.set("memory_fragments", mini(3, int(current_world.get("memory_fragments")) + 1))
        get_tree().current_scene.show_message("Memory fragment recovered. It carries the sound of someone laughing.")
    elif pickup_type == "reliquary":
        grant_catalog_item("veyron_heirloom", 1, true)
        var relic_world = get_tree().current_scene
        if int(relic_world.get("buried_chime_state")) == 2:
            relic_world.set("buried_chime_state", 3)
            relic_world.set("objective", "A Bell Without a Hand — complete. The Veyron Heirloom is yours.")
            relic_world.call("_record_quest_event", "A Bell Without a Hand: Kael recovered the Veyron Heirloom after restoring the cellar's three-part witness rite.")
            relic_world.call("_discover_codex_entry", "A BELL WITHOUT A HAND — The Veyron household hid its blade beneath Valdris after refusing the first Crown census. Their rite preserved three witnesses: a home, a bell, and the right to leave a line blank. The Crown's purge began when refusal was recast as treason.")
            relic_world.call("show_message", "The Veyron Heirloom is yours to carry. Its maker left a final memory: a woman hides the blade beneath Valdris after her family refuses the Crown's first census. The blank line was not an omission. It was their answer. Equip it from the Field Compendium when you are ready.")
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
