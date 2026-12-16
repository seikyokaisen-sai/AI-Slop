extends SceneTree

const ASSETS := [
	{"id":"Kael", "path":"res://characters/kael_whitewake.glb", "role":"player", "clips":["idle","walk","run","attack","block","climb"]},
	{"id":"Mira", "path":"res://characters/mira_redthread.glb", "role":"human", "clips":["idle","walk","run","interact","talk","gesture","attack"]},
	{"id":"Tavin", "path":"res://characters/tavin_route_runner.glb", "role":"human_light", "clips":["idle"]},
	{"id":"Nessa", "path":"res://characters/nessa_bellkeeper.glb", "role":"human", "clips":["idle","walk","run","interact","talk","gesture","attack"]},
	{"id":"Aldric", "path":"res://characters/aldric_roadwarden.glb", "role":"human", "clips":["idle","walk","run","interact","talk","gesture","attack"]},
	{"id":"Elowen", "path":"res://characters/sister_elowen.glb", "role":"human", "clips":["idle","walk","run","interact","talk","gesture","attack"]},
	{"id":"Ysabet", "path":"res://characters/ysabet_rook.glb", "role":"human", "clips":["idle","walk","run","interact","talk","gesture","attack"]},
	{"id":"Vaelor", "path":"res://characters/prince_vaelor.glb", "role":"boss_human", "clips":["idle","walk","attack","gesture"]},
	{"id":"Bell-Mire Bride", "path":"res://characters/bride_of_reeds_boss.glb", "role":"boss", "clips":["idle","walk","attack"]},
	{"id":"Kiln Warden", "path":"res://characters/furnace_warden_boss.glb", "role":"boss", "clips":["idle","walk","attack"]},
	{"id":"Root-Eater", "path":"res://characters/root_eater_boss.glb", "role":"boss", "clips":["idle","walk","attack"]},
	{"id":"Forest Stag", "path":"res://characters/blackpine_forest_stag.glb", "role":"fauna", "clips":["idle","walk","run"]},
	{"id":"Marsh Heron", "path":"res://characters/greyfen_marsh_heron.glb", "role":"fauna", "clips":["idle","walk","run"]},
	{"id":"Cliff Gull", "path":"res://characters/cliff_gull.glb", "role":"fauna", "clips":["idle","walk","run"]}
]

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("CHARACTER RIG CHECK FAILED: " + message)

func _scan(node: Node, stats: Dictionary) -> void:
	if node is Skeleton3D:
		var skeleton := node as Skeleton3D
		stats["skeletons"] = int(stats["skeletons"]) + 1
		stats["bones"] = maxi(int(stats["bones"]), skeleton.get_bone_count())
	if node is AnimationPlayer:
		var animation_player := node as AnimationPlayer
		stats["players"] = int(stats["players"]) + 1
		for clip in animation_player.get_animation_list():
			stats["clips"].append(String(clip).to_lower())
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh != null:
			stats["meshes"] = int(stats["meshes"]) + 1
			if mesh_instance.get("skin") != null:
				stats["skinned_meshes"] = int(stats["skinned_meshes"]) + 1
			var skeleton_path: NodePath = mesh_instance.get("skeleton")
			if not skeleton_path.is_empty():
				stats["skeleton_paths"] = int(stats["skeleton_paths"]) + 1
			var mesh_bounds: AABB = mesh_instance.global_transform * mesh_instance.get_aabb()
			if bool(stats["has_bounds"]):
				stats["bounds"] = (stats["bounds"] as AABB).merge(mesh_bounds)
			else:
				stats["bounds"] = mesh_bounds
				stats["has_bounds"] = true
	for child in node.get_children():
		_scan(child, stats)

func _run() -> void:
	var all_passed := true
	for entry in ASSETS:
		var asset_id := str(entry["id"])
		var asset_path := str(entry["path"])
		var role := str(entry["role"])
		_expect(ResourceLoader.exists(asset_path), "%s asset is missing: %s" % [asset_id, asset_path])
		if not ResourceLoader.exists(asset_path):
			continue
		var packed := ResourceLoader.load(asset_path) as PackedScene
		_expect(packed != null, "%s asset must import as PackedScene" % asset_id)
		if packed == null:
			continue
		var model := packed.instantiate() as Node3D
		_expect(model != null, "%s model root must be Node3D" % asset_id)
		if model == null:
			continue
		root.add_child(model)
		await process_frame
		var stats := {"skeletons":0, "bones":0, "players":0, "clips":[], "meshes":0, "skinned_meshes":0, "skeleton_paths":0, "has_bounds":false, "bounds":AABB()}
		_scan(model, stats)
		var clip_set: Dictionary = {}
		for clip in stats["clips"]:
			clip_set[String(clip)] = true
		var missing_clips: Array[String] = []
		for expected_clip in entry["clips"]:
			if not clip_set.has(str(expected_clip).to_lower()):
				missing_clips.append(str(expected_clip))
		var bounds: AABB = stats["bounds"]
		var bounds_size := bounds.size if bool(stats["has_bounds"]) else Vector3.ZERO
		print("RIG_ASSET id=%s role=%s meshes=%d skeletons=%d bones=%d skin=%d skeleton_paths=%d players=%d clips=%s size=%s missing=%s" % [asset_id, role, int(stats["meshes"]), int(stats["skeletons"]), int(stats["bones"]), int(stats["skinned_meshes"]), int(stats["skeleton_paths"]), int(stats["players"]), ",".join(PackedStringArray(stats["clips"])), str(bounds_size), ",".join(missing_clips)])
		_expect(int(stats["meshes"]) > 0, "%s must contain at least one rendered mesh" % asset_id)
		_expect(bool(stats["has_bounds"]) and bounds_size.length() > 0.05 and bounds_size.length() < 100.0, "%s rendered bounds must have a plausible nonzero scale" % asset_id)
		_expect(int(stats["players"]) > 0, "%s must contain an AnimationPlayer" % asset_id)
		_expect(missing_clips.is_empty(), "%s lacks required runtime clips: %s" % [asset_id, ", ".join(missing_clips)])
		if role in ["human", "human_light", "boss_human"]:
			_expect(int(stats["skeletons"]) > 0 and int(stats["bones"]) >= 20, "%s must expose a usable 20+ bone character rig" % asset_id)
			_expect(int(stats["skinned_meshes"]) > 0 or int(stats["skeleton_paths"]) > 0, "%s must have a mesh bound to its skeleton" % asset_id)
		elif role == "boss":
			_expect(int(stats["skeletons"]) > 0 and int(stats["bones"]) >= 18, "%s must expose an articulated 18+ bone boss rig" % asset_id)
			_expect(int(stats["skinned_meshes"]) > 0 or int(stats["skeleton_paths"]) > 0, "%s must have a mesh bound to its skeleton" % asset_id)
		elif role == "fauna":
			_expect(int(stats["skeletons"]) > 0 and int(stats["bones"]) >= 8, "%s must expose an articulated fauna rig" % asset_id)
		model.queue_free()
		await process_frame
	if failures.is_empty():
		print("CHARACTER_RIGS_V143_PASS assets=%d" % ASSETS.size())
		quit(0)
	else:
		print("CHARACTER_RIGS_V143_FAIL count=%d" % failures.size())
		quit(1)
