extends SceneTree

const MAIN_SCENE := preload("res://scenes/main.tscn")

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var world = MAIN_SCENE.instantiate()
    root.add_child(world)
    current_scene = world
    await process_frame
    world.save_path = "user://qa_achievement_test.tmp.cfg"
    world.quest_stage = 3
    world.advance_quest("Mira")
    assert(world.world_flags.has("achievement_chapter_one"), "chapter_one should unlock on prologue completion")
    world._resolve_dialogue_choice("census_shelter")
    assert(world.world_flags.has("census_sheltered"), "census shelter choice should resolve")
    assert(world.world_flags.has("achievement_rook_heard"), "rook_heard should unlock for census resolution")
    var player = world.player
    var catalogs: Array = [player.get_weapon_catalog(), player.get_armor_catalog(), player.get_relic_catalog()]
    var ownership_prefixes: Array[String] = ["owned_weapon_", "owned_armor_", "owned_relic_"]
    for catalog_index in range(catalogs.size()):
        for item in catalogs[catalog_index]:
            world.world_flags.append(ownership_prefixes[catalog_index] + str(item.get("id", "")))
    player.check_equipment_achievements()
    assert(world.world_flags.has("achievement_armory_25"), "25 distinct equipment should unlock armory achievement")
    var relics: Array = player.get_relic_catalog()
    assert(relics.size() >= 2, "two relic definitions required")
    player.equip_relic(0, str(relics[0]["id"]))
    assert(not world.world_flags.has("achievement_relic_pair"), "one relic must not unlock pair achievement")
    player.equip_relic(1, str(relics[1]["id"]))
    assert(world.world_flags.has("achievement_relic_pair"), "two different equipped relics should unlock pair achievement")
    player.check_equipment_achievements()
    assert(world.world_flags.count("achievement_armory_25") == 1, "armory achievement must be idempotent")
    print("PASS: chapter, census, armory, relic-pair, idempotence")
    var qa_save := ProjectSettings.globalize_path("user://qa_achievement_test.tmp.cfg")
    if FileAccess.file_exists("user://qa_achievement_test.tmp.cfg"):
        DirAccess.remove_absolute(qa_save)
    world.queue_free()
    await process_frame
    quit(0)
