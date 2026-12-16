extends SceneTree

const Catalog := preload("res://scripts/world_sector_catalog.gd")

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("SECTOR SCALE CHECK FAILED: " + message)

func _contains_rect(outer: Rect2, inner: Rect2) -> bool:
	return outer.position.x <= inner.position.x \
		and outer.position.y <= inner.position.y \
		and outer.end.x >= inner.end.x \
		and outer.end.y >= inner.end.y

func _run() -> void:
	var planned_bounds: Rect2 = Catalog.planned_mainland_bounds()
	var expected_edge := Catalog.SECTOR_SIZE_METERS * float(Catalog.MAINLAND_GRID_COLUMNS)
	var mainland_km2 := planned_bounds.size.x * planned_bounds.size.y / 1_000_000.0
	var island_km2 := 0.0
	for chunk_id in ["crownscar_isle", "vesper_isle"]:
		var chunk: Dictionary = Catalog.CHUNKS[chunk_id]
		island_km2 += float(chunk["width"]) * float(chunk["depth"]) / 1_000_000.0
	var nominal_envelope_sum_km2 := mainland_km2 + island_km2
	_expect(is_equal_approx(planned_bounds.size.x, expected_edge), "mainland width must equal the planned sector count × sector size")
	_expect(is_equal_approx(planned_bounds.size.y, expected_edge), "mainland depth must equal the planned sector count × sector size")
	_expect(is_equal_approx(mainland_km2, 21.233664), "9 × 9 mainland envelope should be about 21.23 km²")
	_expect(is_equal_approx(island_km2, 0.524288), "two planned 512 m island envelopes should sum to about 0.52 km²")
	_expect(nominal_envelope_sum_km2 >= 20.0 and nominal_envelope_sum_km2 <= 25.0, "nominal mainland-plus-island envelope sum should fit the 20–25 km² target range (%.3f km²); this is not unique land area" % nominal_envelope_sum_km2)
	_expect(is_equal_approx(nominal_envelope_sum_km2, 21.757952), "nominal envelope sum should total about 21.76 km²; this is not unique land area")
	_expect(Catalog.MAINLAND_GRID_COLUMNS * Catalog.MAINLAND_GRID_ROWS == 81, "planned mainland must enumerate 81 sectors")
	var planned_ids: Array[String] = Catalog.planned_mainland_sector_ids()
	_expect(planned_ids.size() == 81, "planned sector id list must contain 81 entries")
	var unique_ids := {}
	for sector_id in planned_ids:
		unique_ids[sector_id] = true
	_expect(unique_ids.size() == planned_ids.size(), "planned sector ids must be unique")
	_expect(planned_ids.front() == "eld_mainland/w04_n04", "planned grid begins at the documented northwest sector")
	_expect(planned_ids.back() == "eld_mainland/e04_s04", "planned grid ends at the documented southeast sector")
	_expect(is_equal_approx(planned_bounds.position.x, -2048.0) and is_equal_approx(planned_bounds.position.y, -2048.0), "planned bounds should straddle current map coordinates")
	_expect(_contains_rect(planned_bounds, Catalog.current_terrain_bounds()), "current terrain envelope must remain inside the future mainland bounds")
	_expect(_contains_rect(planned_bounds, Catalog.current_coast_bounds()), "current coast must remain inside the future mainland bounds")
	for entry in Catalog.CURRENT_REGIONS:
		if str(entry["chunk"]) == "eld_mainland":
			var values: Array = entry["bounds"]
			var region_bounds := Rect2(Vector2(float(values[0]), float(values[1])), Vector2(float(values[2]), float(values[3])))
			_expect(_contains_rect(planned_bounds, region_bounds), "current mainland region must fit planned envelope: " + str(entry["id"]))
	var current_ids: Array[String] = Catalog.current_mainland_sector_ids()
	var expected_current := ["eld_mainland/w01_n01", "eld_mainland/e00_n01", "eld_mainland/w01_s00", "eld_mainland/e00_s00"]
	_expect(current_ids == expected_current, "current authored terrain must keep its existing four sector IDs")
	_expect(float(Catalog.CHUNKS["eld_mainland"]["width"]) == expected_edge and float(Catalog.CHUNKS["eld_mainland"]["depth"]) == expected_edge, "mainland chunk metadata must match 9 × 9 planned extent")
	_expect(is_equal_approx(float(Catalog.CHUNKS["eld_mainland"]["planned_min_x"]), planned_bounds.position.x) and is_equal_approx(float(Catalog.CHUNKS["eld_mainland"]["planned_min_z"]), planned_bounds.position.y), "planned spatial bounds must be explicit without changing zero-anchored sector IDs")
	var crownscar_bounds := Rect2(Vector2(float(Catalog.CHUNKS["crownscar_isle"]["origin_x"]), float(Catalog.CHUNKS["crownscar_isle"]["origin_z"])), Vector2(float(Catalog.CHUNKS["crownscar_isle"]["width"]), float(Catalog.CHUNKS["crownscar_isle"]["depth"])))
	var vesper_bounds := Rect2(Vector2(float(Catalog.CHUNKS["vesper_isle"]["origin_x"]), float(Catalog.CHUNKS["vesper_isle"]["origin_z"])), Vector2(float(Catalog.CHUNKS["vesper_isle"]["width"]), float(Catalog.CHUNKS["vesper_isle"]["depth"])))
	_expect(planned_bounds.intersects(crownscar_bounds) and planned_bounds.intersects(vesper_bounds), "current planned island envelopes overlap mainland bounds and must remain a spatial-contract gate")
	_expect(Catalog.CHUNKS["heartfire_instance"]["label"] == "Heartfire Arena", "Heartfire remains a separate instance and is not counted as open-world acreage")
	if failures.is_empty():
		print("SECTOR_SCALE_V143_PASS mainland_envelope=%.3f km2 island_envelopes=%.3f km2 nominal_sum=%.3f km2 unique_land=unresolved sectors=%d current_ids_preserved=yes" % [mainland_km2, island_km2, nominal_envelope_sum_km2, planned_ids.size()])
		quit(0)
	else:
		print("SECTOR_SCALE_V143_FAIL count=%d" % failures.size())
		quit(1)
