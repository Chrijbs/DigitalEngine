class_name VisualCanvas2D
extends Node2D

var config: Resource
var visual_config: Resource
var run_state: Node
var time_mode: Node
var reward: Node
var spawn: Node
var player: Node


func bind(p_config: Resource, refs: Dictionary) -> void:
	config = p_config
	visual_config = config.feedback_visual_config if config != null else null
	run_state = refs.get("run_state")
	time_mode = refs.get("time_mode")
	reward = refs.get("reward")
	spawn = refs.get("spawn")
	player = refs.get("player")


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if config == null:
		return
	var survival_time: float = run_state.survival_time if run_state != null else 0.0
	var throttle: float = time_mode.time_throttle if time_mode != null else 0.0
	var fever_active: bool = reward.fever_active if reward != null else false
	_draw_background(survival_time)
	_draw_time_overlay(fever_active, throttle, survival_time)
	_draw_play_area()
	_draw_formation_preview()


func _play_rect() -> Rect2:
	var size := get_viewport_rect().size
	return Rect2(
		Vector2(config.play_margin_left, config.play_margin_top),
		Vector2(size.x - config.play_margin_left - config.play_margin_right, size.y - config.play_margin_top - config.play_margin_bottom)
	)


func _slot_y(slot: int, play: Rect2) -> float:
	var t := (float(clampi(slot, 0, config.lane_count - 1)) + 0.5) / float(config.lane_count)
	return lerpf(play.position.y, play.end.y, t)


func _draw_background(survival_time: float) -> void:
	var size := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, size), _visual_color(&"background_fill_color", Color(0.08, 0.09, 0.13, 1.0)))

	var play := _play_rect()
	draw_rect(Rect2(0.0, play.position.y - 34.0, size.x, play.size.y + 68.0), _visual_color(&"play_area_fill_color", Color(0.11, 0.13, 0.17, 1.0)))

	var world_scale: float = time_mode.get_world_scale() if time_mode != null else 1.0
	var speed_offset := fmod(survival_time * world_scale * 120.0, 180.0)
	for i in range(10):
		var x := size.x - fmod(speed_offset + float(i) * 180.0, size.x + 260.0)
		draw_line(Vector2(x, play.position.y - 22.0), Vector2(x - 90.0, play.position.y - 22.0), _visual_color(&"background_streak_color", Color(0.18, 0.28, 0.38, 0.3)), 2.0)
		draw_line(Vector2(x + 40.0, play.end.y + 22.0), Vector2(x - 50.0, play.end.y + 22.0), _visual_color(&"background_streak_color", Color(0.18, 0.28, 0.38, 0.3)), 2.0)

	for i in range(7):
		var y := lerpf(play.position.y, play.end.y, float(i) / 6.0)
		draw_line(Vector2(play.position.x, y), Vector2(play.end.x, y), _visual_color(&"lane_line_color", Color(0.16, 0.2, 0.26, 0.32)), 1.0)


func _draw_time_overlay(fever_active: bool, time_throttle: float, survival_time: float) -> void:
	var size := get_viewport_rect().size
	if fever_active:
		var fever_color: Color = config.fever_color
		draw_rect(Rect2(Vector2.ZERO, size), Color(fever_color.r, fever_color.g, fever_color.b, _visual_float(&"fever_overlay_alpha", 0.22)))
		var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 55.0)
		draw_rect(Rect2(Vector2.ZERO, size), Color(fever_color.r, fever_color.g, fever_color.b, _visual_float(&"fever_border_alpha", 0.45) + _visual_float(&"fever_border_pulse_alpha", 0.25) * pulse), false, 8.0)
		for i in range(int(_visual_float(&"fever_speed_line_count", 28.0))):
			var y := fmod(float(i) * 42.0 + survival_time * 980.0, size.y + 160.0) - 80.0
			var x_offset := fmod(float(i) * 97.0 + survival_time * 680.0, size.x + 260.0)
			draw_line(
				Vector2(size.x - x_offset + 180.0, y),
				Vector2(size.x - x_offset - 170.0, y + 34.0),
				Color(fever_color.r, fever_color.g, fever_color.b, _visual_float(&"fever_speed_line_alpha", 0.42)),
				3.0
			)
	if time_throttle > 0.02:
		var a := 0.12 * time_throttle
		var fast_color := _visual_color(&"fast_overlay_color", Color(1.0, 0.42, 0.08, 1.0))
		draw_rect(Rect2(Vector2.ZERO, size), Color(fast_color.r, fast_color.g, fast_color.b, a))
		for i in range(12):
			var y := fmod(float(i) * 70.0 + survival_time * 360.0 * time_throttle, size.y + 120.0) - 60.0
			var line_color := _visual_color(&"fast_line_color", Color(1.0, 0.66, 0.2, 1.0))
			draw_line(Vector2(size.x, y), Vector2(0.0, y + 80.0), Color(line_color.r, line_color.g, line_color.b, 0.18 * time_throttle), 2.0)
	elif time_throttle < -0.02:
		var slow := -time_throttle
		var slow_color := _visual_color(&"slow_overlay_color", Color(0.08, 0.42, 1.0, 1.0))
		draw_rect(Rect2(Vector2.ZERO, size), Color(slow_color.r, slow_color.g, slow_color.b, 0.13 * slow))
		var play := _play_rect()
		for i in range(4):
			var border_color := _visual_color(&"slow_border_color", Color(0.28, 0.75, 1.0, 1.0))
			draw_rect(play.grow(float(i) * 8.0), Color(border_color.r, border_color.g, border_color.b, 0.08 * slow), false, 1.0)


func _draw_play_area() -> void:
	var play := _play_rect()
	draw_rect(play, _visual_color(&"play_area_border_color", Color(0.22, 0.32, 0.42, 0.72)))
	draw_rect(Rect2(play.position, Vector2(play.size.x, 3.0)), _visual_color(&"play_area_edge_color", Color(0.45, 0.72, 1.0, 0.55)))
	draw_rect(Rect2(Vector2(play.position.x, play.end.y - 3.0), Vector2(play.size.x, 3.0)), _visual_color(&"play_area_edge_color", Color(0.45, 0.72, 1.0, 0.55)))


func _draw_formation_preview() -> void:
	if spawn == null or not ("pending" in spawn):
		return
	var pending: Array = spawn.pending
	if pending.is_empty():
		return
	var play := _play_rect()
	var min_y := play.end.y
	var max_y := play.position.y
	for entry in pending:
		var preview_value = entry.get("preview_y")
		var sy := play.get_center().y
		if preview_value != null:
			sy = float(preview_value)
		else:
			var position_value = entry.get("position")
			if position_value is Vector2:
				sy = position_value.y
		min_y = minf(min_y, sy)
		max_y = maxf(max_y, sy)
	var x := play.end.x - 5.0
	var col := _visual_color(&"formation_preview_color", Color(1.0, 0.7, 0.25, 0.35))
	draw_line(Vector2(x, min_y - 18.0), Vector2(x, max_y + 18.0), col, 3.0)
	draw_line(Vector2(x - 5.0, min_y - 18.0), Vector2(x + 2.0, min_y - 18.0), col, 2.0)
	draw_line(Vector2(x - 5.0, max_y + 18.0), Vector2(x + 2.0, max_y + 18.0), col, 2.0)


func _visual_color(property: StringName, fallback: Color) -> Color:
	if visual_config != null:
		var value = visual_config.get(property)
		if value is Color:
			return value
	return fallback


func _visual_float(property: StringName, fallback: float) -> float:
	if visual_config != null:
		var value = visual_config.get(property)
		if value != null:
			return float(value)
	return fallback
