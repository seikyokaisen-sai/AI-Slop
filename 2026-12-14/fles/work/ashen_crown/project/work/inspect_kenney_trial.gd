extends SceneTree

const ASSET_DIR := "res://world_assets/kenney_retro_trial/"
const ASSETS := [
	"barrels.glb", "detail-crate-ropes.glb", "dock-side.glb", "dock-corner.glb",
	"ladder.glb", "stairs-wood.glb", "pulley.glb", "pulley-crate.glb"
]

func _initialize() -> void:
	call_deferred("_inspect")

func _inspect() -> void:
	for asset_name in ASSETS:
		var packed := load(ASSET_DIR + asset_name) as PackedScene
		assert(packed != null, "Could not load %s" % asset_name)
		var instance := packed.instantiate()
		root.add_child(instance)
		await process_frame
		var combined := AABB()
		var found_mesh := false
		var mesh_count := 0
		var surface_count := 0
		for child in _walk(instance):
			if child is MeshInstance3D and child.mesh != null:
				var mesh_node := child as MeshInstance3D
				var bounds := mesh_node.global_transform * mesh_node.get_aabb()
				combined = bounds if not found_mesh else combined.merge(bounds)
				found_mesh = true
				mesh_count += 1
				surface_count += mesh_node.mesh.get_surface_count()
		assert(found_mesh, "%s contains no MeshInstance3D" % asset_name)
		assert(combined.size.x < 20.0 and combined.size.y < 20.0 and combined.size.z < 20.0, "%s has unexpected dimensions: %s" % [asset_name, combined.size])
		print("PASS %s bounds=%s meshes=%d surfaces=%d" % [asset_name, combined.size, mesh_count, surface_count])
		instance.queue_free()
	await process_frame
	quit(0)

func _walk(node: Node) -> Array[Node]:
	var result: Array[Node] = [node]
	for child in node.get_children():
		result.append_array(_walk(child))
	return result
