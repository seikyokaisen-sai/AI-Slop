extends SceneTree

const Chart := preload("res://scripts/region_chart.gd")

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var chart := Chart.new()

	var paths: Dictionary = chart.call("_geographic_paths")
	_check_geographic_paths(paths)

	var regions: Array[Dictionary] = [
		{"id":"valdris","name":"Valdris","position":Vector2(0.48,0.50)},
		{"id":"blackpine","name":"Blackpine","position":Vector2(0.47,0.32)},
		{"id":"crownscar","name":"Crownscar","position":Vector2(0.88,0.34)},
		{"id":"unmapped","name":"Unmapped Vale","position":Vector2(0.36,0.44)}
	]
	var routes: Array[Array] = [["valdris","blackpine"]]
	chart.call("set_regions", regions, ["valdris"], "valdris", routes, ["crownscar"], ["blackpine"])
	chart.size = Vector2(640.0, 360.0)
	root.add_child(chart)
	await process_frame
	_expect(chart.discovered == ["valdris"], "only discovered IDs remain in the discovered state")
	_expect(chart.scouted == ["blackpine"], "scouted IDs remain distinct from discovered IDs")
	_expect(chart.rumored == ["crownscar"], "rumored IDs remain distinct from discovered IDs")
	_expect(not chart.discovered.has("unmapped"), "unknown regions stay undiscovered")
	_expect(chart.selected_id == "valdris", "topography does not change the selected region")
	_expect(chart.routes.size() == 1 and chart.routes[0] == ["valdris","blackpine"], "existing route data is preserved")
	_expect(chart.call("_geographic_paths") == paths, "geographic paths do not depend on region discovery state")

	regions[0]["name"] = "Changed Source Data"
	routes[0].append("unmapped")
	_expect(str(chart.regions[0].get("name","")) == "Valdris", "region inputs remain defensively copied")
	_expect(chart.routes[0] == ["valdris","blackpine"], "route inputs remain defensively copied")
	chart.call("set_player_position", Vector2(0.48,0.50))
	_expect(chart.player_position == Vector2(0.48,0.50), "the player marker position remains independent")

	chart.call("set_regions", [{"id":"unmapped","name":"Unmapped Vale","position":Vector2(0.36,0.44)}], [], "unmapped", [["unmapped","missing"]])
	await process_frame
	_expect(chart.discovered.is_empty() and not chart.discovered.has("unmapped"), "refreshing an unknown region does not reveal it")
	_expect(chart.call("_geographic_paths") == paths, "the same topography remains when all regions are unknown")
	chart.free()

	if failures.is_empty():
		print("REGION_TOPOGRAPHY_V150_PASS paths=3 discovery_privacy=preserved routes=preserved player_marker=independent")
		quit(0)
	else:
		push_error("REGION_TOPOGRAPHY_V150_FAIL count=%d" % failures.size())
		quit(1)


func _check_geographic_paths(paths: Dictionary) -> void:
	_expect(paths.size() == 3, "the chart generates one spine and two watershed paths")
	for path_name in ["northern_spine","western_river","eastern_river"]:
		if not paths.has(path_name):
			_expect(false, "%s path is present" % path_name)
			continue
		var path: Array = paths[path_name]
		_expect(path.size() >= 7, "%s has enough points to communicate its geographic course" % path_name)
		for value in path:
			var point: Vector2 = value
			_expect(point.x >= 0.0 and point.x <= 1.0 and point.y >= 0.0 and point.y <= 1.0, "%s stays within chart coordinates" % path_name)

	var spine: Array = paths.get("northern_spine", [])
	var west: Array = paths.get("western_river", [])
	var east: Array = paths.get("eastern_river", [])
	if spine.size() >= 2 and west.size() >= 2 and east.size() >= 2:
		var spine_start: Vector2 = spine[0]
		var spine_end: Vector2 = spine[spine.size()-1]
		var west_start: Vector2 = west[0]
		var west_end: Vector2 = west[west.size()-1]
		var east_start: Vector2 = east[0]
		var east_end: Vector2 = east[east.size()-1]
		_expect(spine_start.x < spine_end.x and _min_path_y(spine) < 0.30, "the northern spine traverses the upper island")
		_expect(_distance_to_path(spine, west[0]) < 0.05, "the western river begins at the northern watershed")
		_expect(_distance_to_path(spine, east[0]) < 0.05, "the eastern river begins at the northern watershed")
		_expect(west_end.x < west_start.x and west_end.y > west_start.y, "the western river drains toward the southwest")
		_expect(east_end.y > east_start.y, "the eastern river drains toward the south")


func _distance_to_path(path: Array, value: Variant) -> float:
	var point: Vector2 = value
	var closest := INF
	for index in range(path.size()-1):
		var start: Vector2 = path[index]
		var finish: Vector2 = path[index+1]
		var segment := finish-start
		var length_squared := segment.length_squared()
		if length_squared <= 0.000001:
			closest = minf(closest, point.distance_to(start))
		else:
			var t := clampf((point-start).dot(segment)/length_squared, 0.0, 1.0)
			closest = minf(closest, point.distance_to(start+segment*t))
	return closest


func _min_path_y(path: Array) -> float:
	var result := 1.0
	for value in path:
		var point: Vector2 = value
		result = minf(result, point.y)
	return result


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error(message)
