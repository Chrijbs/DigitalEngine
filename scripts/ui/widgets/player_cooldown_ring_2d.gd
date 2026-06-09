@tool
class_name PlayerCooldownRing2D
extends Control

@export var follow_offset := Vector2.ZERO
@export var clamp_to_viewport := true
@export var label_text := "":
	set(value):
		label_text = value
		_apply_label()

@export var ring_radius := 15.0:
	set(value):
		ring_radius = value
		queue_redraw()

@export var ring_width := 4.0:
	set(value):
		ring_width = value
		queue_redraw()

@export var fill_color := Color(0.45, 0.55, 0.82, 1.0):
	set(value):
		fill_color = value
		queue_redraw()

@export var background_color := Color(0.05, 0.07, 0.09, 0.72):
	set(value):
		background_color = value
		queue_redraw()

@export var track_color := Color(1.0, 1.0, 1.0, 0.34):
	set(value):
		track_color = value
		queue_redraw()

@export var label_color := Color(1.0, 1.0, 1.0, 0.9):
	set(value):
		label_color = value
		_apply_label()

@onready var label: Label = get_node_or_null("Label") as Label

var _remaining := 0.0
var _total := 1.0
var _enabled := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()
	_apply_label()


func set_cooldown(remaining: float, total: float, player_screen_position: Vector2, enabled: bool) -> void:
	_enabled = enabled
	_remaining = maxf(0.0, remaining)
	_total = maxf(0.01, total)
	visible = _enabled and _remaining > 0.01
	if not visible:
		return
	_update_screen_position(player_screen_position)
	queue_redraw()


func _draw() -> void:
	if not visible:
		return
	var center := size * 0.5
	var progress := 1.0 - clampf(_remaining / _total, 0.0, 1.0)
	var points := 48
	draw_circle(center, ring_radius + 3.0, background_color)
	draw_arc(center, ring_radius, 0.0, TAU, points, track_color, ring_width)
	if progress > 0.0:
		var start_angle := -PI * 0.5
		draw_arc(center, ring_radius, start_angle, start_angle + TAU * progress, points, fill_color, ring_width + 1.0)


func _update_screen_position(player_screen_position: Vector2) -> void:
	var next_position := player_screen_position + follow_offset - size * 0.5
	if clamp_to_viewport:
		var viewport_size := Vector2(get_viewport_rect().size)
		next_position.x = clampf(next_position.x, 0.0, maxf(0.0, viewport_size.x - size.x))
		next_position.y = clampf(next_position.y, 0.0, maxf(0.0, viewport_size.y - size.y))
	position = next_position.round()


func _apply_label() -> void:
	if label == null:
		return
	label.text = label_text
	label.visible = label_text != ""
	label.add_theme_color_override("font_color", label_color)
