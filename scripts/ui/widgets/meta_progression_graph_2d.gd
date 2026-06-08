extends Control
class_name MetaProgressionGraph2D

signal node_selected(kind: String, id: StringName)

@export var node_size := Vector2(238.0, 82.0)
@export var node_indent := 34.0
@export var node_gap := 12.0
@export var graph_margin := Vector2(8.0, 8.0)
@export var line_thickness := 2.0
@export var line_color := Color(0.12, 0.36, 0.62, 0.78)
@export var line_completed_color := Color(0.0, 0.85, 0.53, 0.88)
@export var selected_color := Color(0.0, 0.95, 0.58, 1.0)
@export var completed_color := Color(0.0, 0.85, 0.53, 0.92)
@export var locked_color := Color(0.46, 0.52, 0.66, 0.72)
@export var warning_color := Color(1.0, 0.62, 0.22, 0.92)
@export var normal_color := Color(0.74, 0.84, 1.0, 0.92)
@export var empty_text := "暂无成长节点"

@onready var scroll: ScrollContainer = get_node_or_null("Scroll") as ScrollContainer
@onready var canvas: Control = get_node_or_null("Scroll/Canvas") as Control
@onready var line_layer: Control = get_node_or_null("Scroll/Canvas/LineLayer") as Control
@onready var node_layer: Control = get_node_or_null("Scroll/Canvas/NodeLayer") as Control

var _nodes: Array[Dictionary] = []
var _links: Array[Dictionary] = []
var _selected_kind := ""
var _selected_id: StringName = &""
var _node_positions := {}


func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	if scroll != null:
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO


func set_graph(nodes: Array, links: Array, selected_kind := "", selected_id: StringName = &"") -> void:
	_nodes = _safe_node_array(nodes)
	_links = _safe_link_array(links)
	_selected_kind = selected_kind
	_selected_id = selected_id
	_rebuild()


func _safe_node_array(nodes: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for node in nodes:
		if node is Dictionary:
			var graph_node: Dictionary = node
			result.append(graph_node)
	return result


func _safe_link_array(links: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for link in links:
		if link is Dictionary and String(link.get("from", "")) != "" and String(link.get("to", "")) != "":
			var graph_link: Dictionary = link
			result.append(graph_link)
	return result


func _rebuild() -> void:
	if canvas == null or line_layer == null or node_layer == null:
		return
	_clear_layer(line_layer)
	_clear_layer(node_layer)
	_node_positions.clear()
	if _nodes.is_empty():
		_add_empty_label()
		_resize_canvas(1)
		return
	var depths := _resolved_depths()
	var ordered := _nodes.duplicate(true)
	ordered.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var depth_a := int(depths.get(String(a.get("id", "")), 0))
		var depth_b := int(depths.get(String(b.get("id", "")), 0))
		if depth_a == depth_b:
			return int(a.get("sort_order", 0)) < int(b.get("sort_order", 0))
		return depth_a < depth_b
	)
	for i in range(ordered.size()):
		var node: Dictionary = ordered[i]
		var id := String(node.get("id", ""))
		var depth := int(depths.get(id, 0))
		var position := Vector2(
			graph_margin.x + float(depth) * node_indent,
			graph_margin.y + float(i) * (node_size.y + node_gap)
		)
		_node_positions[id] = position
		_add_node_button(node, position)
	_resize_canvas(ordered.size())
	_add_link_lines()


func _resolved_depths() -> Dictionary:
	var ids := {}
	for node: Dictionary in _nodes:
		ids[String(node.get("id", ""))] = true
	var incoming := {}
	for link: Dictionary in _links:
		var from_id := String(link.get("from", ""))
		var to_id := String(link.get("to", ""))
		if not ids.has(from_id) or not ids.has(to_id):
			continue
		var parents: Array = incoming.get(to_id, [])
		parents.append(from_id)
		incoming[to_id] = parents
	var depths := {}
	for id in ids.keys():
		_depth_for(id, incoming, depths, {})
	return depths


func _depth_for(id: String, incoming: Dictionary, depths: Dictionary, visiting: Dictionary) -> int:
	if depths.has(id):
		return int(depths[id])
	if visiting.has(id):
		return 0
	visiting[id] = true
	var parents: Array = incoming.get(id, [])
	var depth := 0
	for parent_id in parents:
		depth = maxi(depth, _depth_for(String(parent_id), incoming, depths, visiting) + 1)
	depths[id] = depth
	visiting.erase(id)
	return depth


func _add_node_button(node: Dictionary, position: Vector2) -> void:
	var button := Button.new()
	button.name = _node_name(String(node.get("id", "node")))
	button.position = position
	button.custom_minimum_size = node_size
	button.size = node_size
	button.toggle_mode = true
	button.button_pressed = _is_selected(node)
	button.focus_mode = Control.FOCUS_NONE
	button.clip_text = true
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.text = _node_text(node)
	button.tooltip_text = _node_tooltip(node)
	button.add_theme_color_override("font_color", _node_color(node))
	button.add_theme_color_override("font_hover_color", selected_color)
	button.add_theme_color_override("font_pressed_color", selected_color)
	button.pressed.connect(_emit_node_selected.bind(String(node.get("kind", "")), StringName(String(node.get("resource_id", "")))))
	node_layer.add_child(button)


func _node_text(node: Dictionary) -> String:
	var lines: Array[String] = []
	var title := String(node.get("title", ""))
	var status := String(node.get("status", ""))
	var body := String(node.get("body", ""))
	if title != "":
		lines.append(title)
	if status != "":
		lines.append(status)
	if body != "":
		lines.append(body)
	return "\n".join(lines)


func _node_tooltip(node: Dictionary) -> String:
	var parts: Array[String] = []
	for key in [&"title", &"status", &"body", &"requirements", &"reward"]:
		var value := String(node.get(key, ""))
		if value != "":
			parts.append(value)
	return "\n".join(parts)


func _node_color(node: Dictionary) -> Color:
	if _is_selected(node):
		return selected_color
	if bool(node.get("completed", false)):
		return completed_color
	if bool(node.get("locked", false)):
		return locked_color
	if bool(node.get("warning", false)):
		return warning_color
	return normal_color


func _is_selected(node: Dictionary) -> bool:
	return String(node.get("kind", "")) == _selected_kind and StringName(String(node.get("resource_id", ""))) == _selected_id


func _emit_node_selected(kind: String, id: StringName) -> void:
	if kind == "" or id == &"":
		return
	node_selected.emit(kind, id)


func _add_link_lines() -> void:
	for link: Dictionary in _links:
		var from_id := String(link.get("from", ""))
		var to_id := String(link.get("to", ""))
		if not _node_positions.has(from_id) or not _node_positions.has(to_id):
			continue
		var from_pos: Vector2 = _node_positions[from_id]
		var to_pos: Vector2 = _node_positions[to_id]
		var from_point := from_pos + Vector2(14.0, node_size.y)
		var to_point := to_pos + Vector2(14.0, 0.0)
		var color := line_completed_color if bool(link.get("completed", false)) else line_color
		_add_line_rect(Rect2(from_point, Vector2(line_thickness, maxf(line_thickness, to_point.y - from_point.y))), color)
		_add_line_rect(Rect2(Vector2(from_point.x, to_point.y), Vector2(maxf(line_thickness, to_point.x - from_point.x + 1.0), line_thickness)), color)


func _add_line_rect(rect: Rect2, color: Color) -> void:
	var line := ColorRect.new()
	line.color = color
	line.position = rect.position
	line.size = rect.size
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line_layer.add_child(line)


func _add_empty_label() -> void:
	var label := Label.new()
	label.text = empty_text
	label.modulate = locked_color
	label.position = graph_margin
	node_layer.add_child(label)


func _resize_canvas(count: int) -> void:
	var height := graph_margin.y * 2.0 + maxf(node_size.y, float(count) * (node_size.y + node_gap))
	var width := graph_margin.x * 2.0 + node_size.x + node_indent * 4.0
	canvas.custom_minimum_size = Vector2(width, height)
	canvas.size = canvas.custom_minimum_size


func _node_name(raw_id: String) -> String:
	var safe := raw_id.replace(":", "_").replace("/", "_").replace(" ", "_")
	return "Node_%s" % safe


func _clear_layer(layer: Node) -> void:
	for child in layer.get_children():
		layer.remove_child(child)
		child.queue_free()
