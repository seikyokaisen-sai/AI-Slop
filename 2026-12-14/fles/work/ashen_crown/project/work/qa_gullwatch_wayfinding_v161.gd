extends SceneTree

const MainScene := preload("res://scenes/main.tscn")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var game := MainScene.instantiate()
	root.add_child(game)
	for _frame in range(6):
		await physics_frame

	var post := game.get_node_or_null("V40OpenWorldExpansion/GullwatchCityDistrict/GullwatchRouteFingerpost")
	assert(post is Node3D, "Gullwatch's market-to-harbor route needs a visible fingerpost.")
	var gate_market := post.get_node_or_null("GateMarketLabel") as Label3D
	var quay_ferry := post.get_node_or_null("QuayFerryLabel") as Label3D
	assert(gate_market != null and gate_market.text == "GATE / MARKET  >", "The eastward finger must identify the gate and market.")
	assert(quay_ferry != null and quay_ferry.text == "<  QUAY / FERRY", "The westward finger must identify the quay and ferry.")
	assert(gate_market.billboard == BaseMaterial3D.BILLBOARD_ENABLED and quay_ferry.billboard == BaseMaterial3D.BILLBOARD_ENABLED, "Both route labels must remain readable from the approach.")
	assert(not _contains_collision_object(post), "The wayfinding prop must remain visual-only and add no collision.")
	assert(is_equal_approx(post.position.x, -309.0) and is_equal_approx(post.position.z, 20.0), "The fingerpost must sit at the open market-to-harbor junction.")
	print("GULLWATCH_WAYFINDING_V161 passed: market fingerpost labels gate/market east and quay/ferry west; visual-only.")
	game.queue_free()
	await process_frame
	quit(0)

func _contains_collision_object(node: Node) -> bool:
	if node is CollisionObject3D:
		return true
	for child in node.get_children():
		if _contains_collision_object(child):
			return true
	return false
