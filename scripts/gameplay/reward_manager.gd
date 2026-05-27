class_name RewardManager
extends Node

signal score_changed(new_score: float)
signal combo_changed(stacks: int, timer: float)
signal coins_changed(coins: int)
signal fever_state_changed(active: bool)
signal fever_started()
signal fever_ended()
signal time_backlash_entered()
signal time_backlash_ended()

@export var config: RunBalanceConfig
@export var coin_config: CoinConfig
@export var fever_config: FeverConfig
@export var graze_energy_config: GrazeEnergyConfig
@export var run_buff_manager: RunBuffManager
@export var time_controller: TimeController
@export var time_backlash_duration: float = 5.0
@export var time_backlash_spawn_rate_multiplier: float = 3.0

const RunModifiersClass := preload("res://scripts/meta/run_modifiers.gd")

var score := 0.0:
	set(value):
		score = value
		score_changed.emit(score)

var run_coins_collected := 0:
	set(value):
		run_coins_collected = value
		coins_changed.emit(run_coins_collected)

var combo_stacks := 0:
	set(value):
		combo_stacks = value
		combo_changed.emit(combo_stacks, combo_timer)

var combo_timer := 0.0:
	set(value):
		combo_timer = value
		combo_changed.emit(combo_stacks, combo_timer)

var fever_active := false:
	set(value):
		if fever_active != value:
			fever_active = value
			fever_state_changed.emit(fever_active)
			if fever_active:
				fever_elapsed = 0.0
				fever_started.emit()
			else:
				fever_ended.emit()

var fever_elapsed := 0.0
var time_backlash_active := false
var time_backlash_timer := 0.0
var run_modifiers: RunModifiers = null
var boss_fight_active := false

func reset() -> void:
	score = 0.0
	run_coins_collected = 0
	combo_stacks = 0
	combo_timer = 0.0
	fever_active = false
	fever_elapsed = 0.0
	time_backlash_active = false
	time_backlash_timer = 0.0
	boss_fight_active = false

func update(delta: float, active_mode: TimeController.SpeedMode) -> void:
	_update_time_backlash(delta)
	# Update combo
	if combo_stacks > 0:
		var drain := delta
		if active_mode == TimeController.SpeedMode.SLOW:
			var slow_mult := graze_energy_config.combo_drain_slow_mult if graze_energy_config != null else 1.9
			drain *= slow_mult
		elif active_mode == TimeController.SpeedMode.FAST:
			var fast_mult := graze_energy_config.combo_drain_fast_mult if graze_energy_config != null else 0.65
			drain *= fast_mult

		combo_timer -= drain
		if combo_timer <= 0.0:
			var window_secs := 2.2
			if config != null:
				window_secs = config.combo_window_seconds
			
			combo_stacks = maxi(0, combo_stacks - 1)
			combo_timer = window_secs if combo_stacks > 0 else 0.0

	# Update Fever state
	var fever_enter_stacks := 12
	if fever_config != null:
		fever_enter_stacks = fever_config.fever_enter_combo_stacks
	if run_buff_manager != null and run_buff_manager.fever_enter_combo_override > 0:
		fever_enter_stacks = run_buff_manager.fever_enter_combo_override

	if fever_active:
		fever_elapsed += delta
		if fever_elapsed >= _get_fever_min_duration() and combo_stacks <= _get_fever_exit_combo_stacks():
			fever_active = false
	elif combo_stacks >= fever_enter_stacks and not boss_fight_active and not time_backlash_active:
		fever_active = true

func add_combo(amount: int) -> void:
	var max_combo := 12
	var window_secs := 2.2
	if config != null:
		max_combo = config.max_combo_stacks
		window_secs = config.combo_window_seconds
		
	combo_stacks = mini(max_combo, combo_stacks + amount)
	combo_timer = window_secs

func break_combo() -> void:
	combo_stacks = 0
	combo_timer = 0.0

func register_graze(is_slow: bool, is_fast: bool) -> void:
	if is_slow:
		add_combo(1)
	var graze_score := config.graze_score_slow if config != null else 300.0
	if not is_slow:
		graze_score = config.graze_score_normal if config != null else 190.0
	score += graze_score * get_total_score_multiplier(1.0 if is_fast else (0.0 if not is_slow else -1.0))

func register_time_shard_collected(time_throttle: float) -> void:
	var shard_score := config.time_shard_score if config != null else 260.0
	score += shard_score * get_total_score_multiplier(time_throttle)
	add_combo(1)

func register_boost_gate_collected(time_throttle: float) -> void:
	var gate_score := config.boost_gate_score if config != null else 500.0
	score += gate_score * get_total_score_multiplier(time_throttle)
	add_combo(2)

func register_coin_collected(coin_value: int, time_throttle: float) -> void:
	var collected_val := maxi(0, coin_value)
	run_coins_collected += collected_val
	var c_score_val := 35.0
	if coin_config != null:
		c_score_val = coin_config.coin_score_value
	score += c_score_val * float(collected_val) * get_total_score_multiplier(time_throttle)

func register_unstable_explosion(time_throttle: float) -> void:
	var base_reward := 650.0
	if config != null:
		base_reward = config.unstable_explosion_score
	score += base_reward * get_total_score_multiplier(time_throttle)

func register_near_miss(is_fast: bool) -> void:
	var miss_score := 90.0
	if config != null:
		miss_score = config.near_miss_score
	score += miss_score * get_total_score_multiplier(1.0 if is_fast else 0.0)
	if is_fast:
		add_combo(1)

func register_hazard_hit() -> void:
	var penalty := config.hazard_hit_penalty if config != null else 120.0
	score = maxf(score - penalty, 0.0)
	break_combo()

func get_combo_multiplier() -> float:
	var bonus_per_stack := 0.16
	if config != null:
		bonus_per_stack = config.combo_bonus_per_stack
	return 1.0 + float(combo_stacks) * bonus_per_stack

func get_score_multiplier(time_throttle: float) -> float:
	var slow_mult := 0.45
	var fast_mult := 3.0
	if config != null:
		slow_mult = config.slow_score_multiplier
		fast_mult = config.fast_score_multiplier
		
	if time_throttle > 0.0:
		return lerpf(1.0, fast_mult, time_throttle)
	if time_throttle < 0.0:
		return lerpf(1.0, slow_mult, -time_throttle)
	return 1.0

func get_total_score_multiplier(time_throttle: float) -> float:
	var fever_multiplier := 1.0
	if fever_active:
		if fever_config != null:
			fever_multiplier = fever_config.fever_score_multiplier
		else:
			fever_multiplier = 1.25
	var buff_mult := run_buff_manager.mult_score if run_buff_manager != null else 1.0
	if run_buff_manager != null and time_controller != null and time_controller.player != null:
		if time_controller.fast_overdrive_time > time_controller.player.fast_overdrive_grace:
			buff_mult *= run_buff_manager.mult_overdrive_score
	return get_score_multiplier(time_throttle) * get_combo_multiplier() * fever_multiplier * buff_mult

func get_coin_value_multiplier() -> float:
	var progression_multiplier := run_modifiers.coin_value_multiplier if run_modifiers != null else 1.0
	var run_buff_multiplier := run_buff_manager.mult_coin_value if run_buff_manager != null else 1.0
		
	var fever_bonus := run_modifiers.fever_coin_multiplier_add if run_modifiers != null else 0.0
		
	var fever_base := 2.0
	if fever_config != null:
		fever_base = fever_config.fever_coin_multiplier
		
	var active_fever_multiplier := fever_base + fever_bonus if fever_active else 1.0
	return progression_multiplier * run_buff_multiplier * active_fever_multiplier

func _get_fever_min_duration() -> float:
	var base := 3.0
	if fever_config != null:
		base = fever_config.fever_min_duration
	var bonus := run_modifiers.fever_min_duration_add if run_modifiers != null else 0.0
	var duration := base + bonus
	if run_buff_manager != null:
		duration += run_buff_manager.add_fever_duration
		if run_buff_manager.fever_min_duration_override >= 0.0:
			duration = run_buff_manager.fever_min_duration_override
	return maxf(0.0, duration)

func _get_fever_exit_combo_stacks() -> int:
	var base := 10
	if fever_config != null:
		base = fever_config.fever_exit_combo_stacks
	var tolerance := run_modifiers.fever_exit_combo_tolerance_add if run_modifiers != null else 0
	var exit_stacks := maxi(0, base - tolerance)
	
	# Hysteresis buffer: exit stacks must be strictly less than enter stacks
	var enter_stacks := 12
	if fever_config != null:
		enter_stacks = fever_config.fever_enter_combo_stacks
	if run_buff_manager != null and run_buff_manager.fever_enter_combo_override > 0:
		enter_stacks = run_buff_manager.fever_enter_combo_override
		
	return mini(exit_stacks, enter_stacks - 2)

func trigger_time_backlash() -> void:
	if not fever_active:
		return
	time_backlash_active = true
	time_backlash_timer = time_backlash_duration
	fever_active = false
	time_backlash_entered.emit()

func _update_time_backlash(delta: float) -> void:
	if not time_backlash_active:
		return
	time_backlash_timer -= delta
	if time_backlash_timer <= 0.0:
		time_backlash_active = false
		time_backlash_timer = 0.0
		time_backlash_ended.emit()
