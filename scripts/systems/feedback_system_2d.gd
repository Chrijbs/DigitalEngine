class_name FeedbackSystem2D
extends Node2D

@export var particles_explosion_scene: PackedScene = preload("res://scenes/effects/particles_explosion.tscn")
@export var particles_collect_scene: PackedScene = preload("res://scenes/effects/particles_collect.tscn")
@export var particles_graze_scene: PackedScene = preload("res://scenes/effects/particles_graze.tscn")

var config: Resource
var visual_config: Resource
var reward_config: Resource
var flash_rect: ColorRect
var flash_time := 0.0
var flash_duration := 0.0
var flash_color := Color.TRANSPARENT
var shockwave_active := false
var shockwave_radius := 0.0
var shockwave_center := Vector2.ZERO
var effect_root: Node2D
var screen_effects: Node
var rings: Array[Dictionary] = []
var streaks: Array[Dictionary] = []


func configure(p_config: Resource, refs := {}) -> void:
	config = p_config
	visual_config = config.feedback_visual_config if config != null else null
	reward_config = _resource_property(config, &"reward_config", config) as Resource
	screen_effects = refs.get("screen_effects")
	if screen_effects != null and screen_effects.has_method("configure"):
		screen_effects.configure(visual_config, config)
	if effect_root != null:
		return
	effect_root = Node2D.new()
	effect_root.name = "EffectRoot"
	add_child(effect_root)
	if screen_effects == null or not screen_effects.has_method("request_flash"):
		flash_rect = ColorRect.new()
		flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		flash_rect.visible = false
		add_child(flash_rect)


func _process(delta: float) -> void:
	if flash_rect != null:
		var flash_bounds := _play_rect()
		flash_rect.position = flash_bounds.position
		flash_rect.size = flash_bounds.size
	if flash_rect != null and flash_time > 0.0:
		flash_time = maxf(0.0, flash_time - delta)
		var alpha: float = flash_time / maxf(0.01, flash_duration)
		flash_rect.color = Color(flash_color.r, flash_color.g, flash_color.b, flash_color.a * alpha)
		flash_rect.visible = flash_time > 0.0
	if shockwave_active:
		shockwave_radius += _visual_float(&"shockwave_speed", 2400.0) * delta
		if shockwave_radius >= _visual_float(&"shockwave_max_radius", 1200.0):
			shockwave_active = false
	_update_rings(delta)
	_update_streaks(delta)
	queue_redraw()


func hit(pos := Vector2.INF) -> void:
	_flash(_visual_color(&"hit_flash_color", Color(1.0, 0.1, 0.1, 0.5)), _visual_float(&"hit_flash_duration", 0.18))
	_request_screen_shake(_visual_float(&"hit_shake_duration", 0.16), _visual_float(&"hit_shake_amplitude", 12.0))
	_request_hit_stop(_visual_float(&"hit_stop_duration", 0.12), _visual_float(&"hit_stop_time_scale", 0.0))
	var ring_center := get_viewport_rect().size * 0.5 if pos == Vector2.INF else pos
	_add_visual_ring(ring_center, &"hit", Color(1.0, 0.12, 0.08, 0.55), 280.0, 920.0, 0.32, 7.0)


func rewind() -> void:
	_flash(_visual_color(&"rewind_flash_color", Color(0.45, 0.78, 1.0, 0.36)), _visual_float(&"rewind_flash_duration", 0.22))
	if screen_effects != null and screen_effects.has_method("trigger_snap"):
		screen_effects.trigger_snap()
	_request_screen_shake(_visual_float(&"rewind_shake_duration", 0.18), _visual_float(&"rewind_shake_amplitude", 8.0))
	_add_visual_sweep(&"rewind", Color(0.42, 0.82, 1.0, 0.48), 0.36, 180.0)


func post_rewind_slow_motion() -> void:
	if config == null or config.rewind_config == null or screen_effects == null or not screen_effects.has_method("request_slow_motion_bonus"):
		return
	var rewind_config: Resource = config.rewind_config
	screen_effects.request_slow_motion_bonus(
		_rewind_float(rewind_config, &"post_rewind_slow_motion_seconds", 0.35),
		_rewind_float(rewind_config, &"post_rewind_slow_motion_time_scale", 0.35),
		_rewind_float(rewind_config, &"post_rewind_slow_motion_max_seconds", 0.35)
	)


func burst() -> void:
	_flash(_visual_color(&"burst_flash_color", Color(0.2, 0.9, 1.0, 0.45)), _visual_float(&"burst_flash_duration", 0.28))
	_request_screen_shake(_visual_float(&"burst_shake_duration", 0.28), _visual_float(&"burst_shake_amplitude", 22.0))
	_request_hit_stop(_visual_float(&"burst_hit_stop_duration", 0.08), _visual_float(&"burst_hit_stop_time_scale", 0.12))
	_add_visual_sweep(&"burst", Color(0.35, 0.95, 1.0, 0.62), 0.38, 18.0)


func snap() -> void:
	_flash(_visual_color(&"snap_flash_color", Color(0.4, 0.7, 1.0, 0.32)), _visual_float(&"snap_flash_duration", 0.22))
	if _visual_bool(&"snap_freeze_enabled", false) and screen_effects != null and screen_effects.has_method("trigger_snap"):
		screen_effects.trigger_snap()
	_request_screen_shake(_visual_float(&"snap_shake_duration", 0.12), _visual_float(&"snap_shake_amplitude", 5.0))
	_add_visual_sweep(&"snap", Color(0.4, 0.75, 1.0, 0.45), 0.28, -10.0)


func skill_denied(pos: Vector2) -> void:
	var color := _visual_color(&"skill_denied_color", Color(1.0, 0.18, 0.25, 0.74))
	_add_vignette_ring(
		pos,
		color,
		_visual_float(&"skill_denied_ring_start_radius", 18.0),
		_visual_float(&"skill_denied_ring_end_radius", 72.0),
		_visual_float(&"skill_denied_ring_duration", 0.18),
		_visual_float(&"skill_denied_ring_width", 3.0)
	)
	_request_screen_shake(_visual_float(&"skill_denied_shake_duration", 0.06), _visual_float(&"skill_denied_shake_amplitude", 2.2))


func fever() -> void:
	_flash(_visual_color(&"fever_flash_color", Color(1.0, 0.9, 0.2, 0.25)), _visual_float(&"fever_flash_duration", 0.25))
	_request_screen_shake(_visual_float(&"fever_shake_duration", 0.24), _visual_float(&"fever_shake_amplitude", 4.0))
	_add_visual_sweep(&"fever", Color(1.0, 0.76, 0.16, 0.5), 0.42, 0.0)


func fast_overdrive_forced_recovery() -> void:
	_flash(_visual_color(&"overdrive_break_flash_color", Color(1.0, 0.22, 0.04, 0.62)), _visual_float(&"overdrive_break_flash_duration", 0.32))
	_request_screen_shake(_visual_float(&"overdrive_break_shake_duration", 0.42), _visual_float(&"overdrive_break_shake_amplitude", 30.0))
	_request_hit_stop(_visual_float(&"overdrive_break_hit_stop_duration", 0.1), _visual_float(&"overdrive_break_hit_stop_time_scale", 0.18))
	var play := _play_rect()
	var center := play.get_center()
	_add_vignette_ring(
		center,
		_visual_color(&"overdrive_break_ring_color", Color(1.0, 0.18, 0.04, 0.58)),
		_visual_float(&"overdrive_break_ring_start_radius", 120.0),
		maxf(play.size.x, play.size.y) * _visual_float(&"overdrive_break_ring_end_radius_scale", 0.72),
		_visual_float(&"overdrive_break_ring_duration", 0.34),
		_visual_float(&"overdrive_break_ring_width", 8.0)
	)
	_add_visual_sweep(&"overdrive_break", Color(1.0, 0.38, 0.08, 0.7), 0.34, 0.0)


func set_backlash_intensity(intensity: float) -> void:
	if screen_effects != null and screen_effects.has_method("set_backlash_intensity"):
		screen_effects.set_backlash_intensity(intensity)


func set_overdrive_pressure(pressure: float) -> void:
	if screen_effects != null and screen_effects.has_method("set_overdrive_pressure"):
		screen_effects.set_overdrive_pressure(pressure)


func pulse(duration: float, strength: float) -> void:
	_request_screen_shake(duration, strength)


func spawn_death_wall_particle(pos: Vector2, vel: Vector2, color: Color, life: float) -> void:
	var direction := vel.normalized()
	var length := clampf(
		vel.length() * _visual_float(&"death_wall_streak_velocity_length_scale", 0.16),
		_visual_float(&"death_wall_streak_min_length", 18.0),
		_visual_float(&"death_wall_streak_max_length", 52.0)
	)
	_add_directional_streak(pos, color, direction, length, life)


func spawn_explosion(pos: Vector2, color: Color, amount := 20, scale_max := 8.0) -> void:
	if particles_explosion_scene == null or effect_root == null:
		return
	var particles := particles_explosion_scene.instantiate() as CPUParticles2D
	particles.position = pos
	particles.color = color
	particles.amount = amount
	particles.scale_amount_max = scale_max
	effect_root.add_child(particles)
	_add_vignette_ring(
		pos,
		Color(color.r, color.g, color.b, _visual_float(&"explosion_ring_alpha", 0.72)),
		_visual_float(&"explosion_ring_start_radius", 18.0),
		_visual_float(&"explosion_ring_end_radius", 135.0),
		_visual_float(&"explosion_ring_duration", 0.26),
		_visual_float(&"explosion_ring_width", 5.0)
	)
	_add_radial_streaks(
		pos,
		Color(color.r, color.g, color.b, _visual_float(&"explosion_streak_alpha", 0.55)),
		_visual_int(&"explosion_streak_count", 10),
		_visual_float(&"explosion_streak_length", 52.0),
		_visual_float(&"explosion_streak_duration", 0.22)
	)


func spawn_burst_shatter(pos: Vector2) -> void:
	if particles_explosion_scene == null or effect_root == null:
		return
	var particles := particles_explosion_scene.instantiate() as CPUParticles2D
	particles.position = pos
	particles.color = _visual_color(&"burst_shatter_color", Color(0.5, 0.85, 1.0))
	particles.amount = _visual_int(&"burst_shatter_particle_amount", 30)
	particles.lifetime = _visual_float(&"burst_shatter_particle_lifetime", 0.35)
	particles.spread = _visual_float(&"burst_shatter_particle_spread", 360.0)
	particles.initial_velocity_min = _visual_float(&"burst_shatter_initial_velocity_min", 200.0)
	particles.initial_velocity_max = _visual_float(&"burst_shatter_initial_velocity_max", 450.0)
	particles.damping_min = _visual_float(&"burst_shatter_damping_min", 160.0)
	particles.damping_max = _visual_float(&"burst_shatter_damping_max", 280.0)
	particles.scale_amount_min = _visual_float(&"burst_shatter_scale_amount_min", 2.0)
	particles.scale_amount_max = _visual_float(&"burst_shatter_scale_amount_max", 6.0)
	particles.one_shot = true
	particles.emitting = true
	effect_root.add_child(particles)
	_add_visual_ring(pos, &"burst_shatter", _visual_color(&"burst_shatter_color", Color(0.5, 0.85, 1.0)), 20.0, 180.0, 0.3, 5.0)
	_add_radial_streaks(
		pos,
		_visual_color(&"burst_shatter_streak_color", Color(0.55, 0.95, 1.0, 0.58)),
		_visual_int(&"burst_shatter_streak_count", 14),
		_visual_float(&"burst_shatter_streak_length", 78.0),
		_visual_float(&"burst_shatter_streak_duration", 0.26)
	)


func spawn_collect(pos: Vector2, kind: StringName = &"") -> void:
	if particles_collect_scene == null or effect_root == null:
		return
	var particles := particles_collect_scene.instantiate() as CPUParticles2D
	particles.position = pos
	var color := _collect_feedback_color(kind)
	particles.color = color
	effect_root.add_child(particles)
	_add_vignette_ring(
		pos,
		Color(color.r, color.g, color.b, _visual_float(&"collect_ring_alpha", 0.62)),
		_visual_float(&"collect_ring_start_radius", 10.0),
		_visual_float(&"collect_ring_end_radius", 64.0),
		_visual_float(&"collect_ring_duration", 0.2),
		_visual_float(&"collect_ring_width", 3.0)
	)
	_add_radial_streaks(
		pos,
		Color(color.r, color.g, color.b, _visual_float(&"collect_streak_alpha", 0.48)),
		_visual_int(&"collect_streak_count", 6),
		_visual_float(&"collect_streak_length", 30.0),
		_visual_float(&"collect_streak_duration", 0.18)
	)
	if kind == &"boost_gate":
		_add_directional_streak(
			pos,
			Color(color.r, color.g, color.b, _visual_float(&"boost_gate_streak_alpha", 0.72)),
			Vector2.RIGHT,
			_visual_float(&"boost_gate_streak_length", 130.0),
			_visual_float(&"boost_gate_streak_duration", 0.22)
		)


func spawn_graze(pos: Vector2, is_slow: bool) -> void:
	if particles_graze_scene == null or effect_root == null:
		return
	var particles := particles_graze_scene.instantiate() as CPUParticles2D
	particles.position = pos
	particles.amount = _visual_int(&"graze_slow_particle_amount", 12) if is_slow else _visual_int(&"graze_fast_particle_amount", 8)
	effect_root.add_child(particles)
	var color := _visual_color(&"graze_slow_ring_color", Color(0.35, 0.95, 1.0, 0.52)) if is_slow else _visual_color(&"graze_fast_ring_color", Color(1.0, 0.72, 0.18, 0.42))
	_add_vignette_ring(
		pos,
		color,
		_visual_float(&"graze_ring_start_radius", 20.0),
		_visual_float(&"graze_ring_end_radius", 92.0),
		_visual_float(&"graze_ring_duration", 0.18),
		_visual_float(&"graze_ring_width", 2.5)
	)
	_add_directional_streak(pos, color, Vector2.LEFT, _visual_float(&"graze_streak_length", 76.0), _visual_float(&"graze_streak_duration", 0.16))


func graze_slow_motion() -> void:
	if reward_config == null or screen_effects == null or not screen_effects.has_method("request_slow_motion_bonus"):
		return
	screen_effects.request_slow_motion_bonus(
		reward_config.graze_slow_motion_bonus_seconds,
		reward_config.graze_slow_motion_time_scale,
		reward_config.graze_slow_motion_max_seconds
	)


func trigger_shockwave(center: Vector2) -> void:
	shockwave_center = center
	shockwave_radius = 0.0
	shockwave_active = true
	_add_visual_ring(center, &"shockwave", _visual_color(&"shockwave_color", Color(0.25, 0.95, 1.0, 0.8)), 28.0, 360.0, 0.42, 8.0)
	_add_radial_streaks(
		center,
		_visual_color(&"shockwave_streak_color", Color(0.45, 0.95, 1.0, 0.5)),
		_visual_int(&"shockwave_streak_count", 24),
		_visual_float(&"shockwave_streak_length", 170.0),
		_visual_float(&"shockwave_streak_duration", 0.32)
	)


func _draw() -> void:
	for ring in rings:
		var ring_color: Color = ring["color"]
		var ring_life: float = ring["life"]
		var ring_duration: float = ring["duration"]
		var ring_width: float = ring["width"]
		var t: float = 1.0 - ring_life / maxf(0.01, ring_duration)
		var radius: float = lerpf(ring["start_radius"], ring["end_radius"], t)
		var alpha: float = ring_color.a * ring_life / maxf(0.01, ring_duration)
		var ring_points := _visual_int(&"ring_arc_points", 80)
		draw_arc(ring["center"], radius, 0.0, TAU, ring_points, Color(ring_color.r, ring_color.g, ring_color.b, alpha), ring_width)
		draw_arc(
			ring["center"],
			maxf(0.0, radius - _visual_float(&"ring_inner_offset", 14.0)),
			0.0,
			TAU,
			ring_points,
			Color(ring_color.r, ring_color.g, ring_color.b, alpha * _visual_float(&"ring_inner_alpha_scale", 0.35)),
			maxf(1.0, ring_width * _visual_float(&"ring_inner_width_scale", 0.45))
		)
	for streak in streaks:
		var streak_color: Color = streak["color"]
		var streak_life: float = streak["life"]
		var streak_duration: float = streak["duration"]
		var alpha: float = streak_color.a * streak_life / maxf(0.01, streak_duration)
		var start: Vector2 = streak["start"]
		var end: Vector2 = start + streak["direction"] * streak["length"]
		draw_line(start, end, Color(streak_color.r, streak_color.g, streak_color.b, alpha), streak["width"])
	if shockwave_active:
		var max_radius: float = _visual_float(&"shockwave_max_radius", 1200.0)
		var base: Color = _visual_color(&"shockwave_color", Color(0.25, 0.95, 1.0, 0.8))
		var alpha: float = base.a * (1.0 - shockwave_radius / max_radius)
		var pulse_color: Color = Color(base.r, base.g, base.b, alpha)
		var shockwave_points := _visual_int(&"shockwave_draw_arc_points", 64)
		draw_arc(shockwave_center, shockwave_radius, 0.0, TAU, shockwave_points, pulse_color, _visual_float(&"shockwave_draw_width", 4.0))
		draw_arc(
			shockwave_center,
			maxf(0.0, shockwave_radius - _visual_float(&"shockwave_trail_offset", 20.0)),
			0.0,
			TAU,
			shockwave_points,
			Color(pulse_color.r, pulse_color.g, pulse_color.b, pulse_color.a * _visual_float(&"shockwave_trail_alpha_scale", 0.4)),
			_visual_float(&"shockwave_trail_width", 2.0)
		)


func _flash(color: Color, duration: float) -> void:
	if screen_effects != null and screen_effects.has_method("request_flash"):
		screen_effects.request_flash(color, duration)
		return
	flash_color = color
	flash_duration = duration
	flash_time = duration
	if flash_rect != null:
		flash_rect.visible = true


func _request_screen_shake(duration: float, amplitude: float) -> void:
	if screen_effects != null and screen_effects.has_method("request_shake"):
		screen_effects.request_shake(duration, amplitude, _visual_float(&"shake_frequency", 20.0))


func _request_hit_stop(duration: float, time_scale: float) -> void:
	if screen_effects != null and screen_effects.has_method("request_hit_stop"):
		screen_effects.request_hit_stop(duration, time_scale)


func _add_visual_ring(center: Vector2, prefix: StringName, fallback_color: Color, fallback_start_radius: float, fallback_end_radius: float, fallback_duration: float, fallback_width: float) -> void:
	_add_vignette_ring(
		center,
		_visual_color(_feedback_property(prefix, "ring_color"), fallback_color),
		_visual_float(_feedback_property(prefix, "ring_start_radius"), fallback_start_radius),
		_visual_float(_feedback_property(prefix, "ring_end_radius"), fallback_end_radius),
		_visual_float(_feedback_property(prefix, "ring_duration"), fallback_duration),
		_visual_float(_feedback_property(prefix, "ring_width"), fallback_width)
	)


func _add_visual_sweep(prefix: StringName, fallback_color: Color, fallback_duration: float, fallback_angle_degrees: float) -> void:
	_add_screen_sweep(
		_visual_color(_feedback_property(prefix, "sweep_color"), fallback_color),
		_visual_float(_feedback_property(prefix, "sweep_duration"), fallback_duration),
		_visual_float(_feedback_property(prefix, "sweep_angle_degrees"), fallback_angle_degrees)
	)


func _add_vignette_ring(center: Vector2, color: Color, start_radius: float, end_radius: float, duration: float, width: float) -> void:
	rings.append({
		"center": center,
		"color": color,
		"start_radius": start_radius,
		"end_radius": end_radius,
		"duration": duration,
		"life": duration,
		"width": width,
	})


func _add_radial_streaks(center: Vector2, color: Color, count: int, length: float, duration: float) -> void:
	for i in range(count):
		var jitter := _visual_float(&"radial_streak_angle_jitter", 0.12)
		var angle := TAU * float(i) / float(maxi(1, count)) + randf_range(-jitter, jitter)
		_add_directional_streak(center, color, Vector2(cos(angle), sin(angle)), length * randf_range(0.65, 1.15), duration)


func _add_directional_streak(center: Vector2, color: Color, direction: Vector2, length: float, duration: float) -> void:
	streaks.append({
		"start": center,
		"direction": direction.normalized(),
		"length": length,
		"duration": duration,
		"life": duration,
		"color": color,
		"width": randf_range(_visual_float(&"streak_width_min", 2.0), _visual_float(&"streak_width_max", 5.0)),
	})


func _add_screen_sweep(color: Color, duration: float, angle_degrees: float) -> void:
	var play := _play_rect()
	var dir := Vector2.RIGHT.rotated(deg_to_rad(angle_degrees))
	var count := _visual_int(&"screen_sweep_line_count", 8)
	for i in range(count):
		var y := lerpf(play.position.y, play.end.y, (float(i) + 0.5) / float(maxi(1, count)))
		var start := Vector2(
			lerpf(play.position.x, play.end.x, randf_range(_visual_float(&"screen_sweep_start_x_min_ratio", 0.05), _visual_float(&"screen_sweep_start_x_max_ratio", 0.35))),
			y
		)
		_add_directional_streak(
			start,
			color,
			dir,
			play.size.x * randf_range(_visual_float(&"screen_sweep_length_min_ratio", 0.28), _visual_float(&"screen_sweep_length_max_ratio", 0.52)),
			duration
		)


func _collect_feedback_color(kind: StringName) -> Color:
	match kind:
		&"time_shard":
			return _with_alpha(_visual_color(&"time_shard_text_color", Color(0.25, 0.95, 1.0)), 1.0)
		&"heart":
			return _with_alpha(_visual_color(&"heart_outer_color", Color(1.0, 0.16, 0.24, 1.0)), 1.0)
		&"boost_gate":
			return _with_alpha(_visual_color(&"boost_gate_text_color", Color(1.0, 0.72, 0.18)), 1.0)
		&"coin":
			return _with_alpha(_visual_color(&"coin_text_color", Color(1.0, 0.86, 0.24)), 1.0)
	return _with_alpha(_visual_color(&"coin_text_color", Color(1.0, 0.86, 0.24)), 1.0)


func _with_alpha(color: Color, alpha: float) -> Color:
	return Color(color.r, color.g, color.b, alpha)


func _play_rect() -> Rect2:
	var viewport_size := get_viewport_rect().size
	if config != null and config.has_method("get_play_rect"):
		return config.get_play_rect(viewport_size)
	return Rect2(Vector2.ZERO, viewport_size)


func _update_rings(delta: float) -> void:
	for i in range(rings.size() - 1, -1, -1):
		rings[i]["life"] = maxf(0.0, rings[i]["life"] - delta)
		if rings[i]["life"] <= 0.0:
			rings.remove_at(i)


func _update_streaks(delta: float) -> void:
	for i in range(streaks.size() - 1, -1, -1):
		streaks[i]["life"] = maxf(0.0, streaks[i]["life"] - delta)
		streaks[i]["start"] += streaks[i]["direction"] * _visual_float(&"streak_move_speed", 240.0) * delta
		if streaks[i]["life"] <= 0.0:
			streaks.remove_at(i)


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


func _visual_int(property: StringName, fallback: int) -> int:
	if visual_config != null:
		var value = visual_config.get(property)
		if value != null:
			return int(value)
	return fallback


func _feedback_property(prefix: StringName, suffix: String) -> StringName:
	return StringName("%s_%s" % [String(prefix), suffix])


func _rewind_float(rewind_config: Resource, property: StringName, fallback: float) -> float:
	if rewind_config != null:
		var value = rewind_config.get(property)
		if value != null:
			return float(value)
	return fallback


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value
