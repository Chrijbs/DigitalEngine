class_name PlayerActor2D
extends Area2D

signal health_changed(lives: int, max_lives: int)
signal died()
signal grazed(actor)

@export var texture: Texture2D
@export var visual_config: Resource
@export var visual_size := Vector2(64.0, 52.0)

var move_speed := 600.0
var acceleration := 2000.0
var drag := 900.0
var home_x := 180.0
var homing_strength := 4.0
var collision_size := Vector2(38.0, 28.0)
var slow_collision_size := Vector2(24.0, 18.0)
var normal_graze_distance := 38.0
var slow_graze_distance := 64.0
var slow_speed_scale := 0.5
var fast_speed_scale := 2.0
var invulnerable_duration := 0.9
var fast_overdrive_grace := 1.25
var fast_overdrive_hitbox_scale := 0.22
var lives := 3
var max_lives := 3
var velocity := Vector2.ZERO
var input_enabled := true
var invulnerable_time := 0.0
var time_throttle := 0.0
var fast_overdrive_time := 0.0
var brake_drift_velocity := 0.0
var brake_forward_drift_decay := 600.0
var boost_catapult_time := 0.0
var boost_catapult_velocity := 0.0
var boost_catapult_decay := 950.0

@onready var sprite: Sprite2D = $VisualRoot/Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var graze_area: Area2D = $GrazeArea
@onready var graze_shape: CollisionShape2D = $GrazeArea/CollisionShape2D


func _ready() -> void:
	collision_layer = 1 << 0
	collision_mask = (1 << 1) | (1 << 2)
	graze_area.collision_layer = 0
	graze_area.collision_mask = 1 << 1
	graze_area.area_entered.connect(_on_graze_area_entered)
	_apply_visual()
	_update_shapes()


func configure(config: Resource, p_texture: Texture2D) -> void:
	move_speed = config.player_move_speed
	acceleration = config.player_acceleration
	drag = config.player_drag
	home_x = config.player_home_x
	homing_strength = config.player_homing_strength
	collision_size = config.player_collision_size
	slow_collision_size = config.player_slow_collision_size
	normal_graze_distance = config.player_normal_graze_distance
	slow_graze_distance = config.player_slow_graze_distance
	slow_speed_scale = config.player_slow_speed_scale
	fast_speed_scale = config.player_fast_speed_scale
	invulnerable_duration = config.player_invulnerable_duration
	fast_overdrive_grace = config.fast_overdrive_grace
	fast_overdrive_hitbox_scale = config.fast_overdrive_hitbox_scale
	brake_forward_drift_decay = config.brake_forward_drift_decay
	boost_catapult_decay = config.boost_collect_catapult_decay
	max_lives = config.player_lives
	visual_config = config.feedback_visual_config
	texture = p_texture
	reset(Vector2.ZERO)
	_apply_visual()
	_update_shapes()


func reset(start_pos: Vector2) -> void:
	position = start_pos
	velocity = Vector2.ZERO
	lives = max_lives
	invulnerable_time = 0.0
	input_enabled = true
	brake_drift_velocity = 0.0
	boost_catapult_time = 0.0
	boost_catapult_velocity = 0.0
	health_changed.emit(lives, max_lives)


func update_player(delta: float, vertical_axis: float, throttle: float, play_rect: Rect2) -> void:
	time_throttle = throttle
	invulnerable_time = maxf(0.0, invulnerable_time - delta)
	var mode_scale := 1.0
	if throttle > 0.0:
		mode_scale = lerpf(1.0, fast_speed_scale, throttle)
	elif throttle < 0.0:
		mode_scale = lerpf(1.0, slow_speed_scale, -throttle)
	var is_catapulting := boost_catapult_time > 0.0
	if is_catapulting:
		boost_catapult_time = maxf(boost_catapult_time - delta, 0.0)
		boost_catapult_velocity = move_toward(boost_catapult_velocity, 0.0, boost_catapult_decay * delta)
	var target_home_x := play_rect.position.x + home_x
	var x_velocity := 0.0 if is_catapulting else (target_home_x - position.x) * homing_strength
	var target := Vector2(x_velocity, vertical_axis * move_speed * mode_scale)
	if not input_enabled:
		target.y = 0.0
	if absf(vertical_axis) > 0.01 and input_enabled:
		velocity = velocity.move_toward(target, acceleration * delta)
	else:
		velocity = velocity.move_toward(Vector2(x_velocity, 0.0), drag * delta)
	position += velocity * delta
	if brake_drift_velocity > 0.0:
		position.x += brake_drift_velocity * delta
		brake_drift_velocity = maxf(brake_drift_velocity - brake_forward_drift_decay * delta, 0.0)
	if is_catapulting:
		position.x += boost_catapult_velocity * delta
	var bounds := play_rect.grow(-18.0)
	position.x = clampf(position.x, bounds.position.x, bounds.end.x)
	position.y = clampf(position.y, bounds.position.y, bounds.end.y)
	_update_shapes()
	queue_redraw()


func take_damage(amount: int) -> void:
	if invulnerable_time > 0.0:
		return
	lives = maxi(0, lives - amount)
	invulnerable_time = invulnerable_duration
	health_changed.emit(lives, max_lives)
	if lives <= 0:
		died.emit()


func restore_full_health() -> void:
	lives = max_lives
	health_changed.emit(lives, max_lives)


func apply_boost_catapult(duration: float, start_velocity: float) -> void:
	boost_catapult_time = maxf(0.0, duration)
	boost_catapult_velocity = maxf(boost_catapult_velocity, start_velocity)


func get_active_collision_size() -> Vector2:
	if time_throttle < -0.25:
		return slow_collision_size
	var overdrive_pressure := clampf((fast_overdrive_time - fast_overdrive_grace) / 2.0, 0.0, 1.0)
	return collision_size * (1.0 + fast_overdrive_hitbox_scale * overdrive_pressure)


func _apply_visual() -> void:
	if sprite == null:
		return
	sprite.texture = texture
	sprite.rotation = PI / 2.0
	if texture != null:
		sprite.scale = Vector2.ONE


func _update_shapes() -> void:
	if collision_shape != null:
		var rect := collision_shape.shape as RectangleShape2D
		if rect == null:
			rect = RectangleShape2D.new()
			collision_shape.shape = rect
		var active_size := get_active_collision_size()
		rect.size = active_size
	if graze_shape != null:
		var graze_rect := graze_shape.shape as RectangleShape2D
		if graze_rect == null:
			graze_rect = RectangleShape2D.new()
			graze_shape.shape = graze_rect
		var graze_distance := slow_graze_distance if time_throttle < -0.25 else normal_graze_distance
		graze_rect.size = get_active_collision_size() + Vector2(graze_distance, graze_distance) * 2.0


func _on_graze_area_entered(area: Area2D) -> void:
	if area != null and area.has_method("update_actor"):
		grazed.emit(area)


func _draw() -> void:
	if time_throttle > 0.02:
		_draw_boost_flame()
	elif time_throttle < -0.02:
		_draw_slow_indicator()


func _draw_boost_flame() -> void:
	var threshold := _visual_float(&"boost_burst_threshold", 0.68)
	var charge := clampf(time_throttle / threshold, 0.0, 1.0)
	var burst := clampf((time_throttle - threshold) / maxf(0.01, 1.0 - threshold), 0.0, 1.0)
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / _visual_float(&"flame_pulse_speed", 45.0))
	var glow_base := _visual_color(&"flame_glow_color", Color(1.0, 0.58, 0.12, 1.0))
	var line_base := _visual_color(&"flame_line_color", Color(1.0, 0.48, 0.08, 1.0))
	var glow_color := Color(glow_base.r, glow_base.g, glow_base.b, 0.22 + 0.16 * charge)
	var line_color := Color(line_base.r, line_base.g, line_base.b, 0.2 + 0.28 * charge)
	if burst <= 0.0:
		draw_circle(Vector2(-36.0, 0.0), _visual_float(&"flame_glow_radius_base", 14.0) + _visual_float(&"flame_glow_radius_charge", 10.0) * charge + 3.0 * pulse, glow_color)
		for i in range(int(_visual_float(&"flame_line_count", 3.0))):
			var length := _visual_float(&"flame_line_length_base", 20.0) + charge * _visual_float(&"flame_line_length_charge", 34.0) + float(i) * 8.0
			var y := _visual_float(&"flame_line_y_start", -10.0) + float(i) * _visual_float(&"flame_line_y_step", 10.0)
			var start_x := _visual_float(&"flame_line_start_x", -28.0)
			draw_line(Vector2(start_x, y), Vector2(start_x - length, y * 0.6), line_color, _visual_float(&"flame_line_thickness_base", 3.0) + 2.0 * charge)
	else:
		var burst_base := _visual_color(&"flame_burst_color", Color(1.0, 0.75, 0.22, 1.0))
		var burst_color := Color(burst_base.r, burst_base.g, burst_base.b, 0.34 + 0.25 * burst)
		for i in range(int(_visual_float(&"flame_burst_line_count", 7.0))):
			var length := _visual_float(&"flame_burst_length_base", 58.0) + burst * _visual_float(&"flame_burst_length_charge", 82.0) + float(i) * 18.0
			var spread := _visual_float(&"flame_burst_spread_base", 8.0) + float(i % 3) * 8.0
			var y_top := -spread - float(i) * 1.7
			var y_bottom := spread + float(i) * 1.7
			var start_x := _visual_float(&"flame_burst_line_start_x", -30.0) - i * 5.0
			draw_line(Vector2(start_x, y_top), Vector2(start_x - length, y_top * 0.2), burst_color, _visual_float(&"flame_burst_line_thickness_base", 5.0) + burst * 4.0)
			draw_line(Vector2(start_x, y_bottom), Vector2(start_x - length, y_bottom * 0.2), burst_color, _visual_float(&"flame_burst_line_thickness_base", 5.0) + burst * 4.0)
		var circle_base := _visual_color(&"flame_burst_circle_color", Color(1.0, 0.74, 0.22, 1.0))
		draw_circle(Vector2(-46.0, 0.0), _visual_float(&"flame_burst_circle_radius_base", 20.0) + _visual_float(&"flame_burst_circle_pulse_px", 9.0) * pulse, Color(circle_base.r, circle_base.g, circle_base.b, 0.28 + 0.24 * burst))


func _draw_slow_indicator() -> void:
	var slow := clampf(-time_throttle, 0.0, 1.0)
	var ring_color := _visual_color(&"slow_indicator_ring_color", Color(0.18, 0.95, 0.42, 0.36))
	var radius := _visual_float(&"slow_indicator_radius", 40.0)
	draw_circle(Vector2.ZERO, radius, Color(ring_color.r, ring_color.g, ring_color.b, _visual_float(&"slow_indicator_outer_alpha_base", 0.1) + _visual_float(&"slow_indicator_alpha_percent", 0.08) * slow))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, Color(ring_color.r, ring_color.g, ring_color.b, ring_color.a + _visual_float(&"slow_indicator_ring_extra_alpha", 0.18) * slow), _visual_float(&"slow_indicator_ring_thickness", 1.5))
	draw_circle(Vector2.ZERO, _visual_float(&"slow_indicator_inner_circle_radius", 6.0), _visual_color(&"slow_indicator_inner_circle_color", Color(0.2, 0.8, 1.0, 0.95)))
	draw_circle(Vector2.ZERO, _visual_float(&"slow_indicator_dot_radius", 2.5), _visual_color(&"slow_indicator_dot_color", Color(1.0, 1.0, 1.0, 1.0)))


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
