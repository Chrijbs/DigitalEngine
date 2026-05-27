class_name RunBuffManager
extends Node

# Game system references for immediate-effect buffs
@export var player: Player
@export var reward_manager: RewardManager
@export var time_controller: TimeController

var _active_buffs: Array = []
var _buff_stacks: Dictionary = {}

# ── Accumulated persistent stats (recomputed from active buffs) ──
var mult_speed := 1.0
var add_magnet_range := 0.0
var mult_shard_value := 1.0
var mult_graze_gain := 1.0
var mult_coin_value := 1.0
var mult_slow_penalty := 1.0
var add_fever_duration := 0.0
var mult_score := 1.0
var mult_overdrive_score := 1.0
var mult_overdrive_damage_interval := 1.0
var mult_slow_graze_gain := 1.0
var add_fast_score_multiplier := 0.0
var fever_enter_combo_override := 0
var fever_min_duration_override := -1.0
var shard_collect_any_mode := false
var shard_any_mode_bonus_seconds := -1.0
var rusher_missile_damage_multiplier := 1.0
var rusher_missile_speed_multiplier := 1.0


func reset_run() -> void:
	_active_buffs.clear()
	_buff_stacks.clear()
	_recalc_stats()


func add_buff(buff_data: RunBuffData) -> bool:
	if buff_data == null:
		return false

	var buff_id := buff_data.id
	var current_stacks: int = _buff_stacks.get(buff_id, 0)
	if buff_data.max_stacks > 0 and current_stacks >= buff_data.max_stacks:
		return false

	_active_buffs.append(buff_data)
	_buff_stacks[buff_id] = current_stacks + 1

	_apply_immediate(buff_data)
	_recalc_stats()
	return true


func _apply_immediate(buff: RunBuffData) -> void:
	if buff.immediate_heal > 0 and player != null and player.health_component != null:
		var hc = player.health_component
		hc.lives = mini(hc.max_lives, hc.lives + int(buff.immediate_heal))

	if buff.immediate_max_hp > 0 and player != null and player.health_component != null:
		var hc = player.health_component
		hc.max_lives += int(buff.immediate_max_hp)
		hc.lives = mini(hc.max_lives, hc.lives + int(buff.immediate_max_hp))

	if buff.immediate_shield > 0:
		# Shield system placeholder — shields buffer one collision hit
		if player != null and "shield_count" in player:
			player.shield_count += int(buff.immediate_shield)


func _recalc_stats() -> void:
	mult_speed = 1.0
	add_magnet_range = 0.0
	mult_shard_value = 1.0
	mult_graze_gain = 1.0
	mult_coin_value = 1.0
	mult_slow_penalty = 1.0
	add_fever_duration = 0.0
	mult_score = 1.0
	mult_overdrive_score = 1.0
	mult_overdrive_damage_interval = 1.0
	mult_slow_graze_gain = 1.0
	add_fast_score_multiplier = 0.0
	fever_enter_combo_override = 0
	fever_min_duration_override = -1.0
	shard_collect_any_mode = false
	shard_any_mode_bonus_seconds = -1.0
	rusher_missile_damage_multiplier = 1.0
	rusher_missile_speed_multiplier = 1.0

	for buff in _active_buffs:
		mult_speed *= buff.mult_speed
		add_magnet_range += buff.add_magnet_range
		mult_shard_value *= buff.mult_shard_value
		mult_graze_gain *= buff.mult_graze_gain
		mult_coin_value *= buff.mult_coin_value
		mult_slow_penalty *= buff.mult_slow_penalty
		add_fever_duration += buff.add_fever_duration
		mult_score *= buff.mult_score
		mult_overdrive_score *= buff.mult_overdrive_score
		mult_overdrive_damage_interval *= buff.mult_overdrive_damage_interval
		mult_slow_graze_gain *= buff.mult_slow_graze_gain
		add_fast_score_multiplier += buff.add_fast_score_multiplier
		if buff.fever_enter_combo_override > 0:
			fever_enter_combo_override = buff.fever_enter_combo_override if fever_enter_combo_override <= 0 else mini(fever_enter_combo_override, buff.fever_enter_combo_override)
		if buff.fever_min_duration_override >= 0.0:
			fever_min_duration_override = buff.fever_min_duration_override if fever_min_duration_override < 0.0 else minf(fever_min_duration_override, buff.fever_min_duration_override)
		shard_collect_any_mode = shard_collect_any_mode or buff.shard_collect_any_mode
		if buff.shard_any_mode_bonus_seconds >= 0.0:
			shard_any_mode_bonus_seconds = buff.shard_any_mode_bonus_seconds if shard_any_mode_bonus_seconds < 0.0 else minf(shard_any_mode_bonus_seconds, buff.shard_any_mode_bonus_seconds)
		rusher_missile_damage_multiplier *= buff.rusher_missile_damage_multiplier
		rusher_missile_speed_multiplier *= buff.rusher_missile_speed_multiplier
