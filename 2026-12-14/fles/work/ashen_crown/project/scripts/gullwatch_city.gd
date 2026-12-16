extends Node3D
class_name GullwatchCity

## Builds the coastal port city of Gullwatch across the Watch Quarter, Market Row,
## Cliffside Quay, and Harbor Pier, including authored climb routes and named cast.

var world: Node3D
var expansion: Node3D
var _ferry_outcome_panel: MeshInstance3D
var _ferry_outcome_label: Label3D


func initialize(owner_world: Node3D, owner_expansion: Node3D) -> void:
	world = owner_world
	expansion = owner_expansion
	name = "GullwatchCityDistrict"
	_build_watch_quarter_and_gatehouse()
	_build_market_row()
	_build_route_fingerpost()
	_build_ropewalk_and_lower_harbor()
	_build_harbor_quay_and_piers()
	_build_moored_ferry()
	_build_seawatch_climb_route()
	_build_harbor_interiors()
	_build_harbor_cast_and_props()
	_build_nine_lantern_signal_station()


func _ground_y(x: float, z: float) -> float:
	return float(world.call("_terrain_height", x, z))


func _tex(path: String, tint: Color, scale: float = 1.0) -> Material:
	return world.call("_texture_mat", path, tint, scale) as Material


func _mat(tint: Color, roughness: float = 0.85) -> Material:
	return world.call("_mat", tint, roughness) as Material


func _solid(parent: Node3D, size: Vector3, pos: Vector3, mat: Variant) -> MeshInstance3D:
	return world.call("_box", parent, size, pos, mat, true) as MeshInstance3D


func _decor(parent: Node3D, size: Vector3, pos: Vector3, mat: Variant) -> MeshInstance3D:
	return world.call("_box", parent, size, pos, mat, false) as MeshInstance3D


func _build_watch_quarter_and_gatehouse() -> void:
	var stone := _tex("res://textures/dungeon_stone.png", Color(0.68, 0.72, 0.75), 1.4)
	var slate := _tex("res://textures/dungeon_stone.png", Color(0.45, 0.50, 0.54), 1.8)
	var timber := _tex("res://textures/timber_dark.png", Color(0.72, 0.58, 0.40), 1.2)
	var iron := _tex("res://textures/iron_aged.png", Color(0.76, 0.74, 0.68), 1.0)

	# North gatehouse archway linking Westreach hamlet (-285, -28) to Gullwatch Fort (-285, 55).
	var gate_pos := Vector3(-285.0, _ground_y(-285.0, 26.0), 26.0)
	_solid(self, Vector3(14.0, 0.4, 7.5), gate_pos + Vector3(0.0, 0.12, 0.0), slate)
	for side in [-1.0, 1.0]:
		_solid(self, Vector3(3.4, 7.2, 4.2), gate_pos + Vector3(side * 4.8, 3.6, 0.0), stone)
		_decor(self, Vector3(4.0, 0.65, 4.8), gate_pos + Vector3(side * 4.8, 7.45, 0.0), slate)
		_decor(self, Vector3(0.24, 2.2, 0.24), gate_pos + Vector3(side * 2.9, 1.2, -2.3), iron)
	_solid(self, Vector3(7.0, 2.1, 3.6), gate_pos + Vector3(0.0, 5.9, 0.0), stone)
	_decor(self, Vector3(7.4, 0.5, 4.0), gate_pos + Vector3(0.0, 7.2, 0.0), timber)

	# Paved Watch Plaza slabs leading from the gatehouse to Gullwatch Fort courtyard.
	for step_i in range(6):
		var pz := 30.0 + float(step_i) * 4.2
		var py := _ground_y(-285.0, pz)
		_solid(self, Vector3(9.5, 0.34, 4.1), Vector3(-285.0, py + 0.06, pz), slate)

	# Fort courtyard lantern posts (2 warm lights total here).
	for side in [-1.0, 1.0]:
		var lx: float = -285.0 + float(side) * 6.5
		var lz := 39.0
		var ly := _ground_y(lx, lz)
		_decor(self, Vector3(0.22, 3.4, 0.22), Vector3(lx, ly + 1.7, lz), iron)
		_decor(self, Vector3(0.45, 0.55, 0.45), Vector3(lx, ly + 3.45, lz), _mat(Color(1.0, 0.68, 0.32), 0.35))
		var lantern := OmniLight3D.new()
		lantern.position = Vector3(lx, ly + 3.4, lz)
		lantern.light_color = Color(1.0, 0.69, 0.36)
		lantern.light_energy = 1.25
		lantern.omni_range = 16.0
		add_child(lantern)


func _build_market_row() -> void:
	var timber := _tex("res://textures/timber_dark.png", Color(0.76, 0.60, 0.42), 1.1)
	var stone := _tex("res://textures/dungeon_stone.png", Color(0.72, 0.70, 0.65), 1.3)
	var stall_colors := [
		Color(0.44, 0.23, 0.17), # Smoked fish & salt goods
		Color(0.20, 0.32, 0.35), # Rope & chandlery
		Color(0.45, 0.36, 0.19)  # Provisions & lanterns
	]
	var stall_positions := [
		Vector3(-297.0, 0.0, 8.0),
		Vector3(-273.0, 0.0, 8.0),
		Vector3(-297.0, 0.0, -4.0)
	]
	for idx in range(stall_positions.size()):
		var pos: Vector3 = stall_positions[idx]
		pos.y = _ground_y(pos.x, pos.z)
		var awning := _mat(stall_colors[idx], 0.92)
		_solid(self, Vector3(5.2, 0.28, 3.8), pos + Vector3(0.0, 0.10, 0.0), stone)
		_solid(self, Vector3(4.6, 1.05, 1.3), pos + Vector3(0.0, 0.62, 0.85), timber)
		for px in [-2.2, 2.2]:
			for pz in [-1.5, 1.5]:
				_decor(self, Vector3(0.18, 2.8, 0.18), pos + Vector3(px, 1.45, pz), timber)
		var canopy := _decor(self, Vector3(5.2, 0.16, 3.8), pos + Vector3(0.0, 2.85, 0.0), awning)
		canopy.rotation.x = 0.12
		# Crates & barrels beside each stall.
		_solid(self, Vector3(0.9, 0.85, 0.9), pos + Vector3(2.9, 0.42, -0.5), timber)
		_solid(self, Vector3(0.75, 0.75, 0.75), pos + Vector3(-2.8, 0.38, 0.6), timber)

	# Authored town buildings along Market Row & Harbor Bluff.
	_build_townhouse(Vector3(-304.0, 0.0, 48.0), Vector2(9.2, 8.2), Color(0.32, 0.35, 0.37), "GULLWATCH HARBOR ARCHIVE")
	_build_townhouse(Vector3(-272.0, 0.0, 22.0), Vector2(10.0, 8.4), Color(0.42, 0.31, 0.22), "TIDEWATCH INN")
	_build_townhouse(Vector3(-271.0, 0.0, -8.0), Vector2(8.0, 7.0), Color(0.35, 0.33, 0.30), "")


func _build_route_fingerpost() -> void:
	var post := Node3D.new()
	post.name = "GullwatchRouteFingerpost"
	post.position = Vector3(-309.0, _ground_y(-309.0, 20.0), 20.0)
	add_child(post)

	var timber := _tex("res://textures/timber_dark.png", Color(0.66, 0.49, 0.32), 1.0)
	var iron := _tex("res://textures/iron_aged.png", Color(0.67, 0.62, 0.50), 1.0)
	var post_mesh := _decor(post, Vector3(0.28, 3.2, 0.28), Vector3(0.0, 1.6, 0.0), timber)
	post_mesh.name = "Post"
	for direction in [
		{"name": "GateMarket", "text": "GATE / MARKET  >", "y": 2.25},
		{"name": "QuayFerry", "text": "<  QUAY / FERRY", "y": 1.42},
	]:
		var board_y := float(direction["y"])
		var board := _decor(post, Vector3(3.3, 0.68, 0.18), Vector3(0.0, board_y, 0.0), timber)
		board.name = str(direction["name"], "Board")
		_decor(post, Vector3(3.0, 0.08, 0.20), Vector3(0.0, board_y - 0.29, -0.02), iron)
		var label := Label3D.new()
		label.name = str(direction["name"], "Label")
		label.text = str(direction["text"])
		label.position = Vector3(0.0, board_y, -0.12)
		label.font_size = 20
		label.outline_size = 5
		label.modulate = Color(0.96, 0.86, 0.66)
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		post.add_child(label)


func _build_townhouse(pos: Vector3, footprint: Vector2, tint: Color, sign_text: String) -> void:
	pos.y = _ground_y(pos.x, pos.z)
	var wall_mat := _mat(tint, 0.90)
	var roof_mat := _mat(tint.darkened(0.45), 0.88)
	var timber := _tex("res://textures/timber_dark.png", Color(0.72, 0.56, 0.38), 1.0)
	_solid(self, Vector3(footprint.x, 5.2, footprint.y), pos + Vector3(0.0, 2.6, 0.0), wall_mat)
	var roof := PrismMesh.new()
	roof.size = Vector3(footprint.x + 1.1, 2.6, footprint.y + 0.9)
	var roof_mesh := MeshInstance3D.new()
	roof_mesh.mesh = roof
	roof_mesh.position = pos + Vector3(0.0, 6.45, 0.0)
	roof_mesh.material_override = roof_mat
	add_child(roof_mesh)
	# Timber framing, door, warm windows.
	_decor(self, Vector3(footprint.x + 0.25, 0.24, footprint.y + 0.25), pos + Vector3(0.0, 5.1, 0.0), timber)
	_decor(self, Vector3(1.4, 2.4, 0.16), pos + Vector3(0.0, 1.2, -footprint.y * 0.5 - 0.08), timber)
	for wx in [-footprint.x * 0.28, footprint.x * 0.28]:
		_decor(self, Vector3(1.0, 0.95, 0.14), pos + Vector3(wx, 3.1, -footprint.y * 0.5 - 0.08), _mat(Color(0.88, 0.64, 0.30), 0.4))
	if not sign_text.is_empty():
		var board := Label3D.new()
		board.text = sign_text
		board.position = pos + Vector3(0.0, 4.4, -footprint.y * 0.5 - 0.35)
		board.font_size = 24
		board.outline_size = 6
		board.modulate = Color(0.95, 0.83, 0.58)
		add_child(board)


func _build_ropewalk_and_lower_harbor() -> void:
	# A narrow working quarter fills the gap between Market Row and the quay.
	# Keep the three buildings separated so the market-to-water route stays open.
	var timber := _tex("res://textures/timber_dark.png", Color(0.70, 0.54, 0.37), 1.25)
	var stone := _tex("res://textures/dungeon_stone.png", Color(0.54, 0.56, 0.54), 1.45)
	var iron := _tex("res://textures/iron_aged.png", Color(0.58, 0.57, 0.52), 1.0)
	var canvas := _mat(Color(0.36, 0.27, 0.20), 0.96)

	# The Ropewalk is long and low, with an exterior loading gallery. Its open
	# yard makes the building read differently from the compact market houses.
	var rope_pos := Vector3(-326.0, _ground_y(-326.0, 17.0), 17.0)
	_solid(self, Vector3(15.8, 0.38, 7.2), rope_pos + Vector3(0.0, 0.17, 0.0), stone)
	_solid(self, Vector3(14.5, 3.5, 5.7), rope_pos + Vector3(0.0, 2.05, 0.0), timber)
	var rope_roof := PrismMesh.new()
	rope_roof.size = Vector3(16.2, 2.2, 7.4)
	var rope_roof_mesh := MeshInstance3D.new()
	rope_roof_mesh.mesh = rope_roof
	rope_roof_mesh.position = rope_pos + Vector3(0.0, 4.7, 0.0)
	rope_roof_mesh.material_override = _mat(Color(0.28, 0.22, 0.17), 0.92)
	add_child(rope_roof_mesh)
	# Carved timber braces make the long roofline legible from the road.
	for bx in [-6.4, -3.2, 0.0, 3.2, 6.4]:
		_decor(self, Vector3(0.22, 4.4, 0.24), rope_pos + Vector3(bx, 2.2, -3.0), timber)
		_decor(self, Vector3(0.18, 0.18, 6.4), rope_pos + Vector3(bx, 3.8, 0.0), timber)
	# Loading gallery and a roofed hand-crank for twisting wet hemp.
	_solid(self, Vector3(12.8, 0.28, 2.1), rope_pos + Vector3(0.0, 1.0, 4.8), stone)
	for px in [-5.7, -2.0, 2.0, 5.7]:
		_solid(self, Vector3(0.24, 2.8, 0.24), rope_pos + Vector3(px, 1.4, 5.7), timber)
	_solid(self, Vector3(12.8, 0.22, 0.22), rope_pos + Vector3(0.0, 2.75, 5.7), timber)
	_decor(self, Vector3(0.30, 2.4, 0.30), rope_pos + Vector3(4.2, 1.4, 4.6), iron)
	_decor(self, Vector3(1.5, 0.20, 0.20), rope_pos + Vector3(4.2, 2.5, 4.6), iron)
	var rope_sign := Label3D.new()
	rope_sign.text = "THE ROPEWALK  ·  TIDE WORKS"
	rope_sign.position = rope_pos + Vector3(0.0, 3.3, -3.0)
	rope_sign.font_size = 20
	rope_sign.outline_size = 5
	rope_sign.modulate = Color(0.90, 0.78, 0.57)
	add_child(rope_sign)
	world.call("_make_interactable", "Ropewalk Shift Slate", Vector3(-334.0, 0.0, 12.7), "inspect", "A slate records paired shifts and equal rope lengths. Beside the last name, someone has written: 'The tide can take a boat. It cannot take a wage twice.'")

	# A tight two-storey net loft with a projecting upper room and covered stair.
	# The upper mass is intentionally offset, so the skyline is not a row of
	# identical pitched blocks.
	var loft_pos := Vector3(-313.0, _ground_y(-313.0, 30.0), 30.0)
	_solid(self, Vector3(8.8, 4.2, 8.0), loft_pos + Vector3(0.0, 2.1, 0.0), stone)
	_solid(self, Vector3(6.5, 2.8, 6.0), loft_pos + Vector3(-0.8, 5.4, 0.0), timber)
	var loft_roof := PrismMesh.new()
	loft_roof.size = Vector3(7.2, 1.9, 6.8)
	var loft_roof_mesh := MeshInstance3D.new()
	loft_roof_mesh.mesh = loft_roof
	loft_roof_mesh.position = loft_pos + Vector3(-0.8, 7.7, 0.0)
	loft_roof_mesh.material_override = _mat(Color(0.25, 0.29, 0.30), 0.88)
	add_child(loft_roof_mesh)
	# Projecting shutter bay and covered exterior stair hint at an enterable loft.
	_solid(self, Vector3(2.7, 2.6, 1.25), loft_pos + Vector3(0.8, 5.0, -4.35), timber)
	for step_i in range(7):
		var stair_z := 3.2 - float(step_i) * 0.65
		_solid(self, Vector3(1.8, 0.28, 0.82), loft_pos + Vector3(5.0, 0.45 + float(step_i) * 0.43, stair_z), timber)
	for rail_z in [-0.8, 3.8]:
		_decor(self, Vector3(0.12, 3.4, 0.12), loft_pos + Vector3(5.65, 1.65, rail_z), timber)
	_solid(self, Vector3(2.2, 0.18, 4.7), loft_pos + Vector3(5.6, 3.25, 1.5), timber)
	world.call("_make_interactable", "Net Loft Drying Rack", Vector3(-307.8, 0.0, 31.0), "inspect", "Heavy nets hang above the spring tide. One is woven with paired knots like a courier's route cord.")

	# The Salt Ledger Shed uses a low shed roof and stone footings rather than
	# another full-height house. Its battered lintel suggests repeated flooding.
	var shed_pos := Vector3(-340.0, _ground_y(-340.0, 18.0), 18.0)
	_solid(self, Vector3(9.4, 0.42, 7.2), shed_pos + Vector3(0.0, 0.20, 0.0), stone)
	_solid(self, Vector3(8.4, 3.0, 6.4), shed_pos + Vector3(0.0, 1.8, 0.0), timber)
	var shed_roof := PrismMesh.new()
	shed_roof.size = Vector3(10.1, 1.35, 7.5)
	var shed_roof_mesh := MeshInstance3D.new()
	shed_roof_mesh.mesh = shed_roof
	shed_roof_mesh.position = shed_pos + Vector3(0.0, 3.9, 0.0)
	shed_roof_mesh.rotation.z = -0.12
	shed_roof_mesh.material_override = _mat(Color(0.32, 0.26, 0.20), 0.94)
	add_child(shed_roof_mesh)
	for x_offset in [-3.1, 3.1]:
		_solid(self, Vector3(0.45, 4.0, 0.45), shed_pos + Vector3(x_offset, 2.0, 3.2), stone)
		_decor(self, Vector3(0.18, 0.18, 6.8), shed_pos + Vector3(x_offset, 3.5, 0.0), timber)
	# A visible tide mark, stacked ledgers, and a covered side counter give the
	# shed a specific harbor purpose without another expensive light or actor.
	_decor(self, Vector3(0.08, 1.45, 0.08), shed_pos + Vector3(-4.4, 0.75, -3.3), iron)
	_decor(self, Vector3(0.65, 0.78, 0.55), shed_pos + Vector3(-4.25, 0.48, -3.2), timber)
	_decor(self, Vector3(4.4, 0.14, 1.8), shed_pos + Vector3(0.0, 2.75, 4.2), canvas)
	world.call("_make_interactable", "Salt Ledger Tide Mark", Vector3(-344.0, 0.0, 14.2), "inspect", "Three flood lines are cut into the shed post. The highest is dated to the night a passenger column vanished from the harbor book.")

	if is_instance_valid(expansion):
		expansion.call("_create_interior_door", "Gullwatch Ropewalk", Vector3(-326.0, 0.0, 12.7), Vector3.ZERO, "A long, warm workroom where hemp is combed, twisted, and measured against the harbor's tide board.")


func _build_harbor_quay_and_piers() -> void:
	var stone := _tex("res://textures/dungeon_stone.png", Color(0.62, 0.65, 0.68), 1.6)
	var timber := _tex("res://textures/timber_dark.png", Color(0.70, 0.54, 0.38), 1.4)
	var iron := _tex("res://textures/iron_aged.png", Color(0.68, 0.68, 0.66), 1.0)

	# Stepped stone causeway descending from the Harbor Archive bluff (-312, 42)
	# down to the Western Quay (-356, 42) and out onto the main ferry pier (-382, 42).
	var quay_y := _ground_y(-354.0, 42.0) + 0.35
	# Use many short treads rather than nine high risers. The original 0.94 m
	# steps were difficult to climb, and the straight interpolation dipped
	# beneath the natural hillside near the middle of the route.
	var stair_count := 25
	var stair_start_x := -314.0
	var stair_end_x := -352.4
	var stair_start_y := _ground_y(stair_start_x, 42.0)
	for i in range(stair_count):
		var t := float(i) / float(stair_count - 1)
		var sx := lerpf(stair_start_x, stair_end_x, t)
		var line_surface := lerpf(stair_start_y, quay_y, t) + 0.15
		var terrain_clearance := _ground_y(sx, 42.0) + 0.15
		var step_surface := maxf(line_surface, terrain_clearance)
		_solid(self, Vector3(2.0, 1.4, 7.6), Vector3(sx, step_surface - 0.7, 42.0), stone)

	# Main Stone Quay deck along the coast.
	_solid(self, Vector3(18.0, 4.2, 44.0), Vector3(-358.0, quay_y - 2.1, 42.0), stone)
	# Quay parapet posts & mooring bollards.
	for bz in [24.0, 34.0, 50.0, 60.0]:
		_solid(self, Vector3(0.65, 1.1, 0.65), Vector3(-365.5, quay_y + 0.55, bz), iron)

	# Timber Ferry Pier extending west out over the harbor water (x: -367..-392, z: 42).
	var pier_y := quay_y - 0.35
	_solid(self, Vector3(26.0, 0.45, 7.2), Vector3(-379.0, pier_y, 42.0), timber)
	# Bridge step from Quay down to Pier.
	_solid(self, Vector3(2.4, 0.45, 7.2), Vector3(-366.8, lerpf(quay_y, pier_y, 0.5) - 0.1, 42.0), timber)
	# Pier pilings down to sea floor.
	for px in [-370.0, -378.0, -386.0, -391.0]:
		for pz in [38.8, 45.2]:
			_decor(self, Vector3(0.48, 16.0, 0.48), Vector3(px, pier_y - 7.8, pz), timber)

	# Secondary North Fishing Pier (x: -367..-384, z: 24).
	_solid(self, Vector3(18.0, 0.40, 4.8), Vector3(-375.5, pier_y, 24.0), timber)
	for px in [-370.0, -377.0, -383.0]:
		for pz in [22.0, 26.0]:
			_decor(self, Vector3(0.40, 15.0, 0.40), Vector3(px, pier_y - 7.4, pz), timber)

	# Wooden cargo crane & stacked crates on the Quay.
	_solid(self, Vector3(0.65, 7.2, 0.65), Vector3(-360.0, quay_y + 3.6, 54.0), timber)
	var boom := _decor(self, Vector3(6.2, 0.42, 0.42), Vector3(-363.0, quay_y + 6.4, 54.0), timber)
	boom.rotation.z = -0.32
	_solid(self, Vector3(1.5, 1.3, 1.5), Vector3(-355.0, quay_y + 0.65, 52.0), timber)
	_solid(self, Vector3(1.2, 1.1, 1.2), Vector3(-353.4, quay_y + 0.55, 52.8), timber)

	# Harbor pier lantern (light #3 of <=4).
	_decor(self, Vector3(0.24, 3.8, 0.24), Vector3(-376.0, pier_y + 1.9, 45.0), iron)
	_decor(self, Vector3(0.45, 0.55, 0.45), Vector3(-376.0, pier_y + 3.9, 45.0), _mat(Color(1.0, 0.72, 0.36), 0.35))
	var pier_light := OmniLight3D.new()
	pier_light.position = Vector3(-376.0, pier_y + 3.8, 45.0)
	pier_light.light_color = Color(1.0, 0.70, 0.36)
	pier_light.light_energy = 1.4
	pier_light.omni_range = 18.0
	add_child(pier_light)
	_build_widow_tide_orrery(quay_y, timber, stone, iron)


func _build_widow_tide_orrery(quay_y: float, timber: Material, stone: Material, iron: Material) -> void:
	# A climbable tide-reading post gives the harbor a skyline landmark and a
	# practical reason to understand its erased ferry manifest. It sits on the
	# outer edge of the quay, clear of the tested road-to-pier walking line.
	var center := Vector3(-357.4, quay_y, 58.2)
	var footing := _solid(self, Vector3(4.5, 0.28, 4.5), center + Vector3(0.0, 0.14, 0.0), stone)
	footing.name = "WidowTideOrreryFooting"
	var rail_mat := _mat(Color(0.24, 0.27, 0.28), 0.78)
	var brass_mat := _mat(Color(0.68, 0.48, 0.23), 0.42)
	var faded_red := _mat(Color(0.48, 0.20, 0.16), 0.72)
	var tower_height := 5.0
	var top_center := center + Vector3(0.0, tower_height, 0.0)
	var deck := CylinderMesh.new()
	deck.top_radius = 1.78
	deck.bottom_radius = 1.78
	deck.height = 0.32
	deck.radial_segments = 12
	deck.rings = 1
	var deck_visual := MeshInstance3D.new()
	deck_visual.name = "OrreryRoundLookoutDeck"
	deck_visual.mesh = deck
	deck_visual.position = top_center
	deck_visual.material_override = timber
	add_child(deck_visual)
	var deck_body := StaticBody3D.new()
	deck_body.name = "OrreryLookoutDeckCollision"
	deck_body.position = top_center
	add_child(deck_body)
	var deck_collision := CollisionShape3D.new()
	var deck_shape := CylinderShape3D.new()
	deck_shape.radius = 1.72
	deck_shape.height = 0.32
	deck_collision.shape = deck_shape
	deck_body.add_child(deck_collision)
	var platform_surface_y := top_center.y + 0.20

	# Tapered oak legs and diagonal iron braces create a narrow, open frame
	# instead of another solid tower box.
	for sx in [-1.28, 1.28]:
		for sz in [-1.28, 1.28]:
			var leg_mesh := CylinderMesh.new()
			leg_mesh.top_radius = 0.10
			leg_mesh.bottom_radius = 0.22
			leg_mesh.height = tower_height
			leg_mesh.radial_segments = 7
			var leg := MeshInstance3D.new()
			leg.mesh = leg_mesh
			leg.position = center + Vector3(sx, tower_height * 0.5, sz)
			leg.material_override = timber
			add_child(leg)
			var foot := _solid(self, Vector3(0.46, 0.50, 0.46), center + Vector3(sx, 0.25, sz), stone)
			foot.name = "OrreryStoneFoot"
	for level in [1.55, 3.45]:
		for side in [-1.0, 1.0]:
			var brace := _decor(self, Vector3(3.65, 0.10, 0.11), center + Vector3(0.0, level, side * 1.28), iron)
			brace.rotation.z = 0.22 * side
			var crossbrace := _decor(self, Vector3(3.65, 0.08, 0.10), center + Vector3(side * 1.28, level, 0.0), iron)
			crossbrace.rotation.x = 0.22 * side
	
	# Three short parapet rails protect the landing; the east quarter stays open
	# for the ladder. The access route is explicit and can be descended again.
	for side in [-1.0, 1.0]:
		_decor(self, Vector3(2.8, 0.13, 0.13), top_center + Vector3(side * 1.1, 0.52, -1.14), rail_mat)
		_decor(self, Vector3(2.8, 0.13, 0.13), top_center + Vector3(side * 1.1, 0.52, 1.14), rail_mat)
	_decor(self, Vector3(0.13, 0.13, 2.4), top_center + Vector3(-1.30, 0.52, 0.0), rail_mat)
	for rail_x in [-0.42, 0.42]:
		_decor(self, Vector3(0.10, tower_height - 0.25, 0.10), center + Vector3(2.26, (tower_height - 0.25) * 0.5, rail_x), timber)
	for rung in range(10):
		_decor(self, Vector3(0.13, 0.09, 0.92), center + Vector3(2.20, 0.38 + float(rung) * 0.46, 0.0), iron)
	var lower_rung := Vector3(center.x + 2.18, center.y + 0.10, center.z)
	var upper_rung := Vector3(center.x + 1.30, platform_surface_y + 0.08, center.z)
	var climb := Area3D.new()
	climb.name = "WidowTideOrreryLadder"
	climb.add_to_group("player_interaction_targets")
	climb.position = lower_rung
	climb.set_meta("interactable", "traversal_route")
	climb.set_meta("traversal_start", lower_rung)
	climb.set_meta("traversal_destination", upper_rung)
	climb.set_meta("traversal_label", "WIDOW'S TIDE ORRERY")
	climb.set_meta("traversal_facing", Vector3(-1.0, 0.0, 0.0))
	var climb_shape := CollisionShape3D.new()
	var climb_sphere := SphereShape3D.new()
	climb_sphere.radius = 0.82
	climb_shape.shape = climb_sphere
	climb_shape.position.y = 0.95
	climb.add_child(climb_shape)
	add_child(climb)
	var descend := Area3D.new()
	descend.name = "WidowTideOrreryDescent"
	descend.add_to_group("player_interaction_targets")
	descend.position = upper_rung
	descend.set_meta("interactable", "traversal_route")
	descend.set_meta("traversal_start", upper_rung)
	descend.set_meta("traversal_destination", lower_rung)
	descend.set_meta("traversal_label", "GULLWATCH QUAY")
	descend.set_meta("traversal_facing", Vector3(1.0, 0.0, 0.0))
	var descend_shape := CollisionShape3D.new()
	var descend_sphere := SphereShape3D.new()
	descend_sphere.radius = 0.72
	descend_shape.shape = descend_sphere
	descend_shape.position.y = 0.9
	descend.add_child(descend_shape)
	add_child(descend)

	# Brass tide ring, eight enamel marks, and a wind vane can be read from the
	# harbor road; it has no added light cost and draws only on its small platform.
	var dial_center := top_center + Vector3(0.0, 0.47, 0.0)
	var dial_base := CylinderMesh.new()
	dial_base.top_radius = 1.02
	dial_base.bottom_radius = 1.12
	dial_base.height = 0.20
	dial_base.radial_segments = 12
	var dial := MeshInstance3D.new()
	dial.mesh = dial_base
	dial.position = dial_center
	dial.material_override = stone
	add_child(dial)
	var tide_ring := TorusMesh.new()
	tide_ring.inner_radius = 0.82
	tide_ring.outer_radius = 0.94
	tide_ring.rings = 3
	tide_ring.ring_segments = 16
	var ring_visual := MeshInstance3D.new()
	ring_visual.mesh = tide_ring
	ring_visual.position = dial_center + Vector3(0.0, 0.19, 0.0)
	ring_visual.rotation.x = PI * 0.5
	ring_visual.material_override = brass_mat
	add_child(ring_visual)
	for tick in range(8):
		var angle := TAU * float(tick) / 8.0
		var tick_pos := dial_center + Vector3(cos(angle) * 0.70, 0.17, sin(angle) * 0.70)
		var tide_mark := SphereMesh.new()
		tide_mark.radius = 0.11
		tide_mark.height = 0.20
		var mark := MeshInstance3D.new()
		mark.mesh = tide_mark
		mark.position = tick_pos
		mark.material_override = faded_red if tick == 0 or tick == 4 else brass_mat
		add_child(mark)
	var vane_post := CylinderMesh.new()
	vane_post.top_radius = 0.06
	vane_post.bottom_radius = 0.10
	vane_post.height = 1.35
	var vane := MeshInstance3D.new()
	vane.mesh = vane_post
	vane.position = top_center + Vector3(0.0, 1.12, 0.0)
	vane.material_override = iron
	add_child(vane)
	var arrow := _decor(self, Vector3(1.45, 0.08, 0.14), top_center + Vector3(0.0, 1.83, 0.0), brass_mat)
	arrow.rotation.y = -0.48
	var pennant := _decor(self, Vector3(0.62, 0.36, 0.08), top_center + Vector3(0.55, 1.78, 0.0), faded_red)
	pennant.rotation.y = -0.48
	var title := Label3D.new()
	title.text = "THE WIDOW'S TIDE ORRERY"
	title.position = top_center + Vector3(0.0, 2.16, -1.05)
	title.font_size = 22
	title.outline_size = 5
	title.modulate = Color(0.91, 0.77, 0.50)
	add_child(title)
	world.call("_make_interactable", "Widow's Tide Orrery", Vector3(upper_rung.x, upper_rung.y - _ground_y(upper_rung.x, upper_rung.z), upper_rung.z), "inspect", "The eight tide marks correspond to the island's witness shores. At the west bearing, a notch points away from the charted route: the ferries once carried families through a narrow channel the Crown omitted from its winter manifests.")
	var gauge := world.get_node_or_null("Widow's Tide Orrery") as Area3D
	if gauge != null:
		var generic_marker := gauge.get_node_or_null("MeshInstance3D") as MeshInstance3D
		if generic_marker != null:
			generic_marker.visible = false


func _build_moored_ferry() -> void:
	var hull_mat := _tex("res://textures/timber_dark.png", Color(0.56, 0.42, 0.28), 1.2)
	var deck_mat := _tex("res://textures/timber_dark.png", Color(0.76, 0.62, 0.44), 1.4)
	var sail_mat := _mat(Color(0.84, 0.79, 0.68), 0.94)
	var iron := _tex("res://textures/iron_aged.png", Color(0.70, 0.70, 0.68), 1.0)

	var quay_y := _ground_y(-354.0, 42.0) + 0.35
	var deck_y := quay_y - 0.15
	var ship_pos := Vector3(-384.0, deck_y, 50.5)

	# Walkable hull & deck moored alongside the main pier.
	_solid(self, Vector3(16.0, 2.2, 5.4), ship_pos + Vector3(0.0, -1.0, 0.0), hull_mat)
	_solid(self, Vector3(14.6, 0.28, 4.6), ship_pos + Vector3(0.0, 0.16, 0.0), deck_mat)
	# Bow & stern rails + cabin.
	_solid(self, Vector3(4.2, 1.9, 3.6), ship_pos + Vector3(4.8, 1.05, 0.0), hull_mat)
	var gangplank_center_x := -382.5
	var gangplank_width := 2.2
	var rail_left_x := ship_pos.x - 7.8
	var rail_right_x := ship_pos.x + 7.8
	var opening_left_x := gangplank_center_x - gangplank_width * 0.5
	var opening_right_x := gangplank_center_x + gangplank_width * 0.5
	var left_rail_width := opening_left_x - rail_left_x
	var right_rail_width := rail_right_x - opening_right_x
	_solid(
		self,
		Vector3(left_rail_width, 0.7, 0.24),
		Vector3(rail_left_x + left_rail_width * 0.5, ship_pos.y + 0.55, ship_pos.z - 2.35),
		hull_mat
	)
	_solid(
		self,
		Vector3(right_rail_width, 0.7, 0.24),
		Vector3(opening_right_x + right_rail_width * 0.5, ship_pos.y + 0.55, ship_pos.z - 2.35),
		hull_mat
	)
	_solid(self, Vector3(15.6, 0.7, 0.24), ship_pos + Vector3(0.0, 0.55, 2.35), hull_mat)
	# Gangplank connecting pier (z=45.6) to ferry deck (z=48.2).
	var pier_top := quay_y - 0.35 + 0.225
	var ferry_top := deck_y + 0.30
	var gangplank_top := lerpf(pier_top, ferry_top, 0.5)
	_solid(self, Vector3(gangplank_width, 0.18, 3.8), Vector3(gangplank_center_x, gangplank_top - 0.09, 46.8), deck_mat)

	# Mast, yardarm, furled sail, and ship banner.
	_decor(self, Vector3(0.36, 10.5, 0.36), ship_pos + Vector3(-1.2, 5.2, 0.0), hull_mat)
	_decor(self, Vector3(0.24, 0.24, 6.2), ship_pos + Vector3(-1.2, 8.2, 0.0), hull_mat)
	_decor(self, Vector3(0.55, 1.6, 5.4), ship_pos + Vector3(-1.45, 7.1, 0.0), sail_mat)
	_decor(self, Vector3(0.16, 1.8, 0.16), ship_pos + Vector3(-6.8, 1.1, 0.0), iron)

	var ship_label := Label3D.new()
	ship_label.text = "GULLWATCH PACKET"
	ship_label.position = ship_pos + Vector3(4.8, 2.7, 0.0)
	ship_label.font_size = 24
	ship_label.outline_size = 6
	ship_label.modulate = Color(0.94, 0.84, 0.62)
	add_child(ship_label)

	var outcome_sign := Node3D.new()
	outcome_sign.name = "TavinFerryOutcomeSign"
	outcome_sign.position = ship_pos + Vector3(4.8, 1.1, -1.95)
	add_child(outcome_sign)
	_ferry_outcome_panel = _decor(
		outcome_sign,
		Vector3(3.4, 1.0, 0.14),
		Vector3.ZERO,
		_mat(Color(0.22, 0.25, 0.26), 0.9)
	)
	_ferry_outcome_panel.name = "OutcomeSlate"
	_ferry_outcome_panel.visible = false
	_ferry_outcome_label = Label3D.new()
	_ferry_outcome_label.name = "OutcomeLabel"
	_ferry_outcome_label.position = Vector3(0.0, 0.0, -0.09)
	_ferry_outcome_label.font_size = 22
	_ferry_outcome_label.outline_size = 5
	_ferry_outcome_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_ferry_outcome_label.visible = false
	outcome_sign.add_child(_ferry_outcome_label)


func set_tavin_ferry_outcome(outcome_id: String) -> bool:
	var outcomes := {
		"tavin_ferry_sealed": ["SEALED MANIFEST", Color(0.94, 0.84, 0.62)],
		"tavin_ferry_false_tally": ["FALSE TALLY", Color(0.91, 0.48, 0.35)],
		"tavin_ferry_public_challenge": ["PUBLIC CHALLENGE", Color(0.56, 0.82, 0.91)],
	}
	if not outcomes.has(outcome_id) or not is_instance_valid(_ferry_outcome_label) or not is_instance_valid(_ferry_outcome_panel):
		return false

	var outcome: Array = outcomes[outcome_id]
	if str(_ferry_outcome_label.get_meta("outcome_id", "")) == outcome_id:
		return true
	_ferry_outcome_label.text = outcome[0]
	_ferry_outcome_label.modulate = outcome[1]
	_ferry_outcome_panel.visible = true
	_ferry_outcome_label.visible = true
	_ferry_outcome_label.set_meta("outcome_id", outcome_id)
	return true

func clear_tavin_ferry_outcome() -> void:
	if is_instance_valid(_ferry_outcome_panel):
		_ferry_outcome_panel.visible = false
	if is_instance_valid(_ferry_outcome_label):
		_ferry_outcome_label.visible = false
		_ferry_outcome_label.set_meta("outcome_id", "")


func _build_seawatch_climb_route() -> void:
	var stone := _tex("res://textures/dungeon_stone.png", Color(0.64, 0.68, 0.70), 1.4)
	var ladder_wood := _tex("res://textures/timber_dark.png", Color(0.76, 0.60, 0.42), 1.0)
	var iron := _tex("res://textures/iron_aged.png", Color(0.75, 0.73, 0.66), 1.0)

	# Sea-Watch Bastion lookout tower on the western fort edge (-301, 66).
	# Keep the climbable bastion clear of the pre-existing north-west fort
	# tower at (-299, 67), whose solid wall used to occupy the ladder landing.
	var bx := -306.0
	var bz := 55.0
	var by := _ground_y(bx, bz)
	_solid(self, Vector3(4.8, 5.2, 4.8), Vector3(bx, by + 2.6, bz), stone)
	var deck_y := by + 5.32
	_solid(self, Vector3(5.6, 0.26, 5.6), Vector3(bx, deck_y, bz), ladder_wood)
	for rx in [-2.5, 2.5]:
		for rz in [-2.5, 2.5]:
			_solid(self, Vector3(0.20, 0.90, 0.20), Vector3(bx + rx, deck_y + 0.45, bz + rz), ladder_wood)
	_solid(self, Vector3(5.2, 0.16, 0.16), Vector3(bx, deck_y + 0.86, bz + 2.5), ladder_wood)
	_decor(self, Vector3(0.45, 0.75, 0.45), Vector3(bx - 1.8, deck_y + 0.45, bz - 1.8), iron)

	# Authored climb ladder on the east face (x = bx + 2.48).
	var lower_rung := Vector3(bx + 3.05, by + 0.08, bz)
	var upper_rung := Vector3(bx + 1.85, deck_y + 0.18, bz)
	var climb_up := Area3D.new()
	climb_up.name = "GullwatchBastionLadder"
	climb_up.add_to_group("player_interaction_targets")
	climb_up.position = lower_rung
	climb_up.set_meta("interactable", "traversal_route")
	climb_up.set_meta("traversal_start", lower_rung)
	climb_up.set_meta("traversal_destination", upper_rung)
	climb_up.set_meta("traversal_label", "GULLWATCH SEA-WATCH BASTION")
	climb_up.set_meta("traversal_facing", Vector3(-1.0, 0.0, 0.0))
	var up_shape := CollisionShape3D.new()
	var up_sphere := SphereShape3D.new()
	up_sphere.radius = 0.85
	up_shape.shape = up_sphere
	up_shape.position.y = 1.0
	climb_up.add_child(up_shape)
	add_child(climb_up)

	for r_side in [-0.45, 0.45]:
		_decor(self, Vector3(0.14, 5.4, 0.14), Vector3(bx + 2.52, by + 2.7, bz + r_side), ladder_wood)
	for rung_i in range(11):
		_decor(self, Vector3(0.16, 0.12, 1.05), Vector3(bx + 2.54, by + 0.35 + float(rung_i) * 0.46, bz), ladder_wood)

	var climb_down := Area3D.new()
	climb_down.name = "GullwatchBastionLanding"
	climb_down.add_to_group("player_interaction_targets")
	climb_down.position = upper_rung
	climb_down.set_meta("interactable", "traversal_route")
	climb_down.set_meta("traversal_start", upper_rung)
	climb_down.set_meta("traversal_destination", lower_rung)
	climb_down.set_meta("traversal_label", "GULLWATCH COURTYARD")
	climb_down.set_meta("traversal_facing", Vector3(-1.0, 0.0, 0.0))
	var down_shape := CollisionShape3D.new()
	var down_sphere := SphereShape3D.new()
	down_sphere.radius = 0.72
	down_shape.shape = down_sphere
	down_shape.position.y = 1.05
	climb_down.add_child(down_shape)
	add_child(climb_down)

	# Upper lookout clue overlooking the harbor.
	world.call("_make_interactable", "Sea-Watch Spyglass Post", Vector3(bx - 1.4, deck_y + 0.15 - _ground_y(bx - 1.4, bz - 1.4), bz - 1.4), "inspect", "A brass spyglass aimed toward the western sea road. Someone scratched two ferry departure times into the stone parapet.")


func _build_harbor_interiors() -> void:
	if not is_instance_valid(expansion):
		return
	expansion.call("_create_interior_door", "Gullwatch Harbor Archive", Vector3(-304.0, 0.0, 42.6), Vector3.ZERO, "A salt-stained harbor office where cargo tallies and passenger slips are stored.")
	expansion.call("_create_interior_door", "Tidewatch Inn", Vector3(-272.0, 0.0, 16.6), Vector3.ZERO, "A timber harbor inn warmed by driftwood coals, dry coats, and sailors' talk.")


func _build_harbor_cast_and_props() -> void:
	world.call("_make_npc", "Harbor Clerk Maraen", Vector3(-309.0, 0.0, 43.0), Color(0.28, 0.33, 0.39), "Maraen: Cargo weight is stamped in ink. Passenger names only appear when a clerk wants to bill someone twice.")
	world.call("_make_npc", "Dockmaster Hal", Vector3(-355.0, 0.0, 43.0), Color(0.39, 0.31, 0.22), "Hal: The packet sails on the slack tide. Half the crates on that quay arrived after dark with no seal.")
	world.call("_make_npc", "Ferryman Corin", Vector3(-364.0, 0.0, 40.0), Color(0.24, 0.35, 0.36), "Corin: A boy with a patched dispatch case helped us fix the deck lock three nights back. Never gave a family name.")
	world.call("_make_npc", "Archive Keeper Linnet", Vector3(-296.0, 0.0, 48.0), Color(0.36, 0.28, 0.33), "Linnet: Magistrate Rook asked for every duplicate manifest from last winter. Someone already tore out the dates.")
	world.call("_make_npc", "Watchman Garren", Vector3(-284.0, 0.0, 29.0), Color(0.30, 0.34, 0.36), "Garren: Keep clear of the western sea stairs if the wind rises. Edrik wants every stranger logged at the gate.")

	world.call("_make_interactable", "Gullwatch Ferry Manifest", Vector3(-358.0, 0.0, 38.0), "noticeboard", "A slate-framed harbor board listing tide tables, grain shipments, and one scratched-out passenger column.")
	world.call("_make_interactable", "Harbor Tide Bell", Vector3(-363.0, 0.0, 46.5), "bell", "A weathered brass tide bell hung on timber posts to guide ferries through western fog.")
	world.call("_make_interactable", "Bonded Salt Crates", Vector3(-354.0, 0.0, 50.0), "inspect", "Wax-sealed salt crates bearing a Crown customs stamp—yet the crates smell faintly of dry paper and ink.")


func _build_nine_lantern_signal_station() -> void:
	var center := Vector3(-333.0, _ground_y(-333.0, 70.0), 70.0)
	var tower := Node3D.new()
	tower.name = "GullwatchNineLanternSignalTower"
	tower.position = center
	add_child(tower)

	var stone := _tex("res://textures/dungeon_stone.png", Color(0.53, 0.57, 0.59), 1.5)
	var timber := _tex("res://textures/timber_dark.png", Color(0.56, 0.40, 0.27), 1.2)
	var iron := _tex("res://textures/iron_aged.png", Color(0.48, 0.49, 0.47), 1.0)
	var brass := _mat(Color(0.63, 0.43, 0.21), 0.54)
	var amber_glass := _mat(Color(0.83, 0.60, 0.29), 0.42) as StandardMaterial3D
	amber_glass.emission_enabled = true
	amber_glass.emission = Color(0.48, 0.23, 0.07)
	amber_glass.emission_energy_multiplier = 0.55
	var shutter_mat := _mat(Color(0.25, 0.28, 0.29), 0.76)

	# An open counterweight frame keeps the working mechanism visible from the
	# harbor approach instead of turning the signal tower into a solid landmark.
	_solid(tower, Vector3(7.8, 0.38, 7.8), Vector3(0.0, 0.19, 0.0), stone).name = "SignalTowerFooting"
	for sx in [-3.35, 3.35]:
		for sz in [-3.35, 3.35]:
			_solid(tower, Vector3(0.38, 5.9, 0.38), Vector3(sx, 2.95, sz), timber)
			_solid(tower, Vector3(0.72, 0.48, 0.72), Vector3(sx, 0.24, sz), stone)
	for level in [1.9, 4.1]:
		for side in [-1.0, 1.0]:
			var brace := _decor(tower, Vector3(6.1, 0.18, 0.20), Vector3(0.0, level, side * 3.05), timber)
			brace.rotation.z = 0.20 * side
			var crossbrace := _decor(tower, Vector3(6.1, 0.14, 0.18), Vector3(side * 3.05, level, 0.0), iron)
			crossbrace.rotation.x = 0.20 * side

	var platform_surface_y := 6.18
	var platform := _solid(tower, Vector3(7.8, 0.36, 7.8), Vector3(0.0, 6.0, 0.0), timber)
	platform.name = "GullwatchNineLanternPlatform"
	# The east rail stays open for the ladder landing; the other three rails
	# protect the small work deck without closing its view of the harbor.
	_decor(tower, Vector3(7.3, 0.14, 0.14), Vector3(0.0, 6.78, -3.72), iron)
	_decor(tower, Vector3(7.3, 0.14, 0.14), Vector3(0.0, 6.78, 3.72), iron)
	_decor(tower, Vector3(0.14, 0.14, 7.3), Vector3(-3.72, 6.78, 0.0), iron)
	for sx in [-3.45, 3.45]:
		for sz in [-3.45, 3.45]:
			_decor(tower, Vector3(0.18, 1.15, 0.18), Vector3(sx, 6.55, sz), timber)

	# The paired guide ropes, suspended counterweight, and hand drum show what
	# a keeper actually services here. They add no moving actor or dynamic light.
	for rx in [-1.65, -0.55]:
		_decor(tower, Vector3(0.10, 5.1, 0.10), Vector3(rx, 3.25, 0.0), iron)
	_decor(tower, Vector3(1.0, 1.35, 0.82), Vector3(-1.1, 3.05, 0.0), stone)
	var winch := TorusMesh.new()
	winch.inner_radius = 0.52
	winch.outer_radius = 0.64
	winch.rings = 3
	winch.ring_segments = 12
	var winch_mesh := MeshInstance3D.new()
	winch_mesh.name = "SignalShutterHandDrum"
	winch_mesh.mesh = winch
	winch_mesh.position = Vector3(3.12, 1.55, -1.8)
	winch_mesh.rotation.z = -PI * 0.5
	winch_mesh.material_override = brass
	tower.add_child(winch_mesh)
	_decor(tower, Vector3(1.4, 0.14, 0.14), Vector3(3.12, 1.55, -1.8), iron)

	# Nine shuttered lamp housings face the western sea. Their fixed, low-cost
	# geometry makes the signal legible without nine real-time light sources.
	var lantern_array := Node3D.new()
	lantern_array.name = "NineLanternArray"
	lantern_array.position = Vector3(0.0, platform_surface_y, 0.0)
	tower.add_child(lantern_array)
	for lantern_index in range(9):
		var lantern := Node3D.new()
		lantern.name = "SignalLantern%02d" % (lantern_index + 1)
		lantern.add_to_group("gullwatch_nine_lanterns")
		lantern.position = Vector3(-3.44, 0.0, -2.8 + float(lantern_index) * 0.7)
		lantern_array.add_child(lantern)
		_decor(lantern, Vector3(0.48, 0.62, 0.42), Vector3(0.0, 0.34, 0.0), brass)
		var lens := _decor(lantern, Vector3(0.10, 0.40, 0.28), Vector3(-0.29, 0.34, 0.0), amber_glass)
		lens.name = "SignalLens"
		_decor(lantern, Vector3(0.12, 0.50, 0.48), Vector3(-0.33, 0.34, 0.0), shutter_mat)

	var tower_title := Label3D.new()
	tower_title.text = "NINE-LANTERN SIGNAL CROWN"
	tower_title.position = Vector3(0.0, 7.18, -3.78)
	tower_title.font_size = 18
	tower_title.outline_size = 5
	tower_title.modulate = Color(0.91, 0.77, 0.50)
	tower.add_child(tower_title)

	var lower_rung := Vector3(center.x + 4.0, _ground_y(center.x + 4.0, center.z) + 0.08, center.z)
	var upper_rung := center + Vector3(2.4, platform_surface_y + 0.08, 0.0)
	for rail_z in [-0.55, 0.55]:
		_decor(tower, Vector3(0.12, 6.1, 0.12), Vector3(3.95, 3.05, rail_z), timber)
	for rung_index in range(12):
		_decor(tower, Vector3(0.14, 0.11, 1.02), Vector3(3.95, 0.35 + float(rung_index) * 0.49, 0.0), iron)
	_add_signal_route_anchor(tower, "GullwatchSignalCrownLadder", lower_rung, upper_rung, "NINE-LANTERN SIGNAL CROWN", Vector3(-1.0, 0.0, 0.0), 0.82, 0.95)
	_add_signal_route_anchor(tower, "GullwatchSignalCrownLanding", upper_rung, lower_rung, "GULLWATCH LOWER HARBOR", Vector3(-1.0, 0.0, 0.0), 0.74, 0.9)

	world.call(
		"_make_interactable",
		"Nine-Lantern Shutter Register",
		Vector3(center.x + 2.4, 0.0, center.z - 5.1),
		"noticeboard",
		"Nine shutters carry the harbor code. The log records an extra west-facing lamp on the night the passenger book changed; no keeper signed the order, though the counterweight was warm after use."
	)


func _add_signal_route_anchor(
	parent: Node3D,
	anchor_name: String,
	start: Vector3,
	destination: Vector3,
	label: String,
	facing: Vector3,
	radius: float,
	shape_height: float
) -> void:
	var anchor := Area3D.new()
	anchor.name = anchor_name
	anchor.add_to_group("player_interaction_targets")
	anchor.position = start - parent.global_position
	anchor.set_meta("interactable", "traversal_route")
	anchor.set_meta("traversal_start", start)
	anchor.set_meta("traversal_destination", destination)
	anchor.set_meta("traversal_label", label)
	anchor.set_meta("traversal_facing", facing)
	var collision := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = radius
	collision.shape = sphere
	collision.position.y = shape_height
	anchor.add_child(collision)
	parent.add_child(anchor)
