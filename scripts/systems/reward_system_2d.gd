class_name RewardSystem2D
extends Node

signal score_changed(score: float)
signal combo_changed(stacks: int, timer: float)
signal coins_changed(coins: int)
signal energy_changed(energy: float, max_energy: float)
signal fever_changed(active: bool)

var config: Resource
var upgrade_system: Node
var run_modifiers := {}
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
		best_combo_stacks = maxi(best_combo_stacks, combo_stacks)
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
var best_combo_stacks := 0
var fever_active := false:
	set(value):
		if fever_active == value:
			return
		fever_active = value
		fever_elapsed = 0.0 if fever_active else fever_elapsed
		fever_changed.emit(fever_active)
var fever_elapsed := 0.0


func configure(p_config: Resource, modifiers := {}) -> void:
	config = p_config
	run_modifiers = modifiers if modifiers is Dictionary else {}
	max_energy = config.max_energy


func bind_upgrade_system(system: Node) -> void:
	upgrade_system = system


func reset() -> void:
	score = 0.0
	coins = 0
	best_combo_stacks = 0
	combo_stacks = 0
	combo_timer = 0.0
	max_energy = config.max_energy if config != null else 80.0
	energy = 0.0
	fever_active = false
	fever_elapsed = 0.0


func update(delta: float, throttle: float, speed_mode: int, world_scale := 1.0) -> void:
	if config == null:
		return
	score += delta * config.base_score_per_second * get_total_score_multiplier(throttle) * world_scale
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
	else:
		_try_enter_fever()


func add_combo(amount: int) -> void:
	if config == null:
		return
	combo_stacks = mini(config.max_combo_stacks, combo_stacks + amount)
	combo_timer = config.combo_window_seconds
	_try_enter_fever()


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
			coins += maxi(1, int(round(float(data.coin_value) * _coin_value_multiplier())))
			score += data.score_value * get_total_score_multiplier(throttle)
		"time_shard":
			score += data.score_value * get_total_score_multiplier(throttle)
			add_combo(1)
		"heart":
			score += data.score_value * get_total_score_multiplier(throttle)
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
	if config != null:
		score = maxf(score - config.hazard_hit_penalty, 0.0)
	break_combo()


func register_fever_rewind() -> void:
	if config != null and config.rewind_config != null:
		score = maxf(score - config.rewind_config.score_penalty, 0.0)
	break_combo()
	fever_active = false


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


func _try_enter_fever() -> void:
	if config != null and not fever_active and combo_stacks >= config.fever_enter_combo_stacks:
		fever_active = true


func _coin_value_multiplier() -> float:
	var multiplier := 1.0
	if _has_upgrade(&"magnet_coin_value"):
		multiplier *= _upgrade_float(&"magnet_coin_value", "coin_multiplier", 2.0)
	return multiplier


func _has_upgrade(upgrade_id: StringName) -> bool:
	return upgrade_system != null and upgrade_system.has_method("has_upgrade") and upgrade_system.has_upgrade(upgrade_id)


func _upgrade_float(upgrade_id: StringName, key: String, fallback: float) -> float:
	if upgrade_system == null or not upgrade_system.has_method("get_upgrade_params"):
		return fallback
	var params: Dictionary = upgrade_system.get_upgrade_params(upgrade_id)
	return float(params[key]) if params.has(key) else fallback
