class_name VisualCanvas2D
extends Node2D

var config: Resource
var visual_config: Resource
var run_state: Node
var time_mode: Node
var reward: Node


func bind(p_config: Resource, refs: Dictionary) -> void:
	config = p_config
	visual_config = config.feedback_visual_config if config != null else null
	run_state = refs.get("run_state")
	time_mode = refs.get("time_mode")
	reward = refs.get("reward")


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if config == null:
		return
	var survival_time: float = run_state.survival_time if run_state != null else 0.0
	var throttle: float = time_mode.time_throttle if time_mode != null else 0.0
	var fever_active: bool = reward.fever_active if reward != null else false
	_draw_time_overlay(fever_active, throttle, survival_time)


func _play_rect() -> Rect2:
	var size := get_viewport_rect().size
	return Rect2(
		Vector2(config.play_margin_left, config.play_margin_top),
		Vector2(size.x - config.play_margin_left - config.play_margin_right, size.y - config.play_margin_top - config.play_margin_bottom)
	)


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
