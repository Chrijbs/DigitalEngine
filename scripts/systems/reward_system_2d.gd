class_name RewardSystem2D
extends Node

signal score_changed(score: float)
signal combo_changed(stacks: int, timer: float)
signal coins_changed(coins: int)
signal energy_changed(energy: float, max_energy: float)
signal fever_changed(active: bool)
signal time_backlash_changed(active: bool, remaining: float, total: float)

var config: Resource
var score := 0.0:
	set(value):
		score = maxf(0.0, value)
		score_changed.emit(score)
var coins := 0:
	set(value):
		coins = maxi(0, value)
		coins_changed.emit(coins)
var combo_stacks := 0:
	set(value):
		combo_stacks = value
		combo_changed.emit(combo_stacks, combo_timer)
var combo_timer := 0.0:
	set(value):
		combo_timer = value
		combo_changed.emit(combo_stacks, combo_timer)
var energy := 0.0:
	set(value):
		energy = clampf(value, 0.0, max_energy)
		energy_changed.emit(energy, max_energy)
var max_energy := 80.0
var fever_active := false:
	set(value):
		if fever_active == value:
			return
		fever_active = value
		fever_elapsed = 0.0 if fever_active else fever_elapsed
		fever_changed.emit(fever_active)
var fever_elapsed := 0.0
var time_backlash_active := false
var time_backlash_timer := 0.0


func configure(p_config: Resource) -> void:
	config = p_config
	max_energy = config.max_energy


func reset() -> void:
	score = 0.0
	coins = 0
	combo_stacks = 0
	combo_timer = 0.0
	max_energy = config.max_energy if config != null else 80.0
	energy = 0.0
	fever_active = false
	fever_elapsed = 0.0
	time_backlash_active = false
	time_backlash_timer = 0.0
	time_backlash_changed.emit(false, 0.0, config.time_backlash_duration if config != null else 5.0)


func update(delta: float, throttle: float, speed_mode: int, world_scale := 1.0) -> void:
	if config == null:
		return
	score += delta * config.base_score_per_second * get_total_score_multiplier(throttle) * world_scale
	_update_time_backlash(delta)
	if combo_stacks > 0:
		var drain := delta
		if speed_mode == 0:
			drain *= config.combo_drain_slow_mult
		elif speed_mode == 2:
			drain *= config.combo_drain_fast_mult
		combo_timer -= drain
		if combo_timer <= 0.0:
			combo_stacks = maxi(0, combo_stacks - 1)
			combo_timer = config.combo_window_seconds if combo_stacks > 0 else 0.0
	if fever_active:
		fever_elapsed += delta
		if fever_elapsed >= config.fever_min_duration and combo_stacks <= config.fever_exit_combo_stacks:
			fever_active = false
	elif combo_stacks >= config.fever_enter_combo_stacks and not time_backlash_active:
		fever_active = true


func add_combo(amount: int) -> void:
	if config == null:
		return
	combo_stacks = mini(config.max_combo_stacks, combo_stacks + amount)
	combo_timer = config.combo_window_seconds


func break_combo() -> void:
	combo_stacks = 0
	combo_timer = 0.0


func add_energy(amount: float) -> void:
	energy += amount


func spend_energy(amount: float) -> bool:
	if energy < amount:
		return false
	energy -= amount
	return true


func collect_entity(data: Resource, throttle: float) -> void:
	if data == null:
		return
	match data.kind:
		"coin":
			coins += maxi(1, data.coin_value)
			score += data.score_value * get_total_score_multiplier(throttle)
		"time_shard":
			score += data.score_value * get_total_score_multiplier(throttle)
			add_combo(1)
		"boost_gate":
			score += data.score_value * get_total_score_multiplier(throttle)
			add_combo(2)


func register_graze(speed_mode: int) -> void:
	if config == null:
		return
	var gain := 0.0
	match speed_mode:
		0:
			gain = config.graze_energy_slow
		2:
			gain = config.graze_energy_fast
		_:
			gain = config.graze_energy_normal
	add_energy(gain)
	if speed_mode == 0:
		add_combo(1)
	var throttle := -1.0 if speed_mode == 0 else 1.0 if speed_mode == 2 else 0.0
	var graze_score: float = config.graze_score_slow if speed_mode == 0 else config.graze_score_normal
	score += graze_score * get_total_score_multiplier(throttle)


func register_hazard_destroyed(data: Resource, throttle: float) -> void:
	if data != null:
		score += data.score_value * get_total_score_multiplier(throttle)


func register_hit() -> void:
	if fever_active:
		trigger_time_backlash()
	if config != null:
		score = maxf(score - config.hazard_hit_penalty, 0.0)
	break_combo()


func trigger_time_backlash() -> void:
	if config == null or not fever_active:
		return
	time_backlash_active = true
	time_backlash_timer = config.time_backlash_duration
	fever_active = false
	time_backlash_changed.emit(true, time_backlash_timer, config.time_backlash_duration)


func register_near_miss(is_fast: bool) -> void:
	if config == null:
		return
	score += config.near_miss_score * get_total_score_multiplier(1.0 if is_fast else 0.0)
	if is_fast:
		add_combo(1)


func get_score_multiplier(throttle: float) -> float:
	if config == null:
		return 1.0
	if throttle > 0.0:
		return lerpf(1.0, config.fast_score_multiplier, throttle)
	if throttle < 0.0:
		return lerpf(1.0, config.slow_score_multiplier, -throttle)
	return 1.0


func get_combo_multiplier() -> float:
	return 1.0 + float(combo_stacks) * (config.combo_bonus_per_stack if config != null else 0.16)


func get_total_score_multiplier(throttle: float) -> float:
	var fever_mult: float = config.fever_score_multiplier if config != null and fever_active else 1.0
	return get_score_multiplier(throttle) * get_combo_multiplier() * fever_mult


func _update_time_backlash(delta: float) -> void:
	if config == null or not time_backlash_active:
		return
	time_backlash_timer = maxf(0.0, time_backlash_timer - delta)
	time_backlash_changed.emit(time_backlash_active, time_backlash_timer, config.time_backlash_duration)
	if time_backlash_timer <= 0.0:
		time_backlash_active = false
		time_backlash_changed.emit(false, 0.0, config.time_backlash_duration)
