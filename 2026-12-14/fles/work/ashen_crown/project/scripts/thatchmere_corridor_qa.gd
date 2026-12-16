extends Node
class TestPlayer extends Node:
	var xp := 0
	var items: Array[String] = []
	var xp_awards: Array[String] = []
	func grant_experience(amount: int, _source: String = "") -> void: xp += amount
	func grant_experience_once(amount: int, award_id: String, _source: String = "") -> bool:
		if xp_awards.has(award_id): return false
		xp_awards.append(award_id); xp += amount; return true
	func grant_catalog_item(item_id: String, _count: int = 1, _announce: bool = true) -> bool:
		if items.has(item_id): return false
		items.append(item_id); return true

class TestWorld extends Node:
	var world_flags: Array = []
	var player := TestPlayer.new()
	var journal: Array[String] = []
	var last_message := ""
	var choice_prompt := ""
	var choices: Array = []
	var saves := 0
	func _init() -> void: add_child(player)
	func _streamed_terrain_height(x: float, z: float) -> float: return 0.6 * sin(x * 0.003) + 0.4 * cos(z * 0.004)
	func _terrain_height(x: float, z: float) -> float: return _streamed_terrain_height(x,z)
	func _record_quest_event(line: String) -> void: if not journal.has(line): journal.append(line)
	func _discover_codex_entry(_line: String) -> void: pass
	func save_progress_silent() -> bool: saves += 1; return true
	func show_message(line: String) -> void: last_message=line
	func begin_dialogue_choice(prompt: String, options: Array) -> void: choice_prompt=prompt; choices=options

func _ready() -> void:
	var world=TestWorld.new(); world.name="HarnessHost"; add_child(world)
	var corridor=(load("res://scenes/thatchmere_corridor.tscn") as PackedScene).instantiate()
	corridor.attach_world(world)
	await get_tree().process_frame
	assert(corridor.handles_interaction("parish_toll_ledger"))
	assert(corridor.handles_npc("Ada Venn") and corridor.handles_npc("Sella Morn") and corridor.handles_npc("Reed Marshal"))
	assert(corridor.get_node_or_null("TollHouse/InteriorFloor") != null)
	assert(corridor.areas.size() >= 6)
	var decks: Array[Node] = []
	for child in corridor.get_children():
		if str(child.name).begins_with("CausewayDeck_"): decks.append(child)
	assert(decks.size()==94, "Causeway segment count changed")
	var first_deck: Node3D=corridor.get_node("CausewayDeck_000")
	var last_deck: Node3D=corridor.get_node("CausewayDeck_093")
	assert(absf(corridor.global_position.x+first_deck.position.x-(-240.0)) < 5.0)
	assert(absf(corridor.global_position.x+last_deck.position.x-(-980.0)) < 5.0)
	var first_body=corridor.get_child(first_deck.get_index()+1) as StaticBody3D
	assert(first_body != null and first_body.get_child(0) is CollisionShape3D, "Causeway deck lacks matching solid collision")
	assert(corridor.actors["Ada Venn"].get_node("CharacterRig/IdleArm") != corridor.actors["Sella Morn"].get_node("CharacterRig/IdleArm"))
	assert(corridor.get_node("TollHouse").get_node("LedgerBook") != null)
	assert(corridor.actors["Reed Marshal"].get_node("MarshalSilhouette") != null)
	assert(corridor.get_node("PublicRosterCopy") != null and corridor.get_node("AnonymousRouteSheet") != null and corridor.get_node("CommunityRecordBox") != null)
	corridor.advance_npc("Ada Venn")
	corridor.advance_npc("Reed Marshal")
	assert(world.last_message.contains("Not lost"))
	corridor.interact("parish_toll_ledger")
	corridor.interact("parish_lintel_tally")
	corridor.interact("parish_ferry_manifest")
	corridor.advance_npc("Reed Marshal")
	assert(world.last_message.contains("Eight crossed"))
	corridor.interact("parish_bell_signal")
	assert(bool(world.world_flags.has("thatchmere_evidence_toll_ledger")))
	assert(bool(world.world_flags.has("thatchmere_evidence_lintel_tally")))
	assert(bool(world.world_flags.has("thatchmere_testimony_sella")))
	assert(bool(world.world_flags.has("thatchmere_route_signal_set")))
	assert(not corridor.reed_marshal.visible)
	corridor.interact("parish_noticeboard")
	assert(world.choices.size()==3)
	assert(corridor.resolve_choice("thatchmere_record_community"))
	assert(world.world_flags.has("thatchmere_parish_choice=community"))
	assert(corridor.board_label.text.contains("ASK THE HOUSEHOLDS"))
	assert(world.player.xp==180 and world.player.items.has("briar_reed_knot"))
	corridor.resolve_choice("thatchmere_record_public")
	assert(world.player.xp==180 and world.player.items.count("briar_reed_knot")==1)
	var restored=(load("res://scenes/thatchmere_corridor.tscn") as PackedScene).instantiate()
	world.add_child(restored); restored.attach_world(world); await get_tree().process_frame
	assert(restored.board_label.text.contains("ASK THE HOUSEHOLDS"))
	print("THATCHMERE_QA_PASS: build, interior, stable dispatch IDs, three evidence channels, signal resolution, choice aftermath, reward, save restore")
	get_tree().quit(0)



