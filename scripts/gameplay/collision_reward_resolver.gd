class_name CollisionRewardResolver
extends Node

signal energy_changed(new_value: float)
signal time_burst_cooldown_changed(remaining: float, total: float)
signal hazard_hit_penalty

@export var player: Player
@export var entity_container: Node2D
@export var spawn_director: SpawnDirector
@export var reward_manager: RewardManager
@export var time_controller: TimeController
@export var fx_controller: FXController
@export var interaction_manager: Node
@export var run_buff_manager: RunBuffManager

@export var run_balance: RunBalanceConfig
@export var coin_config: CoinConfig
@export var fever_config: FeverConfig
@export var damage_config: DamageConfig
@export var graze_energy_config: GrazeEnergyConfig
@export var boost_catapult_config: BoostCatapultConfig
@export var time_snap_burst_config: TimeSnapBurstConfig

const InteractionContextScript := preload("res://scripts/gameplay/interaction/interaction_context.gd")

var god_mode := false
var unstable_radius_scale := 1.0
var unstable_score_scale := 1.0
var skill_difficulty_level := 0
var boss_controller = null
var time_burst_cooldown := 0.0
var time_burst_cooldown_remaining := 0.0
var _last_overdrive_damage_step := 0
var _rusher_missile_damage_credit := 0.0

var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	if time_snap_burst_config != null:
		time_burst_cooldown = time_snap_burst_config.time_burst_cooldown


func reset() -> void:
	time_burst_cooldown_remaining = 0.0
	time_burst_cooldown_changed.emit(0.0, time_burst_cooldown)
	_last_overdrive_damage_step = 0
	_rusher_missile_damage_credit = 0.0

func on_player_hit_received(hitbox: HitboxComponent) -> void:
	var entity = hitbox.owner_entity
	if entity != null and "hit" in entity and not entity.hit:
		var context = _run_interaction(entity, entity.position, false, true)
		if context != null and context.cancel_default_damage:
			entity.hit = true
			if "passed" in entity:
				entity.passed = true
			if context.target_destroyed and is_instance_valid(entity):
				entity.queue_free()
			return
		entity.hit = true
		if "passed" in entity:
			entity.passed = true
		_hit_hazard(hitbox)
		entity.queue_free()

func on_player_grazed(hitbox: HitboxComponent) -> void:
	var entity = hitbox.owner_entity
	if entity != null and "grazed" in entity and not entity.grazed:
		entity.grazed = true
		_trigger_graze(entity, entity.position)

func on_collectible_collected(entity: Node2D) -> void:
	if reward_manager != null and reward_manager.time_backlash_active:
		return
	if entity is TimeShard:
		var is_slow_mode := time_controller.get_speed_mode() == 0 if time_controller != null else false
		var can_absorb := is_slow_mode or (run_buff_manager != null and run_buff_manager.shard_collect_any_mode)
		if not can_absorb and not entity.ultimate_shard:
			if not entity.locked_hint:
				entity.locked_hint = true
				if fx_controller != null:
					fx_controller.add_floaty_text("\u51cf\u901f\u5438\u6536", entity.position, Color(0.45, 0.78, 1.0))
			return
	
	if entity != null and "hit" in entity and not entity.hit:
		entity.hit = true
		if "passed" in entity:
			entity.passed = true
		_collect_entity(entity)
		entity.queue_free()

func score_hazard_pass(entity: Hazard, _skill_difficulty_level: int) -> void:
	var perfect_column_time_bonus := 0.22
	var near_miss_gap := 22.0
	var near_miss_fast_time_bonus := 0.1
	if run_balance != null:
		perfect_column_time_bonus = run_balance.perfect_column_time_bonus
		near_miss_gap = run_balance.near_miss_gap
		near_miss_fast_time_bonus = run_balance.near_miss_fast_time_bonus

	var active_mode := time_controller.get_speed_mode() if time_controller != null else 1
	var max_time_seconds := time_controller.max_time_seconds if time_controller != null else 120.0

	if not entity.hit:
		if time_controller != null:
			time_controller.time_left = minf(time_controller.time_left + perfect_column_time_bonus, max_time_seconds)
	
	if player != null:
		var pos := entity.position
		var size := entity.size
		var vertical_gap := absf(pos.y - player.position.y) - (size.y + player.get_size().y) * 0.5
		if vertical_gap < near_miss_gap:
			if reward_manager != null:
				reward_manager.register_near_miss(active_mode == 2)
			if active_mode == 2: # SpeedMode.FAST
				if time_controller != null:
					time_controller.time_left = minf(time_controller.time_left + near_miss_fast_time_bonus, max_time_seconds)

func trigger_time_burst(_current_energy: float, play_rect: Rect2) -> float:
	if time_burst_cooldown_remaining > 0.0:
		return _current_energy
	
	if time_controller != null:
		if time_controller.near_death_grace_timer > 0.0:
			time_controller.near_death_grace_timer = 0.0
			if player != null and player.health_component != null:
				player.health_component.lives = 1
			if fx_controller != null:
				fx_controller.add_floaty_text("\u65f6\u7a7a\u590d\u82cf!", player.position if player != null else Vector2.ZERO, Color(0.2, 1.0, 0.4))
				fx_controller.trigger_rescue_flash(damage_config.rescue_flash_duration if damage_config != null else 0.45)
			time_controller.rescue_slowmo_timer = damage_config.rescue_slowmo_duration if damage_config != null else 0.6

	if player != null and player.health_component != null:
		player.health_component.lives = player.health_component.max_lives

	if fx_controller != null:
		fx_controller.play_hit_sound(0.55)
		fx_controller.pulse(0.75, 22.0)
		fx_controller.spawn_explosion(player.position if player != null else Vector2.ZERO, Color(0.25, 0.95, 1.0), 40, 14.0)
		fx_controller.trigger_shockwave(player.position if player != null else Vector2.ZERO)
		fx_controller.add_floaty_text("TIME BURST!", player.position if player != null else Vector2.ZERO, Color(0.25, 0.95, 1.0))
		fx_controller.add_floaty_text("\u751f\u547d\u6062\u590d", (player.position if player != null else Vector2.ZERO) + Vector2(0.0, -38.0), Color(1.0, 0.35, 0.35))

	var entities = entity_container.get_children() if entity_container != null else []
	for entity in entities:
		var global_pos: Vector2 = entity.global_position
		var local_pos: Vector2 = entity_container.to_local(global_pos)
		if global_pos.x > play_rect.position.x - 50.0:
			if entity is Hazard:
				entity.queue_free()
				if spawn_director != null:
					spawn_director.spawn_time_shard_at(local_pos, 0.15, true, true)
				if fx_controller != null:
					fx_controller.spawn_burst_shatter(global_pos)
			elif entity is TimeShard and not entity.hit:
				entity.magnetized = true
				entity.ultimate_shard = true

	if boss_controller != null and boss_controller.active and boss_controller.boss != null:
		boss_controller.boss.apply_burst_damage(1.0)

	time_burst_cooldown_remaining = time_burst_cooldown
	time_burst_cooldown_changed.emit(time_burst_cooldown_remaining, time_burst_cooldown)

	return 0.0 # Returns the cleared energy value

func _hit_hazard(_hitbox: HitboxComponent = null) -> void:
	if god_mode:
		return
	if time_controller != null and time_controller.near_death_grace_timer > 0.0:
		return

	if player != null and player.health_component != null:
		var health := player.health_component
		var lives_decrement := damage_config.lives_decrement_per_hit if damage_config != null else 1
		if damage_config != null:
			health.default_invulnerability_duration = damage_config.invulnerable_duration
		var source_entity = _hitbox.owner_entity if _hitbox != null else null
		if _should_ignore_reduced_collision_damage(source_entity):
			if fx_controller != null:
				fx_controller.add_floaty_text("减伤", player.position, Color(0.45, 0.9, 1.0))
			return
		if not health.damage(lives_decrement):
			return
		
		# Time Backlash: hit during Fever triggers backlash
		if reward_manager != null and reward_manager.fever_active:
			reward_manager.trigger_time_backlash()
			if time_controller != null:
				time_controller.rescue_slowmo_timer = 0.75
		
		# Apply visual juice hit-flash shader to player
		player.flash(0.3 if health.lives <= 0 else 0.25)

		# Apply screen shake and hit stop via EffectsManager
		if EffectsManager != null:
			if health.lives <= 0:
				EffectsManager.shake(0.5, 20.0)
				EffectsManager.hit_stop(0.18)
			else:
				EffectsManager.shake(0.35, 12.0)
				EffectsManager.hit_stop(0.12)

		if fx_controller != null:
			fx_controller.spawn_explosion(player.position, Color(1.0, 0.25, 0.2))
			fx_controller.play_hit_sound()

		if health.lives <= 0:
			if time_controller != null:
				time_controller.near_death_grace_timer = damage_config.near_death_grace_duration if damage_config != null else 3.0
			if fx_controller != null:
				fx_controller.add_floaty_text("\u6fd2\u6b7b\u6323\u624e!", player.position, Color(1.0, 0.2, 0.2))
				fx_controller.pulse(0.5, 30.0)
				fx_controller.trigger_hit_flash(0.3)
		else:
			if reward_manager != null:
				reward_manager.register_hazard_hit()
			hazard_hit_penalty.emit()
			if time_controller != null:
				energy_changed.emit(-time_controller.energy)
			if fx_controller != null:
				fx_controller.trigger_hit_flash(0.25)
				fx_controller.pulse(0.48, 28.0)

func _should_ignore_reduced_collision_damage(source_entity) -> bool:
	if run_buff_manager == null or source_entity == null:
		return false
	if not ("subtype" in source_entity):
		return false
	var subtype := String(source_entity.subtype)
	if subtype != "rusher" and subtype != "missile":
		return false
	var multiplier := clampf(run_buff_manager.rusher_missile_damage_multiplier, 0.0, 1.0)
	if multiplier >= 1.0:
		return false
	_rusher_missile_damage_credit += 1.0 - multiplier
	if _rusher_missile_damage_credit >= 1.0:
		_rusher_missile_damage_credit -= 1.0
		return true
	return false

func _collect_entity(entity: Node2D) -> void:
	var coin_text_color := Color(1.0, 0.86, 0.24)
	if coin_config != null:
		coin_text_color = coin_config.coin_text_color

	var max_time_seconds := time_controller.max_time_seconds if time_controller != null else 120.0
	var time_throttle := time_controller.time_throttle if time_controller != null else 0.0

	if entity is TimeShard:
		var shard_bonus := _get_time_shard_bonus_seconds(skill_difficulty_level)
		if run_buff_manager != null and run_buff_manager.shard_any_mode_bonus_seconds >= 0.0:
			shard_bonus = _get_time_shard_bonus_seconds(skill_difficulty_level, run_buff_manager.shard_any_mode_bonus_seconds)
		
		if time_controller != null:
			time_controller.time_left = minf(time_controller.time_left + shard_bonus, max_time_seconds)
		if reward_manager != null:
			reward_manager.register_time_shard_collected(time_throttle)
		
		if fx_controller != null:
			fx_controller.add_floaty_text("+%.1fs" % shard_bonus, entity.position, Color(0.25, 0.95, 1.0))
			fx_controller.play_collect_sound(1.0)
			fx_controller.pulse(0.08, 2.0)
			fx_controller.spawn_collect(entity.position)
			
	elif entity is BoostGate:
		if time_controller != null:
			var bonus_secs := run_balance.boost_gate_bonus_seconds if run_balance != null else 1.8
			time_controller.time_left = minf(time_controller.time_left + bonus_secs, max_time_seconds)
		if reward_manager != null:
			reward_manager.register_boost_gate_collected(time_throttle)
		if player != null:
			player.boost_catapult_time = boost_catapult_config.collect_catapult_duration if boost_catapult_config != null else 0.7
			player.boost_catapult_velocity = boost_catapult_config.collect_catapult_velocity if boost_catapult_config != null else 950.0
		
		if fx_controller != null:
			fx_controller.add_floaty_text("BOOST!", entity.position, Color(1.0, 0.72, 0.18))
			fx_controller.play_collect_sound(1.0)
			fx_controller.pulse(0.15, 6.0)
			fx_controller.spawn_explosion(entity.position, Color(1.0, 0.72, 0.18))
			
	elif entity is Coin:
		var coin := entity as Coin
		var collected_value := maxi(0, coin.value)
		if reward_manager != null:
			reward_manager.register_coin_collected(collected_value, time_throttle)
		
		if fx_controller != null:
			var pitch_base := coin_config.coin_collect_pitch_base if coin_config != null else 0.9
			var pitch_step := coin_config.coin_collect_pitch_step if coin_config != null else 0.055
			var pitch_max := coin_config.coin_collect_pitch_max if coin_config != null else 1.75
			fx_controller.play_coin_collect_sound(pitch_base, pitch_step, pitch_max)
			
			fx_controller.add_floaty_text("+%d" % collected_value, entity.position, coin_text_color)
			fx_controller.spawn_collect(entity.position)

func trigger_laser_graze(at_position: Vector2) -> void:
	if EffectsManager != null:
		EffectsManager.hit_stop(0.2, 0.3)

	if boss_controller != null and boss_controller.active and boss_controller.boss != null:
		boss_controller.boss.apply_graze_damage_heart(graze_energy_config.graze_boss_damage if graze_energy_config != null else 0.25)

	if time_controller != null and time_controller.near_death_grace_timer > 0.0:
		time_controller.near_death_grace_timer = 0.0
		if player != null and player.health_component != null:
			player.health_component.lives = 1
		if fx_controller != null:
			fx_controller.add_floaty_text("极限生还!", player.position if player != null else Vector2.ZERO, Color(0.2, 1.0, 0.4))
			fx_controller.trigger_rescue_flash(damage_config.rescue_flash_duration if damage_config != null else 0.45)
		if time_controller != null:
			time_controller.rescue_slowmo_timer = damage_config.rescue_slowmo_duration if damage_config != null else 0.6

	var active_mode := time_controller.get_speed_mode() if time_controller != null else 1
	var is_slow := active_mode == 0
	var base_gain := 0.0
	if graze_energy_config != null:
		match active_mode:
			0: # SpeedMode.SLOW
				base_gain = graze_energy_config.energy_gain_slow
			1: # SpeedMode.NORMAL
				base_gain = graze_energy_config.energy_gain_normal
			2: # SpeedMode.FAST
				base_gain = graze_energy_config.energy_gain_fast
	else:
		match active_mode:
			0: # SpeedMode.SLOW
				base_gain = 8.0
			1: # SpeedMode.NORMAL
				base_gain = 16.0
			2: # SpeedMode.FAST
				base_gain = 24.0

	var graze_gain_scale := 1.0
	if reward_manager != null and reward_manager.run_modifiers != null:
		graze_gain_scale = reward_manager.run_modifiers.graze_gain_multiplier
	if run_buff_manager != null:
		graze_gain_scale *= run_buff_manager.mult_graze_gain
	if is_slow and run_buff_manager != null:
		graze_gain_scale *= run_buff_manager.mult_slow_graze_gain

	var gain := base_gain * graze_gain_scale
	if gain > 0.0:
		energy_changed.emit(gain)

	if reward_manager != null:
		reward_manager.register_graze(is_slow, active_mode == 2)

	if active_mode == 2: # SpeedMode.FAST
		if spawn_director != null:
			var coin_val_mult := reward_manager.get_coin_value_multiplier() if reward_manager != null else 1.0
			var magnet_delay := coin_config.coin_burst_magnet_delay if coin_config != null else 0.42
			spawn_director.spawn_coin_burst_deferred(at_position, _get_fast_graze_coin_amount(), coin_val_mult, 1.15, magnet_delay)
		if fx_controller != null:
			fx_controller.pulse(0.12, 4.5)

	var text := "充电 +%d" % int(gain) if gain > 0.0 else "擦边得分"
	if fx_controller != null:
		fx_controller.add_floaty_text(text, at_position, Color(0.2, 1.0, 0.4) if is_slow else Color(1.0, 0.78, 0.25))

	if EffectsManager != null:
		EffectsManager.shake(0.12, 4.0)

	if fx_controller != null:
		fx_controller.spawn_graze(at_position, is_slow)
		fx_controller.play_collect_sound(1.8 if is_slow else 1.5)

func _trigger_graze(entity: Node2D, at_position: Vector2) -> void:
	var interaction_context = _run_interaction(entity, at_position, true, false)

	if EffectsManager != null:
		EffectsManager.hit_stop(0.2, 0.3)

	if boss_controller != null and boss_controller.active and boss_controller.boss != null:
		boss_controller.boss.apply_graze_damage_heart(graze_energy_config.graze_boss_damage if graze_energy_config != null else 0.25)

	if time_controller != null and time_controller.near_death_grace_timer > 0.0:
		time_controller.near_death_grace_timer = 0.0
		if player != null and player.health_component != null:
			player.health_component.lives = 1
		if fx_controller != null:
			fx_controller.add_floaty_text("\u6781\u9650\u751f\u8fd8!", player.position if player != null else Vector2.ZERO, Color(0.2, 1.0, 0.4))
			fx_controller.trigger_rescue_flash(damage_config.rescue_flash_duration if damage_config != null else 0.45)
		if time_controller != null:
			time_controller.rescue_slowmo_timer = damage_config.rescue_slowmo_duration if damage_config != null else 0.6

	var active_mode := time_controller.get_speed_mode() if time_controller != null else 1
	var is_slow := active_mode == 0
	var base_gain := 0.0
	if graze_energy_config != null:
		match active_mode:
			0: # SpeedMode.SLOW
				base_gain = graze_energy_config.energy_gain_slow
			1: # SpeedMode.NORMAL
				base_gain = graze_energy_config.energy_gain_normal
			2: # SpeedMode.FAST
				base_gain = graze_energy_config.energy_gain_fast
	else:
		match active_mode:
			0: # SpeedMode.SLOW
				base_gain = 8.0
			1: # SpeedMode.NORMAL
				base_gain = 16.0
			2: # SpeedMode.FAST
				base_gain = 24.0

	var graze_gain_scale := 1.0
	if reward_manager != null and reward_manager.run_modifiers != null:
		graze_gain_scale = reward_manager.run_modifiers.graze_gain_multiplier
	if run_buff_manager != null:
		graze_gain_scale *= run_buff_manager.mult_graze_gain
	if is_slow and run_buff_manager != null:
		graze_gain_scale *= run_buff_manager.mult_slow_graze_gain

	var gain := base_gain * graze_gain_scale
	if gain > 0.0:
		# Emit signal so main can update energy
		energy_changed.emit(gain)

	if reward_manager != null:
		reward_manager.register_graze(is_slow, active_mode == 2)

	var _time_throttle := time_controller.time_throttle if time_controller != null else 0.0

	if active_mode == 2: # SpeedMode.FAST
		if spawn_director != null:
			var coin_val_mult := reward_manager.get_coin_value_multiplier() if reward_manager != null else 1.0
			var magnet_delay := coin_config.coin_burst_magnet_delay if coin_config != null else 0.42
			spawn_director.spawn_coin_burst_deferred(at_position, _get_fast_graze_coin_amount(), coin_val_mult, 1.15, magnet_delay)
		if fx_controller != null:
			fx_controller.pulse(0.12, 4.5)

	var text := "\u5145\u80fd +%d" % int(gain) if gain > 0.0 else "\u64e6\u8fb9\u5f97\u5206"
	if fx_controller != null:
		fx_controller.add_floaty_text(text, at_position, Color(0.2, 1.0, 0.4) if is_slow else Color(1.0, 0.78, 0.25))

	var subtype: String = entity.subtype if "subtype" in entity else ""
	if interaction_context != null and interaction_context.target_destroyed:
		return

	if subtype == "unstable" and active_mode == 2:
		entity.hit = true
		_trigger_unstable_explosion(at_position)
		entity.queue_free()

	# Trigger camera micro-shake
	if EffectsManager != null:
		EffectsManager.shake(0.12, 4.0)

	# Spawn CPUParticles2D graze sparks
	if fx_controller != null:
		fx_controller.spawn_graze(at_position, is_slow)

	# Flash hazard visual when grazed as visual feedback
	if entity != null and entity.has_method("flash"):
		entity.flash(0.15)

	if fx_controller != null:
		fx_controller.play_collect_sound(1.8 if is_slow else 1.5)

func _run_interaction(entity: Node2D, at_position: Vector2, is_graze: bool, is_collision: bool):
	if interaction_manager == null or entity == null:
		return null
	var context = InteractionContextScript.new()
	context.position = at_position
	context.is_graze = is_graze
	context.is_collision = is_collision
	return interaction_manager.interact(entity, context)

func _trigger_unstable_explosion(center: Vector2) -> void:
	var base_radius := 190.0
	var base_score := 650.0
	if run_balance != null:
		base_radius = run_balance.unstable_explosion_radius
		base_score = run_balance.unstable_explosion_score

	var radius := base_radius * unstable_radius_scale
	var time_throttle := time_controller.time_throttle if time_controller != null else 0.0

	if reward_manager != null:
		reward_manager.register_unstable_explosion(time_throttle)
		if unstable_score_scale != 1.0:
			reward_manager.score += base_score * (unstable_score_scale - 1.0) * reward_manager.get_total_score_multiplier(time_throttle)
		reward_manager.add_combo(3)
		
	if fx_controller != null:
		fx_controller.add_floaty_text("CHAIN!", center, Color(1.0, 0.55, 0.95))
		fx_controller.pulse(0.22, 14.0)
		fx_controller.spawn_explosion(center, Color(1.0, 0.35, 0.8), 30, 12.0)
		fx_controller.trigger_shockwave(center)
	
	if EffectsManager != null:
		EffectsManager.shake(0.4, 15.0)
		EffectsManager.hit_stop(0.08)

	var entities = entity_container.get_children() if entity_container != null else []
	for entity in entities:
		if entity is Hazard and not entity.hit:
			var pos: Vector2 = entity.position
			if pos.distance_to(center) <= radius:
				entity.hit = true
				if entity.subtype == "unstable":
					call_deferred("_trigger_unstable_explosion", pos)
				entity.queue_free()
				if spawn_director != null:
					spawn_director.spawn_time_shard_at_deferred(pos, 0.18, true, false)
					var coin_val_mult := reward_manager.get_coin_value_multiplier() if reward_manager != null else 1.0
					spawn_director.spawn_coin_burst_deferred(pos, 1, coin_val_mult) # unstable_kill_coin_amount := 1
				
				if fx_controller != null:
					fx_controller.spawn_explosion(pos, Color(1.0, 0.45, 0.9), 12)

func _get_time_shard_bonus_seconds(skill_level: int, base_override := -1.0) -> float:
	var bonus_sec := 2.0
	var reduction := 0.5
	var min_bonus := 0.5
	if run_balance != null:
		bonus_sec = run_balance.time_shard_bonus_seconds
		reduction = run_balance.time_shard_bonus_reduction_per_skill
		min_bonus = run_balance.time_shard_min_bonus_seconds
	if base_override >= 0.0:
		bonus_sec = base_override
	var reduced_bonus := bonus_sec - float(skill_level) * reduction
	return maxf(min_bonus, reduced_bonus)

func _get_fast_graze_coin_amount() -> int:
	var combo_st := reward_manager.combo_stacks if reward_manager != null else 0
	var max_combo := run_balance.max_combo_stacks if run_balance != null else 12
	var min_coin := coin_config.fast_graze_coin_min if coin_config != null else 4
	var max_coin := coin_config.fast_graze_coin_max if coin_config != null else 7
	var max_bonus := coin_config.max_combo_coin_bonus if coin_config != null else 7

	var ratio := clampf(float(combo_st) / maxf(1.0, float(max_combo)), 0.0, 1.0)
	var base_amount := rng.randi_range(min_coin, max_coin)
	return base_amount + int(round(float(max_bonus) * ratio))

func _process(delta: float) -> void:
	if time_burst_cooldown_remaining > 0.0:
		time_burst_cooldown_remaining = maxf(0.0, time_burst_cooldown_remaining - delta)
		time_burst_cooldown_changed.emit(time_burst_cooldown_remaining, time_burst_cooldown)

	# Overdrive damage triggers when fast_overdrive_time crosses interval boundaries.
	if time_controller != null and not god_mode:
		var overdrive_time := time_controller.fast_overdrive_time
		var in_fast := time_controller.get_speed_mode() == 2
		var interval := damage_config.overdrive_damage_interval if damage_config != null else 1.0
		var amount := damage_config.overdrive_damage_amount if damage_config != null else 1
		if run_buff_manager != null:
			interval *= run_buff_manager.mult_overdrive_damage_interval
		interval = maxf(0.05, interval)

		if overdrive_time > 0.0 and in_fast:
			var current_step := int(floor(overdrive_time / interval))
			if current_step > _last_overdrive_damage_step:
				for _i in range(current_step - _last_overdrive_damage_step):
					_apply_overdrive_damage(amount)
					if player == null or player.health_component == null or player.health_component.lives <= 0:
						break
				_last_overdrive_damage_step = current_step
		else:
			_last_overdrive_damage_step = int(floor(overdrive_time / interval)) if overdrive_time > 0.0 else 0


func _apply_overdrive_damage(amount: int) -> void:
	if player == null or player.health_component == null:
		return
	if time_controller != null and time_controller.near_death_grace_timer > 0.0:
		return

	var health := player.health_component
	if damage_config != null:
		health.default_invulnerability_duration = damage_config.invulnerable_duration
	if not health.damage(amount):
		return

	player.flash(0.15)
	if fx_controller != null:
		fx_controller.spawn_explosion(player.position, Color(1.0, 0.35, 0.1), 5)

	if health.lives <= 0:
		if time_controller != null:
			time_controller.near_death_grace_timer = damage_config.near_death_grace_duration if damage_config != null else 3.0
		if fx_controller != null:
			fx_controller.add_floaty_text("过载崩溃!", player.position, Color(1.0, 0.2, 0.2))
			fx_controller.pulse(0.4, 20.0)
	elif fx_controller != null:
		fx_controller.pulse(0.15, 6.0)
