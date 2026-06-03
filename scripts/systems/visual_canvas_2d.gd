class_name VisualCanvas2D
extends Node2D

var config: Resource
var visual_config: Resource
var run_state: Node
var time_mode: Node
var reward: Node
var death_wall: Node
var player: Node


func bind(p_config: Resource, refs: Dictionary) -> void:
	config = p_config
	visual_config = config.feedback_visual_config if config != null else null
	run_state = refs.get("run_state")
	time_mode = refs.get("time_mode")
	reward = refs.get("reward")
	death_wall = refs.get("death_wall")
	player = refs.get("player")


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if config == null:
		return
	var survival_time: float = run_state.survival_time if run_state != null else 0.0
	var throttle: float = time_mode.time_throttle if time_mode != null else 0.0
	var fever_active: bool = reward.fever_active if reward != null else false
	_draw_time_overlay(fever_active, throttle, survival_time)
	_draw_player_tracker_lines()
	_draw_death_wall()


func _play_rect() -> Rect2:
	var size := get_viewport_rect().size
	if config != null and config.has_method("get_play_rect"):
		return config.get_play_rect(size)
	return Rect2(Vector2.ZERO, size)


func _draw_time_overlay(fever_active: bool, time_throttle: float, survival_time: float) -> void:
	var play := _play_rect()
	if fever_active:
		var fever_color := _visual_color(&"fever_color", Color(1.0, 0.9, 0.25, 1.0))
		draw_rect(play, Color(fever_color.r, fever_color.g, fever_color.b, _visual_float(&"fever_overlay_alpha", 0.22)))
		var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 55.0)
		draw_rect(play, Color(fever_color.r, fever_color.g, fever_color.b, _visual_float(&"fever_border_alpha", 0.45) + _visual_float(&"fever_border_pulse_alpha", 0.25) * pulse), false, 8.0)
		for i in range(int(_visual_float(&"fever_speed_line_count", 28.0))):
			var y := play.position.y + fmod(float(i) * 42.0 + survival_time * 980.0, play.size.y + 160.0) - 80.0
			var x_offset := fmod(float(i) * 97.0 + survival_time * 680.0, play.size.x + 260.0)
			draw_line(
				Vector2(play.end.x - x_offset + 180.0, y),
				Vector2(play.end.x - x_offset - 170.0, y + 34.0),
				Color(fever_color.r, fever_color.g, fever_color.b, _visual_float(&"fever_speed_line_alpha", 0.42)),
				3.0
			)
	if time_throttle > 0.02:
		var a := 0.12 * time_throttle
		var fast_color := _visual_color(&"fast_overlay_color", Color(1.0, 0.42, 0.08, 1.0))
		draw_rect(play, Color(fast_color.r, fast_color.g, fast_color.b, a))
		for i in range(12):
			var y := play.position.y + fmod(float(i) * 70.0 + survival_time * 360.0 * time_throttle, play.size.y + 120.0) - 60.0
			var line_color := _visual_color(&"fast_line_color", Color(1.0, 0.66, 0.2, 1.0))
			draw_line(Vector2(play.end.x, y), Vector2(play.position.x, y + 80.0), Color(line_color.r, line_color.g, line_color.b, 0.18 * time_throttle), 2.0)
	elif time_throttle < -0.02:
		var slow := -time_throttle
		var slow_color := _visual_color(&"slow_overlay_color", Color(0.08, 0.42, 1.0, 1.0))
		draw_rect(play, Color(slow_color.r, slow_color.g, slow_color.b, 0.13 * slow))
		for i in range(4):
			var border_color := _visual_color(&"slow_border_color", Color(0.28, 0.75, 1.0, 1.0))
			draw_rect(play.grow(float(i) * 8.0), Color(border_color.r, border_color.g, border_color.b, 0.08 * slow), false, 1.0)


func _draw_death_wall() -> void:
	if death_wall == null or not ("wall_x" in death_wall):
		return
	var play := _play_rect()
	if death_wall.has_method("is_visible") and not death_wall.is_visible(play):
		return
	var wall_x: float = death_wall.wall_x
	if wall_x <= play.position.x:
		return
	var pulse := sin(Time.get_ticks_msec() / 150.0)
	var fill := _visual_color(&"death_wall_fill_color", Color(1.0, 0.15, 0.15, 0.14))
	var line := _visual_color(&"death_wall_line_color", Color(1.0, 0.2, 0.2, 0.8))
	var secondary := _visual_color(&"death_wall_secondary_line_color", Color(1.0, 0.4, 0.4, 0.35))
	draw_rect(
		Rect2(play.position, Vector2(wall_x - play.position.x, play.size.y)),
		Color(fill.r, fill.g, fill.b, fill.a + _visual_float(&"death_wall_pulse_alpha", 0.04) * pulse)
	)
	draw_line(Vector2(wall_x, play.position.y), Vector2(wall_x, play.end.y), line, _visual_float(&"death_wall_line_width", 5.0))
	draw_line(Vector2(wall_x - 3.0, play.position.y), Vector2(wall_x - 3.0, play.end.y), secondary, _visual_float(&"death_wall_secondary_line_width", 2.0))

	if player == null or not ("position" in player) or not death_wall.has_method("contact_pressure"):
		return
	var pressure: float = death_wall.contact_pressure()
	if pressure <= 0.0:
		return
	var bar_width := _visual_float(&"death_wall_contact_bar_width", 68.0)
	var bar_height := _visual_float(&"death_wall_contact_bar_height", 5.0)
	var bar_pos := Vector2(player.position.x - bar_width * 0.5, player.position.y - 42.0)
	var contact_fill := _visual_color(&"death_wall_contact_fill_color", Color(1.0, 0.18, 0.12, 0.9))
	var contact_outline := _visual_color(&"death_wall_contact_outline_color", Color(1.0, 0.55, 0.42, 0.45))
	draw_rect(Rect2(bar_pos, Vector2(bar_width * pressure, bar_height)), contact_fill)
	draw_rect(Rect2(bar_pos, Vector2(bar_width, bar_height)), contact_outline, false, 1.0)


func _draw_player_tracker_lines() -> void:
	if player == null or not ("position" in player):
		return
	if not _visual_bool(&"player_tracker_line_enabled", true):
		return
	var bounds := _play_rect() if _visual_bool(&"player_tracker_line_use_play_rect", false) else Rect2(Vector2.ZERO, get_viewport_rect().size)
	var player_position: Vector2 = player.position
	var x := clampf(player_position.x, bounds.position.x, bounds.end.x)
	var y := clampf(player_position.y, bounds.position.y, bounds.end.y)
	var color := _visual_color(&"player_tracker_line_color", Color(1.0, 0.0, 0.86, 1.0))
	var width := maxf(0.5, _visual_float(&"player_tracker_line_width", 4.0))
	draw_line(Vector2(x, bounds.position.y), Vector2(x, bounds.end.y), color, width)
	draw_line(Vector2(bounds.position.x, y), Vector2(bounds.end.x, y), color, width)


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


func _visual_bool(property: StringName, fallback: bool) -> bool:
	if visual_config != null:
		var value = visual_config.get(property)
		if value != null:
			return bool(value)
	return fallback
