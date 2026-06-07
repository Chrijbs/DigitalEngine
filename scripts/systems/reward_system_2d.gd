class_name RewardSystem2D
extends Node

signal score_changed(score: float)
signal combo_changed(stacks: int, timer: float)
signal coins_changed(coins: int)
signal energy_changed(energy: float, max_energy: float)
signal fever_changed(active: bool)

var config: Resource
var rewind_config: Resource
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
var run_stats := {}
var fever_active := false:
	set(value):
		if fever_active == value:
			return
		fever_active = value
		if fever_active:
			_add_stat(&"fever_entries", 1.0)
			fever_elapsed = 0.0
		fever_changed.emit(fever_active)
var fever_elapsed := 0.0


func configure(p_config: Resource, modifiers := {}) -> void:
	config = _resource_property(p_config, &"reward_config", p_config) as Resource
	rewind_config = _resource_property(p_config, &"rewind_config", null) as Resource
	run_modifiers = modifiers if modifiers is Dictionary else {}
	max_energy = config.max_energy if config != null else 80.0


func bind_upgrade_system(system: Node) -> void:
	upgrade_system = system


func reset() -> void:
	_reset_stats()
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
	_record_mode_seconds(speed_mode, delta)
	var passive_score: float = delta * config.base_score_per_second * get_total_score_multiplier(throttle) * world_scale
	_add_score(&"score_passive", passive_score, throttle)
	if combo_stacks > 0:
		var drain := delta
		if speed_mode == TimeModeController2D.SpeedMode.SLOW:
			drain *= config.combo_drain_slow_mult
		elif speed_mode == TimeModeController2D.SpeedMode.FAST:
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
			var coin_value := maxi(1, int(round(float(data.coin_value) * _coin_value_multiplier())))
			coins += coin_value
			_add_stat(&"coins_collected", 1.0)
			_add_stat(&"coin_value_collected", float(coin_value))
			_add_score(&"score_coin", data.score_value * get_total_score_multiplier(throttle), throttle)
		"time_shard":
			_add_stat(&"time_shards_collected", 1.0)
			_add_score(&"score_time_shard", data.score_value * get_total_score_multiplier(throttle), throttle)
			add_combo(1)
		"heart":
			_add_stat(&"hearts_collected", 1.0)
			_add_score(&"score_heart", data.score_value * get_total_score_multiplier(throttle), throttle)
		"boost_gate":
			_add_stat(&"boost_gates_collected", 1.0)
			_add_score(&"score_boost_gate", data.score_value * get_total_score_multiplier(throttle), throttle)
			add_combo(2)
		"cargo":
			_add_stat(&"cargo_collected", 1.0)
			var pack_id := _loot_pack_id(data)
			if pack_id != &"":
				_add_stat(StringName("%s_collected" % String(pack_id)), 1.0)
			_add_score(&"score_cargo", data.score_value * get_total_score_multiplier(throttle), throttle)


func register_graze(speed_mode: int) -> void:
	if config == null:
		return
	var gain := 0.0
	match speed_mode:
		TimeModeController2D.SpeedMode.SLOW:
			gain = config.graze_energy_slow
			_add_stat(&"grazes_slow", 1.0)
		TimeModeController2D.SpeedMode.FAST:
			gain = config.graze_energy_fast
			_add_stat(&"grazes_fast", 1.0)
		_:
			gain = config.graze_energy_normal
			_add_stat(&"grazes_normal", 1.0)
	add_energy(gain)
	_add_stat(&"grazes_total", 1.0)
	_add_stat(&"graze_energy_gained", gain)
	if speed_mode == TimeModeController2D.SpeedMode.SLOW:
		add_combo(1)
	var throttle := -1.0 if speed_mode == TimeModeController2D.SpeedMode.SLOW else 1.0 if speed_mode == TimeModeController2D.SpeedMode.FAST else 0.0
	var graze_score: float = config.graze_score_slow if speed_mode == TimeModeController2D.SpeedMode.SLOW else config.graze_score_normal
	_add_score(&"score_graze", graze_score * get_total_score_multiplier(throttle), throttle)


func register_hazard_destroyed(data: Resource, throttle: float) -> void:
	if data != null:
		_add_stat(&"hazards_destroyed", 1.0)
		_add_score(&"score_hazard_destroy", data.score_value * get_total_score_multiplier(throttle), throttle)


func register_hit() -> void:
	_add_stat(&"hits_taken", 1.0)
	if config != null:
		_subtract_score(&"score_hit_penalty", config.hazard_hit_penalty)
	break_combo()


func register_fever_rewind() -> void:
	_add_stat(&"fever_rewinds", 1.0)
	if rewind_config != null:
		_subtract_score(&"score_rewind_penalty", rewind_config.score_penalty)
	break_combo()
	fever_active = false


func register_burst(cleared_hazards: int, force := false) -> void:
	_add_stat(&"burst_uses", 1.0)
	_add_stat(&"burst_hazards_cleared", float(maxi(0, cleared_hazards)))
	if force:
		_add_stat(&"burst_forced", 1.0)


func register_time_gain(source: StringName, amount: float) -> void:
	var gained := maxf(0.0, amount)
	if gained <= 0.0:
		return
	_add_stat(&"time_gained_total", gained)
	match source:
		&"time_shard":
			_add_stat(&"time_gained_shards", gained)
		&"boost_gate":
			_add_stat(&"time_gained_boost_gates", gained)
		_:
			_add_stat(&"time_gained_other", gained)


func register_overflow_energy(amount: float) -> void:
	_add_stat(&"overflow_energy_gained", maxf(0.0, amount))


func register_timer_drain(amount: float, speed_mode: int) -> void:
	var drained := maxf(0.0, amount)
	_add_stat(&"time_drain_total", drained)
	match speed_mode:
		TimeModeController2D.SpeedMode.SLOW:
			_add_stat(&"time_drain_slow", drained)
		TimeModeController2D.SpeedMode.FAST:
			_add_stat(&"time_drain_fast", drained)
		_:
			_add_stat(&"time_drain_normal", drained)


func register_snap(energy_cost: float) -> void:
	_add_stat(&"snap_uses", 1.0)
	_add_stat(&"snap_energy_spent", maxf(0.0, energy_cost))


func grant_mission_reward(mission_id: StringName, amount: int) -> void:
	var coins_to_grant := maxi(0, amount)
	if coins_to_grant <= 0:
		return
	coins += coins_to_grant
	_add_stat(&"missions_completed", 1.0)
	_add_stat(&"mission_reward_coins", float(coins_to_grant))
	_add_stat(StringName("mission_completed_%s" % String(mission_id)), 1.0)


func get_run_stats() -> Dictionary:
	return run_stats.duplicate(true)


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


func _reset_stats() -> void:
	run_stats = {
		"score_passive": 0.0,
		"score_coin": 0.0,
		"score_time_shard": 0.0,
		"score_heart": 0.0,
		"score_boost_gate": 0.0,
			"score_cargo": 0.0,
			"score_graze": 0.0,
			"score_hazard_destroy": 0.0,
			"score_hit_penalty": 0.0,
		"score_rewind_penalty": 0.0,
		"score_fast_mode": 0.0,
		"score_slow_mode": 0.0,
		"score_normal_mode": 0.0,
		"seconds_fast": 0.0,
		"seconds_slow": 0.0,
		"seconds_normal": 0.0,
		"time_drain_fast": 0.0,
		"time_drain_slow": 0.0,
		"time_drain_normal": 0.0,
		"time_drain_total": 0.0,
		"time_gained_total": 0.0,
		"time_gained_shards": 0.0,
		"time_gained_boost_gates": 0.0,
		"time_gained_other": 0.0,
		"coins_collected": 0.0,
		"coin_value_collected": 0.0,
		"time_shards_collected": 0.0,
		"hearts_collected": 0.0,
		"boost_gates_collected": 0.0,
		"cargo_collected": 0.0,
		"grazes_total": 0.0,
		"grazes_slow": 0.0,
		"grazes_fast": 0.0,
		"grazes_normal": 0.0,
			"graze_energy_gained": 0.0,
			"hazards_destroyed": 0.0,
		"burst_uses": 0.0,
		"burst_hazards_cleared": 0.0,
		"burst_forced": 0.0,
		"hits_taken": 0.0,
			"fever_entries": 0.0,
			"fever_rewinds": 0.0,
			"snap_uses": 0.0,
		"snap_energy_spent": 0.0,
		"overflow_energy_gained": 0.0,
		"missions_completed": 0.0,
		"mission_reward_coins": 0.0,
	}


func _add_score(source: StringName, amount: float, throttle: float) -> void:
	if amount <= 0.0:
		return
	score += amount
	_add_stat(source, amount)
	if throttle > 0.25:
		_add_stat(&"score_fast_mode", amount)
	elif throttle < -0.25:
		_add_stat(&"score_slow_mode", amount)
	else:
		_add_stat(&"score_normal_mode", amount)


func _subtract_score(source: StringName, amount: float) -> void:
	var before := score
	score = maxf(score - maxf(0.0, amount), 0.0)
	_add_stat(source, before - score)


func _record_mode_seconds(speed_mode: int, delta: float) -> void:
	match speed_mode:
		TimeModeController2D.SpeedMode.SLOW:
			_add_stat(&"seconds_slow", delta)
		TimeModeController2D.SpeedMode.FAST:
			_add_stat(&"seconds_fast", delta)
		_:
			_add_stat(&"seconds_normal", delta)


func _add_stat(key: StringName, amount: float) -> void:
	run_stats[String(key)] = float(run_stats.get(String(key), 0.0)) + amount


func _loot_pack_id(data: Resource) -> StringName:
	if data == null:
		return &""
	var pack := _resource_property(data, &"loot_pack", null) as Resource
	if pack == null:
		return &""
	var value = pack.get(&"id")
	if value is StringName:
		return value
	if value is String:
		return StringName(value)
	return &""


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value
