class_name PlayerActor2D
extends Area2D

const SOLID_TINT_SHADER := preload("res://scenes/ui/shaders/solid_sprite_tint_2d.gdshader")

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
var fast_overdrive_ramp_seconds := 2.0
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
var boost_catapult_decay_multiplier := 1.0
var boost_catapult_max_duration := 1.35
var boost_catapult_max_velocity := 1900.0
var boost_catapult_stack_duration_multiplier := 0.55
var boost_catapult_stack_velocity_multiplier := 0.5
var safe_forward_dash_time := 0.0
var safe_forward_dash_duration := 0.0
var safe_forward_dash_remaining_distance := 0.0
var safe_forward_dash_max_distance := 720.0
var safe_forward_dash_min_effective_distance := 90.0
var safe_forward_dash_direction := Vector2.RIGHT
var safe_forward_dash_home_suppression_time := 0.0
var safe_forward_dash_home_suppression_duration := 0.0
var fever_active := false
var fast_input_pressed := false
var sprite_idle_texture: Texture2D
var sprite_up_texture: Texture2D
var sprite_up_return_texture: Texture2D
var sprite_down_texture: Texture2D
var sprite_down_return_texture: Texture2D
var sprite_return_seconds := 0.12
var sprite_base_scale := Vector2.ONE
var upgrade_system: Node
var brake_pressure := 0.0
var pressure_shell_active := false
var graze_reward_lockout_timer := 0.0
var graze_reward_lockout_seconds := 0.0
var brake_pressure_max_multiplier := 1.0
var rewind_buffer := 0.0
var rewind_buffer_max := 100.0
var _sprite_input_axis := 0
var _sprite_press_timer := 0.0
var _sprite_return_from_axis := 0
var _sprite_return_timer := 0.0
var _solid_tint_material: ShaderMaterial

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


func configure(config: Resource, entity_data: Resource, player_variant: Resource = null, modifiers := {}) -> void:
	var player_config := _resource_property(config, &"player_tuning_config", config) as Resource
	var time_config := _resource_property(config, &"time_mode_config", config) as Resource
	var reward_config := _resource_property(config, &"reward_config", config) as Resource
	move_speed = _resource_float(player_config, &"player_move_speed", move_speed)
	acceleration = _resource_float(player_config, &"player_acceleration", acceleration)
	drag = _resource_float(player_config, &"player_drag", drag)
	home_x = _resource_float(player_config, &"player_home_x", home_x)
	homing_strength = _resource_float(player_config, &"player_homing_strength", homing_strength)
	collision_size = _resource_vector2(player_config, &"player_collision_size", collision_size)
	slow_collision_size = _resource_vector2(player_config, &"player_slow_collision_size", slow_collision_size)
	normal_graze_distance = _resource_float(player_config, &"player_normal_graze_distance", normal_graze_distance)
	slow_graze_distance = _resource_float(player_config, &"player_slow_graze_distance", slow_graze_distance)
	slow_speed_scale = _resource_float(player_config, &"player_slow_speed_scale", slow_speed_scale)
	fast_speed_scale = _resource_float(player_config, &"player_fast_speed_scale", fast_speed_scale)
	invulnerable_duration = _resource_float(player_config, &"player_invulnerable_duration", invulnerable_duration)
	fast_overdrive_grace = _resource_float(time_config, &"fast_overdrive_grace", fast_overdrive_grace)
	fast_overdrive_ramp_seconds = _resource_float(time_config, &"fast_overdrive_ramp_seconds", fast_overdrive_ramp_seconds)
	fast_overdrive_hitbox_scale = _resource_float(player_config, &"fast_overdrive_hitbox_scale", fast_overdrive_hitbox_scale)
	brake_forward_drift_decay = _resource_float(player_config, &"brake_forward_drift_decay", brake_forward_drift_decay)
	boost_catapult_max_duration = _resource_float(player_config, &"boost_catapult_max_duration", boost_catapult_max_duration)
	boost_catapult_max_velocity = _resource_float(player_config, &"boost_catapult_max_velocity", boost_catapult_max_velocity)
	boost_catapult_stack_duration_multiplier = _resource_float(player_config, &"boost_catapult_stack_duration_multiplier", boost_catapult_stack_duration_multiplier)
	boost_catapult_stack_velocity_multiplier = _resource_float(player_config, &"boost_catapult_stack_velocity_multiplier", boost_catapult_stack_velocity_multiplier)
	safe_forward_dash_max_distance = _resource_float(time_config, &"time_snap_dash_max_distance", safe_forward_dash_max_distance)
	safe_forward_dash_min_effective_distance = _resource_float(time_config, &"time_snap_min_effective_distance", safe_forward_dash_min_effective_distance)
	boost_catapult_decay = _resource_float(reward_config, &"boost_collect_catapult_decay", boost_catapult_decay)
	max_lives = _resource_int(player_config, &"player_lives", max_lives)
	visual_config = _resource_property(config, &"feedback_visual_config", null) as Resource
	var variant_entity: Resource = player_variant.get(&"entity_data") if player_variant != null else null
	var active_entity: Resource = variant_entity if variant_entity != null else entity_data
	var variant_visual: Resource = player_variant.get(&"visual_config") if player_variant != null else null
	var active_visual: Resource = variant_visual if variant_visual != null else (_resource_property(player_config, &"player_visual_config", null) as Resource)
	_apply_player_visual_config(active_visual)
	texture = active_entity.texture if active_entity != null else null
	visual_size = active_entity.visual_size if active_entity != null else visual_size
	if active_visual != null and "visual_size" in active_visual and active_visual.visual_size != Vector2.ZERO:
		visual_size = active_visual.visual_size
	_apply_player_variant(player_variant)
	_apply_run_modifiers(modifiers if modifiers is Dictionary else {})
	reset(Vector2.ZERO)
	_apply_visual()
	_update_shapes()


func bind_upgrade_system(system: Node) -> void:
	upgrade_system = system


func reset(start_pos: Vector2) -> void:
	position = start_pos
	velocity = Vector2.ZERO
	lives = max_lives
	invulnerable_time = 0.0
	input_enabled = true
	brake_drift_velocity = 0.0
	boost_catapult_time = 0.0
	boost_catapult_velocity = 0.0
	boost_catapult_decay_multiplier = 1.0
	safe_forward_dash_time = 0.0
	safe_forward_dash_duration = 0.0
	safe_forward_dash_remaining_distance = 0.0
	safe_forward_dash_direction = Vector2.RIGHT
	safe_forward_dash_home_suppression_time = 0.0
	safe_forward_dash_home_suppression_duration = 0.0
	brake_pressure = 0.0
	pressure_shell_active = false
	graze_reward_lockout_timer = 0.0
	rewind_buffer = 0.0
	_sprite_input_axis = 0
	_sprite_press_timer = 0.0
	_sprite_return_from_axis = 0
	_sprite_return_timer = 0.0
	_set_sprite_texture(_idle_texture())
	_update_sprite_invulnerability_feedback()
	health_changed.emit(lives, max_lives)


func update_player(delta: float, vertical_axis: float, throttle: float, play_rect: Rect2) -> void:
	time_throttle = throttle
	invulnerable_time = maxf(0.0, invulnerable_time - delta)
	graze_reward_lockout_timer = maxf(0.0, graze_reward_lockout_timer - delta)
	_update_brake_pressure(delta)
	var mode_scale := 1.0
	if throttle > 0.0:
		mode_scale = lerpf(1.0, fast_speed_scale, throttle)
	elif throttle < 0.0:
		mode_scale = lerpf(1.0, slow_speed_scale, -throttle)
	var is_catapulting := boost_catapult_time > 0.0
	if is_catapulting:
		boost_catapult_time = maxf(boost_catapult_time - delta, 0.0)
		boost_catapult_velocity = move_toward(boost_catapult_velocity, 0.0, boost_catapult_decay * boost_catapult_decay_multiplier * delta)
	else:
		boost_catapult_decay_multiplier = 1.0
	var target_home_x := play_rect.position.x + home_x
	var dash_home_suppression := 1.0 if _safe_forward_dash_active() else _safe_forward_dash_home_suppression_ratio()
	var x_velocity := 0.0 if is_catapulting else (target_home_x - position.x) * homing_strength * (1.0 - dash_home_suppression)
	safe_forward_dash_home_suppression_time = maxf(0.0, safe_forward_dash_home_suppression_time - delta)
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
	_update_safe_forward_dash(delta)
	var bounds := play_rect.grow(-18.0)
	position.x = clampf(position.x, bounds.position.x, bounds.end.x)
	position.y = clampf(position.y, bounds.position.y, bounds.end.y)
	_update_sprite_tilt(delta, vertical_axis if input_enabled else 0.0)
	_update_sprite_invulnerability_feedback()
	_update_shapes()
	queue_redraw()


func take_damage(amount: int) -> void:
	if invulnerable_time > 0.0:
		return
	if _consume_rewind_buffer():
		return
	if _consume_pressure_shell():
		return
	if graze_reward_lockout_seconds > 0.0:
		graze_reward_lockout_timer = graze_reward_lockout_seconds
	lives = maxi(0, lives - amount)
	invulnerable_time = invulnerable_duration
	health_changed.emit(lives, max_lives)
	if lives <= 0:
		died.emit()


func restore_full_health() -> void:
	lives = max_lives
	health_changed.emit(lives, max_lives)


func heal(amount: int) -> void:
	if amount <= 0:
		return
	var healed := mini(max_lives, lives + amount)
	if healed == lives:
		return
	lives = healed
	health_changed.emit(lives, max_lives)


func grant_invulnerability(duration: float) -> void:
	invulnerable_time = maxf(invulnerable_time, duration)


func can_gain_graze_reward() -> bool:
	return graze_reward_lockout_timer <= 0.0


func add_rewind_buffer(amount: float) -> void:
	if amount <= 0.0 or not _has_upgrade(&"red_rewind_buffer"):
		return
	var params := _upgrade_params(&"red_rewind_buffer")
	rewind_buffer_max = _param_float(params, "buffer_max", rewind_buffer_max)
	rewind_buffer = clampf(rewind_buffer + amount, 0.0, maxf(1.0, rewind_buffer_max))


func get_rewind_buffer_state() -> Dictionary:
	return {
		"enabled": _has_upgrade(&"red_rewind_buffer"),
		"current": rewind_buffer,
		"max": rewind_buffer_max,
	}


func apply_boost_catapult(duration: float, start_velocity: float, decay_multiplier := 1.0) -> void:
	var already_catapulting := boost_catapult_time > 0.0 or boost_catapult_velocity > 0.0
	var duration_multiplier := boost_catapult_stack_duration_multiplier if already_catapulting else 1.0
	var velocity_multiplier := boost_catapult_stack_velocity_multiplier if already_catapulting else 1.0
	var added_duration := maxf(0.0, duration) * maxf(0.0, duration_multiplier)
	var added_velocity := maxf(0.0, start_velocity) * maxf(0.0, velocity_multiplier)
	boost_catapult_time = minf(boost_catapult_time + added_duration, maxf(0.0, boost_catapult_max_duration))
	boost_catapult_velocity = minf(maxf(0.0, boost_catapult_velocity) + added_velocity, maxf(0.0, boost_catapult_max_velocity))
	boost_catapult_decay_multiplier = maxf(boost_catapult_decay_multiplier, maxf(0.1, decay_multiplier))


func apply_safe_forward_dash(
	duration: float,
	distance: float,
	max_distance := -1.0,
	play_rect := Rect2(),
	direction := Vector2.RIGHT,
	min_effective_distance := -1.0,
	home_suppression_seconds := 0.0
) -> bool:
	var dash_duration := maxf(0.0, duration)
	var dash_distance := maxf(0.0, distance)
	if dash_duration <= 0.0 or dash_distance <= 0.0:
		return false
	var already_dashing := safe_forward_dash_time > 0.0 and safe_forward_dash_remaining_distance > 0.0
	var duration_multiplier := boost_catapult_stack_duration_multiplier if already_dashing else 1.0
	var distance_multiplier := boost_catapult_stack_velocity_multiplier if already_dashing else 1.0
	var distance_cap := maxf(0.0, max_distance) if max_distance >= 0.0 else safe_forward_dash_max_distance
	var applied_direction := direction.normalized() if direction.length_squared() > 0.001 else Vector2.RIGHT
	var requested_distance := dash_distance * maxf(0.0, distance_multiplier)
	var current_remaining := safe_forward_dash_remaining_distance if already_dashing else 0.0
	var cap_room := maxf(0.0, distance_cap - current_remaining)
	requested_distance = minf(requested_distance, cap_room)
	if requested_distance <= 0.0:
		return false
	var available_distance := _available_dash_distance(play_rect, applied_direction, requested_distance)
	var effective_distance := minf(requested_distance, available_distance)
	var min_distance := safe_forward_dash_min_effective_distance if min_effective_distance < 0.0 else maxf(0.0, min_effective_distance)
	if effective_distance < min_distance:
		return false
	safe_forward_dash_duration = maxf(safe_forward_dash_duration, dash_duration)
	safe_forward_dash_time = minf(safe_forward_dash_time + dash_duration * maxf(0.0, duration_multiplier), safe_forward_dash_duration)
	safe_forward_dash_direction = applied_direction
	safe_forward_dash_remaining_distance = minf(
		safe_forward_dash_remaining_distance + effective_distance,
		distance_cap
	)
	if home_suppression_seconds > 0.0:
		safe_forward_dash_home_suppression_duration = maxf(safe_forward_dash_home_suppression_duration, home_suppression_seconds)
		safe_forward_dash_home_suppression_time = maxf(safe_forward_dash_home_suppression_time, home_suppression_seconds)
	return true


func _update_safe_forward_dash(delta: float) -> void:
	if safe_forward_dash_time <= 0.0 or safe_forward_dash_remaining_distance <= 0.0:
		safe_forward_dash_time = 0.0
		safe_forward_dash_duration = 0.0
		safe_forward_dash_remaining_distance = 0.0
		safe_forward_dash_direction = Vector2.RIGHT
		return
	var step := minf(safe_forward_dash_remaining_distance, safe_forward_dash_remaining_distance / maxf(safe_forward_dash_time, delta) * delta)
	position += safe_forward_dash_direction * step
	safe_forward_dash_remaining_distance = maxf(0.0, safe_forward_dash_remaining_distance - step)
	safe_forward_dash_time = maxf(0.0, safe_forward_dash_time - delta)
	if safe_forward_dash_time <= 0.0 or safe_forward_dash_remaining_distance <= 0.0:
		safe_forward_dash_time = 0.0
		safe_forward_dash_duration = 0.0
		safe_forward_dash_remaining_distance = 0.0
		safe_forward_dash_direction = Vector2.RIGHT


func _safe_forward_dash_active() -> bool:
	return safe_forward_dash_time > 0.0 and safe_forward_dash_remaining_distance > 0.0


func _safe_forward_dash_home_suppression_ratio() -> float:
	if safe_forward_dash_home_suppression_time <= 0.0 or safe_forward_dash_home_suppression_duration <= 0.0:
		return 0.0
	return clampf(safe_forward_dash_home_suppression_time / safe_forward_dash_home_suppression_duration, 0.0, 1.0)


func _available_dash_distance(play_rect: Rect2, direction: Vector2, requested_distance: float) -> float:
	if play_rect.size.x <= 0.0 or play_rect.size.y <= 0.0:
		return requested_distance
	var bounds := play_rect.grow(-18.0)
	var available := requested_distance
	if direction.x > 0.001:
		available = minf(available, maxf(0.0, (bounds.end.x - position.x) / direction.x))
	elif direction.x < -0.001:
		available = minf(available, maxf(0.0, (bounds.position.x - position.x) / direction.x))
	if direction.y > 0.001:
		available = minf(available, maxf(0.0, (bounds.end.y - position.y) / direction.y))
	elif direction.y < -0.001:
		available = minf(available, maxf(0.0, (bounds.position.y - position.y) / direction.y))
	return maxf(0.0, available)


func get_timeline_state() -> Dictionary:
	return {
		"position": position,
		"velocity": velocity,
		"lives": lives,
		"invulnerable_time": invulnerable_time,
		"time_throttle": time_throttle,
		"fast_overdrive_time": fast_overdrive_time,
		"brake_drift_velocity": brake_drift_velocity,
		"brake_pressure": brake_pressure,
		"pressure_shell_active": pressure_shell_active,
		"boost_catapult_time": boost_catapult_time,
		"boost_catapult_velocity": boost_catapult_velocity,
		"boost_catapult_decay_multiplier": boost_catapult_decay_multiplier,
		"safe_forward_dash_time": safe_forward_dash_time,
		"safe_forward_dash_duration": safe_forward_dash_duration,
		"safe_forward_dash_remaining_distance": safe_forward_dash_remaining_distance,
		"safe_forward_dash_direction": safe_forward_dash_direction,
		"safe_forward_dash_home_suppression_time": safe_forward_dash_home_suppression_time,
		"safe_forward_dash_home_suppression_duration": safe_forward_dash_home_suppression_duration,
	}


func apply_timeline_state(state: Dictionary) -> void:
	if state.has("position"):
		position = state["position"]
	if state.has("velocity"):
		velocity = state["velocity"]
	lives = int(state.get("lives", lives))
	invulnerable_time = float(state.get("invulnerable_time", invulnerable_time))
	time_throttle = float(state.get("time_throttle", time_throttle))
	fast_overdrive_time = float(state.get("fast_overdrive_time", fast_overdrive_time))
	brake_drift_velocity = float(state.get("brake_drift_velocity", brake_drift_velocity))
	brake_pressure = float(state.get("brake_pressure", brake_pressure))
	pressure_shell_active = bool(state.get("pressure_shell_active", pressure_shell_active))
	boost_catapult_time = float(state.get("boost_catapult_time", boost_catapult_time))
	boost_catapult_velocity = float(state.get("boost_catapult_velocity", boost_catapult_velocity))
	boost_catapult_decay_multiplier = float(state.get("boost_catapult_decay_multiplier", boost_catapult_decay_multiplier))
	safe_forward_dash_time = float(state.get("safe_forward_dash_time", safe_forward_dash_time))
	safe_forward_dash_duration = float(state.get("safe_forward_dash_duration", safe_forward_dash_duration))
	safe_forward_dash_remaining_distance = float(state.get("safe_forward_dash_remaining_distance", safe_forward_dash_remaining_distance))
	var dash_direction_value = state.get("safe_forward_dash_direction", safe_forward_dash_direction)
	safe_forward_dash_direction = dash_direction_value if dash_direction_value is Vector2 else Vector2.RIGHT
	safe_forward_dash_home_suppression_time = float(state.get("safe_forward_dash_home_suppression_time", safe_forward_dash_home_suppression_time))
	safe_forward_dash_home_suppression_duration = float(state.get("safe_forward_dash_home_suppression_duration", safe_forward_dash_home_suppression_duration))
	_update_shapes()
	health_changed.emit(lives, max_lives)
	queue_redraw()


func clear_time_motion_after_rewind() -> void:
	time_throttle = 0.0
	fast_overdrive_time = 0.0
	brake_drift_velocity = 0.0
	brake_pressure = 0.0
	pressure_shell_active = false
	boost_catapult_time = 0.0
	boost_catapult_velocity = 0.0
	boost_catapult_decay_multiplier = 1.0
	safe_forward_dash_time = 0.0
	safe_forward_dash_duration = 0.0
	safe_forward_dash_remaining_distance = 0.0
	safe_forward_dash_direction = Vector2.RIGHT
	safe_forward_dash_home_suppression_time = 0.0
	safe_forward_dash_home_suppression_duration = 0.0
	_sprite_input_axis = 0
	_sprite_press_timer = 0.0
	_sprite_return_timer = 0.0
	_set_sprite_texture(_idle_texture())
	_update_sprite_invulnerability_feedback()
	_update_shapes()
	queue_redraw()


func _apply_player_visual_config(player_visual: Resource) -> void:
	sprite_idle_texture = null
	sprite_up_texture = null
	sprite_up_return_texture = null
	sprite_down_texture = null
	sprite_down_return_texture = null
	sprite_return_seconds = 0.12
	sprite_base_scale = Vector2.ONE
	if player_visual == null:
		return
	sprite_idle_texture = player_visual.idle_texture
	sprite_up_texture = player_visual.up_texture
	sprite_up_return_texture = player_visual.up_return_texture
	sprite_down_texture = player_visual.down_texture
	sprite_down_return_texture = player_visual.down_return_texture
	sprite_return_seconds = player_visual.return_seconds
	if "sprite_scale" in player_visual:
		sprite_base_scale = player_visual.sprite_scale


func _apply_player_variant(player_variant: Resource) -> void:
	if player_variant == null:
		return
	move_speed *= _variant_float(player_variant, &"move_speed_multiplier", 1.0)
	acceleration *= _variant_float(player_variant, &"acceleration_multiplier", 1.0)
	var collision_scale := _variant_float(player_variant, &"collision_scale", 1.0)
	collision_size *= collision_scale
	slow_collision_size *= collision_scale
	max_lives = maxi(1, max_lives + int(player_variant.get(&"lives_bonus") if player_variant.get(&"lives_bonus") != null else 0))
	invulnerable_duration += _variant_float(player_variant, &"invulnerable_bonus", 0.0)


func _apply_run_modifiers(modifiers: Dictionary) -> void:
	move_speed *= float(modifiers.get("move_speed_multiplier", 1.0))
	max_lives = maxi(1, max_lives + int(modifiers.get("lives_bonus", 0)))
	invulnerable_duration += float(modifiers.get("invulnerable_bonus", 0.0))
	normal_graze_distance *= float(modifiers.get("graze_distance_multiplier", 1.0))
	slow_graze_distance *= float(modifiers.get("graze_distance_multiplier", 1.0))
	graze_reward_lockout_seconds = maxf(0.0, float(modifiers.get("graze_reward_lockout_seconds", 0.0)))
	fast_overdrive_grace *= float(modifiers.get("fast_overdrive_grace_multiplier", 1.0))
	fast_overdrive_ramp_seconds *= float(modifiers.get("fast_overdrive_ramp_multiplier", 1.0))
	brake_pressure_max_multiplier *= float(modifiers.get("brake_pressure_max_multiplier", 1.0))


func get_active_collision_size() -> Vector2:
	var overdrive_pressure := clampf((fast_overdrive_time - fast_overdrive_grace) / maxf(0.01, fast_overdrive_ramp_seconds), 0.0, 1.0)
	var active_size := collision_size * (1.0 + fast_overdrive_hitbox_scale * overdrive_pressure)
	if _slow_upgrade_active():
		active_size = collision_size * _slow_hitbox_scale()
	return active_size


func get_brake_pressure_state() -> Dictionary:
	return {
		"enabled": _has_upgrade(&"slow_micro_frame"),
		"current": brake_pressure,
		"max": _brake_pressure_max(),
		"shell_active": pressure_shell_active,
	}


func release_brake_pressure_pulse(entity_container: Node, feedback: Node = null) -> bool:
	if not _has_upgrade(&"slow_pressure_pulse"):
		return false
	var params := _upgrade_params(&"slow_pressure_pulse")
	var max_pressure := _brake_pressure_max()
	var min_pressure := _param_float(params, "min_pressure", 25.0)
	if brake_pressure < min_pressure:
		return false
	var ratio := clampf(brake_pressure / maxf(1.0, max_pressure), 0.0, 1.0)
	var radius := lerpf(_param_float(params, "min_radius", 180.0), _param_float(params, "max_radius", 430.0), ratio)
	var push := lerpf(_param_float(params, "min_push", 90.0), _param_float(params, "max_push", 260.0), ratio)
	var push_duration := lerpf(_param_float(params, "min_push_duration", 0.18), _param_float(params, "max_push_duration", 0.48), ratio)
	if entity_container != null:
		for child in entity_container.get_children():
			if child == null or not is_instance_valid(child) or not ("data" in child) or child.data == null:
				continue
			if child.data.kind != "hazard" and child.data.kind != "boss_bullet":
				continue
			var offset: Vector2 = child.position - position
			var distance := offset.length()
			if distance > radius:
				continue
			var direction := offset.normalized() if distance > 0.001 else Vector2.RIGHT
			var falloff := 1.0 - clampf(distance / radius, 0.0, 1.0)
			if child.has_method("apply_pressure_push"):
				child.apply_pressure_push(direction, push * (0.35 + falloff * 0.65), push_duration)
	brake_pressure = 0.0
	pressure_shell_active = false
	if feedback != null and feedback.has_method("trigger_shockwave"):
		feedback.trigger_shockwave(position)
	_update_shapes()
	return true


func _apply_visual() -> void:
	if sprite == null:
		return
	sprite.rotation = PI / 2.0
	sprite.region_enabled = false
	_apply_sprite_solid_tint()
	_set_sprite_texture(_idle_texture())
	_update_sprite_invulnerability_feedback()


func _update_sprite_tilt(delta: float, vertical_axis: float) -> void:
	if sprite == null:
		return
	var axis := 0
	if vertical_axis < -0.01:
		axis = -1
	elif vertical_axis > 0.01:
		axis = 1
	if axis != 0:
		if _sprite_input_axis != axis:
			_sprite_input_axis = axis
			_sprite_press_timer = sprite_return_seconds
		_sprite_return_from_axis = axis
		_sprite_return_timer = 0.0
		if _sprite_press_timer > 0.0:
			_sprite_press_timer = maxf(0.0, _sprite_press_timer - delta)
			if _sprite_press_timer > sprite_return_seconds * 0.5:
				_set_sprite_texture(_transition_texture(axis))
			else:
				_set_sprite_texture(_hold_texture(axis))
			return
		_set_sprite_texture(_up_texture() if axis < 0 else _down_texture())
		return
	if _sprite_input_axis != 0:
		_sprite_return_from_axis = _sprite_input_axis
		_sprite_input_axis = 0
		_sprite_press_timer = 0.0
		_sprite_return_timer = sprite_return_seconds
	if _sprite_return_timer > 0.0:
		_sprite_return_timer = maxf(0.0, _sprite_return_timer - delta)
		if _sprite_return_timer > sprite_return_seconds * 0.5:
			_set_sprite_texture(_transition_texture(_sprite_return_from_axis))
		else:
			_set_sprite_texture(_idle_texture())
		return
	_set_sprite_texture(_idle_texture())


func _set_sprite_texture(frame_texture: Texture2D) -> void:
	if sprite == null:
		return
	sprite.texture = frame_texture
	if frame_texture == null:
		sprite.scale = Vector2.ONE
		return
	var frame_size := frame_texture.get_size()
	if frame_size.x <= 0.0 or frame_size.y <= 0.0:
		sprite.scale = Vector2.ONE
		return
	sprite.scale = Vector2(visual_size.x / frame_size.x, visual_size.y / frame_size.y) * sprite_base_scale
	_apply_sprite_scale()


func _apply_sprite_solid_tint() -> void:
	if sprite == null:
		return
	if not _visual_bool(&"player_solid_tint_enabled", true):
		sprite.material = null
		return
	if _solid_tint_material == null:
		_solid_tint_material = ShaderMaterial.new()
		_solid_tint_material.shader = SOLID_TINT_SHADER
	var tint := _visual_color(&"player_solid_tint_color", Color(0.75, 0.97, 0.0, 1.0))
	_solid_tint_material.set_shader_parameter("tint_color", tint)
	sprite.material = _solid_tint_material


func _hold_texture(axis: int) -> Texture2D:
	return _up_texture() if axis < 0 else _down_texture()


func _transition_texture(axis: int) -> Texture2D:
	return _up_return_texture() if axis < 0 else _down_return_texture()


func _idle_texture() -> Texture2D:
	return sprite_idle_texture if sprite_idle_texture != null else texture


func _up_texture() -> Texture2D:
	return sprite_up_texture if sprite_up_texture != null else _idle_texture()


func _up_return_texture() -> Texture2D:
	return sprite_up_return_texture if sprite_up_return_texture != null else _idle_texture()


func _down_texture() -> Texture2D:
	return sprite_down_texture if sprite_down_texture != null else _idle_texture()


func _down_return_texture() -> Texture2D:
	return sprite_down_return_texture if sprite_down_return_texture != null else _idle_texture()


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
	_apply_sprite_scale()


func _update_brake_pressure(delta: float) -> void:
	if not _has_upgrade(&"slow_micro_frame"):
		brake_pressure = 0.0
		pressure_shell_active = false
		return
	var max_pressure := _brake_pressure_max()
	if time_throttle < -0.25 and input_enabled:
		var params := _upgrade_params(&"slow_micro_frame")
		brake_pressure = minf(max_pressure, brake_pressure + _param_float(params, "pressure_charge_rate", 24.0) * delta)
	if _has_upgrade(&"slow_pressure_shell"):
		var shell_params := _upgrade_params(&"slow_pressure_shell")
		var threshold := _param_float(shell_params, "shield_threshold", max_pressure)
		if brake_pressure >= threshold:
			pressure_shell_active = true


func _consume_pressure_shell() -> bool:
	if not pressure_shell_active or not _has_upgrade(&"slow_pressure_shell"):
		return false
	var params := _upgrade_params(&"slow_pressure_shell")
	brake_pressure = maxf(0.0, brake_pressure - _param_float(params, "pressure_consume", 65.0))
	pressure_shell_active = false
	invulnerable_time = invulnerable_duration
	return true


func _consume_rewind_buffer() -> bool:
	if not _has_upgrade(&"red_rewind_buffer"):
		return false
	var params := _upgrade_params(&"red_rewind_buffer")
	var consume := _param_float(params, "buffer_consume_on_hit", 60.0)
	if rewind_buffer < consume:
		return false
	rewind_buffer = maxf(0.0, rewind_buffer - consume)
	invulnerable_time = maxf(invulnerable_time, _param_float(params, "invulnerable_seconds", invulnerable_duration * 0.65))
	if graze_reward_lockout_seconds > 0.0:
		graze_reward_lockout_timer = graze_reward_lockout_seconds
	return true


func _slow_upgrade_active() -> bool:
	return time_throttle < -0.25 and _has_upgrade(&"slow_micro_frame")


func _slow_hitbox_scale() -> float:
	var params := _upgrade_params(&"slow_micro_frame")
	var base_scale := _param_float(params, "slow_hitbox_scale", 0.72)
	if _has_upgrade(&"slow_compression_dodge"):
		var compression_params := _upgrade_params(&"slow_compression_dodge")
		var min_scale := _param_float(compression_params, "min_hitbox_scale", 0.54)
		return lerpf(base_scale, min_scale, clampf(brake_pressure / _brake_pressure_max(), 0.0, 1.0))
	return base_scale


func _slow_sprite_scale() -> float:
	var params := _upgrade_params(&"slow_micro_frame")
	var base_scale := _param_float(params, "slow_sprite_scale", 0.82)
	if _slow_upgrade_active() and _has_upgrade(&"slow_compression_dodge"):
		var compression_params := _upgrade_params(&"slow_compression_dodge")
		var min_scale := _param_float(compression_params, "min_sprite_scale", 0.66)
		return lerpf(base_scale, min_scale, clampf(brake_pressure / _brake_pressure_max(), 0.0, 1.0))
	return base_scale


func _apply_sprite_scale() -> void:
	if sprite == null or sprite.texture == null:
		return
	var frame_size := sprite.texture.get_size()
	if frame_size.x <= 0.0 or frame_size.y <= 0.0:
		return
	var scale_multiplier := _slow_sprite_scale() if _slow_upgrade_active() else 1.0
	sprite.scale = Vector2(visual_size.x / frame_size.x, visual_size.y / frame_size.y) * sprite_base_scale * scale_multiplier


func _update_sprite_invulnerability_feedback() -> void:
	if sprite == null:
		return
	var alpha := 1.0
	if invulnerable_time > 0.0:
		var interval := maxf(0.01, _visual_float(&"invulnerable_blink_interval", 0.09))
		var blink_on := int(floor(Time.get_ticks_msec() / 1000.0 / interval)) % 2 == 0
		alpha = _visual_float(&"invulnerable_blink_high_alpha", 0.78) if blink_on else _visual_float(&"invulnerable_blink_low_alpha", 0.32)
		alpha = clampf(alpha, 0.0, 1.0)
	sprite.modulate = Color(sprite.modulate.r, sprite.modulate.g, sprite.modulate.b, alpha)


func _brake_pressure_max() -> float:
	var params := _upgrade_params(&"slow_micro_frame")
	return maxf(1.0, _param_float(params, "pressure_max", 100.0) * brake_pressure_max_multiplier)


func _has_upgrade(upgrade_id: StringName) -> bool:
	return upgrade_system != null and upgrade_system.has_method("has_upgrade") and upgrade_system.has_upgrade(upgrade_id)


func _upgrade_params(upgrade_id: StringName) -> Dictionary:
	if upgrade_system == null or not upgrade_system.has_method("get_upgrade_params"):
		return {}
	return upgrade_system.get_upgrade_params(upgrade_id)


func _param_float(params: Dictionary, key: String, fallback: float) -> float:
	if params.has(key):
		return float(params[key])
	return fallback


func _variant_float(variant: Resource, property: StringName, fallback: float) -> float:
	if variant == null:
		return fallback
	var value = variant.get(property)
	return float(value) if value != null else fallback


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value


func _resource_float(resource: Resource, property: StringName, fallback: float) -> float:
	return float(_resource_property(resource, property, fallback))


func _resource_int(resource: Resource, property: StringName, fallback: int) -> int:
	return int(_resource_property(resource, property, fallback))


func _resource_vector2(resource: Resource, property: StringName, fallback: Vector2) -> Vector2:
	var value = _resource_property(resource, property, fallback)
	return value if value is Vector2 else fallback


func _on_graze_area_entered(area: Area2D) -> void:
	if area != null and area.has_method("update_actor"):
		grazed.emit(area)


func _draw() -> void:
	_draw_status_slots()
	if time_throttle > 0.02:
		_draw_boost_flame()
	elif time_throttle < -0.02:
		_draw_slow_indicator()


func _draw_status_slots() -> void:
	for slot in _status_slots():
		_draw_status_slot(slot)


func _status_slots() -> Array[Dictionary]:
	var slots: Array[Dictionary] = []
	if _has_upgrade(&"slow_micro_frame"):
		slots.append({
			"position": &"top",
			"ratio": clampf(brake_pressure / _brake_pressure_max(), 0.0, 1.0),
			"ready": _slow_pressure_ready(),
			"shell": pressure_shell_active,
		})
	return slots


func _draw_status_slot(slot: Dictionary) -> void:
	var slot_position := StringName(slot.get("position", &"top"))
	var angles := _status_slot_angles(slot_position)
	var start_angle := angles.x
	var end_angle := angles.y
	var ratio := clampf(float(slot.get("ratio", 0.0)), 0.0, 1.0)
	var radius := _visual_float(&"status_slot_radius", 52.0)
	var point_count := maxi(4, int(_visual_float(&"status_slot_arc_points", 18.0)))
	var background_width := _visual_float(&"status_slot_background_width", 3.0)
	var fill_width := _visual_float(&"status_slot_fill_width", 5.0)
	var fill_color := _visual_color(&"status_slot_pressure_color", Color(0.0, 0.9, 0.62, 0.95))
	if bool(slot.get("shell", false)):
		fill_color = _visual_color(&"status_slot_shell_color", Color(0.42, 0.86, 1.0, 1.0))
	elif bool(slot.get("ready", false)):
		fill_color = _visual_color(&"status_slot_ready_color", Color(1.0, 0.9, 0.28, 1.0))
	draw_arc(
		Vector2.ZERO,
		radius,
		start_angle,
		end_angle,
		point_count,
		_visual_color(&"status_slot_background_color", Color(0.09, 0.15, 0.2, 0.48)),
		background_width
	)
	if ratio <= 0.0:
		return
	draw_arc(
		Vector2.ZERO,
		radius,
		start_angle,
		lerpf(start_angle, end_angle, ratio),
		point_count,
		fill_color,
		fill_width
	)


func _status_slot_angles(slot_position: StringName) -> Vector2:
	var arc_degrees := clampf(_visual_float(&"status_slot_arc_degrees", 90.0), 15.0, 160.0)
	var half_arc := deg_to_rad(arc_degrees * 0.5)
	var center_angle := -PI * 0.5
	match slot_position:
		&"right":
			center_angle = 0.0
		&"bottom":
			center_angle = PI * 0.5
		&"left":
			center_angle = PI
	return Vector2(center_angle - half_arc, center_angle + half_arc)


func _slow_pressure_ready() -> bool:
	if pressure_shell_active:
		return true
	if _has_upgrade(&"slow_pressure_pulse"):
		var pulse_params := _upgrade_params(&"slow_pressure_pulse")
		return brake_pressure >= _param_float(pulse_params, "min_pressure", 25.0)
	if _has_upgrade(&"slow_pressure_shell"):
		var shell_params := _upgrade_params(&"slow_pressure_shell")
		return brake_pressure >= _param_float(shell_params, "shield_threshold", _brake_pressure_max())
	return false


func _draw_boost_flame() -> void:
	var threshold := _visual_float(&"boost_burst_threshold", 0.68)
	var charge := clampf(time_throttle / threshold, 0.0, 1.0)
	var burst := clampf((time_throttle - threshold) / maxf(0.01, 1.0 - threshold), 0.0, 1.0)
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / _visual_float(&"flame_pulse_speed", 45.0))
	var overdrive_blend := _overdrive_flame_blend()
	var glow_base := _visual_color(&"flame_glow_color", Color(1.0, 0.58, 0.12, 1.0))
	var line_base := _visual_color(&"flame_line_color", Color(1.0, 0.48, 0.08, 1.0))
	if fever_active:
		glow_base = _fever_flame_color(0)
		line_base = _fever_flame_color(2)
	elif overdrive_blend > 0.0:
		glow_base = glow_base.lerp(_visual_color(&"overdrive_flame_color", Color(1.0, 0.08, 0.04, 1.0)), overdrive_blend)
		line_base = line_base.lerp(_visual_color(&"overdrive_flame_core_color", Color(1.0, 0.82, 0.24, 1.0)), overdrive_blend)
	var glow_color := Color(glow_base.r, glow_base.g, glow_base.b, 0.22 + 0.16 * charge)
	var line_color := Color(line_base.r, line_base.g, line_base.b, 0.2 + 0.28 * charge)
	if burst <= 0.0:
		draw_circle(Vector2(-36.0, 0.0), _visual_float(&"flame_glow_radius_base", 14.0) + _visual_float(&"flame_glow_radius_charge", 10.0) * charge + 3.0 * pulse, glow_color)
		for i in range(int(_visual_float(&"flame_line_count", 3.0))):
			if fever_active:
				line_color = _fever_flame_color(i)
			var length := _visual_float(&"flame_line_length_base", 20.0) + charge * _visual_float(&"flame_line_length_charge", 34.0) + float(i) * 8.0
			var y := _visual_float(&"flame_line_y_start", -10.0) + float(i) * _visual_float(&"flame_line_y_step", 10.0)
			var start_x := _visual_float(&"flame_line_start_x", -28.0)
			draw_line(Vector2(start_x, y), Vector2(start_x - length, y * 0.6), line_color, _visual_float(&"flame_line_thickness_base", 3.0) + 2.0 * charge)
	else:
		var burst_base := _visual_color(&"flame_burst_color", Color(1.0, 0.75, 0.22, 1.0))
		if fever_active:
			burst_base = _fever_flame_color(0)
		elif overdrive_blend > 0.0:
			burst_base = burst_base.lerp(_visual_color(&"overdrive_flame_color", Color(1.0, 0.08, 0.04, 1.0)), overdrive_blend)
		var burst_color := Color(burst_base.r, burst_base.g, burst_base.b, 0.34 + 0.25 * burst)
		for i in range(int(_visual_float(&"flame_burst_line_count", 7.0))):
			if fever_active:
				burst_color = _with_alpha(_fever_flame_color(i), 0.34 + 0.25 * burst)
			var length := _visual_float(&"flame_burst_length_base", 58.0) + burst * _visual_float(&"flame_burst_length_charge", 82.0) + float(i) * 18.0
			var spread := _visual_float(&"flame_burst_spread_base", 8.0) + float(i % 3) * 8.0
			var y_top := -spread - float(i) * 1.7
			var y_bottom := spread + float(i) * 1.7
			var start_x := _visual_float(&"flame_burst_line_start_x", -30.0) - i * 5.0
			draw_line(Vector2(start_x, y_top), Vector2(start_x - length, y_top * 0.2), burst_color, _visual_float(&"flame_burst_line_thickness_base", 5.0) + burst * 4.0)
			draw_line(Vector2(start_x, y_bottom), Vector2(start_x - length, y_bottom * 0.2), burst_color, _visual_float(&"flame_burst_line_thickness_base", 5.0) + burst * 4.0)
		var circle_base := _visual_color(&"flame_burst_circle_color", Color(1.0, 0.74, 0.22, 1.0))
		if fever_active:
			circle_base = _fever_flame_color(4)
		elif overdrive_blend > 0.0:
			circle_base = circle_base.lerp(_visual_color(&"overdrive_flame_core_color", Color(1.0, 0.82, 0.24, 1.0)), overdrive_blend)
		draw_circle(Vector2(-46.0, 0.0), _visual_float(&"flame_burst_circle_radius_base", 20.0) + _visual_float(&"flame_burst_circle_pulse_px", 9.0) * pulse, Color(circle_base.r, circle_base.g, circle_base.b, 0.28 + 0.24 * burst))
	if overdrive_blend > 0.0:
		_draw_overdrive_sparks(overdrive_blend)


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


func _visual_bool(property: StringName, fallback: bool) -> bool:
	if visual_config != null:
		var value = visual_config.get(property)
		if value != null:
			return bool(value)
	return fallback


func _fever_flame_color(offset: int) -> Color:
	if visual_config == null:
		return _visual_color(&"flame_burst_color", Color(1.0, 0.75, 0.22, 1.0))
	var colors: Array = visual_config.get("fever_flame_rainbow_colors")
	if colors == null or colors.is_empty():
		return _visual_color(&"flame_burst_color", Color(1.0, 0.75, 0.22, 1.0))
	var speed := _visual_float(&"fever_flame_color_cycle_speed", 7.0)
	var index := int(Time.get_ticks_msec() / 1000.0 * speed + float(offset)) % colors.size()
	return colors[index] as Color


func _with_alpha(color: Color, alpha: float) -> Color:
	return Color(color.r, color.g, color.b, alpha)


func _is_overdrive_flame_active() -> bool:
	return fast_input_pressed and fast_overdrive_time > fast_overdrive_grace


func _overdrive_flame_blend() -> float:
	if fever_active or not _is_overdrive_flame_active():
		return 0.0
	var blend_seconds := _visual_float(&"overdrive_flame_blend_seconds", 0.35)
	if blend_seconds <= 0.0:
		return 1.0
	var progress := clampf((fast_overdrive_time - fast_overdrive_grace) / blend_seconds, 0.0, 1.0)
	return progress * progress * (3.0 - 2.0 * progress)


func _draw_overdrive_sparks(intensity: float) -> void:
	intensity = clampf(intensity, 0.0, 1.0)
	if intensity <= 0.0:
		return
	var count := int(_visual_float(&"overdrive_spark_count", 10.0))
	var speed := _visual_float(&"overdrive_spark_cycle_speed", 18.0)
	var start_x := _visual_float(&"overdrive_spark_start_x", -42.0)
	var travel_px := _visual_float(&"overdrive_spark_travel_px", 42.0)
	var min_length := _visual_float(&"overdrive_spark_min_length", 16.0)
	var max_length := _visual_float(&"overdrive_spark_max_length", 48.0)
	var y_spread := _visual_float(&"overdrive_spark_y_spread", 32.0)
	var thickness := _visual_float(&"overdrive_spark_thickness", 3.0)
	var dot_radius := _visual_float(&"overdrive_spark_dot_radius", 3.0)
	var spark_color := _visual_color(&"overdrive_spark_color", Color(1.0, 0.18, 0.06, 1.0))
	var core_color := _visual_color(&"overdrive_spark_core_color", Color(1.0, 0.9, 0.35, 1.0))
	var spark_alpha_base := _visual_float(&"overdrive_spark_alpha_base", 0.42)
	var spark_alpha_peak := _visual_float(&"overdrive_spark_alpha_peak", 0.58)
	var core_alpha_base := _visual_float(&"overdrive_spark_core_alpha_base", 0.3)
	var core_alpha_peak := _visual_float(&"overdrive_spark_core_alpha_peak", 0.7)
	var time_value := Time.get_ticks_msec() / 1000.0
	for i in range(count):
		var phase := fmod(time_value * speed + float(i) * 0.618, 1.0)
		var wave := sin((phase + float(i) * 0.37) * TAU)
		var y := wave * y_spread * (0.35 + 0.65 * phase)
		var length := lerpf(min_length, max_length, phase)
		var start := Vector2(start_x - phase * travel_px, y)
		var end := start + Vector2(-length, y * 0.18)
		var alpha := 1.0 - phase
		var size_intensity := lerpf(0.7, 1.0, intensity)
		draw_line(start, end, _with_alpha(spark_color, (spark_alpha_base + spark_alpha_peak * alpha) * intensity), thickness * (0.45 + alpha) * size_intensity)
		draw_circle(end, dot_radius * (0.45 + alpha) * size_intensity, _with_alpha(core_color, (core_alpha_base + core_alpha_peak * alpha) * intensity))
