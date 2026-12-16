extends Node3D

var world: Node3D
var map_layer: CanvasLayer
var map_panel: PanelContainer
var map_label: Label
var minimap: Control
var current_interior := ""
var return_position := Vector3.ZERO
var return_rotation := 0.0
var currency := 85
var shop_cooldown := 0.0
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
    "Sunmere / Farmlands", "Southwatch / Salt Coast"
]
var region_points := [
    Vector2(0, 0), Vector2(-82, 0), Vector2(82, 5), Vector2(-18, -85),
    Vector2(15, -255), Vector2(-285, -25), Vector2(280, -45), Vector2(40, 245)
]


class RegionalMapArt extends Control:
    var visited: Dictionary = {}
    var current_region := "Valdris"
    var route_points := [Vector2(430, 128), Vector2(326, 118), Vector2(535, 135), Vector2(412, 64), Vector2(435, 18), Vector2(180, 116), Vector2(690, 105), Vector2(460, 220)]
    var names := ["VALDRIS", "GREYFEN", "CINDERWATCH", "BLACKPINE", "FROSTSPINE", "WESTREACH", "SUNMERE", "SOUTHWATCH"]
    var region_keys := ["Valdris / Ashen Vale", "Greyfen / Drowned Marsh", "Cinderwatch / Iron March", "Blackpine / Northern Wilds", "The High Crown / Frostspine", "Westreach / Broken Coast", "Sunmere / Farmlands", "Southwatch / Salt Coast"]

    func _draw() -> void:
        var paper := Color(0.16, 0.18, 0.16, 1.0)
        draw_rect(Rect2(Vector2.ZERO, size), Color(0.035, 0.045, 0.045, 1.0), true)
        draw_rect(Rect2(Vector2(8, 8), size - Vector2(16, 16)), Color(0.40, 0.34, 0.24, 0.45), false, 1.0)
        var island := PackedVector2Array([Vector2(390, 8), Vector2(470, 24), Vector2(515, 55), Vector2(600, 62), Vector2(735, 105), Vector2(760, 142), Vector2(680, 178), Vector2(590, 198), Vector2(515, 240), Vector2(420, 228), Vector2(355, 195), Vector2(270, 190), Vector2(190, 155), Vector2(125, 130), Vector2(155, 92), Vector2(250, 65), Vector2(310, 38)])
        draw_colored_polygon(island, paper)
        for i in range(1, route_points.size()):
            draw_line(route_points[0], route_points[i], Color(0.73, 0.57, 0.34, 0.78), 2.0, true)
        var font := ThemeDB.fallback_font
        for i in range(route_points.size()):
            var point: Vector2 = route_points[i]
            var known := visited.has(region_keys[i]) or i == 0
            var is_current: bool = current_region == region_keys[i] or current_region == names[i]
            var node_color := Color(0.98, 0.91, 0.66) if is_current else (Color(0.92, 0.78, 0.49) if known else Color(0.43, 0.45, 0.41))
            draw_circle(point, 6.0 if known else 4.0, node_color)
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
        for i in range(owner_system.region_points.size()):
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
    _build_map_ui()
    _build_minimap()
    set_process(true)
    set_process_unhandled_input(true)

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
    _waterway([Vector3(-170,0,-170), Vector3(-145,0,-120), Vector3(-130,0,-70), Vector3(-105,0,-25), Vector3(-80,0,35)], 7.0)
    _waterway([Vector3(150,0,-190), Vector3(135,0,-140), Vector3(160,0,-95), Vector3(190,0,-55), Vector3(225,0,-25)], 6.0)
    _waterway([Vector3(-30,0,90), Vector3(-5,0,130), Vector3(15,0,165), Vector3(40,0,205)], 5.0)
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

func _waterway(points: Array, width: float) -> void:
    for i in range(points.size() - 1):
        var a: Vector3 = points[i]
        var b: Vector3 = points[i + 1]
        var mid := (a + b) * 0.5
        var length := Vector2(b.x-a.x,b.z-a.z).length()
        var water := MeshInstance3D.new()
        var mesh := BoxMesh.new()
        mesh.size = Vector3(width,0.10,length + 2.0)
        water.mesh = mesh
        water.position = Vector3(mid.x, float(world.call("_terrain_height",mid.x,mid.z)) + 0.04, mid.z)
        water.rotation.y = atan2(b.x-a.x,b.z-a.z)
        var mat := StandardMaterial3D.new()
        mat.albedo_color = Color(0.08,0.22,0.27,0.84)
        mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        mat.roughness = 0.18
        water.material_override = mat
        add_child(water)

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
    mount_label.text = "F  /  MOUNT"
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
        mounted = false
        world.player.is_mounted = false
        world.player.is_gliding_mount = false
        world.player_model.position.y = 0.0
        world.player.pivot.position.y = 1.58
        if is_instance_valid(world.player.sword_rig):
            world.player.sword_rig.visible = true
        var mount_stand_position: Vector3 = mount_to_leave.global_position
        world.player.global_position += -world.player.global_transform.basis.z * 2.6
        mount_to_leave.global_position = mount_stand_position
        mounted_node = null
        world.call("show_message", "You dismount.")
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
        mount_line = "Mounted. Hold Shift to gallop; press H again to dismount."
    world.call("show_message", mount_line)
    mount_cooldown = 0.8

func _build_wind_mount() -> void:
    if is_instance_valid(wind_mount_node):
        return
    wind_mount_node = Node3D.new()
    wind_mount_node.name = "Galestrider"
    var spawn := Vector3(12.0, float(world.call("_terrain_height", 12.0, -315.0)), -315.0)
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
        coin_label.text = "COIN  " + str(currency)

func _build_enterable_buildings() -> void:
    _create_interior_door("Valdris Inn", Vector3(25,0, -15), Vector3(0,0,0), "A warm common room with a hearth, beds and a quiet corner for travelers.")
    _create_interior_door("Greyfen Archive", Vector3(-82,0,-18), Vector3(0,0,0), "The drowned ledger archive smells of peat, ink and old rain.")
    _create_interior_door("Cinderwatch Smithy", Vector3(96,0,18), Vector3(0,0,0), "A working forge with an anvil, tool racks and a cooling trough.")
    _create_interior_door("Gullwatch Barracks", Vector3(-285,0,43), Vector3(0,0,0), "A fortified barracks overlooking the western sea road.")
    _create_interior_door("Sunmere Granary", Vector3(280,0,-70), Vector3(0,0,0), "A timber granary stacked with grain sacks and harvest ledgers.")
    _create_interior_door("Southwatch Tavern", Vector3(40,0,230), Vector3(0,0,0), "A salt-worn tavern where sailors trade rumors and weather.")

func _create_interior_door(building_name: String, pos: Vector3, unused: Vector3, description: String) -> void:
    var area := Area3D.new()
    area.name = "Door_" + building_name.replace(" ", "")
    var door_height := float(world.call("_terrain_height", pos.x, pos.z))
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
    return_position = world.player.global_position
    return_rotation = world.player.rotation.y
    await world.call("show_loading_screen", "Entering " + current_interior)
    _make_interior_room(current_interior, str(door.get_meta("description")))
    world.player.global_position = Vector3(0, -999.95, 0)
    world.player.velocity = Vector3.ZERO
    await get_tree().create_timer(0.18).timeout
    await world.call("hide_loading_screen")
    world.call("show_message", "Entered " + current_interior + ". Find the marked door and press E to leave.")

func _make_interior_room(name: String, description: String) -> void:
    var room := Node3D.new()
    room.name = "ActiveInterior"
    room.position = Vector3(0,-1000,0)
    add_child(room)
    var floor_mesh := BoxMesh.new()
    floor_mesh.size = Vector3(24,0.5,20)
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
    for x in [-12.0,12.0]:
        var wall := MeshInstance3D.new()
        var wall_mesh := BoxMesh.new()
        wall_mesh.size = Vector3(0.5,7,20)
        wall.mesh = wall_mesh
        wall.position = Vector3(x,3.2,0)
        wall.material_override = world.call("_mat", Color(0.30,0.24,0.18))
        room.add_child(wall)
    for z in [-10.0,10.0]:
        var wall := MeshInstance3D.new()
        var wall_mesh := BoxMesh.new()
        wall_mesh.size = Vector3(24,7,0.5)
        wall.mesh = wall_mesh
        wall.position = Vector3(0,3.2,z)
        wall.material_override = world.call("_mat", Color(0.30,0.24,0.18))
        room.add_child(wall)
    _furnish_room(room, name)
    var exit_area := Area3D.new()
    exit_area.position = Vector3(0,0,8.2)
    var exit_col := CollisionShape3D.new()
    var exit_shape := SphereShape3D.new()
    exit_shape.radius = 2.4
    exit_col.shape = exit_shape
    exit_area.add_child(exit_col)
    exit_area.body_entered.connect(_on_exit_body_entered)
    room.add_child(exit_area)
    var exit_sign := Label3D.new()
    exit_sign.text = "EXIT  /  E"
    exit_sign.position = Vector3(0,2.8,8.0)
    exit_sign.font_size = 26
    exit_sign.modulate = Color(0.95,0.82,0.57)
    room.add_child(exit_sign)
    var title := Label3D.new()
    title.text = name.to_upper() + "\n" + description
    title.position = Vector3(0,5.0,-8.5)
    title.font_size = 22
    title.modulate = Color(0.95,0.88,0.72)
    room.add_child(title)
    _add_room_discovery(room, name)

func _furnish_room(room: Node3D, name: String) -> void:
    var timber = world.call("_mat", Color(0.25,0.15,0.09))
    var stone = world.call("_mat", Color(0.30,0.27,0.22))
    var iron = world.call("_mat", Color(0.16,0.18,0.18), 0.68)
    var cloth = world.call("_mat", Color(0.39,0.30,0.20))
    if name.contains("Archive") or name.contains("Record House"):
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
    area.position = Vector3(0.0, 1.2, 0.25)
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

func _on_exit_body_entered(body: Node3D) -> void:
    if body != world.player or current_interior == "":
        return
    var room := get_node_or_null("ActiveInterior")
    if room != null:
        room.queue_free()
    await world.call("show_loading_screen", "Returning outside")
    current_interior = ""
    world.player.global_position = return_position + Vector3(0,0,2.5)
    world.player.rotation.y = return_rotation
    world.player.velocity = Vector3.ZERO
    await get_tree().create_timer(0.12).timeout
    await world.call("hide_loading_screen")
    world.call("show_message", "Returned outside.")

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
    stack.add_child(map_art)
    var hint := Label.new()
    hint.text = "M — close chart     ·     H — mount / dismount horse     ·     Walk into marked doors to enter"
    hint.add_theme_color_override("font_color",Color(0.72,0.67,0.56))
    stack.add_child(hint)
    map_layer.visible = false

func _map_text() -> String:
    var current := _current_region()
    var objective_text := str(world.get("objective")) if is_instance_valid(world) else "No active chronicle"
    return "CURRENT REGION: %s     DISCOVERED: %d / 8\nACTIVE CHRONICLE: %s\nCROWN REMNANT  %d     FENWARDENS  %d     FREE COMPANIES  %d     COIN  %d" % [current, visited_regions.size(), objective_text, faction_reputation["Crown Remnant"], faction_reputation["Fenwardens"], faction_reputation["Free Companies"], currency]

func _build_minimap() -> void:
    minimap = MiniMap.new()
    minimap.owner_system = self
    minimap.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
    minimap.position = Vector2(18,-182)
    minimap.size = Vector2(164,164)
    minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE
    var canvas := world.get_node_or_null("HUD") as CanvasLayer
    if canvas != null:
        canvas.add_child(minimap)
        coin_label = Label.new()
        coin_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
        coin_label.position = Vector2(-190, 82)
        coin_label.size = Vector2(168, 28)
        coin_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
        coin_label.add_theme_font_size_override("font_size", 16)
        coin_label.add_theme_color_override("font_color", Color(0.95, 0.82, 0.58))
        canvas.add_child(coin_label)
        _update_coin_label()

func handle_npc_interaction(npc_name: String) -> String:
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

func _current_region() -> String:
    if not is_instance_valid(world.player):
        return "Unknown"
    var p: Vector3 = world.player.global_position
    if p.z < -190: return "High Crown / Frostspine"
    if p.x < -190: return "Westreach / Broken Coast"
    if p.x > 190: return "Sunmere / Farmlands"
    if p.z > 190: return "Southwatch / Salt Coast"
    if p.x < -48: return "Greyfen / Drowned Marsh"
    if p.x > 48: return "Cinderwatch / Iron March"
    if p.z < -60: return "Blackpine / Northern Wilds"
    return "Valdris / Ashen Vale"

func _process(delta: float) -> void:
    shop_cooldown = maxf(0.0, shop_cooldown - delta)
    mount_cooldown = maxf(0.0, mount_cooldown - delta)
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
                    float(world.call("_terrain_height", world.player.global_position.x, world.player.global_position.z)),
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
        var ground_y := float(world.call("_terrain_height", mount_node.position.x, mount_node.position.z))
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
            art.queue_redraw()
    for animal in get_tree().get_nodes_in_group("wildlife"):
        if not is_instance_valid(animal):
            continue
        var origin: Vector3 = animal.get_meta("wander_origin")
        var phase := float(animal.get_meta("wander_phase")) + delta * 0.22
        animal.set_meta("wander_phase", phase)
        var target := origin + Vector3(sin(phase) * 3.2, 0, cos(phase * 0.73) * 2.8)
        if is_instance_valid(world.player) and animal.global_position.distance_to(world.player.global_position) < 10.0:
            var flee: Vector3 = (animal.global_position - world.player.global_position).normalized()
            target = animal.global_position + Vector3(flee.x,0,flee.z) * 9.0
        animal.position = animal.position.lerp(Vector3(target.x, float(world.call("_terrain_height",target.x,target.z)), target.z), minf(1.0,delta*0.7))
        animal.look_at(Vector3(target.x,animal.position.y,target.z) + Vector3(0,0,0.1))
    if is_instance_valid(world.player):
        var region := _current_region()
        if not visited_regions.has(region):
            visited_regions[region] = true
            world.call("show_message", "Discovered: " + region)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
        if current_interior != "":
            return
        map_layer.visible = not map_layer.visible
        get_tree().paused = map_layer.visible
        if map_layer.visible:
            Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
        else:
            Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
        get_viewport().set_input_as_handled()
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E and current_interior == "" and not map_layer.visible:
        _try_shop()
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_H and not map_layer.visible and mount_cooldown <= 0.0:
        _toggle_mount()

func _try_shop() -> void:
    if shop_cooldown > 0.0 or mounted or not is_instance_valid(world.player):
        return
    var pos: Vector3 = world.player.global_position
    var shops := [
        {"name":"Valdris Apothecary","pos":Vector3(35,0,-23)},
        {"name":"Greyfen Herbalist","pos":Vector3(-96,0,8)},
        {"name":"Cinderwatch Smith","pos":Vector3(110,0,28)},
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
