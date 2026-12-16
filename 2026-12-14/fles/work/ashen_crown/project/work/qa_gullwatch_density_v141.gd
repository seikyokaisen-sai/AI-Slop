extends SceneTree

class FakeWorld extends Node3D:
	func _terrain_height(_x: float, _z: float) -> float:
		return 0.0
	func _texture_mat(_path: String, tint: Color, _scale: float = 1.0) -> Material:
		var material := StandardMaterial3D.new()
		material.albedo_color = tint
		return material
	func _mat(tint: Color, roughness: float = 0.85) -> Material:
		var material := StandardMaterial3D.new()
		material.albedo_color = tint
		material.roughness = roughness
		return material
	func _box(parent: Node3D, size: Vector3, pos: Vector3, material: Variant, collision: bool = true) -> MeshInstance3D:
		var mesh_node := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = size
		mesh_node.mesh = box
		mesh_node.position = pos
		mesh_node.material_override = material if material is Material else _mat(material as Color)
		parent.add_child(mesh_node)
		if collision:
			var body := StaticBody3D.new()
			body.position = pos
			var shape := CollisionShape3D.new()
			var box_shape := BoxShape3D.new()
			box_shape.size = size
			shape.shape = box_shape
			body.add_child(shape)
			parent.add_child(body)
		return mesh_node
	func _make_interactable(label: String, pos: Vector3, kind: String, description: String) -> void:
		var area := Area3D.new()
		area.name = label
		area.position = Vector3(pos.x, 0.0, pos.z)
		area.set_meta("interactable", kind)
		area.set_meta("description", description)
		add_child(area)
	func _make_npc(_label: String, _pos: Vector3, _color: Color, _line: String) -> void:
		pass

class FakeExpansion extends Node3D:
	func _create_interior_door(label: String, pos: Vector3, _unused: Vector3, _description: String) -> void:
		var area := Area3D.new()
		area.name = "Door_" + label.replace(" ", "")
		area.position = Vector3(pos.x, 0.0, pos.z)
		add_child(area)

func _initialize() -> void:
	call_deferred("_verify")

func _verify() -> void:
	var world := FakeWorld.new()
	var expansion := FakeExpansion.new()
	root.add_child(world)
	root.add_child(expansion)
	var city := Node3D.new()
	city.set_script(load("res://scripts/gullwatch_city.gd"))
	city.set("world", world)
	city.set("expansion", expansion)
	root.add_child(city)
	city.call("_build_ropewalk_and_lower_harbor")
	await process_frame
	for clue in ["Ropewalk Shift Slate", "Net Loft Drying Rack", "Salt Ledger Tide Mark"]:
		assert(world.get_node_or_null(NodePath(clue)) != null, "missing harbor discovery: " + clue)
	var door := expansion.get_node_or_null("Door_GullwatchRopewalk") as Area3D
	assert(is_instance_valid(door), "ropewalk interior entry should exist")
	var rope_clue := world.get_node("Ropewalk Shift Slate") as Area3D
	assert(door.global_position.distance_to(rope_clue.global_position) >= 3.7, "entry and clue should not overlap interaction reach")
	var collision_shapes := city.find_children("*", "CollisionShape3D", true, false)
	assert(collision_shapes.size() >= 20, "new buildings should keep static collision")
	var mesh_count := city.find_children("*", "MeshInstance3D", true, false).size()
	assert(mesh_count >= 25, "district dressing should be present")
	print("GULLWATCH_DENSITY_V141_PASS: three harbor discoveries, ropewalk interior, separated interaction points, %d collision shapes, %d mesh instances" % [collision_shapes.size(), mesh_count])
	quit(0)

