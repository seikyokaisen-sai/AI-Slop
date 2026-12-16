extends SceneTree

const FILES := [
	"res://world_assets/kenney_castle_trial/tower-hexagon-base.glb",
	"res://world_assets/kenney_castle_trial/tower-hexagon-mid.glb",
	"res://world_assets/kenney_castle_trial/tower-hexagon-roof.glb",
	"res://world_assets/kenney_castle_trial/tower-hexagon-top.glb",
	"res://world_assets/kenney_castle_trial/wall-corner.glb",
	"res://world_assets/kenney_castle_trial/wall-corner-half-tower.glb",
	"res://world_assets/kenney_castle_trial/wall-narrow-stairs.glb",
	"res://world_assets/kenney_nature_trial/tree_pineTallA_detailed.glb",
	"res://world_assets/kenney_nature_trial/tree_pineTallB_detailed.glb",
	"res://world_assets/kenney_nature_trial/tree_oak_dark.glb",
	"res://world_assets/kenney_nature_trial/rock_largeA.glb",
	"res://world_assets/kenney_nature_trial/rock_tallA.glb",
	"res://world_assets/kenney_nature_trial/stone_smallFlatA.glb"
]

func _initialize() -> void:
	call_deferred("_inspect")

func _inspect() -> void:
	for path in FILES:
		var packed := load(path) as PackedScene
		assert(packed != null, "Could not load %s" % path)
		var instance := packed.instantiate()
		root.add_child(instance)
		await process_frame
		var bounds := AABB()
		var found := false
		var mesh_count := 0
		for mesh_node in _walk(instance):
			if mesh_node is MeshInstance3D and mesh_node.mesh != null:
				var mesh := mesh_node as MeshInstance3D
				var mesh_bounds := mesh.global_transform * mesh.get_aabb()
				bounds = mesh_bounds if not found else bounds.merge(mesh_bounds)
				found = true
				mesh_count += 1
		assert(found, "%s has no meshes" % path)
		print("PASS %s bounds=%s at=%s mesh_nodes=%d" % [path.get_file(), bounds.size, bounds.position, mesh_count])
		instance.queue_free()
	await process_frame
	quit(0)

func _walk(node: Node) -> Array[Node]:
	var result: Array[Node] = [node]
	for child in node.get_children():
		result.append_array(_walk(child))
	return result
