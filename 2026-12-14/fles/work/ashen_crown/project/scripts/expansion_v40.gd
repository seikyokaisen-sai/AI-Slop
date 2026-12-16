extends Node3D

var world: Node3D
var wildlife_actors: Array[Node3D] = []
var map_layer: CanvasLayer
var map_panel: PanelContainer
var map_label: Label
var minimap: Control
var current_interior := ""
var interior_exit_nearby := false
var interior_exit_label: Label3D
var return_position := Vector3.ZERO
var return_rotation := 0.0
var currency := 85
var shop_cooldown := 0.0
var warm_room_choice_board: Node3D
var _tavin_ferry_dressing_outcome := ""
var mount_node: Node3D
var wind_mount_node: Node3D
var mounted_node: Node3D
var mount_label: Label3D
var wind_mount_label: Label3D
var mounted := false
var mount_cooldown := 0.0
var horse_leg_pivots: Array[Node3D] = []
var horse_head_pivot: Node3D
var horse_tail_pivot: Node3D
var horse_anim_clock := 0.0
var coin_label: Label
var visited_regions: Dictionary = {}
var met_npcs: Dictionary = {}
var faction_reputation := {"Crown Remnant": 0, "Fenwardens": 0, "Free Companies": 0}
var region_names := [
	"Valdris / Ashen Vale", "Greyfen / Drowned Marsh", "Cinderwatch / Iron March",
	"Blackpine / Northern Wilds", "The High Crown / Frostspine", "Westreach / Broken Coast",
	"Sunmere / Farmlands", "Southwatch / Salt Coast", "Crownscar / Ashen Reach",
    "Vesper Strand / Saltglass Coast"
]
var region_points := [
	Vector2(0, 0), Vector2(-137, 0), Vector2(137, 5), Vector2(-18, -105),
	Vector2(15, -255), Vector2(-285, -25), Vector2(280, -45), Vector2(40, 245), Vector2(478, -55), Vector2(174, -480)
]


class RegionalMapArt extends Control:
	var visited: Dictionary = {}
	var current_region := "Valdris"
	var crownscar_open := false
	var vesper_open := false
	var route_points := [Vector2(430, 128), Vector2(298, 118), Vector2(562, 138), Vector2(412, 52), Vector2(435, 18), Vector2(180, 116), Vector2(690, 105), Vector2(460, 220), Vector2(612, 72), Vector2(330, 20)]
	var names := ["VALDRIS", "GREYFEN", "CINDERWATCH", "BLACKPINE", "FROSTSPINE", "WESTREACH", "SUNMERE", "SOUTHWATCH", "CROWNSCAR", "VESPER STRAND"]
	var region_keys := ["Valdris / Ashen Vale", "Greyfen / Drowned Marsh", "Cinderwatch / Iron March", "Blackpine / Northern Wilds", "The High Crown / Frostspine", "Westreach / Broken Coast", "Sunmere / Farmlands", "Southwatch / Salt Coast", "Crownscar / Ashen Reach", "Vesper Strand / Saltglass Coast"]

	func _draw() -> void:
		var paper := Color(0.16, 0.18, 0.16, 1.0)
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.035, 0.045, 0.045, 1.0), true)
		draw_rect(Rect2(Vector2(8, 8), size - Vector2(16, 16)), Color(0.40, 0.34, 0.24, 0.45), false, 1.0)
		var island := PackedVector2Array([Vector2(390, 8), Vector2(470, 24), Vector2(515, 55), Vector2(600, 62), Vector2(735, 105), Vector2(760, 142), Vector2(680, 178), Vector2(590, 198), Vector2(515, 240), Vector2(420, 228), Vector2(355, 195), Vector2(270, 190), Vector2(190, 155), Vector2(125, 130), Vector2(155, 92), Vector2(250, 65), Vector2(310, 38)])
		draw_colored_polygon(island, paper)
		var outer_coast := PackedVector2Array([Vector2(292, 14), Vector2(310, 8), Vector2(338, 12), Vector2(361, 23), Vector2(350, 34), Vector2(323, 35), Vector2(299, 27)])
		draw_colored_polygon(outer_coast, Color(0.16,0.20,0.19) if vesper_open else Color(0.12,0.15,0.15))
		for i in range(1, 8):
			draw_line(route_points[0], route_points[i], Color(0.73, 0.57, 0.34, 0.78), 2.0, true)
		if crownscar_open:
			draw_line(route_points[2], Vector2(568, 100), Color(0.73, 0.57, 0.34, 0.78), 2.0, true)
			draw_line(Vector2(568, 100), route_points[8], Color(0.73, 0.57, 0.34, 0.78), 2.0, true)
		if vesper_open:
			draw_line(route_points[4], Vector2(379, 20), Color(0.54, 0.70, 0.70, 0.82), 2.0, true)
			draw_line(Vector2(379, 20), route_points[9], Color(0.54, 0.70, 0.70, 0.82), 2.0, true)
		var font := ThemeDB.fallback_font
		for i in range(route_points.size()):
			var point: Vector2 = route_points[i]
			var sealed := i == 8 and not crownscar_open or i == 9 and not vesper_open
			var known := visited.has(region_keys[i]) or i == 0 or (i == 8 and crownscar_open) or (i == 9 and vesper_open)
			var is_current: bool = current_region == region_keys[i] or current_region == names[i]
			var node_color := Color(0.98, 0.91, 0.66) if is_current else (Color(0.92, 0.78, 0.49) if known else Color(0.43, 0.45, 0.41))
			draw_circle(point, 6.0 if known else 4.0, Color(0.22, 0.24, 0.24) if sealed else node_color)
			if sealed:
				draw_arc(point, 7.0, 0.0, TAU, 20, Color(0.48, 0.49, 0.45, 0.9), 1.2)
				draw_string(font, point + Vector2(10, 4), "TIDE ROAD VEILED" if i == 9 else "ASH ROAD SEALED", HORIZONTAL_ALIGNMENT_LEFT, 150, 12, Color(0.53, 0.54, 0.50))
			else:
				draw_string(font, point + Vector2(10, 4), names[i], HORIZONTAL_ALIGNMENT_LEFT, 120, 12, Color(0.88, 0.84, 0.72) if known else Color(0.50, 0.52, 0.47))
		draw_string(font, Vector2(24, 28), "N  ↑", HORIZONTAL_ALIGNMENT_LEFT, 70, 14, Color(0.88, 0.78, 0.58))
		draw_string(font, Vector2(24, size.y - 18), "THE ASHEN VALE  /  ROADS OF THE CROWN", HORIZONTAL_ALIGNMENT_LEFT, 360, 12, Color(0.67, 0.62, 0.50))

class MiniMap extends Control:
	var owner_system
	func _draw() -> void:
		draw_circle(Vector2(82, 82), 80, Color(0.025, 0.035, 0.045, 0.86))
		draw_arc(Vector2(82, 82), 80, 0, TAU, 64, Color(0.72, 0.62, 0.43, 0.9), 2.0)
		draw_line(Vector2(82, 7), Vector2(82, 157), Color(0.38, 0.42, 0.42, 0.5), 1.0)
		draw_line(Vector2(7, 82), Vector2(157, 82), Color(0.38, 0.42, 0.42, 0.5), 1.0)
		if owner_system == null or not is_instance_valid(owner_system.world):
			return
		var p: Vector3 = owner_system.world.player.global_position
		if owner_system.current_interior != "":
			p = owner_system.return_position
		for i in range(owner_system.region_points.size()):
			if (i == 8 and not owner_system.world.get("crownscar_unlocked")) or (i == 9 and not owner_system.world.get("world_flags").has("vesper_route_open")):
				continue
			var q: Vector2 = owner_system.region_points[i]
			var d := Vector2(q.x - p.x, q.y - p.z) * 0.20
			if d.length() < 72.0:
				draw_circle(Vector2(82, 82) + Vector2(d.x, d.y), 3.0, Color(0.82, 0.69, 0.43))
		draw_colored_polygon(PackedVector2Array([
			Vector2(82, 70), Vector2(76, 91), Vector2(82, 87), Vector2(88, 91)
		]), Color(0.95, 0.90, 0.72))
		draw_string(ThemeDB.fallback_font, Vector2(77, 15), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.9, 0.85, 0.7))

func initialize(owner_world: Node3D) -> void:
	world = owner_world
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_new_regions()
	_build_river_network()
	_build_guard_posts_and_wildlife()
	_build_mount()
	_build_enterable_buildings()
	_build_gullwatch_city()
	_build_map_ui()
	_build_minimap()
	set_process(true)
	set_process_unhandled_input(true)

func _build_gullwatch_city() -> void:
	var gullwatch_script := load("res://scripts/gullwatch_city.gd") as Script
	if gullwatch_script == null:
		push_warning("Gullwatch city builder script could not be loaded.")
		return
	var gullwatch := Node3D.new()
	gullwatch.set_script(gullwatch_script)
	add_child(gullwatch)
	gullwatch.call("initialize", world, self)

func _build_new_regions() -> void:
	# Westreach: broken sea cliffs, a watch-fort and fishing hamlet.
	_build_hamlet(Vector3(-285, 0, -28), "Westreach", Color(0.40, 0.34, 0.28), 7)
	_build_fort(Vector3(-285, 0, 55), "Gullwatch Fort", Color(0.30, 0.34, 0.35))
	_build_coastal_route()
	# Sunmere: broad agricultural basin with a market town and farmsteads.
	_build_hamlet(Vector3(280, 0, -45), "Sunmere", Color(0.52, 0.43, 0.29), 9)
	_build_farmstead(Vector3(235, 0, -105))
	_build_farmstead(Vector3(330, 0, 30))
	# High Crown: mountain citadel approach, pass, and ruined observatory.
	_build_fort(Vector3(12, 0, -270), "High Crown Citadel", Color(0.34, 0.36, 0.39))
	_build_observatory(Vector3(-105, 0, -220))
	# Southwatch: salt coast, fishing piers and a lighthouse.
	_build_hamlet(Vector3(40, 0, 245), "Southwatch", Color(0.43, 0.39, 0.32), 6)
	_build_lighthouse(Vector3(115, 0, 285))
	# Connect the new settlements to the established road network.
	world.call("_build_road_route", [Vector3(-90,0,0), Vector3(-145,0,-15), Vector3(-205,0,-22), Vector3(-285,0,-28)], 5.0)
	world.call("_build_road_route", [Vector3(90,0,4), Vector3(150,0,-8), Vector3(220,0,-30), Vector3(280,0,-45)], 5.0)
	world.call("_build_road_route", [Vector3(0,0,-96), Vector3(5,0,-145), Vector3(12,0,-205), Vector3(12,0,-270)], 4.2)
	world.call("_build_road_route", [Vector3(30,0,90), Vector3(35,0,145), Vector3(40,0,195), Vector3(40,0,245)], 4.0)
	world.call("_make_npc", "Captain Edrik", Vector3(-281,0,54), Color(0.35,0.42,0.49), "Gullwatch keeps the western sea road open. The cliffs are full of smugglers.")
	world.call("_make_npc", "Mara of Sunmere", Vector3(278,0,-38), Color(0.55,0.39,0.22), "The harvest is failing wherever the Crown's ash settles. We need honest trade.")
	world.call("_make_npc", "Warden Yseld", Vector3(12,0,-264), Color(0.42,0.47,0.53), "The High Crown pass is old as the island. The stones remember a different king.")
	world.call("_make_npc", "Old Tovin", Vector3(43,0,250), Color(0.43,0.46,0.42), "The sea carries names back to shore. Some should stay drowned.")
	world.call("_make_npc", "Lantern Keeper Sella", Vector3(112,0,282), Color(0.56,0.49,0.34), "The lighthouse keeps two books: the light's schedule, and the names the harbor says it never saw.")
	world.call("_make_npc", "Maren Venn", Vector3(23,0,283), Color(0.34,0.47,0.52), "I know which names the tide returned. I do not know who has the right to speak them.")
	world.call("_make_interactable", "Westreach Tide Shrine", Vector3(-305,0,-12), "inspect", "A tide shrine built from ship ribs. Its offerings are polished smooth by salt wind.")
	world.call("_make_interactable", "Sunmere Harvest Ledger", Vector3(298,0,-60), "inspect", "A harvest ledger records entire fields vanishing from memory overnight.")
	world.call("_make_interactable", "High Crown Star Dial", Vector3(-105,0,-215), "inspect", "The star dial points beneath the mountain, not toward the heavens.")
	world.call("_make_interactable", "Southwatch Signal Bell", Vector3(65,0,265), "bell", "A bronze bell warns ships away from reefs hidden under black water.")
	_scatter_landmarks()

func _build_hamlet(center: Vector3, title: String, tint: Color, count: int) -> void:
	center.y = float(world.call("_terrain_height", center.x, center.z))
	world.call("_box", world, Vector3(2.8,0.18,0.25), center + Vector3(0,2.4,-12), Color(0.18,0.12,0.08), false)
	world.call("_box", world, Vector3(0.18,3.0,0.18), center + Vector3(-1.15,1.5,-12), Color(0.22,0.15,0.09), false)
	world.call("_box", world, Vector3(0.18,3.0,0.18), center + Vector3(1.15,1.5,-12), Color(0.22,0.15,0.09), false)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(abs(center.x * 17.0 + center.z * 31.0)) + 4040
	for i in range(count):
		var angle := TAU * float(i) / float(count)
		var radius := rng.randf_range(10.0, 24.0)
		var pos := center + Vector3(cos(angle) * radius, 0, sin(angle) * radius)
		_house(pos, Vector2(rng.randf_range(6.0,8.0), rng.randf_range(5.5,7.0)), tint.darkened(rng.randf_range(0.0,0.18)))
		if i % 2 == 0:
			var tree_pos := pos + Vector3(5,0,4)
			tree_pos.y = float(world.call("_terrain_height", tree_pos.x, tree_pos.z))
			world.call("_make_tree", tree_pos)
	var title_label := Label3D.new()
	title_label.text = title.to_upper()
	title_label.position = center + Vector3(0,5,-12)
	title_label.font_size = 42
	title_label.outline_size = 8
	title_label.modulate = Color(0.95,0.82,0.58)
	world.add_child(title_label)

func _house(pos: Vector3, size: Vector2, tint: Color) -> void:
	pos.y = float(world.call("_terrain_height", pos.x, pos.z))
	world.call("_box", world, Vector3(size.x,4.8,size.y), pos + Vector3(0,2.4,0), tint, true)
	var roof := PrismMesh.new()
	roof.size = Vector3(size.x + 1.0, 2.4, size.y + 0.8)
	var mesh := MeshInstance3D.new()
	mesh.mesh = roof
	mesh.position = pos + Vector3(0,5.9,0)
	mesh.material_override = world.call("_mat", tint.darkened(0.48))
	world.add_child(mesh)
	world.call("_box", world, Vector3(1.2,2.2,0.12), pos + Vector3(0,1.1,-size.y * 0.5 - 0.08), Color(0.16,0.10,0.07), false)
	world.call("_box", world, Vector3(0.9,0.85,0.12), pos + Vector3(-size.x * 0.28,2.8,-size.y * 0.5 - 0.09), Color(0.12,0.18,0.20), false)
	world.call("_box", world, Vector3(size.x + 0.3,0.18,0.22), pos + Vector3(0,4.6,-size.y * 0.5 - 0.05), Color(0.20,0.13,0.08), false)

func _build_fort(pos: Vector3, title: String, tint: Color) -> void:
	pos.y = float(world.call("_terrain_height", pos.x, pos.z))
	world.call("_box", world, Vector3(34,1.2,30), pos + Vector3(0,0.6,0), tint.darkened(0.35), true)
	for x in [-14.0,14.0]:
		for z in [-12.0,12.0]:
			world.call("_box", world, Vector3(5,15,5), pos + Vector3(x,7.5,z), tint, true)
			world.call("_box", world, Vector3(6,1.0,6), pos + Vector3(x,15.5,z), tint.darkened(0.3), false)
	world.call("_box", world, Vector3(28,8,3), pos + Vector3(0,4,-13), tint, true)
	world.call("_box", world, Vector3(10,10,5), pos + Vector3(0,5,12), tint.darkened(0.18), true)
	var name := Label3D.new()
	name.text = title.to_upper()
	name.position = pos + Vector3(0,12,-18)
	name.font_size = 44
	name.outline_size = 8
	name.modulate = Color(0.92,0.81,0.61)
	world.add_child(name)

func _build_farmstead(pos: Vector3) -> void:
	pos.y = float(world.call("_terrain_height", pos.x, pos.z))
	_house(pos, Vector2(9,8), Color(0.48,0.39,0.26))
	for row in range(4):
		world.call("_box", world, Vector3(22,0.12,0.45), pos + Vector3(15,0.12 + row * 0.02, -9 + row * 3), Color(0.30,0.34,0.19), false)
	world.call("_box", world, Vector3(3,2.8,2.6), pos + Vector3(-8,1.4,8), Color(0.37,0.28,0.19), true)

func _build_observatory(pos: Vector3) -> void:
	pos.y = float(world.call("_terrain_height", pos.x, pos.z))
	world.call("_box", world, Vector3(14,1,14), pos + Vector3(0,0.5,0), Color(0.31,0.32,0.34), true)
	world.call("_box", world, Vector3(8,8,8), pos + Vector3(0,4,0), Color(0.26,0.28,0.31), true)
	world.call("_box", world, Vector3(10,0.8,10), pos + Vector3(0,8.2,0), Color(0.19,0.21,0.24), false)
	world.call("_box", world, Vector3(0.8,11,0.8), pos + Vector3(0,5.5,0), Color(0.48,0.38,0.20), false)

func _build_lighthouse(pos: Vector3) -> void:
	pos.y = float(world.call("_terrain_height", pos.x, pos.z))
	var tower := CylinderMesh.new()
	tower.top_radius = 2.0
	tower.bottom_radius = 3.6
	tower.height = 18.0
	var mesh := MeshInstance3D.new()
	mesh.mesh = tower
	mesh.position = pos + Vector3(0,9,0)
	mesh.material_override = world.call("_mat", Color(0.58,0.54,0.45))
	world.add_child(mesh)
	# The lighthouse tower is a solid stone landmark, not a passage. The old
	# build supplied collision only for the lantern platform, letting Kael walk
	# through the full-height cylinder while approaching the signal bell.
	var tower_body := StaticBody3D.new()
	tower_body.name = "SouthwatchLighthouseCollision"
	tower_body.position = mesh.position
	var tower_collision := CollisionShape3D.new()
	var tower_shape := CylinderShape3D.new()
	tower_shape.radius = 3.0
	tower_shape.height = 18.0
	tower_collision.shape = tower_shape
	tower_body.add_child(tower_collision)
	world.add_child(tower_body)
	world.call("_box", world, Vector3(7,1,7), pos + Vector3(0,18.5,0), Color(0.18,0.16,0.14), true)
	var lamp := OmniLight3D.new()
	lamp.position = pos + Vector3(0,19,0)
	lamp.light_color = Color(1.0,0.68,0.34)
	lamp.light_energy = 1.4
	lamp.omni_range = 28
	world.add_child(lamp)

func _build_coastal_route() -> void:
	for i in range(15):
		var x := -360.0 + float(i) * 10.0
		var z := -65.0 + sin(float(i) * 0.42) * 18.0
		world.call("_box", world, Vector3(5.0,0.7,3.0), Vector3(x, world.call("_terrain_height", x, z) - 0.25, z), Color(0.26,0.28,0.29), false)

func _scatter_landmarks() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 40840
	for i in range(95):
		var x := rng.randf_range(-390.0,390.0)
		var z := rng.randf_range(-290.0,290.0)
		if Vector2(x,z).length() < 145.0:
			continue
		if float(world.call("_island_edge_factor", x, z)) > 0.91:
			continue
		var h := float(world.call("_terrain_height", x,z))
		if h > 18.0:
			world.call("_make_tree", Vector3(x,h,z))
		elif i % 5 == 0:
			world.call("_box", world, Vector3(2.4,1.2,2.0), Vector3(x,h + 0.5,z), Color(0.28,0.29,0.28), false)


func _build_river_network() -> void:
	_waterway([Vector3(-170,0,-170), Vector3(-145,0,-120), Vector3(-130,0,-70), Vector3(-105,0,-25), Vector3(-80,0,35)], 7.0, "west_vale_run")
	_waterway([Vector3(150,0,-190), Vector3(135,0,-140), Vector3(160,0,-95), Vector3(190,0,-55), Vector3(225,0,-25)], 6.0, "sunmere_cut")
	_waterway([Vector3(-30,0,90), Vector3(-5,0,130), Vector3(15,0,165), Vector3(40,0,205)], 5.0, "southwatch_rill")
	_bridge(Vector3(-111,0,-10), 12.0)
	_bridge(Vector3(176,0,-70), 10.0)
	# A visible stepped fall on the western ravine.
	for i in range(5):
		var fall := MeshInstance3D.new()
		var plane := PlaneMesh.new()
		plane.size = Vector2(8.0, 3.0)
		fall.mesh = plane
		fall.position = Vector3(-250.0, 13.0 - float(i) * 2.4, 5.0 + float(i) * 1.2)
		fall.rotation_degrees.x = -90.0
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.24,0.47,0.53,0.72)
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.roughness = 0.22
		fall.material_override = material
		add_child(fall)

func _waterway(points: Array, width: float, river_id: String) -> void:
	for i in range(points.size() - 1):
		var surface_start := _river_point_after_frontier_spacing(points[i])
		var surface_end := _river_point_after_frontier_spacing(points[i + 1])
		var tangent := surface_end - surface_start
		var segment_length := tangent.length()
		if segment_length <= 0.01:
			continue
		var forward := tangent / segment_length
		var side := Vector3.UP.cross(forward).normalized()
		if side.length_squared() < 0.001:
			side = Vector3.RIGHT
		var surface_normal := forward.cross(side).normalized()
		var basis := Basis(side, surface_normal, forward).orthonormalized()
		var mid := (surface_start + surface_end) * 0.5
		var water := MeshInstance3D.new()
		water.name = "RiverSurface_%s_%02d" % [river_id, i]
		var mesh := BoxMesh.new()
		# One metre of overlap at each end keeps adjacent pieces joined at bends.
		mesh.size = Vector3(width, 0.10, segment_length + 2.0)
		water.mesh = mesh
		water.set_meta("water_visual_only", true)
		water.set_meta("river_id", river_id)
		water.set_meta("segment_index", i)
		water.set_meta("segment_count", points.size() - 1)
		water.set_meta("river_width", width)
		water.set_meta("water_start_v145", surface_start)
		water.set_meta("water_end_v145", surface_end)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.08,0.22,0.27,0.84)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.roughness = 0.18
		water.material_override = mat
		water.add_to_group("frontier_spacing_exempt")
		add_child(water)
		water.global_transform = Transform3D(basis, mid)

func _river_point_after_frontier_spacing(point: Vector3) -> Vector3:
	var adjusted := point
	if world.has_method("_frontier_offset_for_point"):
		adjusted += world.call("_frontier_offset_for_point", point)
	var terrain_height := float(world.call("_terrain_height", adjusted.x, adjusted.z))
	if world.has_method("_streamed_terrain_height"):
		terrain_height = float(world.call("_streamed_terrain_height", adjusted.x, adjusted.z))
	adjusted.y = terrain_height + 0.04
	return adjusted

func _bridge(pos: Vector3, length: float) -> void:
	world.call("_box", world, Vector3(length,0.55,4.8), pos + Vector3(0,0.35,0), Color(0.30,0.22,0.15), true)
	for side in [-1.0,1.0]:
		world.call("_box", world, Vector3(length,0.16,0.18), pos + Vector3(0,1.1,side * 2.15), Color(0.18,0.12,0.08), false)
		for i in range(7):
			world.call("_box", world, Vector3(0.18,1.1,0.18), pos + Vector3(-length*0.5 + float(i)*length/6.0,0.8,side*2.15), Color(0.20,0.14,0.09), false)

func _build_guard_posts_and_wildlife() -> void:
	world.call("_make_npc", "Westreach Sentinel", Vector3(-270,0,45), Color(0.30,0.38,0.48), "Westreach Sentinel: Keep to the marked road after dusk.")
	world.call("_make_npc", "Sunmere Watch", Vector3(264,0,-35), Color(0.48,0.39,0.25), "Sunmere Watch: The farms need protection more than the manor does.")
	world.call("_make_npc", "Southwatch Keeper", Vector3(52,0,237), Color(0.36,0.42,0.43), "Southwatch Keeper: The tide has uncovered old stones again.")
	_wildlife(Vector3(-205,0,-135), Color(0.40,0.34,0.26), "Red Deer")
	_wildlife(Vector3(215,0,75), Color(0.34,0.39,0.29), "Marsh Stag")
	_wildlife(Vector3(65,0,175), Color(0.46,0.42,0.34), "Coastal Goat")

func _wildlife(pos: Vector3, tint: Color, animal_name: String) -> void:
	var animal := Node3D.new()
	animal.name = animal_name.replace(" ","")
	animal.position = Vector3(pos.x,float(world.call("_terrain_height",pos.x,pos.z)),pos.z)
	animal.set_meta("wander_origin",animal.position)
	animal.set_meta("wander_phase",randf_range(0.0,TAU))
	var body := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.48
	body_mesh.height = 1.55
	body.mesh = body_mesh
	body.rotation_degrees.z = 90
	body.position.y = 0.95
	body.material_override = world.call("_mat",tint)
	animal.add_child(body)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.42
	head_mesh.height = 0.72
	head.mesh = head_mesh
	head.position = Vector3(0.0,1.25,-0.75)
	head.material_override = world.call("_mat",tint.lightened(0.12))
	animal.add_child(head)
	add_child(animal)
	animal.add_to_group("wildlife")
	wildlife_actors.append(animal)


func _build_mount() -> void:
	var spawn := Vector3(11.0, float(world.call("_terrain_height", 11.0, 20.0)), 20.0)
	mount_node = Node3D.new()
	mount_node.name = "ValdrisRoadHorse"
	mount_node.position = spawn
	add_child(mount_node)
	var coat: StandardMaterial3D = world.call("_mat", Color(0.31, 0.19, 0.12)) as StandardMaterial3D
	var dark: StandardMaterial3D = world.call("_mat", Color(0.12, 0.085, 0.065)) as StandardMaterial3D
	var body := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.48
	body_mesh.height = 2.0
	body.mesh = body_mesh
	body.rotation_degrees.z = 90.0
	body.position = Vector3(0, 1.25, 0)
	body.material_override = coat
	mount_node.add_child(body)
	var neck := MeshInstance3D.new()
	var neck_mesh := CapsuleMesh.new()
	neck_mesh.radius = 0.27
	neck_mesh.height = 1.15
	neck.mesh = neck_mesh
	neck.position = Vector3(0, 1.72, -0.72)
	neck.rotation_degrees.x = -32.0
	neck.material_override = coat
	mount_node.add_child(neck)
	horse_head_pivot = Node3D.new()
	horse_head_pivot.position = Vector3(0, 1.86, -0.88)
	mount_node.add_child(horse_head_pivot)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.31
	head_mesh.height = 0.55
	head.mesh = head_mesh
	head.position = Vector3(0, 0.26, -0.34)
	head.material_override = coat
	horse_head_pivot.add_child(head)
	var mane := MeshInstance3D.new()
	var mane_mesh := CapsuleMesh.new()
	mane_mesh.radius = 0.12
	mane_mesh.height = 0.95
	mane.mesh = mane_mesh
	mane.position = Vector3(0, 2.02, -0.72)
	mane.rotation_degrees.x = -28.0
	mane.material_override = dark
	mount_node.add_child(mane)
	# Each leg is pivoted at the shoulder/hip so gait animation rotates the
	# whole lower limb naturally instead of sliding static blocks.
	for side in [-1.0, 1.0]:
		for fore in [-1.0, 1.0]:
			var leg_pivot := Node3D.new()
			leg_pivot.position = Vector3(side * 0.30, 0.86, fore * 0.62)
			mount_node.add_child(leg_pivot)
			horse_leg_pivots.append(leg_pivot)
			var leg := MeshInstance3D.new()
			var leg_mesh := BoxMesh.new()
			leg_mesh.size = Vector3(0.19, 0.86, 0.20)
			leg.mesh = leg_mesh
			leg.position = Vector3(0, -0.43, 0)
			leg.material_override = dark
			leg_pivot.add_child(leg)
	horse_tail_pivot = Node3D.new()
	horse_tail_pivot.position = Vector3(0, 1.58, 0.88)
	mount_node.add_child(horse_tail_pivot)
	var tail := MeshInstance3D.new()
	var tail_mesh := CapsuleMesh.new()
	tail_mesh.radius = 0.105
	tail_mesh.height = 0.92
	tail.mesh = tail_mesh
	tail.position = Vector3(0, -0.40, 0.20)
	tail.rotation.x = -0.28
	tail.material_override = dark
	horse_tail_pivot.add_child(tail)
	var saddle := MeshInstance3D.new()
	var saddle_mesh := BoxMesh.new()
	saddle_mesh.size = Vector3(0.78, 0.16, 0.78)
	saddle.mesh = saddle_mesh
	saddle.position = Vector3(0, 1.70, 0.05)
	saddle.material_override = world.call("_mat", Color(0.12, 0.075, 0.045))
	mount_node.add_child(saddle)
	mount_label = Label3D.new()
	mount_label.text = "H / LT  ·  MOUNT"
	mount_label.position = Vector3(0, 2.9, 0)
	mount_label.font_size = 26
	mount_label.outline_size = 6
	mount_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	mount_label.modulate = Color(0.95, 0.82, 0.58)
	mount_node.add_child(mount_label)

func _toggle_mount() -> void:
	if not is_instance_valid(world.player) or current_interior != "":
		return
	if mounted:
		var mount_to_leave := mounted_node if is_instance_valid(mounted_node) else mount_node
		var safe_position: Variant = _find_safe_dismount_position()
		if safe_position == null:
			world.call("show_message", "There is no safe room to dismount here.")
			mount_cooldown = 0.65
			return
		mounted = false
		world.player.is_mounted = false
		world.player.is_gliding_mount = false
		world.player_model.position.y = 0.0
		world.player.pivot.position.y = 1.58
		if is_instance_valid(world.player.sword_rig):
			world.player.sword_rig.visible = true
		var mount_stand_position: Vector3 = mount_to_leave.global_position
		world.player.global_position = safe_position
		mount_to_leave.global_position = mount_stand_position
		mounted_node = null
		world.call("show_message", "You dismount.")
		mount_cooldown = 0.8
		return
	for hostile in get_tree().get_nodes_in_group("hostiles"):
		if is_instance_valid(hostile) and not hostile.is_queued_for_deletion() and hostile.global_position.distance_to(world.player.global_position) < 12.0:
			world.call("show_message", "The mount will not answer while danger is close.")
			mount_cooldown = 0.8
			return
	if not is_instance_valid(mount_node):
		return
	var chosen_mount: Node3D = mount_node
	var player_flat := Vector2(world.player.global_position.x, world.player.global_position.z)
	var horse_flat := Vector2(mount_node.global_position.x, mount_node.global_position.z)
	var horse_distance := player_flat.distance_to(horse_flat)
	if is_instance_valid(wind_mount_node) and wind_mount_node.visible:
		var wind_flat := Vector2(wind_mount_node.global_position.x, wind_mount_node.global_position.z)
		if player_flat.distance_to(wind_flat) < horse_distance:
			chosen_mount = wind_mount_node
	var mount_flat := Vector2(chosen_mount.global_position.x, chosen_mount.global_position.z)
	if player_flat.distance_to(mount_flat) > 5.0:
		world.call("show_message", "The nearby mount is too far away.")
		return
	mounted = true
	mounted_node = chosen_mount
	world.player.is_mounted = true
	world.player.is_gliding_mount = chosen_mount == wind_mount_node
	world.player.velocity = Vector3.ZERO
	world.player.global_position = chosen_mount.global_position
	world.player_model.position.y = 1.18 if world.player.is_gliding_mount else 0.92
	world.player.pivot.position.y = 2.56 if world.player.is_gliding_mount else 2.30
	if is_instance_valid(world.player.sword_rig):
		world.player.sword_rig.visible = false
	var mount_line := "The Galestrider carries you on a low wind-glide. Jump from a ridge; hold Shift to travel faster."
	if not world.player.is_gliding_mount:
		mount_line = "Mounted. Hold Shift to gallop; press H or Left Trigger to dismount."
	world.call("show_message", mount_line)
	world.call("_show_tutorial", "mounts", "A RIDE FOR THE ROAD", "Hold Shift to gallop faster. Press H or Left Trigger to dismount. A Galestrider can slow a fall and carry you from a ridge once you have earned its trust.")
	mount_cooldown = 0.8

func _find_safe_dismount_position() -> Variant:
	if not is_instance_valid(world) or not is_instance_valid(world.player):
		return null
	var player_body := world.player as CharacterBody3D
	var collision_shape: CollisionShape3D
	for child in player_body.get_children():
		if child is CollisionShape3D:
			collision_shape = child as CollisionShape3D
			break
	if collision_shape == null or collision_shape.shape == null:
		return null
	var forward := -player_body.global_transform.basis.z
	forward.y = 0.0
	if forward.length_squared() < 0.001:
		forward = Vector3.FORWARD
	forward = forward.normalized()
	var right := player_body.global_transform.basis.x
	right.y = 0.0
	right = right.normalized()
	# Try beside the mount first, then behind/ahead. Every candidate is checked
	# against the rider's real capsule; ground mounts also require nearby floor.
	var offsets: Array[Vector3] = [right * 1.65, -right * 1.65, -forward * 2.35, forward * 2.35, -forward * 1.55 + right * 1.35, -forward * 1.55 - right * 1.35]
	for offset in offsets:
		var candidate := player_body.global_position + offset
		if not bool(player_body.get("is_gliding_mount")):
			var floor_query := PhysicsRayQueryParameters3D.create(
				candidate + Vector3.UP * 2.2,
				candidate - Vector3.UP * 3.8
			)
			floor_query.collision_mask = player_body.collision_mask
			floor_query.exclude = [player_body.get_rid()]
			var floor_hit := world.get_world_3d().direct_space_state.intersect_ray(floor_query)
			if floor_hit.is_empty():
				continue
			var floor_normal: Vector3 = floor_hit.get("normal", Vector3.UP)
			if floor_normal.dot(Vector3.UP) < 0.62:
				continue
			var floor_y := float((floor_hit.position as Vector3).y)
			if absf(floor_y - player_body.global_position.y) > 0.85:
				continue
			candidate.y = floor_y + 0.045
		if _dismount_capsule_clear(player_body, collision_shape, candidate):
			return candidate
	return null

func _dismount_capsule_clear(player_body: CharacterBody3D, collision_shape: CollisionShape3D, candidate: Vector3) -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = collision_shape.shape
	query.transform = Transform3D(player_body.global_transform.basis, candidate) * collision_shape.transform
	query.collision_mask = player_body.collision_mask
	query.exclude = [player_body.get_rid()]
	query.collide_with_areas = false
	return world.get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()

func _build_wind_mount() -> void:
	if is_instance_valid(wind_mount_node):
		return
	wind_mount_node = Node3D.new()
	wind_mount_node.name = "Galestrider"
	var spawn := Vector3(12.0, _regional_ground_height(12.0, -315.0), -315.0)
	wind_mount_node.position = spawn
	wind_mount_node.visible = false
	add_child(wind_mount_node)
	var body := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.62
	body_mesh.height = 2.2
	body.mesh = body_mesh
	body.position = Vector3(0,1.4,0)
	body.rotation_degrees.z = 90.0
	body.material_override = world.call("_mat", Color(0.46,0.62,0.68),0.3)
	wind_mount_node.add_child(body)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.42
	head_mesh.height = 0.7
	head.mesh = head_mesh
	head.position = Vector3(0,1.7,-1.0)
	head.material_override = world.call("_mat", Color(0.67,0.78,0.78),0.28)
	wind_mount_node.add_child(head)
	for side in [-1.0,1.0]:
		var wing := MeshInstance3D.new()
		var wing_mesh := PrismMesh.new()
		wing_mesh.size = Vector3(0.18,0.35,3.9)
		wing.mesh = wing_mesh
		wing.position = Vector3(side * 1.22,1.35,0.1)
		wing.rotation_degrees.x = side * 9.0
		wing.rotation_degrees.z = side * -13.0
		wing.material_override = world.call("_mat", Color(0.34,0.56,0.62),0.36)
		wind_mount_node.add_child(wing)
		var feather := MeshInstance3D.new()
		var feather_mesh := PrismMesh.new()
		feather_mesh.size = Vector3(0.12,0.18,2.1)
		feather.mesh = feather_mesh
		feather.position = Vector3(side * 2.35,1.18,-0.05)
		feather.rotation_degrees.z = side * -18.0
		feather.material_override = world.call("_mat", Color(0.62,0.73,0.72),0.32)
		wind_mount_node.add_child(feather)
	var glow := OmniLight3D.new()
	glow.position = Vector3(0,1.65,0)
	glow.light_color = Color(0.39,0.73,0.87)
	glow.light_energy = 0.65
	glow.omni_range = 7.0
	wind_mount_node.add_child(glow)
	wind_mount_label = Label3D.new()
	wind_mount_label.text = "H  /  GALESTRIDER"
	wind_mount_label.position = Vector3(0,3.2,0)
	wind_mount_label.font_size = 24
	wind_mount_label.outline_size = 6
	wind_mount_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	wind_mount_label.modulate = Color(0.76,0.88,0.87)
	wind_mount_node.add_child(wind_mount_label)

func award_coins(amount: int, reason: String = "") -> void:
	if amount <= 0:
		return
	currency = clampi(currency + amount, 0, 999999)
	_update_coin_label()
	if reason != "":
		world.call("show_message", reason + "  +" + str(amount) + " coin.")
	world.call("save_progress_silent")

func _update_coin_label() -> void:
	if is_instance_valid(coin_label):
		coin_label.text = "PURSE  ·  " + str(currency) + " COIN"

func _build_enterable_buildings() -> void:
	_create_interior_door("Valdris Inn", Vector3(25,0, -15), Vector3(0,0,0), "A warm common room with a hearth, beds and a quiet corner for travelers.")
	_create_interior_door("Valdris Mill", Vector3(0,0,30.5), Vector3(0,0,0), "An abandoned watermill whose machinery still carries the rhythm of its workers.")
	_create_interior_door("Tidewatch Inn", Vector3(-333,0,91), Vector3(0,0,0), "A harbor inn whose west rooms look over the mooring chain and the late tide.")
	_create_interior_door("Greyfen Archive", Vector3(-82,0,-18), Vector3(0,0,0), "The drowned ledger archive smells of peat, ink and old rain.")
	_create_interior_door("Cinderwatch Smithy", Vector3(96,0,18), Vector3(0,0,0), "A working forge with an anvil, tool racks and a cooling trough.")
	_create_interior_door("Gullwatch Barracks", Vector3(-285,0,43), Vector3(0,0,0), "A fortified barracks overlooking the western sea road.")
	_create_interior_door("Sunmere Granary", Vector3(280,0,-70), Vector3(0,0,0), "A timber granary stacked with grain sacks and harvest ledgers.")
	_create_interior_door("Southwatch Tavern", Vector3(40,0,230), Vector3(0,0,0), "A salt-worn tavern where sailors trade rumors and weather.")

func _create_interior_door(building_name: String, pos: Vector3, unused: Vector3, description: String) -> void:
	var area := Area3D.new()
	area.name = "Door_" + building_name.replace(" ", "")
	var door_height := _regional_ground_height(pos.x, pos.z)
	if pos.x >= 440.0 and pos.x <= 520.0 and pos.z > -145.0 and pos.z < 25.0:
		door_height = 1.38
	area.position = Vector3(pos.x, door_height, pos.z)
	area.set_meta("building_name", building_name)
	area.set_meta("description", description)
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 2.3
	shape.shape = sphere
	area.add_child(shape)
	area.body_entered.connect(_on_door_body_entered.bind(area))
	world.add_child(area)
	world.call("_box", world, Vector3(1.6,2.5,0.18), area.position + Vector3(0,1.25,-1.0), Color(0.20,0.12,0.08), false)
	var sign := Label3D.new()
	sign.text = "ENTER  /  " + building_name
	sign.position = area.position + Vector3(0,3.0,-1.0)
	sign.font_size = 22
	sign.outline_size = 6
	sign.modulate = Color(0.93,0.81,0.59)
	world.add_child(sign)

func _on_door_body_entered(body: Node3D, door: Area3D) -> void:
	if body != world.player or current_interior != "":
		return
	current_interior = str(door.get_meta("building_name"))
	if current_interior == "Valdris Mill" and int(world.get("quest_stage")) < 2:
		current_interior = ""
		world.call("show_message", "Aldric's warning holds: clear the Hollowborn before entering the mill.")
		return
	# Interior exits return to the public side of the painted doorway. Reusing
	# the trigger position put the player back inside the 2.3 m entry volume,
	# which immediately sent them back indoors after leaving.
	var outside_x := door.global_position.x
	var outside_z := door.global_position.z - 4.5
	return_position = Vector3(outside_x, _return_ground_height(outside_x, outside_z), outside_z)
	return_rotation = world.player.rotation.y
	await world.call("show_loading_screen", "Entering " + current_interior)
	_make_interior_room(current_interior, str(door.get_meta("description")))
	if current_interior == "Valdris Mill" and int(world.get("quest_stage")) == 2:
		var exterior_seal := world.get_node_or_null("Memory Seal") as Area3D
		if is_instance_valid(exterior_seal):
			exterior_seal.visible = false
			exterior_seal.monitoring = false
			exterior_seal.monitorable = false
	world.player.global_position = Vector3(0, -999.95, 0)
	world.player.velocity = Vector3.ZERO
	await get_tree().create_timer(0.18).timeout
	await world.call("hide_loading_screen")
	world.call("show_message", "Entered " + current_interior + ". Find the marked exit and press E to leave.")
	world.call("_show_tutorial", "interiors", "A ROOM BEHIND THE DOOR", "Interiors hold records, people, and small discoveries. Look for the marked exit and press E to return. The room's traces can add context to the main story or a local quest.")

func enter_veyron_cellar() -> void:
	if current_interior != "" or not is_instance_valid(world.player):
		return
	current_interior = "Veyron Cellar"
	return_position = world.player.global_position
	return_rotation = world.player.rotation.y
	await world.call("show_loading_screen", "Descending beneath Valdris")
	_make_interior_room(current_interior, "A Veyron household chamber sealed beneath the village before the first census.")
	world.player.global_position = Vector3(0,-999.95,1.5)
	world.player.rotation.y = 0.0
	world.player.set("yaw", 0.0)
	world.player.velocity = Vector3.ZERO
	await get_tree().create_timer(0.18).timeout
	await world.call("hide_loading_screen")
	world.call("show_message", "The hatch closes overhead. A three-part rite waits in the dark. Find the household inscription, then follow its order.")
	world.call("_show_tutorial", "veyron_cellar", "A HOUSEHOLD'S LAST WITNESS", "Read the inscription before touching the three keepsakes. The rite is solved by attention, not force. A wrong sequence resets the memory, but nothing is lost.")

func reveal_veyron_reliquary() -> void:
	var room := get_node_or_null("ActiveInterior")
	if room == null or room.get_node_or_null("BuriedReliquary") != null:
		return
	var cover := room.get_node_or_null("ReliquaryCover")
	if cover != null:
		cover.queue_free()
	_add_cellar_reliquary(room)

func _make_interior_room(name: String, description: String) -> void:
	var room := Node3D.new()
	room.name = "ActiveInterior"
	room.position = Vector3(0,-1000,0)
	add_child(room)
	var is_mill := name == "Valdris Mill"
	var half_width := 4.0 if is_mill else 12.0
	var half_depth := 3.5 if is_mill else 10.0
	var room_width := half_width * 2.0
	var room_depth := half_depth * 2.0
	var floor_mesh := BoxMesh.new()
	floor_mesh.size = Vector3(room_width,0.5,room_depth)
	var floor := MeshInstance3D.new()
	floor.mesh = floor_mesh
	floor.position = Vector3(0,-0.3,0)
	floor.material_override = world.call("_mat", Color(0.25,0.19,0.13))
	room.add_child(floor)
	var floor_body := StaticBody3D.new()
	floor_body.position = Vector3(0,-0.3,0)
	var floor_col := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = floor_mesh.size
	floor_col.shape = floor_shape
	floor_body.add_child(floor_col)
	room.add_child(floor_body)
	var interior_wall_material := world.call("_mat", Color(0.30,0.24,0.18)) as Material
	# These were visuals only, so players could leave the enterable buildings by
	# walking straight through their walls. Use the same authored box footprint
	# for inexpensive static collision and rendering.
	for x in [-half_width,half_width]:
		_room_solid_box(room, Vector3(0.5,7,room_depth), Vector3(x,3.2,0), interior_wall_material)
	if is_mill:
		var doorway_width := 1.8
		var front_segment_width := (room_width - doorway_width) * 0.5
		for side in [-1.0,1.0]:
			_room_solid_box(room, Vector3(front_segment_width,7,0.5), Vector3(side * (doorway_width * 0.5 + front_segment_width * 0.5),3.2,-half_depth), interior_wall_material)
		_room_solid_box(room, Vector3(doorway_width,1.8,0.5), Vector3(0,5.8,-half_depth), interior_wall_material)
		_room_solid_box(room, Vector3(room_width,7,0.5), Vector3(0,3.2,half_depth), interior_wall_material)
	else:
		for z in [-half_depth,half_depth]:
			_room_solid_box(room, Vector3(room_width,7,0.5), Vector3(0,3.2,z), interior_wall_material)
	_furnish_room(room, name)
	if name == "Valdris Mill" and int(world.get("quest_stage")) == 2:
		_add_mill_memory_seal(room)
	var exit_area := Area3D.new()
	exit_area.position = Vector3(0,0,-half_depth + 1.2) if is_mill else Vector3(0,0,8.2)
	var exit_col := CollisionShape3D.new()
	var exit_shape := SphereShape3D.new()
	exit_shape.radius = 1.5 if is_mill else 2.4
	exit_col.shape = exit_shape
	exit_area.add_child(exit_col)
	exit_area.body_entered.connect(_on_exit_area_entered)
	exit_area.body_exited.connect(_on_exit_area_exited)
	room.add_child(exit_area)
	var exit_sign := Label3D.new()
	exit_sign.name = "InteriorExitPrompt"
	exit_sign.text = "EXIT  /  PRESS E OR X"
	exit_sign.position = Vector3(0,2.8,-half_depth + (0.25 if is_mill else 18.0))
	exit_sign.font_size = 26
	exit_sign.modulate = Color(0.95,0.82,0.57)
	room.add_child(exit_sign)
	interior_exit_label = exit_sign
	interior_exit_nearby = false
	var title := Label3D.new()
	title.text = name.to_upper() + "\n" + description
	title.position = Vector3(0,5.0,half_depth - 1.0 if is_mill else -8.5)
	title.font_size = 22
	title.modulate = Color(0.95,0.88,0.72)
	room.add_child(title)
	if name != "Veyron Cellar":
		_add_room_discovery(room, name)
	if name in ["Valdris Inn", "Tidewatch Inn", "Greyfen Archive", "Cinderwatch Smithy", "Southwatch Tavern", "Crownscar Warm Room"]:
		_add_interior_save_point(room, name)

func _add_interior_save_point(room: Node3D, building_name: String) -> void:
	# A quiet brass chronicle stand sits inside refuges, beside rather than on top
	# of their hearth furnishings. Manual saving stays a place in the world.
	var stand_position := Vector3(-7.5, 0.0, -6.0)
	if building_name == "Cinderwatch Smithy":
		stand_position = Vector3(-8.0, 0.0, 4.0)
	elif building_name == "Crownscar Warm Room":
		stand_position = Vector3(8.0, 0.0, -4.7)
	var wood := world.call("_texture_mat", "res://textures/timber_dark.png", Color(0.78,0.62,0.43), 1.0) as Material
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.67, 0.46, 0.20)
	brass.metallic = 0.66
	brass.roughness = 0.36
	_room_box(room, Vector3(0.75,0.72,0.62), stand_position + Vector3(0.0,0.36,0.0), wood)
	_room_box(room, Vector3(0.86,0.08,0.72), stand_position + Vector3(0.0,0.76,0.0), brass)
	var rune := MeshInstance3D.new()
	var rune_mesh := TorusMesh.new()
	rune_mesh.inner_radius = 0.18
	rune_mesh.outer_radius = 0.26
	rune_mesh.rings = 8
	rune_mesh.ring_segments = 20
	rune.mesh = rune_mesh
	rune.position = stand_position + Vector3(0.0,1.22,0.0)
	var rune_material := StandardMaterial3D.new()
	rune_material.albedo_color = Color(0.72,0.55,0.30,0.82)
	rune_material.emission_enabled = true
	rune_material.emission = Color(0.20,0.12,0.045)
	rune_material.emission_energy_multiplier = 0.55
	rune_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rune.material_override = rune_material
	room.add_child(rune)
	var label := Label3D.new()
	label.text = "REST  /  CHRONICLE"
	label.position = stand_position + Vector3(0.0,1.75,0.0)
	label.font_size = 22
	label.outline_size = 5
	label.modulate = Color(0.93,0.81,0.59)
	room.add_child(label)
	var area := Area3D.new()
	area.name = "ChroniclePoint_" + building_name.replace(" ", "")
	area.add_to_group("player_interaction_targets")
	area.position = stand_position + Vector3(0.0,0.15,0.0)
	area.set_meta("interactable", "save_point")
	area.set_meta("npc_name", "Chronicle Stand")
	area.set_meta("display_name", "REST / SAVE")
	area.set_meta("save_point_name", building_name)
	var collision := CollisionShape3D.new()
	var reach := SphereShape3D.new()
	reach.radius = 2.5
	collision.shape = reach
	area.add_child(collision)
	room.add_child(area)

func _furnish_room(room: Node3D, name: String) -> void:
	var timber = world.call("_mat", Color(0.25,0.15,0.09))
	var stone = world.call("_mat", Color(0.30,0.27,0.22))
	var iron = world.call("_mat", Color(0.16,0.18,0.18), 0.68)
	var cloth = world.call("_mat", Color(0.39,0.30,0.20))
	if name == "Veyron Cellar":
		_furnish_veyron_cellar(room)
	elif name == "Valdris Mill":
		_room_box(room, Vector3(0.35,5.0,0.35), Vector3(-3.35,2.5,0.8), timber)
		_room_box(room, Vector3(0.35,5.0,0.35), Vector3(3.35,2.5,0.8), timber)
		_room_box(room, Vector3(6.7,0.34,0.42), Vector3(0,4.55,0.8), timber)
		_room_box(room, Vector3(2.4,0.7,2.4), Vector3(0,0.35,-0.5), stone)
		_room_box(room, Vector3(1.55,0.24,1.55), Vector3(0,0.82,-0.5), iron)
		_room_box(room, Vector3(1.8,1.2,1.6), Vector3(-2.2,0.6,1.9), timber)
		_room_box(room, Vector3(1.8,1.2,1.6), Vector3(2.2,0.6,1.9), timber)
		_room_box(room, Vector3(0.18,0.18,4.6), Vector3(0,3.3,0.8), iron)
		_room_box(room, Vector3(0.12,3.0,0.12), Vector3(-2.8,1.5,-2.4), iron)
		_room_box(room, Vector3(0.12,3.0,0.12), Vector3(2.8,1.5,-2.4), iron)
		_room_box(room, Vector3(5.6,0.16,0.16), Vector3(0,2.95,-2.4), iron)
		_room_light(room, Vector3(0,4.8,0.5), Color(0.89,0.63,0.31), 0.45, 7.0)
	elif name.contains("Archive") or name.contains("Record House"):
		for side in [-1.0, 1.0]:
			_room_box(room, Vector3(0.7,4.4,0.9), Vector3(side * 9.6,2.0,-3.5), stone)
			for shelf in range(3):
				_room_box(room, Vector3(0.35,0.12,15.0), Vector3(side * 9.15,0.65 + float(shelf) * 1.25,-2.0), timber)
				for book in range(7):
					var spine_color := Color(0.30 + float(book % 3) * 0.08,0.16 + float(shelf % 2) * 0.08,0.10)
					_room_box(room, Vector3(0.30,0.78,0.58), Vector3(side * 8.85,1.08 + float(shelf) * 1.25,-8.2 + float(book) * 2.0), world.call("_mat", spine_color))
		_room_box(room, Vector3(5.4,0.35,3.1), Vector3(0,1.0,0.3), timber)
		_room_box(room, Vector3(2.2,0.16,1.4), Vector3(0,1.28,0.3), world.call("_mat", Color(0.68,0.61,0.43)))
	elif name.contains("Smithy"):
		_room_box(room, Vector3(4.2,1.1,2.1), Vector3(-5.8,0.55,-5.3), stone)
		_room_box(room, Vector3(1.6,0.9,1.2), Vector3(-5.8,1.55,-5.3), iron)
		_room_box(room, Vector3(2.2,2.6,2.0), Vector3(7.8,1.3,-7.4), stone)
		_room_box(room, Vector3(1.5,0.4,0.25), Vector3(7.8,1.5,-6.3), world.call("_mat", Color(0.88,0.30,0.08)))
		for i in range(4):
			_room_box(room, Vector3(0.12,2.8,0.18), Vector3(3.5 + float(i) * 1.15,2.0,6.8), iron)
			_room_box(room, Vector3(0.7,0.16,0.22), Vector3(3.5 + float(i) * 1.15,2.6,6.8), iron)
		_room_light(room, Vector3(7.8,2.5,-6.1), Color(1.0,0.32,0.10), 1.8, 11.0)
	elif name.contains("Granary"):
		_room_box(room, Vector3(5.5,0.3,2.8), Vector3(-6.5,0.35,-4.2), timber)
		for row in range(3):
			for col in range(3):
				var sack := MeshInstance3D.new()
				var sack_mesh := CapsuleMesh.new()
				sack_mesh.radius = 0.58
				sack_mesh.height = 1.15
				sack.mesh = sack_mesh
				sack.position = Vector3(-8.0 + float(col) * 1.6,0.95 + float(row % 2) * 0.12,-6.0 + float(row) * 2.0)
				sack.material_override = cloth
				room.add_child(sack)
		_room_box(room, Vector3(0.3,4.4,0.3), Vector3(8.0,2.2,-4.0), timber)
		_room_box(room, Vector3(2.6,0.28,2.6), Vector3(8.0,0.7,-4.0), iron)
	elif name.contains("Barracks"):
		for row in range(3):
			for side in [-1.0,1.0]:
				_room_box(room, Vector3(4.4,0.35,1.8), Vector3(side * 7.0,0.65,-6.0 + float(row) * 5.4), timber)
				_room_box(room, Vector3(4.2,0.18,1.6), Vector3(side * 7.0,0.91,-6.0 + float(row) * 5.4), cloth)
		for i in range(4):
			_room_box(room, Vector3(0.14,2.9,0.2), Vector3(-1.8 + float(i) * 1.1,1.6,-8.1), timber)
			_room_box(room, Vector3(0.08,1.65,0.18), Vector3(-1.8 + float(i) * 1.1,1.65,-8.1), iron)
	elif name.contains("Warm Room"):
		_room_box(room, Vector3(4.3,0.35,2.6), Vector3(-6.2,0.62,1.5), timber)
		_room_box(room, Vector3(4.0,0.18,2.3), Vector3(-6.2,0.9,1.5), cloth)
		_room_box(room, Vector3(4.3,0.35,2.6), Vector3(6.2,0.62,1.5), timber)
		_room_box(room, Vector3(4.0,0.18,2.3), Vector3(6.2,0.9,1.5), cloth)
		_room_box(room, Vector3(3.2,1.8,0.9), Vector3(0,0.9,-8.7), stone)
		_room_light(room, Vector3(0,2.1,-7.8), Color(1.0,0.38,0.12), 1.3, 9.0)
	elif name.contains("Tavern") or name.contains("Inn"):
		_room_box(room, Vector3(6.0,1.25,1.4), Vector3(0,1.25,-4.2), timber)
		for x in [-2.0,0.0,2.0]:
			_room_box(room, Vector3(0.7,0.6,0.7), Vector3(x,0.38,-2.5), timber)
		for row in range(2):
			_room_box(room, Vector3(5.0,0.3,2.3), Vector3(-6.0 + float(row) * 12.0,0.75,4.8), timber)
		_room_box(room, Vector3(3.2,1.8,0.9), Vector3(0,0.9,-8.7), stone)
		_room_light(room, Vector3(0,2.1,-7.8), Color(1.0,0.42,0.15), 1.5, 9.0)
	else:
		_room_box(room, Vector3(4.0,0.32,2.2), Vector3(0,0.75,0), timber)
		_room_box(room, Vector3(3.2,1.8,0.9), Vector3(0,0.9,-8.7), stone)
		_room_light(room, Vector3(0,2.1,-7.8), Color(1.0,0.38,0.12), 1.1, 8.0)

func _furnish_veyron_cellar(room: Node3D) -> void:
	var slate: Material = world.call("_texture_mat", "res://textures/dungeon_stone.png", Color(0.72,0.78,0.79), 1.8)
	var ashstone: Material = world.call("_texture_mat", "res://textures/dungeon_stone.png", Color(0.77,0.69,0.56), 1.4)
	var darkwood: Material = world.call("_texture_mat", "res://textures/timber_dark.png", Color(0.72,0.58,0.43), 1.3)
	var bronze := StandardMaterial3D.new()
	bronze.albedo_color = Color(0.52,0.34,0.15)
	bronze.metallic = 0.64
	bronze.roughness = 0.42
	var warm := StandardMaterial3D.new()
	warm.albedo_color = Color(0.75,0.44,0.19)
	warm.emission_enabled = true
	warm.emission = Color(0.30,0.11,0.025)
	# A low-ceilinged household chamber, distinct from civic interiors.
	for x in [-10.7,10.7]:
		_room_solid_box(room, Vector3(2.6,5.8,19.0), Vector3(x,2.6,0), slate)
	for z in [-9.3,9.3]:
		_room_solid_box(room, Vector3(21.0,5.8,1.3), Vector3(0,2.6,z), slate)
	_room_box(room, Vector3(6.0,0.34,1.2), Vector3(0,0.18,-8.1), darkwood)
	# The player enters at the stair foot; the return trigger remains at the hatch.
	for step in range(6):
		var step_z := 7.0 - float(step) * 0.92
		var step_y := 0.18 + float(step) * 0.22
		_room_solid_box(room, Vector3(3.1,0.28,1.08), Vector3(0,step_y,step_z), ashstone)
	_room_box(room, Vector3(4.6,0.3,1.2), Vector3(0,2.0,8.0), darkwood)
	_room_box(room, Vector3(3.9,0.1,0.7), Vector3(0,2.17,8.0), bronze)
	for x in [-5.2,0.0,5.2]:
		_room_box(room, Vector3(3.1,0.38,2.4), Vector3(x,0.2,-5.7), ashstone)
		_room_box(room, Vector3(0.16,1.8,0.18), Vector3(x - 1.35,1.05,-6.55), darkwood)
		_room_box(room, Vector3(0.16,1.8,0.18), Vector3(x + 1.35,1.05,-6.55), darkwood)
	_room_box(room, Vector3(7.2,0.46,2.0), Vector3(0,0.46,-1.0), darkwood)
	_room_box(room, Vector3(6.8,0.14,1.7), Vector3(0,0.76,-1.0), bronze)
	for x in [-2.2,2.2]:
		_room_box(room, Vector3(0.28,3.7,0.34), Vector3(x,1.85,7.8), darkwood)
	_room_box(room, Vector3(4.8,0.24,0.36), Vector3(0,3.65,7.8), bronze)
	var family_mark := _room_box(room, Vector3(1.15,1.15,0.10), Vector3(0,2.45,-8.48), bronze)
	family_mark.rotation.z = PI * 0.25
	for x in [-8.6,8.6]:
		_room_box(room, Vector3(0.42,2.9,0.42), Vector3(x,1.25,-3.5), darkwood)
		_room_box(room, Vector3(0.62,0.3,0.62), Vector3(x,2.9,-3.5), warm)
		_room_light(room, Vector3(x,2.6,-3.5), Color(1.0,0.47,0.19), 0.55, 5.5)
	_room_light(room, Vector3(0,3.4,-7.5), Color(0.42,0.57,0.78), 0.48, 9.0)
	_add_cellar_interactable(room, "Household Inscription", "cellar_inscription", "A slate reads: 'What we built. What we heard. What we refused. Keep the order, and the blade will remember.'", Vector3(0,1.3,-8.0), bronze)
	_add_cellar_interactable(room, "The Hearth Stone", "cellar_hearth", "A black hearth stone carries the shallow outline of a small house.", Vector3(-5.2,1.05,-5.7), warm)
	_add_cellar_interactable(room, "The Bell Clapper", "cellar_bell", "A bronze clapper rests in a bed of felt. A hairline crack matches the village bell.", Vector3(0,1.05,-5.7), bronze)
	_add_cellar_interactable(room, "The Blank Name", "cellar_blank", "An empty census slate has been smoothed by a thumb. No name was ever written here.", Vector3(5.2,1.05,-5.7), slate)
	if world.get("world_flags").has("cellar_rite_complete") and not world.get("collected_pickups").has("BuriedReliquary"):
		_add_cellar_reliquary(room)
	elif world.get("world_flags").has("cellar_rite_complete"):
		_room_box(room, Vector3(0.58,0.16,1.15), Vector3(-0.62,1.05,-1.0), ashstone)
		_room_box(room, Vector3(0.58,0.16,1.15), Vector3(0.62,1.05,-1.0), ashstone)
	else:
		var cover := _room_box(room, Vector3(2.0,0.42,1.3), Vector3(0,0.9,-1.0), ashstone)
		cover.name = "ReliquaryCover"

func _add_cellar_interactable(room: Node3D, title: String, kind: String, description: String, at: Vector3, prop_material: Material) -> void:
	var area := Area3D.new()
	area.name = title.replace(" ", "")
	area.add_to_group("player_interaction_targets")
	area.position = at
	area.set_meta("interactable", kind)
	area.set_meta("npc_name", title)
	area.set_meta("description", description)
	var prop := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.58,0.48,0.16)
	prop.mesh = mesh
	prop.position.y = 0.52
	prop.material_override = prop_material
	area.add_child(prop)
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 1.45
	shape.shape = sphere
	area.add_child(shape)
	room.add_child(area)

func _add_cellar_reliquary(room: Node3D) -> void:
	var pickup := Area3D.new()
	pickup.name = "BuriedReliquary"
	pickup.add_to_group("player_interaction_targets")
	pickup.position = Vector3(0,1.55,-1.0)
	pickup.set_meta("pickup_type", "reliquary")
	pickup.set_meta("npc_name", "Veyron Heirloom")
	pickup.add_to_group("pickups")
	var sword := Node3D.new()
	sword.rotation.z = -0.58
	pickup.add_child(sword)
	var blade := MeshInstance3D.new()
	var blade_mesh := BoxMesh.new()
	blade_mesh.size = Vector3(0.18,1.25,0.085)
	blade.mesh = blade_mesh
	blade.position.y = 0.54
	blade.material_override = world.call("_texture_mat", "res://textures/iron_aged.png", Color(0.78,0.84,0.84), 0.8)
	sword.add_child(blade)
	var point := MeshInstance3D.new()
	var point_mesh := PrismMesh.new()
	point_mesh.size = Vector3(0.18,0.36,0.085)
	point.mesh = point_mesh
	point.position.y = 1.32
	point.material_override = blade.material_override
	sword.add_child(point)
	var fuller := MeshInstance3D.new()
	var fuller_mesh := BoxMesh.new()
	fuller_mesh.size = Vector3(0.035,0.92,0.012)
	fuller.mesh = fuller_mesh
	fuller.position = Vector3(0,0.55,0.049)
	fuller.material_override = world.call("_mat", Color(0.17,0.28,0.31), 0.55)
	sword.add_child(fuller)
	var hilt := MeshInstance3D.new()
	var hilt_mesh := BoxMesh.new()
	hilt_mesh.size = Vector3(0.72,0.10,0.15)
	hilt.mesh = hilt_mesh
	hilt.position.y = -0.12
	hilt.material_override = world.call("_texture_mat", "res://textures/iron_aged.png", Color(0.66,0.48,0.25), 0.8)
	sword.add_child(hilt)
	var grip := MeshInstance3D.new()
	var grip_mesh := CylinderMesh.new()
	grip_mesh.top_radius = 0.075
	grip_mesh.bottom_radius = 0.075
	grip_mesh.height = 0.48
	grip_mesh.radial_segments = 8
	grip.mesh = grip_mesh
	grip.position.y = -0.40
	grip.material_override = world.call("_texture_mat", "res://textures/timber_dark.png", Color(0.66,0.33,0.20), 0.6)
	sword.add_child(grip)
	var pommel := MeshInstance3D.new()
	var pommel_mesh := SphereMesh.new()
	pommel_mesh.radius = 0.13
	pommel_mesh.height = 0.2
	pommel.mesh = pommel_mesh
	pommel.position.y = -0.68
	pommel.material_override = bronze_material()
	sword.add_child(pommel)
	var collider := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 1.45
	collider.shape = sphere
	pickup.add_child(collider)
	room.add_child(pickup)

func bronze_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.67,0.43,0.20)
	material.metallic = 0.66
	material.roughness = 0.38
	material.emission_enabled = true
	material.emission = Color(0.12,0.055,0.012)
	return material

func _room_solid_box(room: Node3D, dimensions: Vector3, position: Vector3, material: Material) -> MeshInstance3D:
	var visual := _room_box(room, dimensions, position, material)
	var body := StaticBody3D.new()
	body.position = position
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	room.add_child(body)
	return visual

func _room_box(room: Node3D, dimensions: Vector3, position: Vector3, material: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = position
	instance.material_override = material
	room.add_child(instance)
	return instance

func _room_light(room: Node3D, position: Vector3, tint: Color, energy: float, reach: float) -> void:
	var light := OmniLight3D.new()
	light.position = position
	light.light_color = tint
	light.light_energy = energy
	light.omni_range = reach
	room.add_child(light)

func _add_room_discovery(room: Node3D, building_name: String) -> void:
	var area := Area3D.new()
	area.name = "RoomMemory_" + building_name.replace(" ", "")
	area.add_to_group("player_interaction_targets")
	area.position = Vector3(-2.2, 1.2, 0.5) if building_name == "Valdris Mill" else Vector3(0.0, 1.2, 0.25)
	area.set_meta("interactable", "interior_discovery")
	area.set_meta("building_name", building_name)
	var page := MeshInstance3D.new()
	var page_mesh := BoxMesh.new()
	page_mesh.size = Vector3(0.78,0.06,0.56)
	page.mesh = page_mesh
	page.position = Vector3(0.0,0.08,0.0)
	page.material_override = world.call("_mat", Color(0.72,0.65,0.49))
	area.add_child(page)
	var collision := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 2.4
	collision.shape = sphere
	area.add_child(collision)
	room.add_child(area)

func _add_mill_memory_seal(room: Node3D) -> void:
	var seal := Area3D.new()
	seal.name = "MemorySeal"
	seal.add_to_group("player_interaction_targets")
	seal.position = Vector3(0.0,0.85,0.8)
	seal.set_meta("npc_name", "Memory Seal")
	var ring := MeshInstance3D.new()
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 0.62
	ring_mesh.outer_radius = 0.78
	ring_mesh.rings = 10
	ring_mesh.ring_segments = 24
	ring.mesh = ring_mesh
	ring.rotation.x = PI * 0.5
	ring.material_override = world.call("_mat", Color(0.78,0.57,0.22), 0.52)
	seal.add_child(ring)
	var stone := MeshInstance3D.new()
	var stone_mesh := SphereMesh.new()
	stone_mesh.radius = 0.42
	stone_mesh.height = 0.84
	stone.mesh = stone_mesh
	stone.material_override = world.call("_mat", Color(0.24,0.22,0.19), 0.24)
	seal.add_child(stone)
	var light := OmniLight3D.new()
	light.position.y = 0.15
	light.light_color = Color(0.88,0.58,0.22)
	light.light_energy = 0.8
	light.omni_range = 4.0
	seal.add_child(light)
	var collision := CollisionShape3D.new()
	var reach := SphereShape3D.new()
	reach.radius = 1.65
	collision.shape = reach
	seal.add_child(collision)
	room.add_child(seal)

func _on_exit_area_entered(body: Node3D) -> void:
	if body != world.player or current_interior == "":
		return
	interior_exit_nearby = true
	if is_instance_valid(interior_exit_label):
		interior_exit_label.text = "E / X  ·  RETURN OUTSIDE"
	world.call("show_message", "Press E to leave " + current_interior + ".")

func _on_exit_area_exited(body: Node3D) -> void:
	if body != world.player:
		return
	interior_exit_nearby = false
	if is_instance_valid(interior_exit_label):
		interior_exit_label.text = "EXIT  /  FIND THE DOOR"

func _leave_interior() -> void:
	if current_interior == "" or not interior_exit_nearby or not is_instance_valid(world.player):
		return
	var leaving_name := current_interior
	interior_exit_nearby = false
	var room := get_node_or_null("ActiveInterior")
	if room != null:
		room.queue_free()
	current_interior = ""
	if leaving_name == "Valdris Mill":
		var exterior_seal := world.get_node_or_null("Memory Seal") as Area3D
		if is_instance_valid(exterior_seal):
			exterior_seal.visible = true
			exterior_seal.monitoring = true
			exterior_seal.monitorable = true
	await world.call("show_loading_screen", "Returning outside")
	world.player.global_position = return_position
	world.player.rotation.y = return_rotation
	world.player.set("yaw", return_rotation)
	world.player.velocity = Vector3.ZERO
	interior_exit_label = null
	await get_tree().create_timer(0.12).timeout
	await world.call("hide_loading_screen")
	world.call("show_message", "Returned outside from " + leaving_name + ".")

func _build_map_ui() -> void:
	map_layer = CanvasLayer.new()
	map_layer.name = "WorldMapLayer"
	add_child(map_layer)
	var shade := ColorRect.new()
	shade.color = Color(0.015,0.02,0.025,0.94)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	map_layer.add_child(shade)
	map_panel = PanelContainer.new()
	map_panel.set_anchors_preset(Control.PRESET_CENTER)
	map_panel.position = Vector2(-480,-300)
	map_panel.size = Vector2(960,600)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055,0.065,0.07,0.98)
	style.border_color = Color(0.55,0.42,0.25)
	style.set_border_width_all(2)
	style.set_content_margin_all(22)
	map_panel.add_theme_stylebox_override("panel",style)
	shade.add_child(map_panel)
	var stack := VBoxContainer.new()
	map_panel.add_child(stack)
	map_label = Label.new()
	map_label.text = "THE ASHEN CROWN  /  REGIONAL CHART"
	map_label.add_theme_font_size_override("font_size",18)
	map_label.add_theme_color_override("font_color",Color(0.91,0.86,0.73))
	stack.add_child(map_label)
	var map_art := RegionalMapArt.new()
	map_art.name = "IllustratedRegionalMap"
	map_art.custom_minimum_size = Vector2(900, 255)
	map_art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_art.visited = visited_regions
	map_art.crownscar_open = world.get("crownscar_unlocked")
	map_art.vesper_open = world.get("world_flags").has("vesper_route_open")
	stack.add_child(map_art)
	var hint := Label.new()
	hint.text = "M / VIEW — close chart     ·     H / LT — mount or dismount     ·     Walk into marked doors to enter"
	hint.add_theme_color_override("font_color",Color(0.72,0.67,0.56))
	stack.add_child(hint)
	map_layer.visible = false

func _map_text() -> String:
	var current := _current_region()
	var objective_text := str(world.get("objective")) if is_instance_valid(world) else "No active chronicle"
	var crownscar_status := "OPEN" if world.get("crownscar_unlocked") else "VEILED"
	var vesper_status := "OPEN" if world.get("world_flags").has("vesper_route_open") else "VEILED"
	return "CURRENT REGION: %s     DISCOVERED: %d / 10     CROWNSCAR: %s     VESPER: %s\nACTIVE CHRONICLE: %s\nCROWN REMNANT  %d     FENWARDENS  %d     FREE COMPANIES  %d     COIN  %d" % [current, visited_regions.size(), crownscar_status, vesper_status, objective_text, faction_reputation["Crown Remnant"], faction_reputation["Fenwardens"], faction_reputation["Free Companies"], currency]

func _build_minimap() -> void:
	minimap = MiniMap.new()
	minimap.owner_system = self
	minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	minimap.custom_minimum_size = Vector2(164, 164)
	minimap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	minimap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var canvas := world.get_node_or_null("HUD") as CanvasLayer
	if canvas != null:
		var map_plate := PanelContainer.new()
		map_plate.name = "MinimapPlate"
		map_plate.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		map_plate.position = Vector2(-190, -190)
		map_plate.custom_minimum_size = Vector2(180, 180)
		map_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var plate_style := StyleBoxFlat.new()
		plate_style.bg_color = Color(0.025, 0.029, 0.031, 0.94)
		plate_style.border_color = Color(0.54, 0.41, 0.24, 0.88)
		plate_style.border_width_left = 2
		plate_style.border_width_top = 1
		plate_style.border_width_right = 1
		plate_style.border_width_bottom = 2
		plate_style.set_corner_radius_all(0)
		plate_style.content_margin_left = 6
		plate_style.content_margin_right = 6
		plate_style.content_margin_top = 6
		plate_style.content_margin_bottom = 6
		map_plate.add_theme_stylebox_override("panel", plate_style)
		canvas.add_child(map_plate)
		map_plate.add_child(minimap)
		coin_label = canvas.get_node_or_null("PrimaryStatusPlate/StatusStack/CurrencyLabel") as Label
		if coin_label == null:
			push_error("The currency status label is missing from the primary HUD plate.")
		_update_coin_label()

func handle_npc_interaction(npc_name: String) -> String:
	var tavin_response := _handle_tavin_arc(npc_name)
	if tavin_response != "":
		return tavin_response
	var southwatch_story := _handle_southwatch_witness(npc_name)
	if southwatch_story != "":
		return southwatch_story
	var faction := ""
	var line := ""
	match npc_name:
		"Captain Edrik", "Westreach Sentinel":
			faction = "Free Companies"
			line = "The western captains respect a steady hand. The sea road remains open to you."
		"Mara of Sunmere", "Sunmere Watch":
			faction = "Crown Remnant"
			line = "Sunmere's stewards value order, but they remember who paid the harvest levy."
		"Warden Yseld", "Southwatch Keeper", "Old Tovin":
			faction = "Fenwardens"
			line = "The old wardens recognize your care for the island's forgotten places."
		_:
			return ""
	var key := "met_" + npc_name.to_lower().replace(" ","_")
	if not met_npcs.has(key):
		met_npcs[key] = true
		faction_reputation[faction] = int(faction_reputation.get(faction,0)) + 1
	return line + "  Standing with %s: %d." % [faction, int(faction_reputation[faction])]

func _handle_southwatch_witness(npc_name: String) -> String:
	if npc_name not in ["Old Tovin", "Lantern Keeper Sella", "Maren Venn"]:
		return ""
	var flags: Array = world.get("world_flags")
	if flags.has("southwatch_witness_resolved"):
		if flags.has("southwatch_witness_public"):
			return _southwatch_aftercare(npc_name, "The harbor read the names aloud. Some families stood in the square; others left before the last line.")
		if flags.has("southwatch_witness_sheltered"):
			return _southwatch_aftercare(npc_name, "The public record now proves the Crown hid the survivors, but keeps their names with the families.")
		return _southwatch_aftercare(npc_name, "The survivor list stays in family hands. The Chronicle carries the evidence, not their names.")
	match npc_name:
		"Old Tovin":
			if not flags.has("southwatch_witness_started"):
				flags.append("southwatch_witness_started")
				world.call("_record_quest_event", "Southwatch — Tovin asked Kael to compare the storm lamp's record with the harbor's lost-passenger list.")
				world.call("show_message", "SIDE STORY  ·  THE TIDE KEEPS TWO LISTS  ·  Compare the lighthouse schedule with a survivor's account.")
				world.call("save_progress_silent")
				return "Tovin: I used to ring the reef bell. On the night the Crown marked a boat lost, our lamp showed two vessels returning. Sella keeps the wick book. Ask her what the harbor refused to count."
			if not flags.has("southwatch_witness_ready"):
				if flags.has("southwatch_witness_lamp"):
					return "Tovin: The lamp was turned by hand. Maren came ashore from that second boat. She will tell you why the passenger page was left blank."
				return "Tovin: A bell can warn a ship, or tell it where the dark water is. Sella kept the lamp schedule; Maren knows who followed it."
			return _resolve_southwatch_witness("family")
		"Lantern Keeper Sella":
			if not flags.has("southwatch_witness_started"):
				return "Sella: Tovin has the old wreck question. I keep only the lamp times—and the ones the harbor asked me to forget."
			if not flags.has("southwatch_witness_lamp"):
				flags.append("southwatch_witness_lamp")
				world.call("_discover_codex_entry", "SOUTHWATCH — The Wick Book: On the night the Crown recorded one boat lost, the lighthouse logged a second landing after the storm. The signal was not a rescue order; it was a warning that someone was watching the harbor.")
				world.call("_record_quest_event", "Southwatch — the lighthouse wick book contradicted the official wreck list.")
				world.call("save_progress_silent")
				return "Sella: Two long flashes after midnight. Not the rescue code. A warning. Someone wanted the second boat to land beyond the harbor clerk's sight. Maren came in with it."
			if not flags.has("southwatch_witness_ready"):
				return "Sella: The lamp does not tell me what to do with the names. That belongs to the people who were made invisible."
			return _resolve_southwatch_witness("public")
		"Maren Venn":
			if not flags.has("southwatch_witness_lamp"):
				return "Maren: Tovin sent you? Find Sella first. I will not let another official call a memory proof because it suits the page."
			if not flags.has("southwatch_witness_ready"):
				flags.append("southwatch_witness_ready")
				world.call("_discover_codex_entry", "SOUTHWATCH — Maren's Account: The second boat carried families who had escaped a Crown census transfer. They survived. Some now want their names restored; others want the evidence kept and their names left private. The old wreck label protected no one after the fact.")
				world.call("_record_quest_event", "Southwatch — Maren testified that the missing passengers survived and disagree about public names.")
				world.call("save_progress_silent")
				return "Maren: We were not drowned. The blank passenger list bought us one night to get away. Years later, some of us want our names back; some do not. Do not make one family answer for another. Return to Tovin for a family-held copy, ask Sella to publish names, or speak to me to publish the proof without names."
			return _resolve_southwatch_witness("sheltered")
	return ""

func _resolve_southwatch_witness(outcome: String) -> String:
	var outcome_flag := "southwatch_witness_" + outcome
	var flags: Array = world.get("world_flags")
	if flags.has("southwatch_witness_resolved"):
		return "The harbor has already chosen how to carry the list."
	flags.append("southwatch_witness_resolved")
	flags.append(outcome_flag)
	var chronicle_line := ""
	var response := ""
	match outcome:
		"public":
			chronicle_line = "Southwatch — Names Read at the Bell: Sella copied the names of the survivors who asked to be restored into the harbor book. Those who refused remained unnamed. The record states that the Crown called them dead to hide their escape."
			response = "Sella reads only the consenting names. The harbor hears the Crown's lie break, and hears the silence of those who chose not to be named."
		"sheltered":
			chronicle_line = "Southwatch — Proof Without Names: Maren let the harbor publish the false wreck order and the lamp times, but kept the survivor names with the families. The record exposes the Crown without claiming the survivors as evidence."
			response = "The harbor posts the false wreck order beside Sella's wick book. The names stay off the board. Maren keeps the family copies."
		_:
			outcome = "family"
			chronicle_line = "Southwatch — Two Lists, Kept Apart: Tovin carried corrected names back to the families who asked for them. The public record keeps the false wreck order and its contradiction, but not the survivors' identities."
			response = "Tovin folds the names into separate family letters. The public Chronicle records how the Crown hid them, without turning anyone's life into a harbor spectacle."
	world.call("_discover_codex_entry", chronicle_line)
	world.call("_record_quest_event", "The Tide Keeps Two Lists resolved: " + outcome + ".")
	if is_instance_valid(world.player):
		world.player.call("grant_experience", 140, "The Tide Keeps Two Lists")
	award_coins(35, "The Tide Keeps Two Lists")
	world.call("show_message", "SIDE STORY COMPLETE  ·  THE TIDE KEEPS TWO LISTS  ·  " + outcome.capitalize() + " record chosen.")
	world.call("save_progress_silent")
	return response

func _southwatch_aftercare(npc_name: String, shared: String) -> String:
	match npc_name:
		"Old Tovin": return "Tovin: I thought the blank page was safer than a lie. Now the families decide what safety means. " + shared
		"Lantern Keeper Sella": return "Sella: The lamp book and the harbor book can both be true. The trick was asking who got to write them. " + shared
		_: return "Maren: They did not drown. That is enough to remember; the rest belongs to us. " + shared

func _handle_tavin_arc(npc_name: String) -> String:
	if not is_instance_valid(world) or int(world.get("quest_stage")) < 4:
		return ""
	var flags: Array = world.get("world_flags")
	var tavin_crownscar_ready := flags.has("tavin_arc_complete") and (bool(world.get("crownscar_unlocked")) or flags.has("crownscar_unlocked"))
	var ferry_response := _handle_tavin_ferry_story(npc_name, flags)
	if ferry_response != "":
		return ferry_response
	var name_hand_response := _handle_tavin_name_in_hand_story(npc_name, flags)
	if name_hand_response != "":
		return name_hand_response
	if tavin_crownscar_ready and flags.has("tavin_warm_resolved"):
		return _tavin_warm_aftercare(npc_name, flags)
	if tavin_crownscar_ready and flags.has("tavin_warm_started"):
		var warm_clues := int(world.call("_count_world_flags_with_prefix", "warm_clue_"))
		match npc_name:
			"Marden Vale":
				if not flags.has("tavin_warm_heard_marden"):
					flags.append("tavin_warm_heard_marden")
					world.call("_record_quest_event", "Tavin's Warm Room chapter: Marden admitted the refuge's key can shelter people and create a single point of control.")
					world.call("save_progress_silent")
					return "Marden: Tavin asked who gets the key if the Crown comes back. The residents have lived with my answers long enough. I will tell you what happened; I will not tell you what they should choose. The room's hearth, window and outside key each remember a different answer."
				return "Marden: I kept the key because I feared what would happen if no one did. Tavin is right to ask who watches the watcher. The answer belongs to the room's residents."
			"Aster Vey":
				if not flags.has("tavin_warm_heard_aster"):
					flags.append("tavin_warm_heard_aster")
					world.call("_record_quest_event", "Tavin's Warm Room chapter: Aster warned that an intact archive copy can preserve a method and expose the people written beside it.")
					world.call("save_progress_silent")
					return "Aster: An unbroken copy is easy to verify and easy to seize. Split it, and no one can quietly rewrite the whole record—but no one can prove what the pieces once said. I will not call either risk theoretical. The Crown already taught us what a complete list is worth."
				return "Aster: I can keep a method without keeping the names. If you put it in my archive, the residents must be able to remove it without asking me."
			"Brother Halden":
				if not flags.has("tavin_warm_heard_halden"):
					flags.append("tavin_warm_heard_halden")
					world.call("_record_quest_event", "Tavin's Warm Room chapter: Halden described the danger of making a refuge legible to the officials who might raid it.")
					world.call("save_progress_silent")
					return "Halden: When I guarded a door, I told myself the list of who was inside kept them safe. Then I kept the key from the people inside. If you post the method in the square, the Crown learns where to look. If you hide every copy, it can say the room never existed. I have no clean answer."
				return "Halden: A locked door can keep danger out. It can also teach the people within to wait for permission."
			"Tavin":
				if warm_clues < 3:
					return "Tavin: I need to see the room before we decide where the docket goes. Hearth, window, outside key. Three different kinds of safety. None of them tell us what the residents want. Details read: %d/3." % warm_clues
				var witnesses := int(flags.has("tavin_warm_heard_marden")) + int(flags.has("tavin_warm_heard_aster")) + int(flags.has("tavin_warm_heard_halden"))
				if witnesses < 3:
					return "Tavin: The residents disagree for reasons that make sense. Talk to Marden, Aster and Halden. I want their actual fears in the Chronicle before I ask anyone to risk the room. Accounts: %d/3." % witnesses
				_open_tavin_warm_choice()
				return "Tavin: Three details, three accounts. The record can protect the room, but each way of keeping it creates a different danger. I want you to hear those costs before you choose."
			"Mira":
				if not flags.has("tavin_warm_started"):
					return "Mira: He made it to Crownscar. That is not permission for me to decide what he does with the docket. Ask him what he needs."
				return "Mira: If he wants a copy hidden, help him hide it. If he wants it destroyed, ask why once—then listen. I am trying not to make his fear into my instructions."
	if flags.has("tavin_arc_complete"):
		if npc_name == "Tavin" and tavin_crownscar_ready and not flags.has("tavin_warm_started"):
			flags.append("tavin_warm_started")
			if not flags.has("warm_room_started"):
				flags.append("warm_room_started")
			world.call("_record_quest_event", "Tavin reached the Crownscar Warm Room by choice. He asked who controls a complete copy of the route docket if the refuge is raided.")
			world.call("_discover_codex_entry", "TAVIN — A ROOM WITH TWO KEYS: After the Crownscar road opened, Tavin brought the docket's method to the Warm Room. He would not bring the family names inside. The residents' refuge is already shaped by a key kept outside, a window that opens inward, and a hearth where someone rubbed a name away. Marden, Aster and Halden disagree about whether a shared key, a divided record or a public method would leave the residents safest. No option removes the danger of being found.")
			world.call("show_message", "OPTIONAL STORY  ·  A ROOM WITH TWO KEYS  ·  Read the Warm Room's three traces; hear Marden, Aster and Halden; return to Tavin.")
			world.call("save_progress_silent")
			return "Tavin: I brought the method, not the names. If the Crown takes one clean copy, it can make the room's residents into a list again. If we break it into pieces, we may lose the proof that the parts belong together. Marden says the key belongs to the people here. Aster says a record can be stolen. Halden says a public truth can point a search party at this door. I will not choose for them. Read the room. Then tell me what risk you think they should be allowed to take."
		if npc_name == "Mira":
			if not flags.has("tavin_mira_reported"):
				flags.append("tavin_mira_reported")
				world.call("_record_quest_event", "Mira heard that Tavin left by choice and chose to carry the docket's method without the families' names.")
				world.call("_discover_codex_entry", "TAVIN — A SISTER'S ANSWER: Mira is not relieved that Tavin was right to leave; she is relieved to know his choice was his. She says she will ask what he wants before offering protection. The promise is not forgiveness, and the fear is not gone.")
				world.call("save_progress_silent")
				return "Mira: He left by choice. I can be angry about that and still be glad he chose. I taught him how to disappear; I never asked what he planned to do once he was gone. If I see him again, I will ask before I start planning for him."
			return "Mira: The road is still dangerous. At least now I know the next step is his to choose."
		if npc_name == "Tavin":
			return "Tavin: I am not lost. I am deciding which road can carry the record without carrying the families into another list. That's slower than running. It is also the point."
		return ""
	if npc_name == "Mira":
		if not flags.has("tavin_arc_started"):
			flags.append("tavin_arc_started")
			world.call("_record_quest_event", "The Place at the Table began: Mira found Tavin's private dispatch-repair mark beneath a second supper bowl.")
			world.call("_discover_codex_entry", "TAVIN — THE PLACE AT THE TABLE: Three nights before the bell called his name, Mira's younger brother left Valdris by a route he had repaired himself. She had taught him how to leave a false trail. She is not ready to call this proof that he is safe.")
			world.call("show_message", "OPTIONAL STORY  ·  THE ROAD THAT WOULDN'T KEEP HIM  ·  Ask Bram about the repair mark and Nessa about the second bell.")
			world.call("save_progress_silent")
			return "Mira: I set a second bowl out without thinking. The mark underneath is Tavin's—two small cuts beside a repaired hinge. Three nights ago he said he was fixing a case. I thought he meant ours. Ask Bram how the mark was made. Then ask Nessa what she heard when the bell spoke his name. Don't call it a kidnapping until we know."
		if not flags.has("tavin_valdris_resolved"):
			if not flags.has("tavin_bram_repair"):
				return "Mira: Bram knows how Tavin repaired that case. I need to know whether the mark is real before I follow another trail he made for me."
			if not flags.has("tavin_nessa_bell"):
				return "Mira: Nessa heard the bell that night. Ask her what came before the second tone; she remembers the rhythm better than I do."
			flags.append("tavin_valdris_resolved")
			flags.append("tavin_left_by_choice")
			world.call("_record_quest_event", "The Place at the Table resolved: Tavin left deliberately, but the evidence does not establish that he is safe.")
			world.call("_discover_codex_entry", "TAVIN — A CHOSEN TRAIL IS NOT A SAFE ONE: Bram recognized the hinge pin as an inside repair. Nessa remembered a second bell after the ordinary village note. Mira saw her own false-route lesson in the marks. Tavin chose to leave; where he went, and what followed him, remain unknown.")
			if is_instance_valid(world.get("player")):
				world.get("player").call("grant_experience", 90, "The Place at the Table")
		award_coins(20, "The Place at the Table")
		world.call("show_message", "OPTIONAL STORY ADVANCED  ·  The road mark points west. A porter above Gullwatch may remember who searched the crossing.")
		world.call("save_progress_silent")
		return "Mira: He left. I can see it now, and I am angry at him for knowing how to disappear because I taught him. I'm angrier that I mistook that lesson for control. That does not tell us whether he reached the next road."
	if not flags.has("tavin_arc_started"):
		return ""
	if npc_name == "Bram" and not flags.has("tavin_valdris_resolved"):
		if not flags.has("tavin_bram_repair"):
			flags.append("tavin_bram_repair")
			world.call("_record_quest_event", "The Place at the Table: Bram confirmed Tavin's dispatch case was repaired from the inside; the false trail was deliberate.")
			world.call("show_message", "TAVIN'S TRAIL  ·  Bram confirms an inside repair. Ask Nessa about the bell's second tone.")
			world.call("save_progress_silent")
			return "Bram: That hinge was replaced from the inside. You have to hold the case shut while you set the pin. Tavin could do it one-handed. He was practicing before he left. The ash outside was brushed the wrong way, too. Someone wanted us to follow the easy road."
		return "Bram: The mark is his. It tells us how he left, not whether the road treated him kindly."
	if npc_name == "Nessa" and not flags.has("tavin_valdris_resolved"):
		if not flags.has("tavin_bram_repair"):
			return "Nessa: I remember the bell. Bram should read the repair mark first; otherwise we may mistake a warning for a trail."
		if not flags.has("tavin_nessa_bell"):
			flags.append("tavin_nessa_bell")
			world.call("_record_quest_event", "The Place at the Table: Nessa heard the ordinary village bell, then a second tone from below the road. She cannot say who answered it.")
			world.call("show_message", "TAVIN'S TRAIL  ·  Nessa heard a second tone beneath the village bell. Return to Mira.")
			world.call("save_progress_silent")
			return "Nessa: The first bell was ours. The second came after, lower and farther off. I did not hear a rope move. Tavin's note said, 'If the bell speaks again, follow the marks in the road. Don't follow a voice.' I cannot tell you whether he wrote that before the bell answered."
		return "Nessa: A bell can call a name without telling us who spoke. Keep Tavin's note separate from what we wish it proves."
	if npc_name == "Porter Jory" and flags.has("tavin_valdris_resolved") and not flags.has("tavin_route_confirmed"):
		flags.append("tavin_route_confirmed")
		world.call("_record_quest_event", "The Road That Lies: Jory admitted the riders searched for a dispatch docket, not Tavin. He invented the abduction story to keep the families off the road.")
		world.call("_discover_codex_entry", "TAVIN — THE ROAD THAT LIES: At the Westreach toll ruin, Jory's story changed when Kael asked what the riders took. They had searched every case and left the people alone. They wanted a duplicate route docket. Jory lied about an abduction because he feared Mira's search would lead the riders to the families Tavin had helped across the ridge. The docket, not the boy, was being pursued.")
		if is_instance_valid(world.get("player")):
			world.get("player").call("grant_experience", 65, "The Road That Lies")
		world.call("show_message", "OPTIONAL STORY ADVANCED  ·  Jory saw Tavin cross toward Greyfen. Ask Lysa what the docket's watermarked fold means.")
		world.call("save_progress_silent")
		return "Jory: The Crown riders were not looking for a boy. They opened every case and asked for a second copy of a route docket. I told Mira he was taken because she was already on the road, asking names out loud. I thought if she turned back, the families Tavin helped could stay hidden. I guessed wrong about what she would do. He crossed toward Greyfen. I saw him choose the ridge when the road patrol came through."
	if npc_name == "Porter Jory" and flags.has("tavin_route_confirmed"):
		return "Jory: He went toward Greyfen under his own feet. I can say where I saw him; I cannot tell you what he chose after that."
	if npc_name == "Lysa" and flags.has("tavin_route_confirmed") and not flags.has("tavin_watermark_read"):
		flags.append("tavin_watermark_read")
		world.call("_record_quest_event", "A Fold in the Water began: Lysa recognized the duplicate docket's Greyfen watermark and explained that its marks record actions, not intent.")
		world.call("_discover_codex_entry", "TAVIN — A FOLD IN THE WATER: Lysa recognized a Greyfen archive watermark on Tavin's copied route docket. Its two marks were made at different times: a blue notch for an offered refuge and a black notch for a forced closure. One household can appear under both. The ledger records what people did to a route; it cannot prove what Tavin believed the marks meant.")
		_ensure_tavin_actor()
		world.call("show_message", "OPTIONAL STORY  ·  TAVIN FOUND  ·  Speak with him beside Greyfen's raised archive walk. The docket's meanings remain contested.")
		world.call("save_progress_silent")
		return "Lysa: This paper was folded through a Greyfen press. Tavin asked whether a blue notch meant someone had been sheltered. It can. The black notch meant the route was forcibly closed. A family may sit in both columns on different dates. I would not hand him the names until he learned that the ledger records an act, not what a person intended. He is nearby. Ask him what he thinks the marks say."
	if npc_name == "Tavin" and flags.has("tavin_watermark_read") and not flags.has("tavin_arc_complete"):
		flags.append("tavin_arc_complete")
		flags.append("tavin_route_docket_mixed")
		world.call("_record_quest_event", "A Fold in the Water: Tavin admitted that his private copy could expose the same families he meant to protect. He chose to keep the docket moving, but leave the names with their owners.")
		world.call("_discover_codex_entry", "TAVIN — TWO COLUMNS, NO VERDICT: Tavin left Valdris by choice to copy the route docket beyond the Crown's archive. He now knows that the marks are morally mixed: some refuge routes were later turned into closures. He chooses not to carry the family names in his own copy. He will keep moving the key and method, and ask each family before sharing a name. The bell's second tone remains unexplained.")
		if is_instance_valid(world.get("player")):
			world.get("player").call("grant_experience", 110, "A Fold in the Water")
			world.get("player").call("unlock_spell", "spell_unlocked_ashen_step")
		award_coins(35, "The Road That Wouldn't Keep Him")
		world.call("show_message", "STORY CHAPTER COMPLETE  ·  THE ROAD THAT WOULDN'T KEEP HIM  ·  Tavin chose his next road; Mira can hear what he decided when you return.")
		world.call("save_progress_silent")
		return "Tavin: I did leave. Three nights before the bell. I thought copying the docket would stop one archive from swallowing it. I did not understand that a copy can become another list. Blue means someone offered a refuge. Black means the route was closed. The same family can be in both. I'll carry the marks and the method, not the names, unless the people ask me to. Mira taught me to leave a false trail. She did not teach me what to do when the trail is true."
	if npc_name == "Tavin" and flags.has("tavin_arc_complete"):
		return "Tavin: I am not lost. I am deciding which road can carry the record without carrying the families into another list. That's slower than running. It is also the point."
	return ""

func _handle_tavin_ferry_story(npc_name: String, flags: Array) -> String:
	if not flags.has("tavin_arc_complete") or npc_name not in ["Captain Edrik", "Ferryman Corin", "Harbor Clerk Maraen"]:
		return ""
	if flags.has("tavin_ferry_resolved"):
		return _tavin_ferry_aftercare(npc_name, flags)
	if npc_name == "Captain Edrik":
		if not flags.has("tavin_ferry_started"):
			flags.append("tavin_ferry_started")
			world.call("_record_quest_event", "No Passenger List began: Edrik recalled Tavin repairing the ferry deck lock before an unlisted crossing.")
			world.call("_discover_codex_entry", "TAVIN — NO PASSENGER LIST: Captain Edrik remembers Tavin repairing the Gullwatch packet's deck lock, then asking the crew to delay departure. Two families boarded outside the passenger column. The manifest proves the crossing was altered, not who travelled. The crew's account establishes the risk they accepted; no passenger names are needed to preserve either fact.")
			world.call("show_message", "OPTIONAL STORY  ·  NO PASSENGER LIST  ·  Read the Gullwatch Ferry Manifest, hear Corin's crew account and Maraen's record comparison, then return to Edrik.")
			world.call("save_progress_silent")
			return "Edrik: Tavin spent the crossing fixing the deck lock. Then he asked me to hold the packet while two families boarded without names in the book. I was angry about the berth and proud of what he did. Neither feeling cancels the other. If we're going to keep the truth, hear the crew and read the manifest. Do not write down who those families were."
		var evidence_count := int(flags.has("tavin_ferry_manifest_read")) + int(flags.has("tavin_ferry_heard_corin")) + int(flags.has("tavin_ferry_heard_maraen"))
		if evidence_count < 3:
			return "Edrik: The crossing is not ready for a decision. Read the scratched passenger column and hear Corin and Maraen separately. Accounts recorded: %d/3." % evidence_count
		_open_tavin_ferry_choice()
		return "Edrik: The manifest, the crew and the clerk's copy agree about the alteration. None gives us the families' names. Which risk should Gullwatch accept?"
	if not flags.has("tavin_ferry_started"):
		return ""
	if npc_name == "Ferryman Corin":
		if not flags.has("tavin_ferry_heard_corin"):
			flags.append("tavin_ferry_heard_corin")
			world.call("_record_quest_event", "No Passenger List: Corin confirmed Tavin repaired the deck lock and delayed the ferry for two unlisted families.")
			world.call("_discover_codex_entry", "TAVIN — THE DECK LOCK: Corin remembers Tavin working the lock from the deck, where the crew could see him. Tavin asked the packet to wait for two families who did not want their passage entered in the Crown's book. The delay risked the crew's berth; it did not make their choice Tavin's to publish.")
			world.call("save_progress_silent")
			return "Corin: He did the repair in the open, not hiding below. Then he asked Edrik to wait. Two families came aboard without names. We knew the berth could be taken from us for it. They chose the crossing; Tavin did not choose their next road."
		return "Corin: The lock held. The berth may not have. Keep the crew's account; leave the passenger column blank."
	if npc_name == "Harbor Clerk Maraen":
		if not flags.has("tavin_ferry_heard_maraen"):
			flags.append("tavin_ferry_heard_maraen")
			world.call("_record_quest_event", "No Passenger List: Maraen compared the manifest's load marks with its erased passenger column and confirmed a clerk requested names afterward.")
			world.call("_discover_codex_entry", "TAVIN — THE CLERK'S COPY: Maraen compared the Gullwatch packet's load marks with its manifest. The cargo tally was altered after departure, while the passenger column stayed blank. A Crown clerk later asked for names the crew had never recorded. The mismatch proves an edit; it does not identify a passenger.")
			world.call("save_progress_silent")
			return "Maraen: The load marks were changed after the packet left. The passenger column was already blank, and a Crown clerk asked me to fill it later. I refused. A false cargo tally can get a ship through a gate, but it can cost the crew its license. Do not mistake proof of an edit for permission to name the passengers."
		return "Maraen: The changed load marks are proof enough of an edited record. No passenger name is required to show it."
	return ""

func interact_with_tavin_ferry_manifest() -> String:
	var flags: Array = world.get("world_flags")
	if flags.has("tavin_ferry_resolved"):
		if flags.has("tavin_ferry_sealed"):
			return "The manifest copy is sealed with Rook. The ferry keeps its berth under review; the passenger column remains blank. The Chronicle records the altered crossing without names."
		if flags.has("tavin_ferry_false_tally"):
			return "The false cargo tally got the families through without a passenger list. The packet's license is under review. No names were added to the manifest."
		return "The altered manifest is posted beside the clerk's request for names. The ferry draws scrutiny, but the passenger column remains blank by the families' choice."
	if not flags.has("tavin_ferry_started"):
		return "A slate-framed harbor board lists tide tables and grain shipments. One passenger column has been scratched away; no names can be read."
	if flags.has("tavin_ferry_manifest_read"):
		return "The load marks do not match the manifest's cargo tally. The passenger column is scratched blank. This comparison is already in the Chronicle; it proves an edit, not who travelled."
	flags.append("tavin_ferry_manifest_read")
	world.call("_record_quest_event", "No Passenger List: the packet's load marks contradicted its manifest while the passenger column remained blank.")
	world.call("_discover_codex_entry", "TAVIN — THE SCRATCHED COLUMN: The packet's deck marks do not match the cargo weight in its manifest. The passenger column was scratched blank before the Crown clerk requested names. The mismatch proves an altered record, not who travelled. The Chronicle preserves the contradiction without restoring the names.")
	world.call("save_progress_silent")
	return "The deck's load marks do not match the cargo tally. The passenger column was scratched blank before a Crown clerk asked for names. The alteration is evidence; the blank belongs to the people who crossed. This comparison is entered in the Chronicle."

func _open_tavin_ferry_choice() -> void:
	if bool(world.get("dialogue_choice_active")):
		return
	var options := [
		{"id":"tavin_ferry_sealed", "label":"Seal a verified duplicate with Rook. The crossing is protected; she keeps one copy."},
		{"id":"tavin_ferry_false_tally", "label":"Use a false cargo tally to cover the crossing. No names are listed; the crew risks its license."},
		{"id":"tavin_ferry_public_challenge", "label":"Expose the clerk's altered manifest in public. The ferry is secured, but the landing draws scrutiny."}
	]
	world.call("begin_dialogue_choice", "Maraen can prove the tally was altered, but no evidence identifies the passengers. Edrik will not let a record turn their choice into a list. Which risk should Gullwatch accept?", options)
	var layer := world.get_node_or_null("HUD/DialogueChoiceLayer")
	if layer == null:
		layer = world.get("dialogue_choice_layer")
	if layer == null or not is_instance_valid(layer):
		return
	var buttons := layer.get_node_or_null("ChoiceShade/ChoicePanel/ChoiceStack/ChoiceScroll/ChoiceButtons") as VBoxContainer
	if buttons == null:
		return
	for index in range(mini(buttons.get_child_count(), options.size())):
		var button := buttons.get_child(index) as Button
		if button != null:
			button.pressed.connect(_resolve_tavin_ferry_choice.bind(str(options[index]["id"])), CONNECT_DEFERRED)

func _resolve_tavin_ferry_choice(choice_id: String) -> void:
	if not is_instance_valid(world):
		return
	var flags: Array = world.get("world_flags")
	if flags.has("tavin_ferry_resolved") or not flags.has("tavin_ferry_started") or not flags.has("tavin_ferry_manifest_read") or not flags.has("tavin_ferry_heard_corin") or not flags.has("tavin_ferry_heard_maraen") or choice_id not in ["tavin_ferry_sealed", "tavin_ferry_false_tally", "tavin_ferry_public_challenge"]:
		return
	flags.append("tavin_ferry_resolved")
	flags.append(choice_id)
	var chronicle := ""
	var reaction := ""
	match choice_id:
		"tavin_ferry_sealed":
			chronicle = "TAVIN — NO PASSENGER LIST: Rook sealed a verified duplicate manifest so the altered crossing could be challenged without adding passenger names. She keeps custody of one copy, and Gullwatch grants the packet's berth under review. Edrik accepts the protection and the risk of a central record."
			reaction = "Rook seals the duplicate. The packet keeps its berth under review; she holds one copy. The passenger column stays blank."
		"tavin_ferry_false_tally":
			chronicle = "TAVIN — NO PASSENGER LIST: A false cargo tally covered the crossing without creating a passenger list. The packet's crew risks losing its license, and the altered record remains uncorrected in public. No one added the families' names."
			reaction = "The false tally gets the packet through without a passenger list. Its license is under review; the crew accepts that risk."
		"tavin_ferry_public_challenge":
			chronicle = "TAVIN — NO PASSENGER LIST: Gullwatch publicly challenged the clerk's altered manifest. The packet's passage is secured, but the landing now draws scrutiny. The corrected record proves the crossing without publishing passenger names."
			reaction = "The altered manifest is posted beside the clerk's request. The ferry is secured, but the landing draws scrutiny. No passenger names are published."
	world.call("_discover_codex_entry", chronicle)
	world.call("_record_quest_event", "No Passenger List resolved: " + choice_id.replace("tavin_ferry_", "") + ". Passenger names remain private.")
	if is_instance_valid(world.get("player")):
		world.get("player").call("grant_experience_once", 140, "tavin_ferry", "No Passenger List")
	award_coins(35, "No Passenger List")
	world.call("show_message", "OPTIONAL STORY COMPLETE  ·  NO PASSENGER LIST  ·  " + reaction)
	world.call("save_progress_silent")

func _tavin_ferry_aftercare(npc_name: String, flags: Array) -> String:
	var consequence := ""
	if flags.has("tavin_ferry_sealed"):
		consequence = "Rook keeps the verified duplicate; the packet's berth is under review. The names stay out of the copy."
	elif flags.has("tavin_ferry_false_tally"):
		consequence = "The false cargo tally kept the passenger column blank, but the crew's license is under review."
	else:
		consequence = "The altered manifest is public and the landing draws scrutiny. No passenger names were posted."
	match npc_name:
		"Captain Edrik":
			return "Edrik: The crossing is on the record now. " + consequence
		"Ferryman Corin":
			return "Corin: The packet made its crossing. " + consequence
		"Harbor Clerk Maraen":
			return "Maraen: The record shows the edit. " + consequence
	return ""

func _handle_tavin_name_in_hand_story(npc_name: String, flags: Array) -> String:
	var participants := ["Tavin", "Mira", "Magistrate Ysabet Rook", "Archive Keeper Linnet"]
	if npc_name not in participants:
		return ""
	var crownscar_open := bool(world.get("crownscar_unlocked")) or flags.has("crownscar_unlocked")
	var finale_ready := flags.has("tavin_arc_complete") and flags.has("tavin_warm_resolved") and crownscar_open
	if flags.has("tavin_name_hand_started") and not crownscar_open:
		return "Tavin: The Crownscar road has sealed again. We will not hold the final meeting until that gate opens."
	if not finale_ready:
		return ""
	if flags.has("tavin_name_hand_resolved"):
		return _tavin_name_hand_aftercare(npc_name, flags)
	if npc_name == "Tavin" and not flags.has("tavin_name_hand_started"):
		flags.append("tavin_name_hand_started")
		world.call("_record_quest_event", "The Name in His Hand began: Tavin sent word to Valdris and Gullwatch. The meeting can proceed only after the Greyfen, ferry and Warm Room accounts are together.")
		world.call("_discover_codex_entry", "TAVIN — THE NAME IN HIS HAND: Tavin sent two possible meeting places, the Valdris supper table and Gullwatch's harbor archive. He reached the other first, by his own route. The Greyfen watermarked docket, Gullwatch crossing and Crownscar Warm Room now give the account three different witnesses. Family names remain private unless each affected survivor chooses in person to share their own; a refusal leaves that name out.")
		world.call("save_progress_silent")
	var evidence_count := _tavin_name_hand_evidence_count(flags)
	if npc_name == "Tavin":
		if evidence_count < 3:
			return "Tavin: I reached the other meeting place first. I need the Greyfen docket, the Gullwatch crossing and the Warm Room account beside one another before I ask where the verified method should live. Evidence: %d/3." % evidence_count
		_open_tavin_name_hand_choice()
		return "Tavin: The marks sheltered some people and exposed others later. I wanted the record to prove Mira wrong about every risk. I was wrong to make that the test. Choose where the method goes; each survivor decides in person whether their own name is shared. A refusal stays a refusal."
	if evidence_count < 3:
		return "The final account is not ready yet. Tavin needs the Greyfen docket, the Gullwatch crossing and the Warm Room decision together. No family names belong on a public page."
	match npc_name:
		"Mira":
			return "Mira: I called his choices mistakes before asking what he wanted. I can still be afraid; I cannot turn that fear into permission to decide for him or for the families."
		"Magistrate Ysabet Rook":
			return "Rook: I can keep a harbor copy of the verified method. If a survivor does not come in person and ask for their name to be appended, it stays private. No proxy and no silence counts as consent."
		"Archive Keeper Linnet":
			return "Linnet: The harbor copy can record what the Crown did without recording who survived it. Anyone who wants their own name added must choose that in person; an explicit no is final."
	return ""

func _tavin_name_hand_evidence_count(flags: Array) -> int:
	return int(flags.has("tavin_watermark_read")) + int(flags.has("tavin_ferry_resolved")) + int(flags.has("tavin_warm_resolved"))

func _open_tavin_name_hand_choice() -> void:
	if bool(world.get("dialogue_choice_active")):
		return
	var options := [
		{"id":"tavin_name_hand_family", "label":"Family-held copies: keep names with their families; share only the verified method."},
		{"id":"tavin_name_hand_harbor", "label":"Harbor copy: Rook keeps the method; survivors may choose in person whether their own name is appended. Refusal keeps it private."},
		{"id":"tavin_name_hand_routes", "label":"Route-distributed: each family holds its own page; no office keeps the complete list."}
	]
	world.call("begin_dialogue_choice", "The record can preserve the method without naming survivors. No choice overrides a survivor's explicit refusal; no roster is restored from the docket. Where should the verified account live?", options)
	var layer := world.get_node_or_null("HUD/DialogueChoiceLayer")
	if layer == null:
		layer = world.get("dialogue_choice_layer")
	if layer == null or not is_instance_valid(layer):
		return
	var buttons := layer.get_node_or_null("ChoiceShade/ChoicePanel/ChoiceStack/ChoiceScroll/ChoiceButtons") as VBoxContainer
	if buttons == null:
		return
	for index in range(mini(buttons.get_child_count(), options.size())):
		var button := buttons.get_child(index) as Button
		if button != null:
			button.pressed.connect(_resolve_tavin_name_hand_choice.bind(str(options[index]["id"])), CONNECT_DEFERRED)

func _resolve_tavin_name_hand_choice(choice_id: String) -> void:
	if not is_instance_valid(world):
		return
	var flags: Array = world.get("world_flags")
	var crownscar_open := bool(world.get("crownscar_unlocked")) or flags.has("crownscar_unlocked")
	if flags.has("tavin_name_hand_resolved") or not flags.has("tavin_name_hand_started") or not flags.has("tavin_arc_complete") or not flags.has("tavin_warm_resolved") or not crownscar_open or _tavin_name_hand_evidence_count(flags) < 3 or choice_id not in ["tavin_name_hand_family", "tavin_name_hand_harbor", "tavin_name_hand_routes"]:
		return
	flags.append("tavin_name_hand_resolved")
	flags.append(choice_id)
	var chronicle := ""
	var consequence := ""
	match choice_id:
		"tavin_name_hand_family":
			chronicle = "TAVIN — THE NAME IN HIS HAND: The verified account's method stays public, while each family keeps its own names and copies. Tavin carries no roster. The harbor record describes the Crown's mixed use of refuge and closure marks without identifying survivors; any false public history may take longer to correct."
			consequence = "The families keep their own copies and names. The verified method is recorded without a survivor roster."
		"tavin_name_hand_harbor":
			chronicle = "TAVIN — THE NAME IN HIS HAND: Rook keeps a harbor copy of the verified method. Survivors may appear in person and choose whether their own name is appended; no proxy, silence or general agreement counts as consent. An explicit refusal keeps the name private. The harbor accepts the ongoing work of protecting the record."
			consequence = "Rook keeps the verified method in the harbor archive. Each survivor decides in person about their own name; refusal keeps it private."
		"tavin_name_hand_routes":
			chronicle = "TAVIN — THE NAME IN HIS HAND: The route network carries distributed copies, with each family holding its own page. No central office keeps the complete list. Names remain private unless their own survivor chooses otherwise; the record will travel slowly and be harder to audit."
			consequence = "The route network distributes separate pages to the families. No office holds the complete record or a survivor roster."
	world.call("_discover_codex_entry", chronicle)
	world.call("_record_quest_event", "The Name in His Hand resolved: " + choice_id.replace("tavin_name_hand_", "") + ". Affected survivors keep control of their own names; explicit refusals remain private.")
	if is_instance_valid(world.get("player")):
		world.get("player").call("grant_experience_once", 180, "tavin_name_in_hand", "The Name in His Hand")
	award_coins(50, "The Name in His Hand")
	world.call("show_message", "OPTIONAL STORY COMPLETE  ·  THE NAME IN HIS HAND  ·  " + consequence)
	world.call("save_progress_silent")

func _tavin_name_hand_aftercare(npc_name: String, flags: Array) -> String:
	var choice := ""
	if flags.has("tavin_name_hand_family"):
		choice = "The families keep their own names and copies; the method is recorded without a roster."
	elif flags.has("tavin_name_hand_harbor"):
		choice = "Rook keeps the method. Survivors choose in person whether their own names are appended; refusal keeps them private."
	else:
		choice = "The routes carry separate family pages; no central office holds the complete list."
	match npc_name:
		"Tavin":
			return "Tavin: I wanted the record to prove my sister wrong. It cannot do that. It can show what happened without making the families pay for my certainty. " + choice
		"Mira":
			return "Mira: I still want to ask whether he is safe. I asked what he wanted instead. " + choice
		"Magistrate Ysabet Rook":
			return "Rook: I will keep the method and leave every name to its owner. " + choice
		"Archive Keeper Linnet":
			return "Linnet: The archive records the method, not a roster. A no stays out of the book. " + choice
	return ""

func _ensure_tavin_road_actor() -> void:
	if not is_instance_valid(world) or world.get_node_or_null("Porter Jory") != null:
		return
	world.call("_make_npc", "Porter Jory", Vector3(-231.0, 0.0, -2.0), Color(0.43, 0.36, 0.29), "Jory: I used to count cases at the toll ruin. I do not count people anymore.")
	var actor := world.get_node_or_null("Porter Jory")
	if actor != null:
		var marker := Label3D.new()
		marker.name = "TavinRouteMarker"
		marker.text = "ROUTE WITNESS"
		marker.position = Vector3(0.0, 3.05, 0.0)
		marker.font_size = 22
		marker.outline_size = 5
		marker.modulate = Color(0.82, 0.69, 0.46)
		actor.add_child(marker)

func _ensure_tavin_actor() -> void:
	if not is_instance_valid(world):
		return
	var actor := world.get_node_or_null("Tavin")
	if actor == null:
		world.call("_make_npc", "Tavin", Vector3(-126.0, 0.0, 14.0), Color(0.36, 0.39, 0.31), "Tavin: I am not lost. I'm checking who a record puts at risk.")
		actor = world.get_node_or_null("Tavin")
	if actor == null:
		return
	if not actor.has_meta("tavin_model_attached"):
		actor.set_meta("tavin_model_attached", true)
		var generic_rig := actor.get_node_or_null("CharacterModel") as Node3D
		if is_instance_valid(generic_rig):
			generic_rig.visible = false
		var model_scene := load("res://characters/tavin_route_runner.glb") as PackedScene
		if model_scene != null:
			var model := model_scene.instantiate() as Node3D
			if model != null:
				model.name = "TavinRouteRunnerModel"
				model.scale = Vector3.ONE * 0.92
				actor.add_child(model)
				var anim := model.find_child("AnimationPlayer", true, false) as AnimationPlayer
				if anim != null and anim.has_animation("idle"):
					anim.play("idle")
				var marker := Label3D.new()
				marker.name = "TavinStoryMarker"
				marker.text = "TAVIN  ·  ROUTE-RUNNER"
				marker.position = Vector3(0.0, 3.25, 0.0)
				marker.font_size = 20
				marker.outline_size = 5
				marker.modulate = Color(0.83, 0.73, 0.52)
				actor.add_child(marker)
	var flags: Array = world.get("world_flags")
	if flags.has("tavin_arc_complete") and (bool(world.get("crownscar_unlocked")) or flags.has("crownscar_unlocked")):
		var target := Vector3(462.0, float(world.call("_terrain_height", 462.0, -34.0)), -34.0)
		if actor.position.distance_to(target) > 2.0:
			actor.position = target
			world.get("npc_home_positions")["Tavin"] = target
			world.get("npc_wander_targets")["Tavin"] = target
		actor.set_meta("tavin_crownscar_placed", true)

func _open_tavin_warm_choice() -> void:
	if bool(world.get("dialogue_choice_active")):
		return
	var options := [
		{"id":"tavin_warm_distributed", "label":"Split the method across the residents. No complete copy can be seized; later proof may be harder."},
		{"id":"tavin_warm_key_rota", "label":"Keep one verified copy under a residents' key rota. Easier to defend and verify; a raid could still take it."},
		{"id":"tavin_warm_public_method", "label":"Post the method without names. The Crown cannot deny the pattern, but the refuge may become a target."}
	]
	world.call("begin_dialogue_choice", "Aster wants no single archive; Halden fears a public trail; Marden wants a key the residents can actually control. Tavin will carry no name without its owner's consent. Which risk should the refuge accept?", options)
	var layer := world.get_node_or_null("HUD/DialogueChoiceLayer")
	if layer == null:
		layer = world.get("dialogue_choice_layer")
	if layer == null or not is_instance_valid(layer):
		return
	var buttons := layer.get_node_or_null("ChoiceShade/ChoicePanel/ChoiceStack/ChoiceScroll/ChoiceButtons") as VBoxContainer
	if buttons == null:
		return
	for index in range(mini(buttons.get_child_count(), options.size())):
		var button := buttons.get_child(index) as Button
		if button != null:
			button.pressed.connect(_resolve_tavin_warm_choice.bind(str(options[index]["id"])), CONNECT_DEFERRED)

func _resolve_tavin_warm_choice(choice_id: String) -> void:
	if not is_instance_valid(world):
		return
	var flags: Array = world.get("world_flags")
	if flags.has("tavin_warm_resolved"):
		return
	flags.append("warm_room_resolved")
	var chronicle := ""
	var reaction := ""
	match choice_id:
		"tavin_warm_distributed":
			flags.append("tavin_warm_resolved")
			flags.append("tavin_warm_distributed")
			chronicle = "TAVIN — THE WARM ROOM'S BROKEN COPY: The residents split the docket's method into separate pieces. No keeper holds a complete account, and the families' names stay with them. This makes one seizure less useful, but also makes later verification difficult. The route remains open to residents who carry their own part."
			reaction = "The residents divide the method into pieces and each chooses who may read their part. No one holds the whole route. Aster warns that the Crown can now call the record incomplete; Tavin accepts that proof will take longer."
		"tavin_warm_key_rota":
			flags.append("tavin_warm_resolved")
			flags.append("tavin_warm_key_rota")
			chronicle = "TAVIN — THE WARM ROOM'S SHARED KEY: The residents keep one verified copy of the route method, without family names, under a rotating key held by the room's users. It is easier to compare and defend than scattered fragments, but a raid could still take the complete record. Marden does not keep the only key."
			reaction = "The residents make a key rota and put a second copy of the route method beside the hearth. Marden is on the rota, not above it. Halden volunteers to stand watch only when asked. The complete account remains vulnerable to a raid."
		"tavin_warm_public_method":
			flags.append("tavin_warm_resolved")
			flags.append("tavin_warm_public_method")
			chronicle = "TAVIN — THE WARM ROOM'S OPEN METHOD: The residents publish how the Crown converted refuge routes into closures, but omit every family name. They make denial harder and accept that the refuge may attract attention. The decision cannot restore the names the Crown already erased, and it does not give anyone permission to add them."
			reaction = "Aster writes the method without a name. The residents post it beyond the Warm Room's door, where the Crown's clerks can read it too. Halden leaves the room's inside bolt on the table. The refuge may be watched now; the families have not been named."
		_:
			return
	world.call("_discover_codex_entry", chronicle)
	world.call("_record_quest_event", "A Room with Two Keys resolved: " + choice_id.replace("tavin_warm_", "") + ". Family names were kept private.")
	if is_instance_valid(world.get("player")):
		world.get("player").call("grant_experience", 175, "A Room with Two Keys")
		world.get("player").call("unlock_archetype", "Rune Knight", "The Warm Room's inside ward becomes a discipline of protection and choice.")
	award_coins(40, "A Room with Two Keys")
	world.call("unlock_achievement", "marden_heard")
	world.call("show_message", "TAVIN'S STORY  ·  A ROOM WITH TWO KEYS  ·  " + reaction)
	world.call("save_progress_silent")

func _tavin_warm_aftercare(npc_name: String, flags: Array) -> String:
	if npc_name == "Tavin":
		if flags.has("tavin_warm_distributed"):
			return "Tavin: I carry the key to the method, not the pages that name anyone. Each resident knows their piece. We may have to prove it slowly, piece by piece."
		if flags.has("tavin_warm_key_rota"):
			return "Tavin: The copy is whole, the names are not in it, and no one person keeps the key. A rota cannot stop a raid. It can make the door answer to the people inside first."
		return "Tavin: The method is public; the names are not. The Crown may come to this room now. The residents know that, and they chose to let the record be seen."
	if npc_name == "Mira":
		if not flags.has("tavin_warm_mira_told"):
			flags.append("tavin_warm_mira_told")
			world.call("_record_quest_event", "Mira learned that the Warm Room residents chose how the route method would be carried; no family names were shared without consent.")
			world.call("save_progress_silent")
		if flags.has("tavin_warm_public_method"):
			return "Mira: He let the method be read, but kept the names out of it. I am afraid the Crown will find the room. I will not tell him that fear means he chose wrong."
		if flags.has("tavin_warm_key_rota"):
			return "Mira: A shared key is still a key someone can take. But at least the people inside decided who carries it. That matters."
		return "Mira: I do not know how many hands a record needs before it is safe. The residents chose to hold its pieces themselves. Tavin listened."
	if npc_name == "Marden Vale":
		if flags.has("tavin_warm_public_method"):
			return "Marden: The method is outside now, without the names. I have moved the lamps to the back windows. No one waits for me to decide whether they leave."
		if flags.has("tavin_warm_key_rota"):
			return "Marden: The key rota includes me, but I do not keep the only copy. We put the spare where the residents chose. I still want to check the latch every hour. I ask first now."
		return "Marden: No one can take the whole method from this room. We will have to trust one another to remember how the pieces fit. I am learning not to call that disorder."
	if npc_name == "Aster Vey":
		if flags.has("tavin_warm_public_method"):
			return "Aster: A public method can be argued with. A public list can be used. We released only the first. I will watch what the clerks do with the distinction."
		if flags.has("tavin_warm_key_rota"):
			return "Aster: One copy can be checked against itself only so far. The rota gives the residents custody, not invulnerability."
		return "Aster: The fragments are less elegant than an archive. They are also harder for a single hand to erase."
	if npc_name == "Brother Halden":
		if flags.has("tavin_warm_public_method"):
			return "Halden: I watch the road because the residents asked. If nobody asks tomorrow, I will put the spear away. A guard should not become another lock."
		if flags.has("tavin_warm_key_rota"):
			return "Halden: The spare key is inside now. I was paid to guard the other side of that door once. I won't do it again without being asked."
		return "Halden: There is no single key to guard. I can listen for trouble, if the residents want me to."
	return ""

func _current_region() -> String:
	if not is_instance_valid(world.player):
		return "Unknown"
	var p: Vector3 = world.player.global_position
	if current_interior != "":
		p = return_position
	if world.get("crownscar_unlocked") and p.x > 375.0 and p.z < 30.0 and p.z > -145.0:
		return "Crownscar / Ashen Reach"
	if p.x > 100.0 and p.x < 250.0 and p.z < -400.0:
		return "Vesper Strand / Saltglass Coast"
	if p.z < -190: return "High Crown / Frostspine"
	if p.x < -245: return "Westreach / Broken Coast"
	if p.x > 245: return "Sunmere / Farmlands"
	if p.z > 190: return "Southwatch / Salt Coast"
	if p.x < -48: return "Greyfen / Drowned Marsh"
	if p.x > 48: return "Cinderwatch / Iron March"
	if p.z < -60: return "Blackpine / Northern Wilds"
	return "Valdris / Ashen Vale"

func _regional_ground_height(x: float, z: float) -> float:
	if x > 400.0 and x < 550.0 and z < 30.0 and z > -145.0:
		return 1.38
	if x > 100.0 and x < 250.0 and z < -400.0:
		return 0.06
	return float(world.call("_streamed_terrain_height", x, z))

func _return_ground_height(x: float, z: float) -> float:
	# The analytic terrain estimate can differ slightly from the triangulated
	# walk mesh on steep settlement slopes. Sample the actual collision surface
	# for door returns so the player does not snap down or appear to hover.
	var fallback := _regional_ground_height(x, z)
	if not is_instance_valid(world):
		return fallback
	var space: PhysicsDirectSpaceState3D = world.get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(Vector3(x, 100.0, z), Vector3(x, -100.0, z))
	query.collision_mask = 1
	if is_instance_valid(world.player):
		query.exclude = [world.player.get_rid()]
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return fallback
	return float((hit.position as Vector3).y)

func _refresh_warm_room_choice_board(flags: Array) -> void:
	# The residents' record policy changes the refuge itself. Build this display
	# from saved choice flags so Continue restores the decision without
	# persisting generated geometry or risking duplicate boards.
	var choice_id := ""
	if flags.has("tavin_warm_distributed"):
		choice_id = "distributed"
	elif flags.has("tavin_warm_key_rota"):
		choice_id = "key_rota"
	elif flags.has("tavin_warm_public_method"):
		choice_id = "public_method"
	if choice_id.is_empty():
		return
	if is_instance_valid(warm_room_choice_board):
		if str(warm_room_choice_board.get_meta("choice_id", "")) == choice_id:
			return
		# This generated notice has no children with external references. Free it
		# before rebuilding so the replacement keeps its stable node name and a
		# one-frame duplicate is never left in the scene during save restoration.
		warm_room_choice_board.free()
		warm_room_choice_board = null
	var board := Node3D.new()
	board.name = "WarmRoomChoiceBoard"
	board.set_meta("choice_id", choice_id)
	board.position = Vector3(466.0, _regional_ground_height(466.0, -34.0), -34.0)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.19, 0.13, 0.085)
	wood.roughness = 0.94
	var frame := MeshInstance3D.new()
	frame.name = "ResidentNoticeFrame"
	var frame_mesh := BoxMesh.new()
	frame_mesh.size = Vector3(1.75, 1.30, 0.13)
	frame.mesh = frame_mesh
	frame.position = Vector3(0.0, 1.48, 0.0)
	frame.material_override = wood
	board.add_child(frame)
	var face := MeshInstance3D.new()
	face.name = "ResidentNoticeFace"
	var face_mesh := BoxMesh.new()
	face_mesh.size = Vector3(1.56, 1.12, 0.035)
	face.mesh = face_mesh
	face.position = Vector3(0.0, 1.48, -0.09)
	var paper := StandardMaterial3D.new()
	paper.albedo_color = Color(0.72, 0.64, 0.48)
	paper.roughness = 1.0
	face.material_override = paper
	board.add_child(face)
	var post_mesh := BoxMesh.new()
	post_mesh.size = Vector3(0.11, 1.62, 0.12)
	for side in [-1.0, 1.0]:
		var post := MeshInstance3D.new()
		post.name = "NoticePostLeft" if side < 0.0 else "NoticePostRight"
		post.mesh = post_mesh
		post.position = Vector3(side * 0.67, 0.82, 0.0)
		post.material_override = wood
		board.add_child(post)
	var message := Label3D.new()
	message.name = "ResidentNoticeText"
	message.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	message.font_size = 22
	message.outline_size = 3
	message.modulate = Color(0.12, 0.105, 0.075)
	message.position = Vector3(0.0, 1.48, -0.12)
	match choice_id:
		"distributed":
			message.text = "THE METHOD\nHELD IN THREE HANDS\nNO FAMILY NAMES"
		"key_rota":
			message.text = "RESIDENTS' KEY ROTA\nTHE ROOM KEEPS ITS COPY\nNO SINGLE KEEPER"
		"public_method":
			message.text = "THE METHOD IS OPEN\nNAMES STAY WITH FAMILIES\nREAD, THEN ASK"
	board.add_child(message)
	add_child(board)
	warm_room_choice_board = board

func _refresh_tavin_ferry_dressing(flags: Array) -> void:
	var harbor := get_node_or_null("GullwatchCityDistrict")
	if harbor == null:
		return
	var outcome_id := ""
	for candidate in ["tavin_ferry_sealed", "tavin_ferry_false_tally", "tavin_ferry_public_challenge"]:
		if flags.has(candidate):
			outcome_id = candidate
			break
	if outcome_id == _tavin_ferry_dressing_outcome:
		return
	if outcome_id.is_empty():
		if harbor.has_method("clear_tavin_ferry_outcome"):
			harbor.call("clear_tavin_ferry_outcome")
		_tavin_ferry_dressing_outcome = ""
		return
	if not harbor.has_method("set_tavin_ferry_outcome"):
		push_error("Gullwatch's ferry outcome dressing handler is unavailable.")
		return
	if not bool(harbor.call("set_tavin_ferry_outcome", outcome_id)):
		push_error("Could not restore the saved Tavin ferry outcome dressing: " + outcome_id)
		return
	_tavin_ferry_dressing_outcome = outcome_id

func reset_tavin_story_state() -> void:
	if is_instance_valid(warm_room_choice_board):
		warm_room_choice_board.free()
		warm_room_choice_board = null
	_tavin_ferry_dressing_outcome = ""
	var harbor := get_node_or_null("GullwatchCityDistrict")
	if harbor != null and harbor.has_method("clear_tavin_ferry_outcome"):
		harbor.call("clear_tavin_ferry_outcome")
	var tavin := world.get_node_or_null("Tavin") as Area3D
	if is_instance_valid(tavin):
		var reset_position := Vector3(-126.0, float(world.call("_terrain_height", -126.0, 14.0)), 14.0)
		tavin.position = reset_position
		if world.has_method("get"):
			if world.get("npc_home_positions") is Dictionary:
				world.get("npc_home_positions")["Tavin"] = reset_position
			if world.get("npc_wander_targets") is Dictionary:
				world.get("npc_wander_targets")["Tavin"] = reset_position

func _process(delta: float) -> void:
	shop_cooldown = maxf(0.0, shop_cooldown - delta)
	mount_cooldown = maxf(0.0, mount_cooldown - delta)
	# The player action poll suppresses a room interaction at this marked point;
	# handle the same semantic action here so keyboard E and controller X both
	# complete the exit even when GUI focus consumes unhandled input.
	if current_interior != "" and interior_exit_nearby and not get_tree().paused and Input.is_action_just_pressed("interact"):
		_leave_interior()
	if is_instance_valid(world):
		var tavin_flags: Array = world.get("world_flags")
		_refresh_warm_room_choice_board(tavin_flags)
		_refresh_tavin_ferry_dressing(tavin_flags)
		if tavin_flags.has("tavin_valdris_resolved") and not tavin_flags.has("tavin_route_confirmed"):
			_ensure_tavin_road_actor()
		if tavin_flags.has("tavin_watermark_read"):
			_ensure_tavin_actor()
	if world.world_flags.has("wind_mount_unlocked"):
		_build_wind_mount()
		wind_mount_node.visible = true
	if is_instance_valid(mount_node):
		horse_anim_clock += delta
		var horse_speed := 0.0
		if mounted and is_instance_valid(world.player):
			if mounted_node == wind_mount_node:
				wind_mount_node.global_position = world.player.global_position
				wind_mount_node.rotation.y = world.player.rotation.y
			else:
				horse_speed = Vector2(world.player.velocity.x, world.player.velocity.z).length()
				mount_node.global_position = Vector3(
					world.player.global_position.x,
					_regional_ground_height(world.player.global_position.x, world.player.global_position.z),
					world.player.global_position.z
				)
				mount_node.rotation.y = world.player.rotation.y
		var gait_rate := 2.8 + horse_speed * 0.72
		var gait_strength := clampf(horse_speed / 7.0, 0.0, 1.0)
		for i in range(horse_leg_pivots.size()):
			var phase_offset := 0.0
			if i == 1 or i == 2:
				phase_offset = PI
			if i == 3:
				phase_offset = PI * 0.5
			var gait := sin(horse_anim_clock * gait_rate + phase_offset)
			var lift := maxf(0.0, cos(horse_anim_clock * gait_rate + phase_offset))
			horse_leg_pivots[i].rotation.x = gait * (0.06 + gait_strength * 0.48)
			horse_leg_pivots[i].position.y = 0.86 + lift * gait_strength * 0.10
		if is_instance_valid(horse_head_pivot):
			horse_head_pivot.rotation.x = sin(horse_anim_clock * 2.0) * (0.025 + gait_strength * 0.035)
		if is_instance_valid(horse_tail_pivot):
			horse_tail_pivot.rotation.x = -0.28 + sin(horse_anim_clock * 2.7) * 0.12
			horse_tail_pivot.rotation.z = sin(horse_anim_clock * 1.8) * 0.08
		var ground_y := _regional_ground_height(mount_node.position.x, mount_node.position.z)
		mount_node.position.y = ground_y + sin(horse_anim_clock * gait_rate * 2.0) * gait_strength * 0.025
	if is_instance_valid(mount_label):
		var near_horse := is_instance_valid(world.player) and Vector2(
			world.player.global_position.x - mount_node.global_position.x,
			world.player.global_position.z - mount_node.global_position.z
		).length() <= 5.0
		mount_label.visible = near_horse and not mounted and current_interior == ""
	if is_instance_valid(wind_mount_label) and is_instance_valid(wind_mount_node):
		var near_galestrider := is_instance_valid(world.player) and Vector2(
			world.player.global_position.x - wind_mount_node.global_position.x,
			world.player.global_position.z - wind_mount_node.global_position.z
		).length() <= 5.0
		wind_mount_label.visible = wind_mount_node.visible and near_galestrider and not mounted and current_interior == ""
	if is_instance_valid(minimap):
		minimap.queue_redraw()
	if is_instance_valid(map_label) and map_layer.visible:
		map_label.text = "THE ASHEN CROWN  /  REGIONAL CHART\n" + _map_text()
		var art := map_panel.find_child("IllustratedRegionalMap", true, false) as RegionalMapArt
		if art != null:
			art.visited = visited_regions
			art.current_region = _current_region()
			art.crownscar_open = world.get("crownscar_unlocked")
			art.vesper_open = world.get("world_flags").has("vesper_route_open")
			art.queue_redraw()
	for animal in wildlife_actors:
		if not is_instance_valid(animal):
			continue
		var origin: Vector3 = animal.get_meta("wander_origin")
		var phase := float(animal.get_meta("wander_phase")) + delta * 0.22
		animal.set_meta("wander_phase", phase)
		var target := origin + Vector3(sin(phase) * 3.2, 0, cos(phase * 0.73) * 2.8)
		if is_instance_valid(world.player) and animal.global_position.distance_to(world.player.global_position) < 10.0:
			var flee: Vector3 = (animal.global_position - world.player.global_position).normalized()
			target = animal.global_position + Vector3(flee.x,0,flee.z) * 9.0
		animal.position = animal.position.lerp(Vector3(target.x, _regional_ground_height(target.x,target.z), target.z), minf(1.0,delta*0.7))
		var target_local := Vector3(target.x, animal.position.y, target.z)
		_face_actor_toward_target(animal, animal.get_parent_node_3d().to_global(target_local))
	if is_instance_valid(world.player):
		var region := _current_region()
		if not visited_regions.has(region):
			visited_regions[region] = true
			world.call("show_message", "Discovered: " + region)
			if visited_regions.size() >= 10:
				world.call("unlock_achievement", "all_regions")

func _face_actor_toward_target(actor: Node3D, target_global: Vector3) -> void:
	if actor.global_position.distance_squared_to(target_global) <= 0.0001:
		return
	actor.look_at(target_global)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and current_interior != "" and interior_exit_nearby:
		_leave_interior()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("interact") and current_interior == "" and not map_layer.visible:
		_try_shop()
	if event.is_action_pressed("mount") and not map_layer.visible and mount_cooldown <= 0.0:
		_toggle_mount()
		get_viewport().set_input_as_handled()

func toggle_world_map_from_input() -> void:
	if current_interior != "" or not is_instance_valid(map_layer):
		return
	if get_tree().paused and not map_layer.visible:
		return
	map_layer.visible = not map_layer.visible
	get_tree().paused = map_layer.visible
	if map_layer.visible:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		world.call("_show_tutorial", "regional_chart", "READING THE REGIONAL CHART", "Your chart marks known roads, settlements, and current objectives. Most of the island is open from the beginning; Crownscar's ash road remains sealed until the regional testimonies give it way. The compass remains available while you travel.")

func _try_shop() -> void:
	if shop_cooldown > 0.0 or mounted or not is_instance_valid(world.player):
		return
	var pos: Vector3 = world.player.global_position
	var shops := [
		{"name":"Valdris Apothecary","pos":Vector3(35,0,-23)},
		{"name":"Greyfen Herbalist","pos":Vector3(-151,0,8)},
		{"name":"Cinderwatch Smith","pos":Vector3(165,0,28)},
		{"name":"Sunmere Provisioner","pos":Vector3(300,0,-40)}
	]
	for shop in shops:
		if Vector2(pos.x - shop.pos.x, pos.z - shop.pos.z).length() < 5.0:
			currency = int(currency)
			var player = world.player
			if int(player.health_potions) >= 9:
				world.call("show_message", "Your health-potion pouch is full.")
			elif currency >= 18:
				currency -= 18
				player.health_potions = clampi(int(player.health_potions) + 1, 0, 9)
				_update_coin_label()
				world.call("show_message", "Purchased a health draught for 18 coin. Purse: " + str(currency))
				world.call("save_progress_silent")
			else:
				world.call("show_message", "The merchant refuses credit. You have " + str(currency) + " coin.")
			shop_cooldown = 1.0
			return

func save_to_config(config: ConfigFile) -> void:
	if current_interior == "" and is_instance_valid(world.player):
		return_position = world.player.global_position
	config.set_value("v41", "currency", currency)
	config.set_value("v41", "resume_position", return_position)
	config.set_value("v41", "visited_regions", visited_regions)
	config.set_value("v41", "met_npcs", met_npcs)
	config.set_value("v41", "faction_reputation", faction_reputation)

func load_from_config(config: ConfigFile) -> void:
	currency = clampi(int(config.get_value("v41", "currency", config.get_value("v40", "currency", 85))), 0, 999999)
	_update_coin_label()
	return_position = config.get_value("v41", "resume_position", config.get_value("v40", "resume_position", Vector3.ZERO))
	var saved_visits = config.get_value("v41", "visited_regions", config.get_value("v40", "visited_regions", {}))
	if saved_visits is Dictionary:
		visited_regions = saved_visits
	var saved_meetings = config.get_value("v41", "met_npcs", config.get_value("v40", "met_npcs", {}))
	if saved_meetings is Dictionary:
		met_npcs = saved_meetings
	var saved_factions = config.get_value("v41", "faction_reputation", config.get_value("v40", "faction_reputation", {}))
	if saved_factions is Dictionary:
		for faction in faction_reputation.keys():
			faction_reputation[faction] = int(saved_factions.get(faction, 0))

func get_resume_position() -> Vector3:
	return return_position

func _exit_tree() -> void:
	if map_layer != null and is_instance_valid(map_layer):
		map_layer.queue_free()
