extends RefCounted
class_name WorldSpatialContract

const NORTH_SPINE := [
	Vector2(-1700.0, -1360.0),
	Vector2(-1180.0, -1120.0),
	Vector2(-620.0, -900.0),
	Vector2(-80.0, -930.0),
	Vector2(440.0, -730.0),
	Vector2(930.0, -420.0),
	Vector2(1280.0, -110.0)
]

const WESTERN_DRAINAGE := [
	Vector2(980.0, -440.0),
	Vector2(650.0, -560.0),
	Vector2(350.0, -500.0),
	Vector2(40.0, -330.0),
	Vector2(-260.0, -120.0),
	Vector2(-520.0, 100.0),
	Vector2(-700.0, 430.0),
	Vector2(-920.0, 720.0),
	Vector2(-1240.0, 800.0),
	Vector2(-1550.0, 760.0),
	Vector2(-1770.0, 680.0)
]

const EASTERN_DRAINAGE := [
	Vector2(980.0, -440.0),
	Vector2(1260.0, -260.0),
	Vector2(1450.0, 20.0),
	Vector2(1320.0, 270.0),
	Vector2(1080.0, 500.0),
	Vector2(790.0, 760.0),
	Vector2(570.0, 1040.0),
	Vector2(430.0, 1370.0),
	Vector2(500.0, 1510.0)
]

const SPINE_HEIGHT_METERS := 46.0
const SPINE_WIDTH_METERS := 340.0
const FLOODPLAIN_DEPTH_METERS := 5.0
const CHANNEL_DEPTH_METERS := 3.2
const FLOODPLAIN_WIDTH_METERS := 240.0
const CHANNEL_WIDTH_METERS := 78.0
const PRESERVATION_BLEND_METERS := 420.0

# These are existing authored footprints. Keep their heightfield unchanged while
# the mainland's surrounding terrain is developed around them.
const PRESERVED_AREAS := [
	Rect2(-690.0, -570.0, 1380.0, 1140.0),
	Rect2(-1536.0, -512.0, 1024.0, 512.0)
]

# A hand-shaped mainland edge. The inset bays and headlands keep the streamed
# land distinct from the rectangular sector-planning envelope.
const MAINLAND_COASTLINE := [
	Vector2(-1410.0, -1900.0),
	Vector2(-1250.0, -1810.0),
	Vector2(-1180.0, -1640.0),
	Vector2(-1380.0, -1510.0),
	Vector2(-1320.0, -1330.0),
	Vector2(-1120.0, -1230.0),
	Vector2(-920.0, -1260.0),
	Vector2(-760.0, -1390.0),
	Vector2(-540.0, -1450.0),
	Vector2(-360.0, -1360.0),
	Vector2(-140.0, -1320.0),
	Vector2(120.0, -1390.0),
	Vector2(390.0, -1280.0),
	Vector2(610.0, -1180.0),
	Vector2(860.0, -1230.0),
	Vector2(1080.0, -1080.0),
	Vector2(1330.0, -900.0),
	Vector2(1450.0, -650.0),
	Vector2(1570.0, -440.0),
	Vector2(1510.0, -220.0),
	Vector2(1710.0, -20.0),
	Vector2(1600.0, 180.0),
	Vector2(1730.0, 390.0),
	Vector2(1550.0, 580.0),
	Vector2(1510.0, 800.0),
	Vector2(1330.0, 920.0),
	Vector2(1250.0, 1130.0),
	Vector2(1080.0, 1290.0),
	Vector2(930.0, 1490.0),
	Vector2(700.0, 1560.0),
	Vector2(500.0, 1510.0),
	Vector2(320.0, 1700.0),
	Vector2(80.0, 1640.0),
	Vector2(-120.0, 1780.0),
	Vector2(-390.0, 1660.0),
	Vector2(-560.0, 1530.0),
	Vector2(-790.0, 1470.0),
	Vector2(-940.0, 1300.0),
	Vector2(-1190.0, 1230.0),
	Vector2(-1400.0, 1020.0),
	Vector2(-1600.0, 900.0),
	Vector2(-1770.0, 680.0),
	Vector2(-1840.0, 420.0),
	Vector2(-1930.0, 230.0),
	Vector2(-1810.0, 20.0),
	Vector2(-1880.0, -210.0),
	Vector2(-1700.0, -420.0),
	Vector2(-1790.0, -640.0),
	Vector2(-1600.0, -840.0),
	Vector2(-1560.0, -1080.0),
	Vector2(-1390.0, -1240.0),
	Vector2(-1430.0, -1470.0),
	Vector2(-1310.0, -1660.0),
	Vector2(-1430.0, -1830.0)
]

const COAST_RAMP_METERS := 128.0
const SHORE_TINT_METERS := 20.0


static func landform_height_delta(point: Vector2) -> float:
	var influence := _landform_influence(point)
	if influence <= 0.0:
		return 0.0
	var ridge_distance := _distance_to_path(point, NORTH_SPINE)
	var spine_gain := 0.82 + 0.18 * (0.5 + 0.5 * sin((point.x + point.y * 0.35) * 0.004))
	var ridge := SPINE_HEIGHT_METERS * spine_gain * exp(-pow(ridge_distance / SPINE_WIDTH_METERS, 2.0))
	var western_valley := _valley_depth(point, WESTERN_DRAINAGE)
	var eastern_valley := _valley_depth(point, EASTERN_DRAINAGE)
	return (ridge - western_valley - eastern_valley) * influence


static func mainland_land_distance(point: Vector2) -> float:
	var inside := false
	var closest_distance := INF
	for index in range(MAINLAND_COASTLINE.size()):
		var start: Vector2 = MAINLAND_COASTLINE[index]
		var end: Vector2 = MAINLAND_COASTLINE[(index + 1) % MAINLAND_COASTLINE.size()]
		var segment := end - start
		var segment_length_squared := segment.length_squared()
		var t := 0.0
		if segment_length_squared > 0.0001:
			t = clampf((point - start).dot(segment) / segment_length_squared, 0.0, 1.0)
		closest_distance = minf(closest_distance, point.distance_to(start + segment * t))
		if (start.y > point.y) != (end.y > point.y):
			var crossing_x := start.x + (point.y - start.y) * (end.x - start.x) / (end.y - start.y)
			if point.x < crossing_x:
				inside = not inside
	if closest_distance <= 0.0001:
		return 0.0
	return closest_distance if inside else -closest_distance


static func is_mainland_land(point: Vector2) -> bool:
	return mainland_land_distance(point) >= 0.0


static func _valley_depth(point: Vector2, path: Array) -> float:
	var distance := _distance_to_path(point, path)
	return FLOODPLAIN_DEPTH_METERS * exp(-pow(distance / FLOODPLAIN_WIDTH_METERS, 2.0)) \
		+ CHANNEL_DEPTH_METERS * exp(-pow(distance / CHANNEL_WIDTH_METERS, 2.0))


static func _landform_influence(point: Vector2) -> float:
	var nearest_preserved_area_distance := INF
	for preserved_area in PRESERVED_AREAS:
		nearest_preserved_area_distance = minf(nearest_preserved_area_distance, _distance_to_rect(point, preserved_area))
	var t := clampf(nearest_preserved_area_distance / PRESERVATION_BLEND_METERS, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func _distance_to_rect(point: Vector2, rect: Rect2) -> float:
	var nearest := Vector2(
		clampf(point.x, rect.position.x, rect.end.x),
		clampf(point.y, rect.position.y, rect.end.y)
	)
	return point.distance_to(nearest)


static func _distance_to_path(point: Vector2, path: Array) -> float:
	var closest_distance := INF
	for index in range(path.size() - 1):
		var start: Vector2 = path[index]
		var end: Vector2 = path[index + 1]
		var segment := end - start
		var segment_length_squared := segment.length_squared()
		if segment_length_squared <= 0.0001:
			closest_distance = minf(closest_distance, point.distance_to(start))
			continue
		var t := clampf((point - start).dot(segment) / segment_length_squared, 0.0, 1.0)
		closest_distance = minf(closest_distance, point.distance_to(start + segment * t))
	return closest_distance
