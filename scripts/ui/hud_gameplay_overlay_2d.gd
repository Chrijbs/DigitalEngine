@tool
class_name HudGameplayOverlay2D
extends Control

@export var sync_pivot_to_size := true:
	set(value):
		sync_pivot_to_size = value
		_sync_pivot()

@export_range(0.0, 1.0, 0.01) var pivot_horizontal_ratio := 0.5:
	set(value):
		pivot_horizontal_ratio = value
		_sync_pivot()

@export_range(0.0, 1.0, 0.01) var pivot_vertical_ratio := 0.0:
	set(value):
		pivot_vertical_ratio = value
		_sync_pivot()


func _ready() -> void:
	_set_mouse_passthrough(self)
	_sync_pivot()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_sync_pivot()


func _sync_pivot() -> void:
	if not sync_pivot_to_size:
		return
	if size.x <= 0.0 and size.y <= 0.0:
		return
	pivot_offset = Vector2(size.x * pivot_horizontal_ratio, size.y * pivot_vertical_ratio)


func _set_mouse_passthrough(node: Node) -> void:
	if node is Control:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_set_mouse_passthrough(child)
