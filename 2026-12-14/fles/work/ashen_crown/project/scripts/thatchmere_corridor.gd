extends Node3D
## Self-contained Briar March / Thatchmere corridor slice. Root dispatches through the stable metadata IDs below.

const WORLD_ORIGIN := Vector3(-1100.0, 0.0, -300.0)
const ARC_ID := "parish_road"
const FLAG_STAGE := "thatchmere_parish_stage"
const FLAG_CHOICE := "thatchmere_parish_choice"
const FLAG_EVIDENCE_LEDGER := "thatchmere_evidence_toll_ledger"
const FLAG_EVIDENCE_LINTEL := "thatchmere_evidence_lintel_tally"
const FLAG_TESTIMONY := "thatchmere_testimony_sella"
const FLAG_GUARDIAN := "thatchmere_route_signal_set"
const SPARE_STARTED := "thatchmere_spare_seat_started"
const SPARE_TIDE := "thatchmere_spare_seat_tide_evidence"
const SPARE_OIL := "thatchmere_spare_seat_oil_evidence"
const SPARE_ROPE := "thatchmere_spare_seat_rope_evidence"
const SPARE_TESTIMONY := "thatchmere_spare_seat_sella_testimony"
const SPARE_CHOICE := "thatchmere_ferry_watch_choice"
const SPARE_REWARD := "thatchmere_spare_seat_reward_granted"
const MAT_PATHS := {
	"wood": "res://textures/timber_dark.png", "plaster": "res://textures/plaster_ashen.png",
	"roof": "res://textures/roof_shingle.png", "stone": "res://textures/dungeon_mossstone.png",
	"iron": "res://textures/iron_aged.png", "path": "res://textures/earth_path.png",
	"floor": "res://textures/dungeon_wood.png", "character_fabric": "res://textures/character_fabric.png",
	"character_leather": "res://textures/character_leather.png", "character_skin": "res://textures/character_skin.png"
}
var host: Node
var built := false
var arc_stage := 0
var chosen_record := ""
var areas: Dictionary = {}
var actors: Dictionary = {}
var board_label: Label3D
var ledger_aftermath_label: Label3D
var bell_mesh: MeshInstance3D
var reward_given := false
var idle_clock := 0.0
var route_event_local := Vector2.ZERO
var aftermath_props: Dictionary = {}
var reed_marshal: Area3D
var route_latch: Node3D
var spare_seat_lamp: OmniLight3D
var spare_seat_board: Label3D

func _ready() -> void:
	if not built:
		position = WORLD_ORIGIN
		_build_slice()

func attach_world(world: Node) -> void:
	host = world
	if get_parent() != world:
		if get_parent() != null:
			get_parent().remove_child(self)
		world.add_child(self)
	position = WORLD_ORIGIN
	if not built:
		_build_slice()
	restore_saved_state()

func _height_local(x: float, z: float) -> float:
	var wx := WORLD_ORIGIN.x + x
	var wz := WORLD_ORIGIN.z + z
	if is_instance_valid(host) and host.has_method("_streamed_terrain_height"):
		return float(host.call("_streamed_terrain_height", wx, wz))
	if is_instance_valid(host) and host.has_method("_terrain_height"):
		return float(host.call("_terrain_height", wx, wz))
	return 0.0

func _mat(key: String, tint: Color = Color.WHITE) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	var tex: Texture2D = load(MAT_PATHS.get(key, "")) if MAT_PATHS.has(key) else null
	if tex != null: m.albedo_texture = tex
	m.roughness = 0.94
	return m

func _box(parent: Node3D, size: Vector3, at: Vector3, material: Material, solid := false, rot_y := 0.0) -> MeshInstance3D:
	var mesh := BoxMesh.new(); mesh.size = size
	var vis := MeshInstance3D.new(); vis.mesh = mesh; vis.material_override = material
	vis.position = at; vis.rotation.y = rot_y; parent.add_child(vis)
	if solid:
		var body := StaticBody3D.new(); body.position = at; body.rotation.y = rot_y; parent.add_child(body)
		var shape := CollisionShape3D.new(); shape.name = "CollisionShape3D"
		var b := BoxShape3D.new(); b.size = size; shape.shape = b; body.add_child(shape)
	return vis

func _collision_box(parent: Node3D, size: Vector3, at: Vector3) -> void:
	var body := StaticBody3D.new(); body.position = at; parent.add_child(body)
	var shape := CollisionShape3D.new(); shape.name = "CollisionShape3D"
	var box := BoxShape3D.new(); box.size = size; shape.shape = box; body.add_child(shape)

func _roof_triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, uv_a: Vector2, uv_b: Vector2, uv_c: Vector2) -> void:
	surface.set_uv(uv_a); surface.add_vertex(a)
	surface.set_uv(uv_b); surface.add_vertex(b)
	surface.set_uv(uv_c); surface.add_vertex(c)

func _span_beam(parent: Node3D, start: Vector3, finish: Vector3, radius: float, material: Material, beam_name: String) -> void:
	var axis := (finish - start).normalized()
	var local_x := Vector3.FORWARD.cross(axis).normalized()
	if local_x.is_zero_approx(): local_x = Vector3.RIGHT
	var local_z := local_x.cross(axis).normalized()
	var beam := MeshInstance3D.new(); var mesh := CylinderMesh.new()
	mesh.top_radius = radius; mesh.bottom_radius = radius; mesh.height = start.distance_to(finish); mesh.radial_segments = 8
	beam.name = beam_name; beam.mesh = mesh; beam.material_override = material
	beam.position = (start + finish) * 0.5; beam.basis = Basis(local_x, axis, local_z); parent.add_child(beam)

func _gable_end(parent: Node3D, panel_name: String, width: float, base_y: float, ridge_y: float, z: float, material: Material) -> MeshInstance3D:
	var left := Vector3(-width * 0.5, base_y, z)
	var right := Vector3(width * 0.5, base_y, z)
	var peak := Vector3(0, ridge_y, z)
	var surface := SurfaceTool.new(); surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	if z > 0:
		_roof_triangle(surface, left, right, peak, Vector2(0, 0), Vector2(1, 0), Vector2(0.5, 1))
	else:
		_roof_triangle(surface, right, left, peak, Vector2(1, 0), Vector2(0, 0), Vector2(0.5, 1))
	surface.generate_normals()
	var panel := MeshInstance3D.new(); panel.name = panel_name
	panel.mesh = surface.commit(); panel.material_override = material; parent.add_child(panel)
	return panel

func _gabled_roof(parent: Node3D, roof_name: String, width: float, depth: float, eave_y: float, ridge_y: float, material: Material, trim: Material) -> MeshInstance3D:
	var half_width := width * 0.5
	var half_depth := depth * 0.5
	var left_near := Vector3(-half_width, eave_y, half_depth)
	var right_near := Vector3(half_width, eave_y, half_depth)
	var ridge_near := Vector3(0, ridge_y, half_depth)
	var left_far := Vector3(-half_width, eave_y, -half_depth)
	var right_far := Vector3(half_width, eave_y, -half_depth)
	var ridge_far := Vector3(0, ridge_y, -half_depth)
	var surface := SurfaceTool.new(); surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Two broad, textured roof planes meet at a raised ridge.
	_roof_triangle(surface, right_near, right_far, ridge_far, Vector2(1, 1), Vector2(1, 0), Vector2(0, 0))
	_roof_triangle(surface, right_near, ridge_far, ridge_near, Vector2(1, 1), Vector2(0, 0), Vector2(0, 1))
	_roof_triangle(surface, left_far, left_near, ridge_near, Vector2(0, 0), Vector2(0, 1), Vector2(1, 1))
	_roof_triangle(surface, left_far, ridge_near, ridge_far, Vector2(0, 0), Vector2(1, 1), Vector2(1, 0))
	surface.generate_normals()
	var roof := MeshInstance3D.new(); roof.name = roof_name
	roof.mesh = surface.commit(); roof.material_override = material; parent.add_child(roof)
	for z_side in [-1.0, 1.0]:
		var z: float = half_depth * float(z_side)
		_span_beam(parent, Vector3(-half_width, eave_y, z), Vector3(0, ridge_y, z), 0.095, trim, "%s_GableLeft_%d" % [roof_name, int(z_side)])
		_span_beam(parent, Vector3(0, ridge_y, z), Vector3(half_width, eave_y, z), 0.095, trim, "%s_GableRight_%d" % [roof_name, int(z_side)])
		_span_beam(parent, Vector3(-half_width, eave_y - 0.06, z), Vector3(half_width, eave_y - 0.06, z), 0.11, trim, "%s_Fascia_%d" % [roof_name, int(z_side)])
	_span_beam(parent, Vector3(-half_width, eave_y, -half_depth), Vector3(-half_width, eave_y, half_depth), 0.11, trim, roof_name + "_LeftEave")
	_span_beam(parent, Vector3(half_width, eave_y, -half_depth), Vector3(half_width, eave_y, half_depth), 0.11, trim, roof_name + "_RightEave")
	_span_beam(parent, Vector3(0, ridge_y, -half_depth), Vector3(0, ridge_y, half_depth), 0.12, trim, roof_name + "_RidgeCap")
	return roof

func _cylinder(parent: Node3D, radius: float, height: float, at: Vector3, material: Material, solid := false) -> MeshInstance3D:
	var mesh := CylinderMesh.new(); mesh.top_radius = radius; mesh.bottom_radius = radius; mesh.height = height; mesh.radial_segments = 8
	var vis := MeshInstance3D.new(); vis.mesh = mesh; vis.material_override = material; vis.position = at; parent.add_child(vis)
	if solid:
		var body := StaticBody3D.new(); body.position = at; parent.add_child(body)
		var shape := CollisionShape3D.new(); var c := CylinderShape3D.new(); c.radius = radius; c.height = height; shape.shape = c; body.add_child(shape)
	return vis

func _capsule(parent: Node3D, radius: float, height: float, at: Vector3, material: Material) -> MeshInstance3D:
	var mesh := CapsuleMesh.new(); mesh.radius=radius; mesh.height=height; mesh.radial_segments=10; mesh.rings=4
	var vis := MeshInstance3D.new(); vis.mesh=mesh; vis.material_override=material; vis.position=at; parent.add_child(vis); return vis

func _process(delta: float) -> void:
	if actors.is_empty(): return
	idle_clock += delta
	for name in actors:
		var actor: Node = actors[name]
		var rig := actor.get_node_or_null("CharacterRig") as Node3D
		if name == "Reed Marshal": rig = actor.get_node_or_null("MarshalSilhouette") as Node3D
		if rig == null: continue
		var arm := rig.get_node_or_null("IdleArm") as Node3D
		if arm != null: arm.rotation.x = sin(idle_clock * (1.25 if name == "Ada Venn" else 0.9)) * 0.055
		rig.position.y = sin(idle_clock * 1.1 + (0.4 if name == "Ada Venn" else 1.2)) * 0.025

func _area(id: String, description: String, pos: Vector3, radius := 1.5) -> Area3D:
	var a := Area3D.new(); a.name = id; a.add_to_group("player_interaction_targets")
	a.set_meta("interactable", id); a.set_meta("npc_name", id); a.set_meta("description", description); a.set_meta("thatchmere_interaction", id)
	a.position = Vector3(pos.x, _height_local(pos.x,pos.z)+pos.y, pos.z)
	var c := CollisionShape3D.new(); var s := SphereShape3D.new(); s.radius = radius; c.shape=s; a.add_child(c); add_child(a); areas[id]=a
	return a

func _build_slice() -> void:
	if built: return
	built = true
	_build_causeway()
	_build_village()
	_build_interior()
	_build_flora_and_fauna()
	_build_people()
	_build_story_markers()
	_build_reed_marshal()
	assert(areas.has("parish_toll_ledger") and areas.has("parish_lintel_tally") and areas.has("parish_bell_signal") and areas.has("parish_noticeboard"), "Parish arc marker missing")
	assert(actors.has("Ada Venn") and actors.has("Sella Morn") and actors.has("Reed Marshal"), "Parish story NPC missing")
	assert(get_node_or_null("TollHouse/InteriorFloor") != null, "Toll house interior missing")
	_update_aftermath()

func _build_causeway() -> void:
	# A real ~750m planked road: on old shore (-240,-180), across the marsh water,
	# then onto streamed Briar March at (-980,-300). Walkable deck pieces overlap 0.35m.
	var start := Vector2(860.0, 120.0)
	var finish := Vector2(120.0, 0.0)
	var delta := finish-start
	var count := 94
	var deck_mat := _mat("wood", Color(0.64,0.62,0.52))
	var rail_mat := _mat("wood", Color(0.38,0.34,0.27))
	for i in range(count):
		var t0 := float(i)/count; var t1 := float(i+1)/count
		var p0 := start+delta*t0; var p1 := start+delta*t1; var mid := (p0+p1)*0.5
		var h0 := _height_local(p0.x,p0.y); var h1 := _height_local(p1.x,p1.y)
		# The plank's long axis is local X, so pitch it along that axis. Rotating
		# around X tilts across the 5.4 m width and leaves metre-scale steps at
		# the joins whenever adjacent terrain samples differ sharply.
		var tangent := Vector3(p1.x-p0.x, h1-h0, p1.y-p0.y).normalized()
		var side_axis := tangent.cross(Vector3.UP).normalized()
		var up_axis := side_axis.cross(tangent).normalized()
		var deck_basis := Basis(tangent, up_axis, side_axis).orthonormalized()
		var deck := _box(self, Vector3(8.35,0.55,5.4), Vector3(mid.x,(h0+h1)*0.5+0.7,mid.y), deck_mat, true, -atan2(delta.y,delta.x))
		deck.name = "CausewayDeck_%03d" % i
		var deck_body := get_child(deck.get_index() + 1) as StaticBody3D
		deck.basis = deck_basis
		if deck_body != null:
			deck_body.name = deck.name + "_Collision"
			deck_body.set_meta("causeway_owner", deck.name)
			deck_body.basis = deck_basis
		# Broken rail rhythm leaves gaps for water views and passing; supports are visibly structural.
		if i%4 != 2:
			for side in [-1.0,1.0]:
				var rail := _box(self,Vector3(8.1,0.3,0.22),Vector3(mid.x,(h0+h1)*0.5+1.55,mid.y+side*2.55),rail_mat,true,-atan2(delta.y,delta.x))
				rail.name = "CausewayRail_%03d_%s" % [i, "Near" if side < 0.0 else "Far"]
				rail.basis = deck_basis
				var rail_body := get_child(rail.get_index() + 1) as StaticBody3D
				if rail_body != null:
					rail_body.name = rail.name + "_Collision"
					rail_body.set_meta("causeway_owner", rail.name)
					rail_body.basis = deck_basis
		if i%4==0:
			for side in [-1.0,1.0]:
				_cylinder(self,0.34,maxf(2.0,((h0+h1)*0.5+0.7)),Vector3(mid.x,((h0+h1)*0.5+0.7)*0.5,mid.y+side*2.25),_mat("wood",Color(0.32,0.28,0.21)),true)
		# Maintenance bays break up the long crossing and carry real work detail.
		if i in [23, 70]:
			var bay_y := (h0+h1)*0.5+0.78
			var bay_slab := _box(self,Vector3(12.0,0.26,8.2),Vector3(mid.x,bay_y,mid.y),_mat("wood",Color(0.54,0.51,0.43)),true,-atan2(delta.y,delta.x))
			bay_slab.name = "CausewayMaintenanceBay_%03d" % i
			bay_slab.basis = deck_basis
			var bay_body := get_child(bay_slab.get_index() + 1) as StaticBody3D
			if bay_body != null:
				bay_body.name = bay_slab.name + "_Collision"
				bay_body.set_meta("causeway_owner", bay_slab.name)
				bay_body.basis = deck_basis
			for side in [-1.0,1.0]:
				# Keep the center walking lane clear. The raised maintenance stands
				# sit at the bay edges, oriented to the same ramp as deck/collider.
				var stand := _box(self,Vector3(3.0,0.18,1.4),Vector3(mid.x,bay_y+0.95,mid.y+side*3.4),_mat("wood",Color(0.35,0.31,0.24)),true,-atan2(delta.y,delta.x))
				stand.name = "CausewayMaintenanceStand_%03d_%s" % [i, "Near" if side < 0.0 else "Far"]
				stand.basis = deck_basis
				var stand_body := get_child(stand.get_index() + 1) as StaticBody3D
				if stand_body != null:
					stand_body.name = stand.name + "_Collision"
					stand_body.set_meta("causeway_owner", stand.name)
					stand_body.basis = deck_basis
			var detail_path := "res://world_assets/kenney_retro_trial/pulley-crate.glb" if i==23 else "res://world_assets/kenney_retro_trial/detail-crate-ropes.glb"
			var detail_scene=load(detail_path) as PackedScene
			if detail_scene:
				var detail=detail_scene.instantiate(); detail.position=Vector3(mid.x+2,bay_y+0.35,mid.y+0.7); detail.scale=Vector3(1.25,1.25,1.25); add_child(detail)
	# One recognizable event: a split toll bell and a route board at the mid-crossing.
	var event_local := start.lerp(finish,0.48)
	route_event_local = event_local
	var ey := _height_local(event_local.x,event_local.y)
	_box(self,Vector3(0.25,5.2,0.25),Vector3(event_local.x,ey+3.3,event_local.y),_mat("wood",Color(0.31,0.24,0.17)),true)
	_box(self,Vector3(2.4,0.24,0.28),Vector3(event_local.x,ey+5.9,event_local.y),_mat("wood",Color(0.31,0.24,0.17)),true)
	bell_mesh = _cylinder(self,0.58,0.92,Vector3(event_local.x,ey+5.18,event_local.y),_mat("iron",Color(0.68,0.56,0.36)),false)
	bell_mesh.name="SplitTollBell"
	_box(self,Vector3(1.8,0.05,0.06),Vector3(event_local.x,ey+5.1,event_local.y+0.31),_mat("iron",Color(0.13,0.11,0.09)),false)
	_area("parish_crossing_bell", "A toll bell rings two notes, though nobody is on the ferry chain.", Vector3(event_local.x,1.1,event_local.y), 3.2)

func _build_village() -> void:
	var mud := _mat("path",Color(0.55,0.52,0.43))
	# Meandering raised street with side yards; no rigid grid.
	for i in range(18):
		var z := -36.0 + float(i)*4.3
		var x := -2.5 + sin(float(i)*0.46)*4.0
		var h := _height_local(x,z)
		_box(self,Vector3(7.0,0.18,5.0),Vector3(x,h+0.08,z),mud,false,0.04*sin(i))
	# Nine-Bell House: stone undercroft, overhanging upper floor, steep roof, chimney.
	var house := Node3D.new(); house.name="TollHouse"; house.position=Vector3(-25,_height_local(-25,0),0); add_child(house)
	var stone=_mat("stone",Color(0.66,0.68,0.60)); var plaster=_mat("plaster",Color(0.67,0.59,0.45)); var roof=_mat("roof",Color(0.29,0.31,0.28)); var timber=_mat("wood",Color(0.32,0.25,0.18))
	_box(house,Vector3(14,0.45,10),Vector3(0,0.25,0),stone,true)
	# Four lower walls with a 2.5m open doorway on the southern wall (+Z).
	_box(house,Vector3(14,3.3,0.45),Vector3(0,2.1,-5),plaster,true)
	_box(house,Vector3(4.8,3.3,0.45),Vector3(-4.6,2.1,5),plaster,true)
	_box(house,Vector3(4.8,3.3,0.45),Vector3(4.6,2.1,5),plaster,true)
	_box(house,Vector3(14,3.3,0.45),Vector3(-7,2.1,0),plaster,true)
	_box(house,Vector3(14,3.3,0.45),Vector3(7,2.1,0),plaster,true)
	_box(house,Vector3(15.2,0.5,11.2),Vector3(0,3.9,0),timber,true)
	_collision_box(house,Vector3(15.8,0.4,12),Vector3(0,4.35,0))
	_collision_box(house,Vector3(11.0,2.1,10.0),Vector3(0,5.5,0))
	_gabled_roof(house,"NineBellRoof",15.8,12.0,4.35,6.45,roof,timber)
	_gable_end(house,"NineBellGableFront",15.0,4.15,6.45,5.0,plaster)
	_gable_end(house,"NineBellGableRear",15.0,4.15,6.45,-5.0,plaster)
	# A dark, timber-framed pair of shutters gives the road-facing wall a human scale.
	for x in [-5.1,5.1]:
		_box(house,Vector3(1.34,1.34,0.08),Vector3(x,2.15,5.23),_mat("iron",Color(0.16,0.19,0.18)),false)
		for offset in [-0.76,0.76]:
			_box(house,Vector3(0.12,1.58,0.12),Vector3(x+offset,2.15,5.27),timber,false)
		_box(house,Vector3(1.62,0.12,0.12),Vector3(x,2.96,5.27),timber,false)
		_box(house,Vector3(1.62,0.12,0.12),Vector3(x,1.34,5.27),timber,false)
	var chimney=_box(house,Vector3(1.5,5.5,1.6),Vector3(-4,5.5,-1),stone,true)
	chimney.rotation.z=-0.06
	for x in [-5.6,5.6]: _box(house,Vector3(0.28,3.2,0.3),Vector3(x,2.1,0),timber,true)
	# Purposeful nearby structures with different footprints and rooflines.
	_build_cottage(Vector3(13,_height_local(13,-15),-15),Vector3(9,4,8),Color(0.60,0.51,0.40),Color(0.34,0.30,0.25),"Net Mender's Lean")
	_build_cottage(Vector3(-8,_height_local(-8,25),25),Vector3(7,3.5,11),Color(0.56,0.62,0.55),Color(0.36,0.32,0.26),"Sella's House")
	_build_cottage(Vector3(22,_height_local(22,18),18),Vector3(11,4.2,7),Color(0.67,0.59,0.46),Color(0.30,0.31,0.29),"Smokehouse")
	# Slanted beacon tower with bell gallery, visually legible across the wet flats.
	var tower=Node3D.new(); tower.name="NineBellTower"; tower.position=Vector3(33,_height_local(33,-28),-28); add_child(tower)
	_cylinder(tower,3.4,8.5,Vector3(0,4.25,0),stone,true)
	_cylinder(tower,4.5,0.7,Vector3(0,8.7,0),timber,true)
	_box(tower,Vector3(8.0,0.35,8.0),Vector3(0,9.2,0),timber,true)
	for x in [-3.2,3.2]: _box(tower,Vector3(0.24,3.0,0.24),Vector3(x,10.8,0),timber,true)
	_box(tower,Vector3(0.24,3.0,0.24),Vector3(0,10.8,-3.2),timber,true)
	_box(tower,Vector3(0.24,3.0,0.24),Vector3(0,10.8,3.2),timber,true)
	_box(tower,Vector3(7.8,0.24,7.8),Vector3(0,12.3,0),roof,true)
	# raised landing and ferry-chain winch, a route service with real collision.
	var dock_y := _height_local(58,30)
	_box(self,Vector3(20,0.7,11),Vector3(58,dock_y+1.1,30),timber,true)
	_box(self,Vector3(18,0.3,9),Vector3(58,dock_y+1.6,30),_mat("wood",Color(0.48,0.43,0.34)),false)
	for x in [51,65]: _cylinder(self,0.22,5,Vector3(x,dock_y+3.0,30),_mat("iron",Color(0.33,0.35,0.32)),true)
	var dock_prop=load("res://world_assets/kenney_retro_trial/pulley-crate.glb") as PackedScene
	if dock_prop:
		var prop=dock_prop.instantiate(); prop.position=Vector3(62,dock_y+1.95,31); prop.scale=Vector3(1.7,1.7,1.7); add_child(prop)

func _build_cottage(pos: Vector3, size: Vector3, wall_color: Color, roof_color: Color, label: String) -> void:
	var root=Node3D.new(); root.name=label.replace(" ",""); root.position=pos; add_child(root)
	_box(root,Vector3(size.x,0.35,size.z),Vector3(0,0.18,0),_mat("stone",Color(0.57,0.59,0.51)),true)
	_box(root,Vector3(size.x-0.5,size.y,size.z-0.5),Vector3(0,size.y*0.5+0.35,0),_mat("plaster",wall_color),true)
	_collision_box(root,Vector3(size.x+1.4,0.45,size.z+1.4),Vector3(0,size.y+0.58,0))
	_collision_box(root,Vector3(size.x*0.7,size.y*0.48,size.z+0.9),Vector3(0,size.y+1.0,0))
	var eave_y := size.y + 0.58
	var ridge_y := size.y + 1.0 + size.y * 0.24
	_gabled_roof(root,"GabledRoof",size.x+1.4,size.z+1.4,eave_y,ridge_y,_mat("roof",roof_color),_mat("wood",roof_color.darkened(0.45)))
	var gable_material := _mat("plaster",wall_color)
	_gable_end(root,"GableFront",size.x-0.5,size.y+0.35,ridge_y,(size.z-0.5)*0.5,gable_material)
	_gable_end(root,"GableRear",size.x-0.5,size.y+0.35,ridge_y,-(size.z-0.5)*0.5,gable_material)
	# Each has one door and two deep-set dark window apertures as facade details.
	_box(root,Vector3(1.4,2.2,0.14),Vector3(0,1.45,size.z*0.5+0.06),_mat("wood",Color(0.28,0.21,0.15)),false)
	for x in [-size.x*0.28,size.x*0.28]: _box(root,Vector3(1.0,1.0,0.12),Vector3(x,size.y*0.52,size.z*0.5+0.08),_mat("iron",Color(0.15,0.20,0.19)),false)

func _build_interior() -> void:
	var house=get_node("TollHouse")
	var interior_floor := _box(house,Vector3(13.3,0.14,9.3),Vector3(0,0.58,0),_mat("floor",Color(0.60,0.51,0.39)),true)
	interior_floor.name = "InteriorFloor"
	# Counter, map rack, lamp, stool and the inspected ledger occupy a traversable room.
	_box(house,Vector3(4.4,1.2,0.75),Vector3(-3,1.2,-2.1),_mat("wood",Color(0.34,0.26,0.18)),true)
	_box(house,Vector3(0.3,2.3,1.8),Vector3(5,1.7,-3),_mat("wood",Color(0.30,0.24,0.17)),true)
	for i in range(4): _box(house,Vector3(0.16,0.13,1.5),Vector3(5,0.75+float(i)*0.42,-3),_mat("plaster",Color(0.42,0.36,0.27)),false)
	_cylinder(house,0.18,1.5,Vector3(3,1.3,2),_mat("wood",Color(0.22,0.19,0.15)),true)
	var ledger=_box(house,Vector3(0.9,0.08,0.7),Vector3(-3,1.85,-2.1),_mat("iron",Color(0.40,0.28,0.16)),false)
	ledger.name="LedgerBook"
	ledger_aftermath_label = Label3D.new()
	ledger_aftermath_label.name = "LedgerAftermathText"
	ledger_aftermath_label.text = "NO COPY RELEASED\nRECORD UNSETTLED"
	ledger_aftermath_label.position = Vector3(-3,2.15,-2.1)
	ledger_aftermath_label.font_size = 16
	ledger_aftermath_label.outline_size = 4
	ledger_aftermath_label.modulate = Color(0.88,0.80,0.62)
	house.add_child(ledger_aftermath_label)
	var lamp=OmniLight3D.new(); lamp.position=Vector3(0,2.7,-0.5); lamp.light_color=Color(0.86,0.62,0.34); lamp.light_energy=0.7; lamp.omni_range=8; house.add_child(lamp)

func _build_flora_and_fauna() -> void:
	var reed_mat=_mat("wood",Color(0.43,0.48,0.34)); var leaf_mat=_mat("plaster",Color(0.44,0.51,0.38))
	for p in [Vector2(-48,-26),Vector2(-43,31),Vector2(44,-13),Vector2(51,18),Vector2(71,3),Vector2(-58,8)]:
		var h=_height_local(p.x,p.y)
		for j in range(5):
			var stalk=_cylinder(self,0.07,1.6+0.15*j,Vector3(p.x+0.22*j,h+0.8,p.y+0.12*j),reed_mat,false)
			stalk.rotation.z=0.12*sin(float(j))
		_box(self,Vector3(1.4,0.25,0.8),Vector3(p.x,h+0.35,p.y),leaf_mat,false)
	# a non-hostile marsh heron made from an authored low-poly imported rig when present.
	var heron_root=Node3D.new(); heron_root.name="MarshHeron"; heron_root.position=Vector3(69,_height_local(69,12),12); add_child(heron_root)
	var bird_scene=load("res://characters/greyfen_marsh_heron.glb") as PackedScene
	if bird_scene:
		var bird=bird_scene.instantiate(); bird.scale=Vector3(0.72,0.72,0.72); heron_root.add_child(bird)
	else:
		_cylinder(heron_root,0.22,1.7,Vector3(0,0.9,0),_mat("plaster",Color(0.48,0.53,0.52)),false)
	var c=CollisionShape3D.new(); c.position.y=0.9; var s=CapsuleShape3D.new(); s.radius=0.55; s.height=2.0; c.shape=s; heron_root.add_child(c)

func _make_person(name: String, at: Vector3, palette: Color, role: String) -> Node3D:
	var a=Area3D.new(); a.name=name; a.add_to_group("player_interaction_targets"); a.set_meta("npc_name",name); a.set_meta("thatchmere_npc",name); a.set_meta("interactable",name); a.set_meta("line",role)
	a.position=Vector3(at.x,_height_local(at.x,at.z),at.z)
	var col=CollisionShape3D.new(); var cap=CapsuleShape3D.new(); cap.radius=0.48; cap.height=1.75; col.shape=cap; col.position.y=0.9; a.add_child(col)
	var rig=Node3D.new(); rig.name="CharacterRig"; a.add_child(rig)
	var cloth=_mat("plaster",palette); var leather=_mat("character_leather",Color(0.25,0.19,0.14)); var skin=_mat("character_skin",Color(0.63,0.48,0.37)); var hairmat=_mat("character_fabric",Color(0.29,0.27,0.22)); var metal=_mat("iron",Color(0.49,0.45,0.34))
	# Layered, proportionate low-poly workwear; each silhouette tells the character's trade.
	_capsule(rig,0.15,0.72,Vector3(-0.16,0.42,0),_mat("character_leather",Color(0.23,0.22,0.19)))
	_capsule(rig,0.15,0.72,Vector3(0.16,0.42,0),_mat("character_leather",Color(0.23,0.22,0.19)))
	_capsule(rig,0.35,0.88,Vector3(0,1.06,0),cloth)
	_capsule(rig,0.21,0.22,Vector3(0,1.49,0),leather)
	_capsule(rig,0.14,0.74,Vector3(-0.43,1.04,0),cloth).rotation.z=-0.12
	var idle_arm=_capsule(rig,0.14,0.74,Vector3(0.43,1.04,0),cloth); idle_arm.name="IdleArm"; idle_arm.rotation.z=0.12
	var head=MeshInstance3D.new(); var sph=SphereMesh.new(); sph.radius=0.25; sph.height=0.5; sph.radial_segments=12; sph.rings=6; head.mesh=sph; head.material_override=skin; head.position=Vector3(0,1.78,0); rig.add_child(head)
	_capsule(rig,0.08,0.43,Vector3(0,1.94,-0.1),hairmat)
	_box(rig,Vector3(0.13,0.08,0.1),Vector3(-0.09,1.79,0.22),metal,false)
	if name=="Ada Venn":
		# A sloped leather map apron, chalk-dark hood and measuring staff identify the tollwright.
		_box(rig,Vector3(0.42,0.55,0.09),Vector3(0,0.98,0.25),leather,false,-0.08)
		_capsule(rig,0.27,0.42,Vector3(0,2.0,-0.03),_mat("character_fabric",Color(0.25,0.29,0.26)))
		var staff=_cylinder(rig,0.055,1.45,Vector3(-0.55,0.75,0.05),_mat("wood",Color(0.34,0.28,0.2)),false); staff.rotation.z=-0.16
		_box(rig,Vector3(0.25,0.13,0.18),Vector3(0.24,0.64,-0.18),metal,false)
		_box(rig,Vector3(0.18,0.36,0.12),Vector3(0.2,0.99,-0.25),_mat("iron",Color(0.41,0.39,0.31)),false)
	else:
		# Sella's rust-weathered shoulder cape, blue-green ferryman's sash and rope/hook kit.
		_box(rig,Vector3(0.88,0.35,0.30),Vector3(0,1.38,-0.08),_mat("character_fabric",Color(0.37,0.25,0.19)),false)
		_box(rig,Vector3(0.19,0.76,0.13),Vector3(-0.12,1.02,0.27),_mat("character_fabric",Color(0.25,0.39,0.37)),false,-0.2)
		_capsule(rig,0.08,0.5,Vector3(-0.31,1.62,-0.03),_mat("character_fabric",Color(0.31,0.24,0.2)))
		for i in range(3): _cylinder(rig,0.045,0.55,Vector3(0.42+0.1*i,0.68,-0.15),_mat("wood",Color(0.49,0.38,0.25)),false)
		var hook=_cylinder(rig,0.05,0.54,Vector3(-0.54,0.95,0.04),metal,false); hook.rotation.z=0.75
	var label=Label3D.new(); label.text=name; label.position=Vector3(0,2.34,0); label.font_size=30; label.modulate=Color(0.88,0.82,0.68); label.outline_size=5; label.pixel_size=0.006; a.add_child(label)
	add_child(a); actors[name]=a; return a

func _build_reed_marshal() -> void:
	# Route-echo silhouette: a toll keeper of reeds, chain loops and a split iron face.
	var pos=Vector3(route_event_local.x,_height_local(route_event_local.x,route_event_local.y),route_event_local.y)
	reed_marshal=Area3D.new(); reed_marshal.name="Reed Marshal"; reed_marshal.position=pos
	reed_marshal.add_to_group("player_interaction_targets"); reed_marshal.set_meta("npc_name","Reed Marshal")
	reed_marshal.set_meta("thatchmere_npc","Reed Marshal"); reed_marshal.set_meta("interactable","Reed Marshal")
	reed_marshal.set_meta("line","The old crossing's keeper, still answering a bell that no longer records consent.")
	var sense=CollisionShape3D.new(); var sphere=SphereShape3D.new(); sphere.radius=2.5; sense.shape=sphere; reed_marshal.add_child(sense)
	var rig=Node3D.new(); rig.name="MarshalSilhouette"; reed_marshal.add_child(rig)
	var robe=_mat("plaster",Color(0.24,0.32,0.29)); var reed=_mat("wood",Color(0.34,0.40,0.31)); var iron=_mat("iron",Color(0.27,0.30,0.27))
	var body=_capsule(rig,0.34,1.45,Vector3(0,1.45,0),robe); body.scale=Vector3(1.12,1.0,0.84)
	var mantle=_capsule(rig,0.57,1.1,Vector3(0,1.18,-0.12),reed); mantle.scale=Vector3(1.1,1.0,0.42)
	for i in range(9):
		var angle=float(i)*TAU/9.0
		var skirt_reed=_cylinder(rig,0.045,1.45,Vector3(cos(angle)*0.43,0.78,sin(angle)*0.28),reed,false)
		skirt_reed.rotation.z=sin(angle)*0.2; skirt_reed.rotation.x=cos(angle)*0.18
	for side in [-1.0,1.0]:
		var arm=_capsule(rig,0.12,1.1,Vector3(side*0.48,1.58,0),robe); arm.rotation.z=-side*0.42
		var chain_loop=_cylinder(rig,0.12,0.09,Vector3(side*0.50,1.15,0.02),iron,false); chain_loop.rotation.z=PI/2
	var mask=MeshInstance3D.new(); var mask_mesh=BoxMesh.new(); mask_mesh.size=Vector3(0.5,0.6,0.12); mask.mesh=mask_mesh; mask.material_override=iron; mask.position=Vector3(0,2.4,0.16); rig.add_child(mask)
	for side in [-1.0,1.0]:
		var eye=MeshInstance3D.new(); var eye_mesh=SphereMesh.new(); eye_mesh.radius=0.07; eye_mesh.height=0.12; eye.mesh=eye_mesh
		var glow=_mat("iron",Color(0.56,0.69,0.61)); glow.emission_enabled=true; glow.emission=Color(0.14,0.24,0.17); eye.material_override=glow; eye.position=Vector3(side*0.12,2.42,0.235); rig.add_child(eye)
	_cylinder(rig,0.28,0.14,Vector3(0,2.73,0),iron,false)
	for i in range(7):
		var tine=_cylinder(rig,0.035,0.7,Vector3((float(i)-3.0)*0.13,3.08,0),reed,false); tine.rotation.z=(float(i)-3.0)*0.17
	var title=Label3D.new(); title.text="REED MARSHAL"; title.position=Vector3(0,3.55,0); title.font_size=30; title.modulate=Color(0.68,0.77,0.66); title.outline_size=5; title.pixel_size=0.006; rig.add_child(title)
	add_child(reed_marshal); actors["Reed Marshal"]=reed_marshal

func _build_people() -> void:
	_make_person("Ada Venn",Vector3(-18,0,12),Color(0.39,0.43,0.38),"Tollwright | Holds the route ledger and repairs the Nine-Bell signal.")
	_make_person("Sella Morn",Vector3(39,0,24),Color(0.51,0.38,0.31),"Ferrymaster | Keeps manifests folded inward; remembers who chose not to cross.")

func _build_story_markers() -> void:
	var n=_area("parish_toll_ledger","The official ledger lists nine households as evacuated. The ink date was changed.",Vector3(-28,1.8,-2.2),1.4)
	n.set_meta("evidence","official_record")
	var lintel=_area("parish_lintel_tally","Under the stone repair is a hand-cut tally: eight marks crossed out, one left open.",Vector3(-25,3.0,5.0),1.8)
	lintel.set_meta("evidence","material_trace")
	_box(get_node("TollHouse"),Vector3(3.0,0.35,0.6),Vector3(0,3.63,5.0),_mat("stone",Color(0.53,0.57,0.52)),true)
	for i in range(9):
		var cut=_box(get_node("TollHouse"),Vector3(0.08,0.22,0.06),Vector3(-1.0+float(i)*0.25,3.64,5.32),_mat("iron",Color(0.2,0.22,0.18)),false)
		if i<8: cut.rotation.z=0.58
	var testimony=_area("parish_ferry_manifest","Sella's folded manifest has blank names pressed into the fibers. She will tell you whose choice the blank protects.",Vector3(42,1.1,27),1.5)
	testimony.set_meta("evidence","lived_account")
	_box(self,Vector3(0.75,0.08,0.56),Vector3(42,_height_local(42,27)+1.18,27),_mat("plaster",Color(0.66,0.57,0.41)),false)
	_box(self,Vector3(0.22,0.06,0.07),Vector3(42,_height_local(42,27)+1.25,27),_mat("iron",Color(0.25,0.22,0.18)),false)
	var sigarea=_area("parish_bell_signal","The chain can be released by sounding the old return sequence: short, long, short. The bell mechanism answers with a low resonance.",Vector3(route_event_local.x,1.2,route_event_local.y),3.0)
	sigarea.set_meta("mechanism","route_guardian")
	var board=_area("parish_noticeboard","The repaired route board waits for a record the residents can live with.",Vector3(-4,1.1,-9),2.0)
	board_label=Label3D.new(); board_label.name="RecordBoardText"; board_label.text="NINE-BELL ROAD\nNO RECORD YET"; board_label.position=Vector3(-4,2.8,-9); board_label.font_size=34; board_label.modulate=Color(0.86,0.78,0.60); board_label.outline_size=5; add_child(board_label)
	# Physical sign face behind text.
	_box(self,Vector3(4.0,2.8,0.28),Vector3(-4,_height_local(-4,-9)+1.7,-9),_mat("wood",Color(0.28,0.21,0.14)),true)
	# These physical copies change with the chosen custodian of the record.
	var public_copy=Node3D.new(); public_copy.name="PublicRosterCopy"; public_copy.position=Vector3(-4,_height_local(-4,-9)+1.7,-8.78); add_child(public_copy)
	_box(public_copy,Vector3(2.7,1.9,0.1),Vector3(0,0,0),_mat("plaster",Color(0.75,0.69,0.53)),false)
	for i in range(9): _box(public_copy,Vector3(1.8,0.035,0.04),Vector3(0,0.72-float(i)*0.17,0.07),_mat("iron",Color(0.32,0.26,0.2)),false)
	var anonymous_copy=Node3D.new(); anonymous_copy.name="AnonymousRouteSheet"; anonymous_copy.position=public_copy.position; add_child(anonymous_copy)
	_box(anonymous_copy,Vector3(2.7,1.9,0.1),Vector3(0,0,0),_mat("plaster",Color(0.61,0.69,0.63)),false)
	_box(anonymous_copy,Vector3(1.8,0.12,0.05),Vector3(0,0.25,0.07),_mat("iron",Color(0.32,0.40,0.36)),false)
	var community_copy=Node3D.new(); community_copy.name="CommunityRecordBox"; community_copy.position=Vector3(-17,_height_local(-17,12)+0.7,12); add_child(community_copy)
	_box(community_copy,Vector3(1.1,1.1,0.75),Vector3(0,0,0),_mat("wood",Color(0.29,0.24,0.17)),true)
	_box(community_copy,Vector3(0.22,0.24,0.12),Vector3(0,0.02,0.44),_mat("iron",Color(0.47,0.42,0.29)),false)
	aftermath_props={"public":public_copy,"anonymous":anonymous_copy,"community":community_copy}
	# The later ferry-watch story uses a real pier-side signal and board. Its
	# local consequences stay in this settlement and never teleport the player.
	_area("parish_spare_tide", "The tide board has a second departure rubbed away beneath the posted last run.", Vector3(58,2.1,26), 1.35)
	_area("parish_spare_oil", "The lantern tin has fresh wick soot and enough oil for a watch long after the ferry should have stopped.", Vector3(64,2.0,30), 1.35)
	_area("parish_spare_rope", "A second return knot is tied where the bell cord meets the ferry chain. Its wear came from repeated hands, not a ghostly pull.", Vector3(52,2.2,31), 1.35)
	_area("parish_spare_schedule", "Sella's ferry-watch board waits for a rule that the people doing the night work can live with.", Vector3(57,1.9,35), 1.8)
	var lantern_post := _cylinder(self, 0.12, 3.4, Vector3(64,_height_local(64,28)+1.7,28), _mat("wood",Color(0.28,0.22,0.16)), true)
	lantern_post.name = "SpareSeatLanternPost"
	var lantern_box := _box(self, Vector3(0.55,0.72,0.55), Vector3(64,_height_local(64,28)+3.55,28), _mat("iron",Color(0.39,0.32,0.22)), false)
	lantern_box.name = "SpareSeatLantern"
	spare_seat_lamp = OmniLight3D.new()
	spare_seat_lamp.name = "SpareSeatLanternLight"
	spare_seat_lamp.position = Vector3(64,_height_local(64,28)+3.5,28)
	spare_seat_lamp.light_color = Color(0.94,0.63,0.30)
	spare_seat_lamp.light_energy = 0.0
	spare_seat_lamp.omni_range = 9.0
	add_child(spare_seat_lamp)
	spare_seat_board = Label3D.new()
	spare_seat_board.name = "FerryWatchBoardText"
	spare_seat_board.text = "FERRY WATCH\nNO RULE SET"
	spare_seat_board.position = Vector3(57,_height_local(57,35)+3.0,35)
	spare_seat_board.font_size = 25
	spare_seat_board.outline_size = 5
	spare_seat_board.modulate = Color(0.86,0.78,0.60)
	add_child(spare_seat_board)

func handles_interaction(target: Variant) -> bool:
	var id := _target_id(target)
	return areas.has(id) or actors.has(id) or str(id).begins_with("parish_")

func handles_npc(name: String) -> bool:
	return name in ["Ada Venn","Sella Morn","Reed Marshal"]

func _target_id(target: Variant) -> String:
	if target is String: return str(target)
	if target is Node:
		if target.has_meta("thatchmere_interaction"): return str(target.get_meta("thatchmere_interaction"))
		if target.has_meta("thatchmere_npc"): return str(target.get_meta("thatchmere_npc"))
		if target.has_meta("interactable"): return str(target.get_meta("interactable"))
		return target.name
	return str(target)

func _say(line: String) -> void:
	if is_instance_valid(host):
		if host.has_method("show_message"): host.call("show_message",line)
		elif host.has_method("set_dialogue_choice_line"): host.call("set_dialogue_choice_line",line)

func _flag(key: String, fallback: Variant = false) -> Variant:
	if not is_instance_valid(host) or not ("world_flags" in host): return fallback
	var flags: Array = host.get("world_flags")
	for raw in flags:
		var entry := str(raw)
		if entry == key: return true
		if entry.begins_with(key + "="):
			var value := entry.substr(key.length() + 1)
			if fallback is bool: return value == "true"
			if fallback is int: return value.to_int()
			return value
	return fallback

func _set_flag(key: String, value: Variant) -> void:
	if is_instance_valid(host) and ("world_flags" in host):
		var flags: Array = host.get("world_flags").duplicate()
		for i in range(flags.size() - 1, -1, -1):
			var entry := str(flags[i])
			if entry == key or entry.begins_with(key + "="): flags.remove_at(i)
		if value is bool:
			if value: flags.append(key)
		else:
			flags.append(key + "=" + str(value))
		host.set("world_flags", flags)
	if is_instance_valid(host) and host.has_method("save_progress_silent"): host.call("save_progress_silent")

func _chronicle(line: String) -> void:
	if is_instance_valid(host) and host.has_method("_record_quest_event"): host.call("_record_quest_event",line)

func _ensure_parish_started() -> bool:
	var is_new := not bool(_flag("thatchmere_parish_started",false))
	if is_new:
		_set_flag("thatchmere_parish_started",true)
	var chart := host.get_node_or_null("WorldMap") if is_instance_valid(host) else null
	if chart != null:
		chart.call("rumor_region","briar_march")
	_chronicle("The Parish Road: Ada Venn asks Kael to investigate a disputed evacuation record and restore Thatchmere's crossing.")
	return is_new

func interact(target: Variant) -> void:
	var id=_target_id(target)
	match id:
		"Ada Venn": advance_npc("Ada Venn")
		"Sella Morn": advance_npc("Sella Morn")
		"Reed Marshal": advance_npc("Reed Marshal")
		"parish_crossing_bell":
			if not bool(_flag(FLAG_GUARDIAN,false)):
				_say("From the split bell comes a second note, delayed by the length of a drowned breath.")
			else: _say("The route bell now answers with one clear return note.")
		"parish_toll_ledger": _inspect_evidence(FLAG_EVIDENCE_LEDGER,"Official register: nine households evacuated before the flood. The date was overwritten in two inks.","recorded the altered toll ledger; it confirms the Crown's count, not consent.")
		"parish_lintel_tally": _inspect_evidence(FLAG_EVIDENCE_LINTEL,"Material trace: eight chisel marks are crossed; the ninth was deliberately left untouched beneath the official lintel.","found the hand-cut lintel tally; the physical mark contradicts the clean official account.")
		"parish_ferry_manifest": _inspect_testimony()
		"parish_bell_signal": _resolve_signal()
		"parish_noticeboard": _open_record_choice()
		"parish_spare_tide": _inspect_spare_seat(SPARE_TIDE,"tide")
		"parish_spare_oil": _inspect_spare_seat(SPARE_OIL,"oil")
		"parish_spare_rope": _inspect_spare_seat(SPARE_ROPE,"rope")
		"parish_spare_schedule": _open_spare_seat_choice()
		_: _say("The marsh keeps its own record here.")

func _inspect_evidence(key: String, line: String, chronicle: String) -> void:
	if bool(_flag(key,false)): _say("You have already recorded this clue. It remains evidence, not a verdict."); return
	_ensure_parish_started()
	_set_flag(key,true); _say(line); _chronicle(chronicle); _sync_stage()

func _inspect_testimony() -> void:
	if bool(_flag(FLAG_TESTIMONY,false)):
		_say("Sella does not repeat herself. ‘I won't have a name made public just because a ledger wants one.’")
		return
	if not bool(_flag(FLAG_EVIDENCE_LEDGER,false)) or not bool(_flag(FLAG_EVIDENCE_LINTEL,false)):
		_say("Sella folds the manifest closed. ‘Bring me what the stone and paper say. Then I'll tell you what the crossing cost.’")
		return
	_set_flag(FLAG_TESTIMONY,true)
	_say("Sella: ‘Those who stayed were not lost. Some refused the ferry. One kept the chain open so the rest could leave. I won't give you their names.’")
	_chronicle("Sella's lived account disputes the evacuation list while refusing to expose the people who stayed.")
	_sync_stage()

func _resolve_signal() -> void:
	if bool(_flag(FLAG_GUARDIAN,false)):
		_say("Ada's short-long-short return sequence has released the chain. The ferrymen can now choose when the crossing answers."); return
	if not bool(_flag(FLAG_EVIDENCE_LEDGER,false)) or not bool(_flag(FLAG_EVIDENCE_LINTEL,false)) or not bool(_flag(FLAG_TESTIMONY,false)):
		_say("The mechanism is sealed. The toll board's three cuts match the lintel, but the missing beat needs Sella's account."); return
	# Investigation resolves the hazardous signal without a mandatory fight; physically unset the chain latch.
	_set_flag(FLAG_GUARDIAN,true)
	if is_instance_valid(host) and host.has_method("play_world_sfx"):
		host.call("play_world_sfx", "sfx_briar_ferry_chain")
	_ensure_route_latch()
	if is_instance_valid(bell_mesh): bell_mesh.material_override=_mat("iron",Color(0.77,0.67,0.43))
	if is_instance_valid(reed_marshal): reed_marshal.visible=false
	_say("You sound the return sequence. The chain gives a hard shudder; through the fog, the waiting ferry answers once. The route guardian's signal falls silent.")
	_chronicle("Released the old crossing by restoring its return signal; force was not required once the three accounts were compared.")
	_sync_stage()

func _sync_stage() -> void:
	var stage=0
	if bool(_flag(FLAG_EVIDENCE_LEDGER,false)): stage=maxi(stage,1)
	if bool(_flag(FLAG_EVIDENCE_LINTEL,false)): stage=maxi(stage,1)
	if bool(_flag(FLAG_TESTIMONY,false)): stage=maxi(stage,2)
	if bool(_flag(FLAG_GUARDIAN,false)): stage=maxi(stage,3)
	if str(_flag(FLAG_CHOICE,""))!="": stage=4
	arc_stage=stage; _set_flag(FLAG_STAGE,arc_stage)
	_update_aftermath()

func advance_npc(npc_name: String) -> void:
	if npc_name=="Ada Venn":
		var first_start := _ensure_parish_started()
		if not bool(_flag(FLAG_EVIDENCE_LEDGER,false)) and not bool(_flag(FLAG_EVIDENCE_LINTEL,false)):
			if first_start:
				_say("Ada, tapping the patched toll board: ‘The official count says everyone crossed. The stone says someone stayed. I need the road opened before another ledger calls silence consent. Start with the Nine-Bell House.’")
			else:
				_say("Ada taps the patched toll board: ‘The Nine-Bell House holds the records. Paper says everyone crossed; the stone says someone stayed. Bring me what the road can prove.’")
		elif not bool(_flag(FLAG_GUARDIAN,false)):
			var found_ledger := bool(_flag(FLAG_EVIDENCE_LEDGER,false))
			var found_lintel := bool(_flag(FLAG_EVIDENCE_LINTEL,false))
			if found_ledger and found_lintel:
				_say("Ada: ‘You found both accounts before I could point you to them. Sella knows what the blank means. Hear her before you touch the chain.’")
			elif found_ledger:
				_say("Ada: ‘You found the altered count. The lintel holds the other half; Sella can tell you what its blank means.’")
			else:
				_say("Ada: ‘You found the lintel tally. The toll ledger shows what the Crown recorded; Sella can explain the blank.’")
		elif str(_flag(FLAG_CHOICE,""))=="":
			_say("Ada: ‘The route works again. What we put on that board is a different matter. Sella will accept no names printed without permission.’")
			_open_record_choice()
		else:
			_say("Ada: ‘The board is being kept as you decided. A record has to be useful to the living, not merely legible to the Crown.’")
	elif npc_name=="Sella Morn":
		if not str(_flag(FLAG_CHOICE,"" )).is_empty():
			_advance_spare_seat()
		else:
			_inspect_testimony()
	elif npc_name=="Reed Marshal":
		if bool(_flag(FLAG_GUARDIAN,false)):
			_say("The Reed Marshal inclines its split mask, then the reeds fall still. The bell carries no names now.")
		elif bool(_flag(FLAG_EVIDENCE_LEDGER,false)) and bool(_flag(FLAG_EVIDENCE_LINTEL,false)) and bool(_flag(FLAG_TESTIMONY,false)):
			_say("Reed Marshal: ‘Eight crossed. One held the chain. The record made refusal look like absence. Give the road its return note, and I will let it remember without counting.’")
		else:
			_say("The Reed Marshal stands where the second bell should be. ‘Not lost. Not gone. Not to be counted.’ The chain answers with a low pull.")

func _open_record_choice() -> void:
	if not bool(_flag(FLAG_GUARDIAN,false)):
		_say("The board cannot be settled until the crossing signal is restored."); return
	if str(_flag(FLAG_CHOICE,""))!="":
		_say("The record has been set: "+str(_flag(FLAG_CHOICE,""))+"."); return
	if is_instance_valid(host) and host.has_method("begin_dialogue_choice"):
		host.call("begin_dialogue_choice","What should Thatchmere keep on the road board? Sella will not surrender the names.",[
			{"id":"thatchmere_record_public","label":"Post the household roster and the altered ledger date"},
			{"id":"thatchmere_record_anonymous","label":"Publish an anonymous route record; keep all names sealed"},
			{"id":"thatchmere_record_community","label":"Let the households hold the only copy; no Crown registry"}])
	else:
		_say("The three record choices are ready: public, anonymous, or held only by the households.")

func _spare_seat_unlocked() -> bool:
	return not str(_flag(FLAG_CHOICE,"")).is_empty()

func _begin_spare_seat() -> bool:
	if not _spare_seat_unlocked():
		_say("The original record still needs a decision before Sella can set a night-watch rule.")
		return false
	if not bool(_flag(SPARE_STARTED,false)):
		_set_flag(SPARE_STARTED,true)
		_chronicle("The Spare Seat: Sella asks who should bear the cost of keeping Thatchmere's late crossing available.")
		return true
	return false

func _spare_seat_evidence_count() -> int:
	var count := 0
	for key in [SPARE_TIDE,SPARE_OIL,SPARE_ROPE]:
		if bool(_flag(key,false)): count += 1
	return count

func _inspect_spare_seat(flag: String, evidence: String) -> void:
	if not _spare_seat_unlocked():
		_say("The ferry-watch board is not ready for a new rule while the old crossing record remains unsettled.")
		return
	_begin_spare_seat()
	if bool(_flag(flag,false)):
		_say("You have already recorded this trace. It shows how the crossing was kept, not who chose it.")
		return
	match evidence:
		"tide":
			_say("Beneath the posted last run, an earlier departure was rubbed away in a different chalk. The board proves a crossing remained possible; it cannot say who took it.")
		"oil":
			_say("The lantern tin holds fresh wick soot and enough oil for hours after last call. Keeping the berth open cost someone a night of sleep.")
		"rope":
			_say("The return knot is worn on the side that takes a hand pulling back to shore. Someone kept the ferry line answerable after the schedule ended.")
	_set_flag(flag,true)
	_chronicle("Recorded a Thatchmere ferry-watch trace: " + evidence + ".")

func _advance_spare_seat() -> void:
	if not _spare_seat_unlocked():
		_inspect_testimony()
		return
	_begin_spare_seat()
	if _spare_seat_evidence_count() < 3:
		_say("Sella: ‘I used to keep the berth open after last call. The tide board, lantern tin, and return knot can show what that meant for the people doing the work. Look at all three before asking me to set the rule again.’")
		return
	if not bool(_flag(SPARE_TESTIMONY,false)):
		_set_flag(SPARE_TESTIMONY,true)
		_chronicle("Sella admits she kept a late return line because she could not bear to make a missed tide final; the practice left her carrying the watch alone.")
		_say("Sella: ‘I kept the lantern burning because a last bell should mark a choice, not close the water behind someone. Then I made myself the only person allowed to choose. I cannot keep doing that. Set a rule with the people who will live under it.’ The ferry-watch board is ready.")
	else:
		var outcome := str(_flag(SPARE_CHOICE,""))
		if outcome.is_empty():
			_say("Sella: ‘The three traces are clear. What rule can the watch actually keep?’ The ferry-watch board is ready.")
		else:
			_say("Sella: ‘The watch now follows the rule you chose: " + outcome.replace("_"," ") + ". I can ask for help without making anyone's name the price.’")

func _open_spare_seat_choice() -> void:
	if not _spare_seat_unlocked():
		_say("The households have not settled the old record yet.")
		return
	_begin_spare_seat()
	if _spare_seat_evidence_count() < 3 or not bool(_flag(SPARE_TESTIMONY,false)):
		_say("The board needs the tide trace, the lantern's oil record, the return knot, and Sella's account before it can set a watch rule.")
		return
	if not str(_flag(SPARE_CHOICE,"")).is_empty():
		_say("The ferry watch is set: " + str(_flag(SPARE_CHOICE,"")).replace("_"," ") + ".")
		return
	if is_instance_valid(host) and host.has_method("begin_dialogue_choice"):
		host.call("begin_dialogue_choice","Who should carry the cost and decide when Thatchmere's late crossing remains open?",[
		{"id":"thatchmere_ferry_watch_night_rotation","label":"Keep it open to first light; share the night rota"},
			{"id":"thatchmere_ferry_watch_last_call","label":"Close at the posted last bell so the workers can rest"},
			{"id":"thatchmere_ferry_watch_resident_call","label":"Open only when a resident calls and takes that watch"}])
	else:
		_say("The three ferry-watch rules are ready for a decision.")

func _resolve_spare_seat_choice(choice_id: String) -> bool:
	var prefix := "thatchmere_ferry_watch_"
	if not choice_id.begins_with(prefix): return false
	if not _spare_seat_unlocked() or _spare_seat_evidence_count() < 3 or not bool(_flag(SPARE_TESTIMONY,false)):
		return true
	var outcome := choice_id.trim_prefix(prefix)
	if outcome not in ["night_rotation","last_call","resident_call"]: return true
	var previous := str(_flag(SPARE_CHOICE,""))
	if previous.is_empty():
		_set_flag(SPARE_CHOICE,outcome)
		match outcome:
			"night_rotation":
				_say("Ada writes the rota beside the ferry times. Sella does not promise an empty watch; she asks for another name only when someone volunteers to share it. The lantern stays lit to first light.")
				_chronicle("Set a shared night rota and kept the late ferry open to first light. The safety of an available crossing now carries a visible labor cost.")
			"last_call":
				_say("Sella lowers the lantern after the posted last bell. The workers will sleep; a traveler who misses the crossing will have to wait for morning. The closing hour is written plainly, not hidden in a ledger.")
				_chronicle("Set a firm last-call closure so ferry workers can rest. The rule makes the cost to late travelers explicit.")
			"resident_call":
				_say("The lantern stays shuttered until a resident rings. Whoever calls must join the watch; no one is expected to wait alone for a signal that may never come.")
				_chronicle("Made late crossings resident-called: the caller joins the watch, so the route remains available without making Sella its sole keeper.")
		_update_spare_seat_aftermath()
		_grant_spare_seat_reward()
	else:
		# Duplicate/stale dialogue events cannot rewrite a settled policy.
		_grant_spare_seat_reward()
	return true

func _grant_spare_seat_reward() -> void:
	if bool(_flag(SPARE_REWARD,false)): return
	var player := host.get("player") as Node if is_instance_valid(host) else null
	if not is_instance_valid(player): return
	if player.has_method("grant_experience_once"):
		player.call("grant_experience_once",120,"thatchmere_spare_seat","The Spare Seat")
	_set_flag(SPARE_REWARD,true)

func _update_spare_seat_aftermath() -> void:
	var outcome := str(_flag(SPARE_CHOICE,""))
	if is_instance_valid(spare_seat_board):
		spare_seat_board.text = "FERRY WATCH\nNO RULE SET"
		match outcome:
			"night_rotation": spare_seat_board.text = "FERRY WATCH\nFIRST LIGHT • SHARED ROTA"
			"last_call": spare_seat_board.text = "FERRY WATCH\nLAST BELL • CLOSES"
			"resident_call": spare_seat_board.text = "FERRY WATCH\nRING TO OPEN\nCALLER SHARES WATCH"
	if is_instance_valid(spare_seat_lamp):
		spare_seat_lamp.light_energy = 0.0
		match outcome:
			"night_rotation": spare_seat_lamp.light_energy = 1.1
			"last_call": spare_seat_lamp.light_energy = 0.08
			"resident_call": spare_seat_lamp.light_energy = 0.46

func resolve_choice(choice_id: String) -> bool:
	if choice_id.begins_with("thatchmere_ferry_watch_"):
		return _resolve_spare_seat_choice(choice_id)
	if not choice_id.begins_with("thatchmere_record_"): return false
	if str(_flag(FLAG_CHOICE,""))!="":
		_grant_reward() # Recover safely if a save was interrupted between the choice and its reward.
		return true
	if not bool(_flag(FLAG_GUARDIAN,false)): return true
	var chosen=choice_id.trim_prefix("thatchmere_record_")
	if chosen not in ["public","anonymous","community"]: return true
	chosen_record=chosen; _set_flag(FLAG_CHOICE,chosen); _set_flag(FLAG_STAGE,4); arc_stage=4
	match chosen:
		"public":
			_say("Ada posts the household roster with the corrected date. Sella turns away as travelers begin copying the names she had kept folded. The route is public now; so is the cost of the refusal.")
			_chronicle("Chose a public route record with household names and the corrected date. Sella's privacy boundary was overruled; the route can no longer hide who refused the crossing.")
		"anonymous":
			_say("The map goes up without names or a household count. Sella adds the ferry schedule; Ada leaves the altered date visible only in the Chronicle copy.")
			_chronicle("Chose an anonymous public route record. Travelers gain a usable crossing; the altered date stays out of the market's copy.")
		"community":
			_say("The board carries only a ferry mark and an invitation to ask the households. Ada seals the Crown copy; Sella keeps the route schedule where residents can reach it.")
			_chronicle("Chose a community-held record. Thatchmere keeps its only complete copy; outsiders must ask rather than take names away.")
	_update_aftermath()
	_grant_reward()
	if is_instance_valid(host) and host.has_method("unlock_achievement"):
		host.call("unlock_achievement", "thatchmere_parish")
	if is_instance_valid(host) and host.has_method("save_progress_silent"): host.call("save_progress_silent")
	return true

func _update_aftermath() -> void:
	var choice := str(_flag(FLAG_CHOICE,""))
	if is_instance_valid(ledger_aftermath_label):
		ledger_aftermath_label.text = "NO COPY RELEASED\nRECORD UNSETTLED"
		match choice:
			"public": ledger_aftermath_label.text = "ROSTER RELEASED\nDATE CORRECTED"
			"anonymous": ledger_aftermath_label.text = "NAMES SEALED\nROUTE COPY POSTED"
			"community": ledger_aftermath_label.text = "CROWN COPY SEALED\nHOUSEHOLDS HOLD ORIGINAL"
	if is_instance_valid(board_label):
		board_label.text = "NINE-BELL ROAD\nNO RECORD YET"
		if bool(_flag(FLAG_GUARDIAN,false)) and choice.is_empty(): board_label.text="NINE-BELL ROAD\nFERRY ANSWERS AGAIN"
		match choice:
			"public": board_label.text="NINE-BELL ROAD\nPUBLIC ROSTER • NAMES POSTED"
			"anonymous": board_label.text="NINE-BELL ROAD\nANONYMOUS FERRY SCHEDULE"
			"community": board_label.text="NINE-BELL ROAD\nASK THE HOUSEHOLDS"
	for key in aftermath_props:
		var prop: Node = aftermath_props[key]
		if is_instance_valid(prop): prop.visible = choice == key
	if actors.has("Ada Venn"):
		actors["Ada Venn"].position = Vector3(-18,_height_local(-18,12),12)
		if choice == "public": actors["Ada Venn"].position=Vector3(-5,_height_local(-5,-6),-6)
	if actors.has("Sella Morn"):
		actors["Sella Morn"].position = Vector3(39,_height_local(39,24),24)
		if choice == "community": actors["Sella Morn"].position=Vector3(35,_height_local(35,28),28)
	if is_instance_valid(reed_marshal): reed_marshal.visible = not bool(_flag(FLAG_GUARDIAN,false))
	if bool(_flag(FLAG_GUARDIAN,false)):
		_ensure_route_latch()
	elif is_instance_valid(route_latch):
		route_latch.queue_free()
		route_latch = null
	if is_instance_valid(bell_mesh):
		bell_mesh.material_override = _mat("iron",Color(0.77,0.67,0.43) if bool(_flag(FLAG_GUARDIAN,false)) else Color(0.68,0.56,0.36))
	_update_spare_seat_aftermath()

func _ensure_route_latch() -> void:
	if is_instance_valid(route_latch): return
	route_latch = _box(self,Vector3(1.3,0.22,0.24),Vector3(route_event_local.x,_height_local(route_event_local.x,route_event_local.y)+1.1,route_event_local.y),_mat("iron",Color(0.38,0.35,0.28)),false)
	route_latch.name = "ReleasedRouteLatch"
	route_latch.rotation.z = 0.8

func _grant_reward() -> void:
	var completed_before := bool(_flag("thatchmere_parish_reward_granted",false))
	var player := host.get("player") as Node if is_instance_valid(host) else null
	if not is_instance_valid(player): return
	# Old completed saves predate the granular XP marker; trust their completion
	# bit for XP, while making sure the catalog item exists after migration.
	if not completed_before and player.has_method("grant_experience_once"):
		player.call("grant_experience_once",180,"thatchmere_parish","The Parish Road")
	if player.has_method("grant_catalog_item"):
		player.call("grant_catalog_item","briar_reed_knot",1,false)
	if not completed_before:
		_set_flag("thatchmere_parish_reward_granted",true)
	reward_given = true
	if not completed_before:
		_say("Reward: 180 experience and the Briar Reed-Knot, a ferry-made keepsake that improves stamina recovery.")

func restore_saved_state() -> void:
	if not is_instance_valid(host): return
	arc_stage=int(_flag(FLAG_STAGE,0)); chosen_record=str(_flag(FLAG_CHOICE,"")); reward_given=bool(_flag("thatchmere_parish_reward_granted",false))
	if bool(_flag(FLAG_EVIDENCE_LEDGER,false)) or bool(_flag(FLAG_EVIDENCE_LINTEL,false)) or bool(_flag(FLAG_TESTIMONY,false)) or bool(_flag(FLAG_GUARDIAN,false)) or not chosen_record.is_empty():
		_ensure_parish_started()
	_update_aftermath()
	if not chosen_record.is_empty():
		_grant_reward()
		if host.has_method("unlock_achievement"):
			host.call("unlock_achievement","thatchmere_parish")
	if not str(_flag(SPARE_CHOICE,"")).is_empty():
		_grant_spare_seat_reward()



