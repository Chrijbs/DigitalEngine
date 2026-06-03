class_name RouteSegmentBadge2D
extends PanelContainer

@export var title_label_path: NodePath = ^"Margin/VBox/TitleLabel"
@export var range_label_path: NodePath = ^"Margin/VBox/RangeLabel"
@export var locked_color := Color(0.46, 0.55, 0.62, 1.0)
@export var active_color := Color(0.52, 0.64, 0.94, 1.0)
@export var completed_color := Color(0.62, 0.72, 0.26, 1.0)

@onready var title_label: Label = get_node_or_null(title_label_path) as Label
@onready var range_label: Label = get_node_or_null(range_label_path) as Label


func set_segment(segment: Variant, state := "active") -> void:
	var title := ""
	var start_distance := 0.0
	var end_distance := -1.0
	if segment is Dictionary:
		title = String(segment.get("display_name", ""))
		start_distance = float(segment.get("start_distance", 0.0))
		end_distance = float(segment.get("end_distance", -1.0))
	elif segment is Resource:
		title = _resource_string(segment, &"display_name")
		start_distance = float(_resource_property(segment, &"start_distance", 0.0))
		end_distance = float(_resource_property(segment, &"end_distance", -1.0))
	var color := _state_color(state)
	if title_label != null:
		title_label.text = title
		title_label.add_theme_color_override("font_color", color)
	if range_label != null:
		range_label.text = _range_text(start_distance, end_distance)
		range_label.add_theme_color_override("font_color", color)


func _state_color(state: String) -> Color:
	match state:
		"locked":
			return locked_color
		"completed":
			return completed_color
		_:
			return active_color


func _range_text(start_distance: float, end_distance: float) -> String:
	if end_distance <= 0.0:
		return "%dm+" % int(round(start_distance))
	return "%d-%dm" % [int(round(start_distance)), int(round(end_distance))]


func _resource_string(resource: Resource, property: StringName) -> String:
	var value = _resource_property(resource, property, "")
	return String(value)


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value
