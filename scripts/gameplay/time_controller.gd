class_name TimeController
extends Node

@export var run_balance: RunBalanceConfig
@export var time_config: TimeConfig
@export var fever_config: FeverConfig
@export var spawn_config: SpawnConfig
@export var player: Player

# Time Snap exported parameters
@export var time_snap_duration: float = 0.3
@export var time_snap_cooldown: float = 15.0
@export var time_snap_energy_cost_ratio: float = 0.5
@export var time_snap_double_click_window: float = 0.2

# Timing variables
var time_left := 60.0
var time_throttle := 0.0
var throttle_velocity := 0.0
var fast_overdrive_time := 0.0
var near_death_grace_timer := 0.0
var rescue_slowmo_timer := 0.0

var run_modifiers = null

# Time Snap state
signal time_snap_activated()
signal time_snap_ended()
signal time_snap_cooldown_changed(remaining: float, total: float)
signal time_snap_energy_consumed(amount: float)

var energy := 0.0
var max_energy := 60.0
var time_snap_cooldown_remaining := 0.0
var time_snap_active := false
var time_snap_timer := 0.0
var _right_mouse_was_pressed := false
var _right_mouse_released_at := -1.0

# Configured parameters (read/copied from config resources)
var start_time_seconds := 60.0
var slow_timer_rate := 2.0
var fast_timer_rate := 0.45
var max_time_seconds := 120.0

# Base parameters (from config defaults for relative modifier additions)
var base_start_time_seconds := 60.0
var base_max_time_seconds := 120.0
var base_slow_timer_rate := 2.0

func _ready() -> void:
	_init_configs()

func _init_configs() -> void:
	if time_config != null:
		start_time_seconds = time_config.start_time_seconds
		slow_timer_rate = time_config.slow_timer_rate
		fast_timer_rate = time_config.fast_timer_rate
		max_time_seconds = time_config.max_time_seconds
		
		base_start_time_seconds = time_config.start_time_seconds
		base_max_time_seconds = time_config.max_time_seconds
		base_slow_timer_rate = time_config.slow_timer_rate

func apply_run_modifiers(modifiers) -> void:
	run_modifiers = modifiers
	if modifiers != null:
		max_time_seconds = base_max_time_seconds + modifiers.max_time_bonus
		slow_timer_rate = base_slow_timer_rate * modifiers.slow_timer_rate_multiplier
	else:
		max_time_seconds = base_max_time_seconds
		slow_timer_rate = base_slow_timer_rate

func reset() -> void:
	var start_bonus := float(run_modifiers.start_time_bonus) if run_modifiers != null and "start_time_bonus" in run_modifiers else 0.0
	time_left = minf(base_start_time_seconds + start_bonus, max_time_seconds)
	time_throttle = 0.0
	throttle_velocity = 0.0
	fast_overdrive_time = 0.0
	near_death_grace_timer = 0.0
	rescue_slowmo_timer = 0.0
	time_snap_cooldown_remaining = 0.0
	time_snap_active = false
	time_snap_timer = 0.0
	
	if player != null:
		player.time_throttle = 0.0
		player.active_mode = 1 # SpeedMode.NORMAL
		player.fast_overdrive_time = 0.0

func update(delta: float, fever_active: bool) -> void:
	_track_right_click(delta)
	_update_time_throttle(delta, fever_active)
	_update_time_snap(delta, fever_active)
	
	# Sync player fields
	if player != null:
		player.time_throttle = time_throttle
		player.active_mode = get_speed_mode()
		player.fast_overdrive_time = fast_overdrive_time

func _update_time_throttle(delta: float, fever_active: bool) -> void:
	var fever_exit_throttle := 0.0
	var fast_launch_max_speed := 3.4
	var fast_overdrive_threshold := 0.72
	
	if fever_config != null:
		fever_exit_throttle = fever_config.fever_exit_throttle
	if time_config != null:
		fast_launch_max_speed = time_config.fast_launch_max_speed

	if fever_active:
		throttle_velocity = fast_launch_max_speed
		time_throttle = 1.0
		fast_overdrive_time = 0.0
		return

	var fast_pressed := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	var slow_pressed := Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)

	# Fetch parameters from time_config with safe defaults
	var fast_launch_acceleration := 3.6
	var brake_force := 3.4
	var throttle_coast_drag := 2.6
	var time_throttle_return_speed := 1.8
	var brake_forward_drift_speed := 460.0
	
	if time_config != null:
		fast_launch_acceleration = time_config.fast_launch_acceleration
		brake_force = time_config.brake_force
		throttle_coast_drag = time_config.throttle_coast_drag
		time_throttle_return_speed = time_config.time_throttle_return_speed
		brake_forward_drift_speed = time_config.brake_forward_drift_speed
	if run_balance != null:
		fast_overdrive_threshold = run_balance.fast_overdrive_threshold

	if fast_pressed and not slow_pressed:
		throttle_velocity = minf(throttle_velocity + fast_launch_acceleration * delta, fast_launch_max_speed)
		time_throttle = minf(1.0, time_throttle + throttle_velocity * delta)
	elif slow_pressed and not fast_pressed:
		if time_throttle > 0.08:
			if player != null:
				player.brake_drift_velocity = maxf(player.brake_drift_velocity, brake_forward_drift_speed * clampf(time_throttle, 0.0, 1.0))
		throttle_velocity = minf(throttle_velocity, 0.0)
		time_throttle = move_toward(time_throttle, -1.0, brake_force * delta)
	else:
		throttle_velocity = move_toward(throttle_velocity, 0.0, throttle_coast_drag * delta)
		time_throttle = move_toward(time_throttle, 0.0, time_throttle_return_speed * delta)

	time_throttle = clampf(time_throttle, -1.0, 1.0)

	if time_throttle > fast_overdrive_threshold:
		fast_overdrive_time += delta * ((time_throttle - fast_overdrive_threshold) / maxf(0.01, 1.0 - fast_overdrive_threshold))
	else:
		fast_overdrive_time = maxf(fast_overdrive_time - delta * 1.35, 0.0)

func get_speed_mode() -> int:
	if time_throttle > 0.25:
		return 2 # SpeedMode.FAST
	if time_throttle < -0.25:
		return 0 # SpeedMode.SLOW
	return 1 # SpeedMode.NORMAL

func get_world_scale() -> float:
	var fast_world_scale := 1.75
	var slow_world_scale := 0.42
	if run_balance != null:
		fast_world_scale = run_balance.fast_world_scale
		slow_world_scale = run_balance.slow_world_scale
		
	if time_throttle > 0.0:
		return lerpf(1.0, fast_world_scale, time_throttle)
	if time_throttle < 0.0:
		return lerpf(1.0, slow_world_scale, -time_throttle)
	return 1.0

func get_timer_rate() -> float:
	if time_throttle > 0.0:
		return lerpf(1.0, fast_timer_rate, time_throttle)
	if time_throttle < 0.0:
		return lerpf(1.0, slow_timer_rate, -time_throttle)
	return 1.0

func get_total_timer_rate(skill_difficulty_level: int) -> float:
	return get_timer_rate() * get_skill_timer_rate_multiplier(skill_difficulty_level)

func get_skill_timer_rate_multiplier(skill_difficulty_level: int) -> float:
	var max_val := 2.6
	if spawn_config != null:
		max_val = spawn_config.skill_timer_rate_max_multiplier
	var level := float(skill_difficulty_level)
	return 1.0 + (max_val - 1.0) * (level / (level + 3.0))

func get_score_multiplier() -> float:
	var base_fast_score_multiplier := 3.0
	var base_slow_score_multiplier := 0.45
	if run_balance != null:
		base_fast_score_multiplier = run_balance.fast_score_multiplier
		base_slow_score_multiplier = run_balance.slow_score_multiplier
		
	var fast_score_multiplier := base_fast_score_multiplier
	if run_modifiers != null and "fast_score_multiplier_add" in run_modifiers:
		fast_score_multiplier += float(run_modifiers.fast_score_multiplier_add)
		
	var slow_score_multiplier := base_slow_score_multiplier
	
	if time_throttle > 0.0:
		return lerpf(1.0, fast_score_multiplier, time_throttle)
	if time_throttle < 0.0:
		return lerpf(1.0, slow_score_multiplier, -time_throttle)
	return 1.0

# ── Time Snap ──

func _track_right_click(_delta: float) -> void:
	var right_pressed := Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	if not right_pressed and _right_mouse_was_pressed:
		_right_mouse_released_at = Time.get_ticks_msec() / 1000.0
	elif right_pressed and not _right_mouse_was_pressed:
		if _right_mouse_released_at > 0.0:
			var elapsed := Time.get_ticks_msec() / 1000.0 - _right_mouse_released_at
			if elapsed > 0.0 and elapsed < time_snap_double_click_window:
				_try_time_snap()
	_right_mouse_was_pressed = right_pressed

func _update_time_snap(delta: float, fever_active: bool) -> void:
	if time_snap_active:
		time_snap_timer -= delta
		if time_snap_timer <= 0.0:
			time_snap_active = false
			_restore_time_scale()
			time_snap_ended.emit()
		return
	
	if time_snap_cooldown_remaining > 0.0:
		time_snap_cooldown_remaining = maxf(time_snap_cooldown_remaining - delta, 0.0)
		time_snap_cooldown_changed.emit(time_snap_cooldown_remaining, time_snap_cooldown)
		if time_snap_cooldown_remaining <= 0.0:
			time_snap_cooldown_changed.emit(0.0, time_snap_cooldown)

func _try_time_snap() -> void:
	if time_snap_active:
		return
	if time_snap_cooldown_remaining > 0.0:
		return
	var is_slow := get_speed_mode() == 0
	if not is_slow:
		return
	if energy < max_energy * time_snap_energy_cost_ratio:
		return
	
	# Activate Time Snap
	var cost := floor(energy * time_snap_energy_cost_ratio)
	time_snap_energy_consumed.emit(cost)
	
	time_snap_active = true
	time_snap_timer = time_snap_duration
	time_snap_cooldown_remaining = time_snap_cooldown
	time_snap_cooldown_changed.emit(time_snap_cooldown_remaining, time_snap_cooldown)
	
	Engine.time_scale = 0.05
	time_snap_activated.emit()

func _restore_time_scale() -> void:
	match get_speed_mode():
		0: Engine.time_scale = 0.5 if slow_timer_rate > 1.5 else slow_timer_rate
		2: Engine.time_scale = 1.5 if fast_timer_rate < 0.5 else fast_timer_rate
		_: Engine.time_scale = 1.0
