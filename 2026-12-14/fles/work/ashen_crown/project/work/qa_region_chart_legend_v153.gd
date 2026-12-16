extends SceneTree

const Chart := preload("res://scripts/region_chart.gd")
const EXPECTED_KEYS := ["player","charted","sighted","sealed_route"]
const EXPECTED_LABELS := ["PLAYER","CHARTED","SIGHTED / RUMORED","SEALED ROUTE"]

var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var chart := Chart.new()
	root.add_child(chart)
	await process_frame
	_expect(chart.has_method("_draw_legend"),"the chart provides a CanvasItem legend draw pass")
	_expect(chart.has_method("_draw_legend_symbol"),"each keyed chart state has a CanvasItem symbol renderer")

	for chart_size in [Vector2(350.0,250.0),Vector2(500.0,330.0)]:
		chart.size = chart_size
		await process_frame
		_check_layout(chart,chart_size,true)

	chart.size = Vector2(260.0,180.0)
	await process_frame
	_check_layout(chart,Vector2(260.0,180.0),false)

	chart.call("set_regions",[{"id":"valdris","name":"Valdris","position":Vector2(0.48,0.50)}],["valdris"],"valdris")
	_expect(chart.get("discovered") == ["valdris"],"drawing/layout metadata does not alter discovered region state")
	_expect(chart.get("selected_id") == "valdris","drawing/layout metadata does not alter region selection")
	chart.free()

	if failures.is_empty():
		print("REGION_CHART_LEGEND_V153_PASS: symbol key, compact/normal sizing, narrow wrapping, and discovery state")
		quit(0)
	else:
		push_error("REGION_CHART_LEGEND_V153_FAIL count=%d" % failures.size())
		quit(1)


func _check_layout(chart: Control, chart_size: Vector2, expect_single_row: bool) -> void:
	var layout: Dictionary = chart.call("_legend_layout")
	var bounds: Rect2 = layout.get("bounds",Rect2())
	var items: Array = layout.get("items",[])
	_expect(items.size() == EXPECTED_KEYS.size(),"the legend contains all four chart symbol/state entries")
	_expect(int(layout.get("font_size",0)) >= 8,"legend labels retain the compact readable type size")
	_expect(bounds.position.x >= 0.0 and bounds.position.y >= 0.0,"the legend panel begins inside the chart")
	_expect(bounds.end.x <= chart_size.x and bounds.end.y <= chart_size.y,"the legend panel stays within compact and normal chart bounds")
	if expect_single_row:
		var padding: Vector2 = chart.get("chart_padding")
		_expect(bounds.end.y <= padding.y+3.0,"the legend stays in the chart's quiet top margin")
		_expect(int(layout.get("rows",0)) == 1,"the supported compact and normal sizes keep the legend to one line")
	else:
		_expect(int(layout.get("rows",0)) > 1,"the legend wraps when chart width is constrained")

	for index in range(mini(items.size(),EXPECTED_KEYS.size())):
		var item: Dictionary = items[index]
		_expect(str(item.get("key","")) == EXPECTED_KEYS[index],"legend symbol order identifies the player, charted, sighted/rumored, and sealed route")
		_expect(str(item.get("label","")) == EXPECTED_LABELS[index],"each legend symbol has an explicit state label")
		var label_position: Vector2 = item.get("label_position",Vector2(-1.0,-1.0))
		_expect(label_position.x >= bounds.position.x and label_position.x < bounds.end.x,"legend labels begin inside the panel")
		_expect(label_position.y <= bounds.end.y,"legend labels fit the panel height")
		var symbol_center: Vector2 = item.get("symbol_center",Vector2(-1.0,-1.0))
		_expect(symbol_center.x >= bounds.position.x and symbol_center.x <= bounds.end.x,"legend symbols fit the panel width")


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error(message)
