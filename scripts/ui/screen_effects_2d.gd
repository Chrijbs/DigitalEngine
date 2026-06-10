class_name ScreenEffects2D
extends CanvasLayer

signal run_end_sequence_finished()

@export var camera_path: NodePath = ^"../ScreenCamera"
@export var allow_pixelize := true
@export var pixelize_material: ShaderMaterial
@export var snap_material: ShaderMaterial
@export var backlash_material: ShaderMaterial

@onready var camera: Camera2D = get_node_or_null(camera_path) as Camera2D
@onready var time_mode_overlay_rect: ColorRect = $TimeModeOverlayLayer
@onready var screen_flash_rect: ColorRect = $ScreenFlashLayer
@onready var run_end_desaturate_rect: ColorRect = $RunEndDesaturateLayer
@onready var pixelize_rect: ColorRect = $PixelizeLayer
@onready var snap_rect: ColorRect = $SnapLayer
@onready var backlash_rect: ColorRect = $BacklashLayer

var visual_config: Resource
var game_config: Resource
var time_mode: Node
var shake_timer := 0.0
var shake_duration := 0.0
var shake_amplitude := 0.0
var shake_frequency := 20.0
var overdrive_shake_pressure := 0.0
var snap_intensity := 0.0
var backlash_intensity := 0.0
var hit_stop_timer := 0.0
var hit_stop_time_scale := 1.0
var screen_flash_time := 0.0
var screen_flash_duration := 0.0
var screen_flash_color := Color.TRANSPARENT
var slow_motion_timer := 0.0
var slow_motion_time_scale := 1.0
var run_end_timer := 0.0
var run_end_duration := 0.0
var run_end_time_scale := 1.0
var run_end_desaturate_target := 0.0
var run_end_desaturate_material: ShaderMaterial
var _last_ticks_msec := 0.0
var _rng := RandomNumberGenerator.new()
var _noise := FastNoiseLite.new()
var _noise_cursor := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	_noise.seed = randi()
	_noise.frequency = 0.5
	_noise.fractal_octaves = 2
	_last_ticks_msec = float(Time.get_ticks_msec())
	_prepare_run_end_desaturate_material()
	_assign_materials()
	_apply_fullscreen_layout()
	if camera != null:
		camera.make_current()


func configure(p_visual_config: Resource, p_game_config: Resource = null, refs := {}) -> void:
	visual_config = p_visual_config
	game_config = p_game_config
	if refs is Dictionary:
		time_mode = refs.get("time_mode", time_mode)
	_apply_visual_config()
	_apply_effect_layout()


func request_shake(duration: float, amplitude: float, frequency := -1.0) -> void:
	shake_timer = maxf(shake_timer, duration)
	shake_duration = maxf(shake_duration, duration)
	shake_amplitude = maxf(shake_amplitude, amplitude)
	if frequency > 0.0:
		shake_frequency = frequency


func request_hit_stop(duration: float, time_scale := 0.0) -> void:
	if duration <= 0.0:
		return
	if duration >= hit_stop_timer or time_scale < hit_stop_time_scale:
		hit_stop_time_scale = time_scale
	hit_stop_timer = maxf(hit_stop_timer, duration)
	_apply_time_scale()


func request_flash(color: Color, duration: float) -> void:
	if duration <= 0.0 or screen_flash_rect == null:
		return
	screen_flash_color = color
	screen_flash_duration = duration
	screen_flash_time = duration
	screen_flash_rect.color = color
	screen_flash_rect.visible = color.a > 0.0


func request_slow_motion_bonus(duration: float, time_scale: float, max_duration: float) -> void:
	if duration <= 0.0:
		return
	var duration_cap := max_duration if max_duration > 0.0 else duration
	slow_motion_timer = minf(slow_motion_timer + duration, duration_cap)
	slow_motion_time_scale = clampf(time_scale, 0.01, 1.0)
	_apply_time_scale()


func request_run_end_sequence(duration: float, time_scale: float, target_saturation: float) -> void:
	run_end_duration = maxf(0.0, duration)
	run_end_timer = run_end_duration
	run_end_time_scale = clampf(time_scale, 0.01, 1.0)
	run_end_desaturate_target = 1.0 - clampf(target_saturation, 0.0, 1.0)
	_set_run_end_desaturate(0.0)
	if run_end_duration <= 0.0:
		_set_run_end_desaturate(run_end_desaturate_target)
		run_end_sequence_finished.emit()
		return
	_apply_time_scale()


func reset_run_end_sequence() -> void:
	run_end_timer = 0.0
	run_end_duration = 0.0
	run_end_time_scale = 1.0
	run_end_desaturate_target = 0.0
	_set_run_end_desaturate(0.0)
	_apply_time_scale()


func trigger_snap() -> void:
	snap_intensity = 1.0
	_set_shader_float(snap_material, &"freeze_intensity", snap_intensity)


func set_backlash_intensity(value: float) -> void:
	backlash_intensity = clampf(value, 0.0, 1.0)
	_set_shader_float(backlash_material, &"intensity", backlash_intensity)
	if backlash_rect != null:
		backlash_rect.visible = backlash_intensity > 0.0


func set_overdrive_pressure(value: float) -> void:
	overdrive_shake_pressure = clampf(value, 0.0, 1.0)


func _process(_delta: float) -> void:
	var real_delta := _real_delta()
	_apply_effect_layout()
	_update_time_mode_overlay()
	_update_screen_flash(real_delta)
	_update_hit_stop(real_delta)
	_update_run_end_sequence(real_delta)
	_update_camera(real_delta)
	_update_shader_feedback(real_delta)


func _assign_materials() -> void:
	if pixelize_rect != null and pixelize_material != null:
		pixelize_rect.material = pixelize_material
	if run_end_desaturate_rect != null and run_end_desaturate_material != null:
		run_end_desaturate_rect.material = run_end_desaturate_material
	if snap_rect != null and snap_material != null:
		snap_rect.material = snap_material
	if backlash_rect != null and backlash_material != null:
		backlash_rect.material = backlash_material


func _prepare_run_end_desaturate_material() -> void:
	if run_end_desaturate_rect == null:
		return
	var source_material := run_end_desaturate_rect.material as ShaderMaterial
	if source_material == null:
		return
	run_end_desaturate_material = source_material.duplicate() as ShaderMaterial
	run_end_desaturate_rect.material = run_end_desaturate_material


func _apply_visual_config() -> void:
	if time_mode_overlay_rect != null:
		time_mode_overlay_rect.visible = false
	if screen_flash_rect != null and screen_flash_time <= 0.0:
		screen_flash_rect.visible = false
	if run_end_desaturate_rect != null and run_end_timer <= 0.0 and run_end_desaturate_target <= 0.0:
		run_end_desaturate_rect.visible = false
	if pixelize_rect != null:
		pixelize_rect.visible = allow_pixelize and _visual_bool(&"pixelize_enabled", true)
	if pixelize_material != null:
		_set_shader_float(pixelize_material, &"enabled_amount", _visual_float(&"pixelize_amount", 0.92))
		_set_shader_vector2(pixelize_material, &"virtual_resolution", _visual_vector2(&"pixel_virtual_resolution", Vector2(480.0, 270.0)))
		_set_shader_float(pixelize_material, &"pixel_grid_strength", _visual_float(&"pixel_grid_strength", 0.08))
		_set_shader_float(pixelize_material, &"posterize_strength", _visual_float(&"pixel_posterize_strength", 0.42))
		_set_shader_float(pixelize_material, &"color_steps", _visual_float(&"pixel_color_steps", 24.0))
		_set_shader_float(pixelize_material, &"dither_strength", _visual_float(&"pixel_dither_strength", 0.16))
		_set_shader_float(pixelize_material, &"contrast", _visual_float(&"pixel_contrast", 1.08))
		_set_shader_float(pixelize_material, &"saturation", _visual_float(&"pixel_saturation", 1.08))
		_set_shader_color(pixelize_material, &"shadow_tint", _visual_color(&"pixel_shadow_tint", Color(0.08, 0.10, 0.16, 1.0)))
		_set_shader_float(pixelize_material, &"edge_strength", _visual_float(&"pixel_edge_strength", 0.22))
		_set_shader_float(pixelize_material, &"edge_threshold", _visual_float(&"pixel_edge_threshold", 0.12))
		_set_shader_float(pixelize_material, &"edge_sample_px", _visual_float(&"pixel_edge_sample_px", 1.0))


func _apply_fullscreen_layout() -> void:
	_apply_effect_layout()


func _apply_effect_layout() -> void:
	var effect_rect := _effect_rect()
	for rect in [time_mode_overlay_rect, screen_flash_rect, run_end_desaturate_rect, pixelize_rect, snap_rect, backlash_rect]:
		if rect != null:
			rect.set_anchors_preset(Control.PRESET_TOP_LEFT)
			rect.position = effect_rect.position
			rect.size = effect_rect.size


func _effect_rect() -> Rect2:
	var viewport_size := get_viewport().get_visible_rect().size
	if game_config != null and game_config.has_method("get_play_rect"):
		return game_config.get_play_rect(viewport_size)
	return Rect2(Vector2.ZERO, viewport_size)


func _update_camera(real_delta: float) -> void:
	if camera == null:
		return
	camera.position = get_viewport().get_visible_rect().size * 0.5
	var camera_offset := Vector2.ZERO
	if shake_timer > 0.0 or overdrive_shake_pressure > 0.0:
		_noise_cursor += shake_frequency * real_delta * 100.0
	if shake_timer > 0.0:
		shake_timer = maxf(0.0, shake_timer - real_delta)
		var t := shake_timer / maxf(0.01, shake_duration)
		var amount := shake_amplitude * t
		camera_offset.x = _noise.get_noise_2d(_noise_cursor, 0.0) * amount
		camera_offset.y = _noise.get_noise_2d(0.0, _noise_cursor) * amount
	else:
		shake_duration = 0.0
		shake_amplitude = 0.0
	if overdrive_shake_pressure > 0.0:
		var amount := _visual_float(&"overdrive_shake_amplitude", 6.8) * overdrive_shake_pressure
		camera_offset.x += _noise.get_noise_2d(_noise_cursor, 100.0) * amount
		camera_offset.y += _noise.get_noise_2d(100.0, _noise_cursor) * amount
	camera.offset = camera_offset


func _update_time_mode_overlay() -> void:
	if time_mode_overlay_rect == null:
		return
	if run_end_timer > 0.0 or run_end_desaturate_target > 0.0:
		time_mode_overlay_rect.visible = false
		return
	var throttle := 0.0
	if time_mode != null and "time_throttle" in time_mode:
		throttle = float(time_mode.time_throttle)
	if throttle > 0.02:
		var fast_color := _visual_color(&"fast_overlay_color", Color(1.0, 0.42, 0.08, 1.0))
		var fast_alpha := _visual_float(&"fast_overlay_alpha", 0.12) * throttle
		time_mode_overlay_rect.color = Color(fast_color.r, fast_color.g, fast_color.b, clampf(fast_alpha, 0.0, 0.5))
		time_mode_overlay_rect.visible = time_mode_overlay_rect.color.a > 0.0
	elif throttle < -0.02:
		var slow := -throttle
		var slow_color := _visual_color(&"slow_overlay_color", Color(0.08, 0.42, 1.0, 1.0))
		var slow_alpha := _visual_float(&"slow_overlay_alpha", 0.13) * slow
		time_mode_overlay_rect.color = Color(slow_color.r, slow_color.g, slow_color.b, clampf(slow_alpha, 0.0, 0.5))
		time_mode_overlay_rect.visible = time_mode_overlay_rect.color.a > 0.0
	else:
		time_mode_overlay_rect.visible = false


func _update_screen_flash(real_delta: float) -> void:
	if screen_flash_rect == null:
		return
	if screen_flash_time <= 0.0:
		screen_flash_rect.visible = false
		return
	screen_flash_time = maxf(0.0, screen_flash_time - real_delta)
	var alpha := screen_flash_time / maxf(0.01, screen_flash_duration)
	screen_flash_rect.color = Color(
		screen_flash_color.r,
		screen_flash_color.g,
		screen_flash_color.b,
		screen_flash_color.a * alpha
	)
	screen_flash_rect.visible = screen_flash_rect.color.a > 0.0


func _update_hit_stop(real_delta: float) -> void:
	var time_scale_changed := false
	if hit_stop_timer > 0.0:
		hit_stop_timer = maxf(0.0, hit_stop_timer - real_delta)
		time_scale_changed = true
	if hit_stop_timer <= 0.0 and hit_stop_time_scale != 1.0:
		hit_stop_time_scale = 1.0
		time_scale_changed = true
	if slow_motion_timer > 0.0:
		slow_motion_timer = maxf(0.0, slow_motion_timer - real_delta)
		time_scale_changed = true
	if slow_motion_timer <= 0.0 and slow_motion_time_scale != 1.0:
		slow_motion_time_scale = 1.0
		time_scale_changed = true
	if time_scale_changed:
		_apply_time_scale()


func _update_run_end_sequence(real_delta: float) -> void:
	if run_end_timer <= 0.0:
		return
	run_end_timer = maxf(0.0, run_end_timer - real_delta)
	var progress := 1.0 - (run_end_timer / maxf(0.01, run_end_duration))
	_set_run_end_desaturate(lerpf(0.0, run_end_desaturate_target, clampf(progress, 0.0, 1.0)))
	if run_end_timer <= 0.0:
		run_end_time_scale = 1.0
		_set_run_end_desaturate(run_end_desaturate_target)
		_apply_time_scale()
		run_end_sequence_finished.emit()


func _apply_time_scale() -> void:
	var target_time_scale := 1.0
	if hit_stop_timer > 0.0:
		target_time_scale = minf(target_time_scale, hit_stop_time_scale)
	if slow_motion_timer > 0.0:
		target_time_scale = minf(target_time_scale, slow_motion_time_scale)
	if run_end_timer > 0.0:
		target_time_scale = minf(target_time_scale, run_end_time_scale)
	Engine.time_scale = target_time_scale


func _update_shader_feedback(real_delta: float) -> void:
	if snap_intensity > 0.0:
		snap_intensity = maxf(0.0, snap_intensity - real_delta * _visual_float(&"snap_freeze_decay_rate", 4.0))
		_set_shader_float(snap_material, &"freeze_intensity", snap_intensity)
	if snap_rect != null:
		snap_rect.visible = snap_intensity > 0.0
	if backlash_intensity > 0.0:
		backlash_intensity = maxf(0.0, backlash_intensity - real_delta * _visual_float(&"backlash_decay_rate", 4.0))
		_set_shader_float(backlash_material, &"intensity", backlash_intensity)
	if backlash_rect != null:
		backlash_rect.visible = backlash_intensity > 0.0


func _real_delta() -> float:
	var now := float(Time.get_ticks_msec())
	var delta := (now - _last_ticks_msec) / 1000.0
	_last_ticks_msec = now
	return minf(maxf(delta, 0.0), 0.15)


func _exit_tree() -> void:
	Engine.time_scale = 1.0


func _set_shader_float(shader_material: ShaderMaterial, parameter: StringName, value: float) -> void:
	if shader_material != null:
		shader_material.set_shader_parameter(parameter, value)


func _set_shader_vector2(shader_material: ShaderMaterial, parameter: StringName, value: Vector2) -> void:
	if shader_material != null:
		shader_material.set_shader_parameter(parameter, value)


func _set_shader_color(shader_material: ShaderMaterial, parameter: StringName, value: Color) -> void:
	if shader_material != null:
		shader_material.set_shader_parameter(parameter, value)


func _set_run_end_desaturate(value: float) -> void:
	var amount := clampf(value, 0.0, 1.0)
	_set_shader_float(run_end_desaturate_material, &"desaturation", amount)
	if run_end_desaturate_rect != null:
		run_end_desaturate_rect.visible = amount > 0.0


func _visual_bool(property: StringName, fallback: bool) -> bool:
	if visual_config != null:
		var value = visual_config.get(property)
		if value != null:
			return bool(value)
	return fallback


func _visual_float(property: StringName, fallback: float) -> float:
	if visual_config != null:
		var value = visual_config.get(property)
		if value != null:
			return float(value)
	return fallback


func _visual_vector2(property: StringName, fallback: Vector2) -> Vector2:
	if visual_config != null:
		var value = visual_config.get(property)
		if value is Vector2:
			return value
	return fallback


func _visual_color(property: StringName, fallback: Color) -> Color:
	if visual_config != null:
		var value = visual_config.get(property)
		if value is Color:
			return value
	return fallback
