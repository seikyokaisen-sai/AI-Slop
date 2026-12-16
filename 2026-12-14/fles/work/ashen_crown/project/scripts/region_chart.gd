extends Control

const LAND := Color(0.24,0.29,0.27,0.96)
const SHORE := Color(0.62,0.52,0.36,0.92)
const ROAD := Color(0.78,0.66,0.46,0.70)
const LEGEND_ITEMS := [
	{"key":"player","label":"PLAYER"},
	{"key":"charted","label":"CHARTED"},
	{"key":"sighted","label":"SIGHTED / RUMORED"},
	{"key":"sealed_route","label":"SEALED ROUTE"}
]
const LEGEND_FONT_SIZE := 8

var regions: Array[Dictionary] = []
var routes: Array[Array] = []
var discovered: Array[String] = []
var scouted: Array[String] = []
var rumored: Array[String] = []
var selected_id := "valdris"
var player_position := Vector2(-1,-1)
var chart_padding := Vector2(24,20)
var topography_paths: Dictionary = {
	"northern_spine": [
		Vector2(0.41,0.36),Vector2(0.44,0.30),Vector2(0.49,0.26),
		Vector2(0.55,0.25),Vector2(0.61,0.28),Vector2(0.67,0.32),Vector2(0.72,0.36)
	],
	"western_river": [
		Vector2(0.69,0.34),Vector2(0.64,0.38),Vector2(0.59,0.42),
		Vector2(0.54,0.47),Vector2(0.49,0.51),Vector2(0.44,0.56),
		Vector2(0.40,0.62),Vector2(0.36,0.67),Vector2(0.33,0.70)
	],
	"eastern_river": [
		Vector2(0.70,0.35),Vector2(0.75,0.39),Vector2(0.79,0.44),
		Vector2(0.80,0.49),Vector2(0.78,0.54),Vector2(0.75,0.59),
		Vector2(0.72,0.64),Vector2(0.69,0.68),Vector2(0.67,0.72)
	]
}

func set_regions(new_regions: Array, discovered_ids: Array, selected: String, new_routes: Array = [], rumored_ids: Array = [], scouted_ids: Array = []) -> void:
	regions.clear()
	for entry in new_regions:
		regions.append(entry.duplicate(true))
	discovered.clear()
	for region_id in discovered_ids:
		discovered.append(str(region_id))
	scouted.clear()
	for region_id in scouted_ids:
		scouted.append(str(region_id))
	rumored.clear()
	for region_id in rumored_ids:
		rumored.append(str(region_id))
	routes.clear()
	for route in new_routes:
		routes.append(route.duplicate(true))
	selected_id = selected
	queue_redraw()

func set_player_position(position: Vector2) -> void:
	player_position = position
	queue_redraw()

func _draw() -> void:
	var bounds := Rect2(Vector2.ZERO,size)
	draw_rect(bounds,Color(0.71,0.66,0.54,0.96),true)
	draw_rect(bounds,Color(0.36,0.31,0.23,0.95),false,2.0)
	var inner := Rect2(chart_padding,size-chart_padding*2.0)
	for line in range(1,7):
		var x := inner.position.x + inner.size.x * float(line) / 7.0
		draw_line(Vector2(x,inner.position.y),Vector2(x,inner.end.y),Color(0.32,0.34,0.30,0.11),1.0)
	for line in range(1,5):
		var y := inner.position.y + inner.size.y * float(line) / 5.0
		draw_line(Vector2(inner.position.x,y),Vector2(inner.end.x,y),Color(0.32,0.34,0.30,0.11),1.0)
	_draw_landmasses(inner)
	_draw_topography(inner)
	_draw_routes(inner)
	for entry in regions:
		_draw_region(entry,inner)
	_draw_compass(inner)
	_draw_legend()

func _legend_layout() -> Dictionary:
	var font := ThemeDB.fallback_font
	var available_width := maxf(0.0,size.x-16.0)
	var item_widths: Array[float] = []
	for item in LEGEND_ITEMS:
		item_widths.append(13.0 + 4.0 + font.get_string_size(item.label,HORIZONTAL_ALIGNMENT_LEFT,-1,LEGEND_FONT_SIZE).x)
	var gap := 8.0
	var one_row_width := gap * float(LEGEND_ITEMS.size()-1)
	for item_width in item_widths:
		one_row_width += item_width
	var rows := 1
	var columns := LEGEND_ITEMS.size()
	var content_width := one_row_width
	if one_row_width > available_width-10.0:
		rows = 2
		columns = 2
		var first_column_width := maxf(item_widths[0],item_widths[2])
		var second_column_width := maxf(item_widths[1],item_widths[3])
		content_width = first_column_width + second_column_width + gap
		if content_width > available_width-10.0:
			rows = LEGEND_ITEMS.size()
			columns = 1
			content_width = 0.0
			for item_width in item_widths:
				content_width = maxf(content_width,item_width)
	var legend_width := minf(available_width,content_width+10.0)
	var row_height := 13.0
	var legend_rect := Rect2(Vector2(7.0,4.0),Vector2(legend_width,float(rows)*row_height+5.0))
	var item_layouts: Array[Dictionary] = []
	var first_column_width := maxf(item_widths[0],item_widths[2]) if rows == 2 else 0.0
	for index in range(LEGEND_ITEMS.size()):
		var row := index if rows == LEGEND_ITEMS.size() else int(index / columns)
		var column := 0 if columns == 1 else index % columns
		var x := legend_rect.position.x+5.0
		if rows == 1:
			for previous in range(index):
				x += item_widths[previous]+gap
		elif columns == 2 and column == 1:
			x += first_column_width+gap
		var baseline := legend_rect.position.y+10.0+float(row)*row_height
		item_layouts.append({
			"key":LEGEND_ITEMS[index].key,
			"label":LEGEND_ITEMS[index].label,
			"symbol_center":Vector2(x+4.0,baseline-3.0),
			"label_position":Vector2(x+13.0,baseline),
			"row":row
		})
	return {"bounds":legend_rect,"items":item_layouts,"rows":rows,"font_size":LEGEND_FONT_SIZE}

func _draw_legend() -> void:
	var layout := _legend_layout()
	var bounds: Rect2 = layout.bounds
	draw_rect(bounds,Color(0.15,0.14,0.12,0.84),true)
	draw_rect(bounds,Color(0.49,0.40,0.27,0.86),false,1.0)
	for item in layout.items:
		_draw_legend_symbol(str(item.key),item.symbol_center)
		draw_string(ThemeDB.fallback_font,item.label_position,str(item.label),HORIZONTAL_ALIGNMENT_LEFT,-1,int(layout.font_size),Color(0.89,0.82,0.67,0.94))

func _draw_legend_symbol(key: String, center: Vector2) -> void:
	match key:
		"player":
			draw_circle(center,4.0,Color(0.12,0.11,0.09,0.95))
			draw_circle(center,2.7,Color(0.86,0.32,0.23,0.97))
			draw_circle(center,1.0,Color(0.99,0.85,0.63,1.0))
		"charted":
			draw_circle(center,3.8,Color(0.12,0.14,0.12,0.95))
			draw_circle(center,2.5,Color(0.84,0.72,0.49,0.97))
		"sighted":
			draw_circle(center,2.7,Color(0.13,0.15,0.14,0.65))
			draw_arc(center,4.0,0.0,TAU,20,Color(0.52,0.67,0.63,0.92),1.0,true)
		"sealed_route":
			for segment in range(3):
				var start := center+Vector2(-6.0+float(segment)*5.0,0.0)
				draw_line(start,start+Vector2(3.0,0.0),Color(0.69,0.58,0.40,0.94),1.4,true)

func _geographic_paths() -> Dictionary:
	return topography_paths.duplicate(true)

func _draw_topography(area: Rect2) -> void:
	var paths := topography_paths
	var spine := _map_path(paths["northern_spine"],area)
	draw_polyline(spine,Color(0.28,0.21,0.13,0.24),4.0,true)
	draw_polyline(spine,Color(0.83,0.68,0.42,0.70),1.15,true)
	for path_name in ["western_river","eastern_river"]:
		var river := _map_path(paths[path_name],area)
		draw_polyline(river,Color(0.83,0.86,0.79,0.48),3.0,true)
		draw_polyline(river,Color(0.19,0.42,0.47,0.78),1.25,true)

func _map_path(normalized_path: Array, area: Rect2) -> PackedVector2Array:
	var mapped := PackedVector2Array()
	for normalized_point in normalized_path:
		var point: Vector2 = normalized_point
		mapped.append(_map_point(point,area))
	return mapped

func _draw_landmasses(area: Rect2) -> void:
	var main_coast := PackedVector2Array([
		_map_point(Vector2(0.31,0.57),area),_map_point(Vector2(0.28,0.48),area),
		_map_point(Vector2(0.31,0.42),area),_map_point(Vector2(0.37,0.37),area),
		_map_point(Vector2(0.40,0.25),area),_map_point(Vector2(0.47,0.20),area),
		_map_point(Vector2(0.51,0.24),area),_map_point(Vector2(0.57,0.17),area),
		_map_point(Vector2(0.63,0.22),area),_map_point(Vector2(0.66,0.34),area),
		_map_point(Vector2(0.74,0.35),area),_map_point(Vector2(0.80,0.42),area),
		_map_point(Vector2(0.91,0.42),area),_map_point(Vector2(0.91,0.55),area),
		_map_point(Vector2(0.79,0.59),area),_map_point(Vector2(0.68,0.60),area),
		_map_point(Vector2(0.62,0.69),area),_map_point(Vector2(0.56,0.73),area),
		_map_point(Vector2(0.53,0.88),area),_map_point(Vector2(0.47,0.90),area),
		_map_point(Vector2(0.44,0.76),area),_map_point(Vector2(0.39,0.71),area),
		_map_point(Vector2(0.32,0.70),area)
	])
	_draw_closed_polygon(main_coast,LAND,SHORE,2.0)
	# Separate shores can be appended for later story-revealed islands without
	# changing discovery, map input, region selection, or save compatibility.
	var crownscar_isle := PackedVector2Array([
		_map_point(Vector2(0.87,0.28),area),_map_point(Vector2(0.94,0.27),area),
		_map_point(Vector2(0.96,0.34),area),_map_point(Vector2(0.92,0.39),area),
		_map_point(Vector2(0.86,0.36),area)
	])
	_draw_closed_polygon(crownscar_isle,Color(0.27,0.29,0.29,0.94),Color(0.67,0.61,0.49,0.72),1.5)
	var vesper_isle := PackedVector2Array([
		_map_point(Vector2(0.73,0.08),area),_map_point(Vector2(0.80,0.07),area),
		_map_point(Vector2(0.84,0.13),area),_map_point(Vector2(0.78,0.17),area),
		_map_point(Vector2(0.72,0.14),area)
	])
	_draw_closed_polygon(vesper_isle,Color(0.27,0.34,0.34,0.88),Color(0.64,0.76,0.70,0.65),1.4)
	for entry in regions:
		var outline = entry.get("landmass_outline",[])
		if not (outline is Array) or outline.size() < 3:
			continue
		if not discovered.has(str(entry.get("id",""))) and not scouted.has(str(entry.get("id",""))):
			continue
		var shore := PackedVector2Array()
		for point in outline:
			if point is Vector2:
				shore.append(_map_point(point,area))
		if shore.size() >= 3:
			_draw_closed_polygon(shore,entry.get("landmass_color",Color(0.27,0.32,0.31,0.9)),entry.get("shore_color",SHORE),1.5)
	draw_string(ThemeDB.fallback_font,_map_point(Vector2(0.35,0.25),area),"ASH RIDGES",HORIZONTAL_ALIGNMENT_LEFT,-1,9,Color(0.90,0.83,0.65,0.42))
	draw_string(ThemeDB.fallback_font,_map_point(Vector2(0.33,0.67),area),"PEATWATER",HORIZONTAL_ALIGNMENT_LEFT,-1,9,Color(0.77,0.86,0.82,0.39))
	draw_string(ThemeDB.fallback_font,_map_point(Vector2(0.76,0.59),area),"IRON ROAD",HORIZONTAL_ALIGNMENT_LEFT,-1,9,Color(0.92,0.69,0.48,0.40))

func _draw_closed_polygon(points: PackedVector2Array, fill: Color, outline: Color, width: float) -> void:
	draw_colored_polygon(points,fill)
	draw_polyline(points,outline,width,true)
	if points.size() > 2:
		draw_line(points[points.size()-1],points[0],outline,width,true)

func _draw_routes(area: Rect2) -> void:
	var positions := {}
	for entry in regions:
		positions[str(entry.id)] = entry.position
	var route_list := routes if not routes.is_empty() else [["westreach","greyfen"],["greyfen","valdris"],["valdris","cinderwatch"],
		["cinderwatch","sunmere"],["valdris","blackpine"],["blackpine","highcrown"],
		["valdris","southwatch"],["sunmere","crownscar"],["highcrown","vesper"]]
	for route in route_list:
		if not positions.has(route[0]) or not positions.has(route[1]):
			continue
		var from_known := discovered.has(str(route[0]))
		var to_known := discovered.has(str(route[1]))
		var route_color := ROAD if from_known and to_known else Color(0.33,0.33,0.29,0.32)
		var a: Vector2 = _map_point(positions[route[0]],area)
		var b: Vector2 = _map_point(positions[route[1]],area)
		var sections := maxi(1,int(a.distance_to(b) / 11.0))
		for section in range(sections):
			if section % 2 == 1:
				continue
			var start := a.lerp(b,float(section)/float(sections))
			var end := a.lerp(b,minf(1.0,float(section+1)/float(sections)))
			draw_line(start,end,route_color,1.5,true)

func _draw_region(entry: Dictionary, area: Rect2) -> void:
	var point := _map_point(entry.position,area)
	var id := str(entry.id)
	var known := discovered.has(id)
	var sighted := scouted.has(id)
	var is_rumored := rumored.has(id)
	var is_selected := id == selected_id
	if not known:
		var marker_name := "?"
		var marker_color := Color(0.78,0.69,0.52,0.72)
		if sighted or is_rumored:
			for candidate in regions:
				if str(candidate.get("id","")) == id:
					marker_name = str(candidate.get("name","?" )).to_upper()
					break
			marker_color = Color(0.52,0.67,0.63,0.88) if sighted else Color(0.49,0.43,0.32,0.70)
		draw_circle(point,6.0,Color(0.13,0.15,0.14,0.54))
		draw_arc(point,7.2,0.0,TAU,20,marker_color,1.0,true)
		if sighted:
			for candidate in regions:
				if str(candidate.get("id","")) == id and (candidate.has("gate") or candidate.has("gate_requirement")):
					if _gate_is_locked(candidate): marker_name += "  ·  SEALED"
					else: marker_name += "  ·  SEEN"
					break
		draw_string(ThemeDB.fallback_font,point+Vector2(9,3.8),marker_name,HORIZONTAL_ALIGNMENT_LEFT,-1,9,marker_color)
		return
	var tint := Color(0.84,0.72,0.49,0.97)
	if id == "greyfen": tint = Color(0.55,0.77,0.70)
	elif id == "cinderwatch": tint = Color(0.88,0.48,0.30)
	elif id == "highcrown": tint = Color(0.72,0.84,0.93)
	elif id == "southwatch" or id == "vesper": tint = Color(0.58,0.82,0.84)
	elif id == "crownscar": tint = Color(0.78,0.80,0.76)
	draw_circle(point,7.0 if is_selected else 5.0,Color(0.10,0.12,0.11,0.94))
	draw_circle(point,4.0 if is_selected else 2.7,tint)
	if is_selected:
		draw_arc(point,10.0,0.0,TAU,24,Color(0.93,0.78,0.49,0.88),1.5,true)
	var label := str(entry.name).to_upper()
	if (entry.has("gate") or entry.has("gate_requirement")) and _gate_is_locked(entry):
		label += "  ·  SEALED"
	draw_string(ThemeDB.fallback_font,point+Vector2(9,-7),label,HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color(0.12,0.15,0.13,0.93))

func _gate_is_locked(entry: Dictionary) -> bool:
	var requirement = entry.get("gate_requirement",{})
	if requirement is Dictionary and not requirement.is_empty():
		var property_name := str(requirement.get("property",""))
		var flag_name := str(requirement.get("flag",""))
		if not property_name.is_empty() and _game_bool_property(property_name):
			return false
		if not flag_name.is_empty() and _game_flag(flag_name):
			return false
		return true
	match str(entry.get("gate","")):
		"crownscar": return not _game_flag("crownscar_unlocked")
		"vesper": return not _game_flag("vesper_route_open")
		"heartfire": return not _game_bool_property("final_arena_active")
	return false

func _game_bool_property(property_name: String) -> bool:
	var root := get_tree().current_scene
	return is_instance_valid(root) and bool(root.get(property_name))

func _game_flag(flag_name: String) -> bool:
	var root := get_tree().current_scene
	if not is_instance_valid(root):
		return false
	var flags = root.get("world_flags")
	return flags is Array and flags.has(flag_name)

func _draw_compass(area: Rect2) -> void:
	var origin := Vector2(area.end.x-25,area.position.y+27)
	draw_circle(origin,17.0,Color(0.13,0.16,0.15,0.55))
	draw_line(origin+Vector2(0,10),origin-Vector2(0,12),Color(0.83,0.70,0.47,0.92),1.5)
	draw_line(origin-Vector2(7,2),origin+Vector2(7,2),Color(0.83,0.70,0.47,0.72),1.0)
	draw_string(ThemeDB.fallback_font,origin+Vector2(-3.5,-19),"N",HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color(0.16,0.19,0.17,0.9))
	if player_position.x >= 0.0 and player_position.y >= 0.0:
		var marker := _map_point(player_position,area)
		draw_circle(marker,9.0,Color(0.12,0.11,0.09,0.84))
		draw_circle(marker,5.8,Color(0.86,0.32,0.23,0.97))
		draw_circle(marker,2.2,Color(0.99,0.85,0.63,1.0))

func _map_point(normalized: Vector2, area: Rect2) -> Vector2:
	return area.position + Vector2(normalized.x*area.size.x,normalized.y*area.size.y)
