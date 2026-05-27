class_name EvolutionManager
extends Node

signal loot_collected()
signal boss_state_changed(active: bool)

@export var run_balance: RunBalanceConfig

var boss_controller: BossController = null
var spawn_director: SpawnDirector = null
var time_controller: TimeController = null
var player: Player = null
var reward_manager: RewardManager = null
var hud: HUD = null
var fx_controller: FXController = null
var entity_container: Node2D = null
var collision_reward_resolver: CollisionRewardResolver = null

# Evolution state
var evolution_pending := false
var evolution_screen_active := false
var boss_fight_active := false
var boss_entrance_phase := false
var evolution_stage := 0
var skill_difficulty_level := 0
var next_evolution_score := 100000.0
var evolution_choices: Array = []
var available_equipment: Array = []
var selected_equipment: Array = []

const BossControllerScript := preload("res://scripts/gameplay/boss_controller.gd")

func _enter_tree() -> void:
	boss_controller = BossControllerScript.new()
	boss_controller.name = "BossController"
	add_child(boss_controller)

func _ready() -> void:
	if boss_controller and boss_controller.loot_collected.is_connected(_on_loot_collected):
		return
	if boss_controller:
		boss_controller.loot_collected.connect(_on_loot_collected)

func configure(
	p_spawn_director: SpawnDirector,
	p_time_controller: TimeController,
	p_player: Player,
	p_reward_manager: RewardManager,
	p_hud: HUD,
	p_fx_controller: FXController,
	p_entity_container: Node2D,
	p_collision_reward_resolver: CollisionRewardResolver
) -> void:
	spawn_director = p_spawn_director
	time_controller = p_time_controller
	player = p_player
	reward_manager = p_reward_manager
	hud = p_hud
	fx_controller = p_fx_controller
	entity_container = p_entity_container
	collision_reward_resolver = p_collision_reward_resolver

	if boss_controller:
		boss_controller.entity_container = entity_container
		boss_controller.player = player
		boss_controller.fx_controller = fx_controller
		boss_controller.spawn_director = spawn_director
		boss_controller.reward_manager = reward_manager
		boss_controller.time_controller = time_controller
		boss_controller.collision_reward_resolver = collision_reward_resolver
		if collision_reward_resolver:
			collision_reward_resolver.boss_controller = boss_controller

func reset() -> void:
	boss_fight_active = false
	if reward_manager:
		reward_manager.boss_fight_active = false
	if boss_controller:
		boss_controller.stop_boss_fight()
	evolution_pending = false
	evolution_screen_active = false
	evolution_stage = 0
	skill_difficulty_level = 0
	if collision_reward_resolver:
		collision_reward_resolver.skill_difficulty_level = skill_difficulty_level
	var step := run_balance.evolution_score_step if run_balance else 100000.0
	next_evolution_score = step
	selected_equipment.clear()

func reset_run_buffs(pool: Array) -> void:
	available_equipment = pool.duplicate()
	selected_equipment.clear()

func get_boss_fight_active() -> bool:
	return boss_fight_active

func get_boss_entrance_phase() -> bool:
	return boss_entrance_phase

func get_evolution_pending() -> bool:
	return evolution_pending

func get_evolution_screen_active() -> bool:
	return evolution_screen_active

func get_evolution_stage() -> int:
	return evolution_stage

func get_skill_difficulty_level() -> int:
	return skill_difficulty_level

func update_phase(delta: float, score: float, tutorial_active: bool, fever_active: bool, current_speed_mode: TimeController.SpeedMode, _time_throttle: float, player_position: Vector2, play_rect: Rect2) -> void:
	if boss_entrance_phase:
		if entity_container and entity_container.get_child_count() == 0:
			_start_boss_fight()
		return

	if boss_fight_active and boss_controller and boss_controller.active:
		boss_controller.update(delta, player_position, fever_active, current_speed_mode, play_rect)
		return

	_check_evolution(score, tutorial_active, fever_active)

func _check_evolution(score: float, tutorial_active: bool, fever_active: bool) -> void:
	if tutorial_active:
		return
	if evolution_pending:
		return
	if score < next_evolution_score:
		return

	evolution_pending = true
	boss_entrance_phase = true
	if spawn_director:
		spawn_director.clear_queues()

	if reward_manager:
		reward_manager.boss_fight_active = true
		reward_manager.fever_active = false

func _start_boss_fight() -> void:
	boss_entrance_phase = false
	boss_fight_active = true
	if boss_controller:
		boss_controller.start_boss_fight(evolution_stage, _get_boss_pattern_stage())

	if reward_manager:
		reward_manager.boss_fight_active = true
		reward_manager.fever_active = false
	if time_controller:
		time_controller.time_throttle = 0.0
		time_controller.throttle_velocity = 0.0
		time_controller.fast_overdrive_time = 0.0
	if player:
		player.time_throttle = 0.0
		player.active_mode = TimeController.SpeedMode.NORMAL
		player.fever_active = false
		player.fast_overdrive_time = 0.0

	if hud and boss_controller and boss_controller.boss:
		hud.show_boss_health(true, boss_controller.boss.get_max_hp())

	boss_state_changed.emit(true)

func _on_loot_collected() -> void:
	boss_fight_active = false
	if reward_manager:
		reward_manager.boss_fight_active = false
	evolution_choices = _roll_evolution_choices()
	if evolution_choices.is_empty():
		_advance_after_boss_without_choice()
		evolution_screen_active = false
	else:
		evolution_screen_active = true
	if EffectsManager:
		EffectsManager.reset_effects()
	if fx_controller:
		fx_controller.shake_time = 0.0
		fx_controller.shake_strength = 0.0
		fx_controller.backlash_shake_intensity = 0.0
		fx_controller.backlash_vignette_intensity = 0.0
	loot_collected.emit()
	boss_state_changed.emit(false)

func _roll_evolution_choices() -> Array:
	var pool := available_equipment.duplicate()
	pool.shuffle()
	var count := mini(3, pool.size())
	var choices: Array = []
	for i in range(count):
		var buff: RunBuffData = pool[i]
		var display_item := {
			"id": buff.id,
			"name": "%d %s" % [i + 1, buff.display_name],
			"desc": buff.description,
			"resource": buff
		}
		choices.append(display_item)
	return choices

func _advance_after_boss_without_choice() -> void:
	evolution_stage += 1
	skill_difficulty_level = evolution_stage
	if collision_reward_resolver:
		collision_reward_resolver.skill_difficulty_level = skill_difficulty_level
	var step := run_balance.evolution_score_step if run_balance else 100000.0
	next_evolution_score = maxf(next_evolution_score + step, (reward_manager.score if reward_manager else next_evolution_score) + step)
	evolution_pending = false

func _get_boss_pattern_stage() -> int:
	var max_stages := run_balance.evolution_max_stages if run_balance else 3
	return maxi(0, mini(evolution_stage, max_stages - 1))

func apply_evolution_choice(index: int, run_buff_manager, _skill_enemy_speed_multiplier_fn: Callable, _skill_wall_speed_multiplier_fn: Callable, _skill_timer_rate_multiplier_fn: Callable) -> void:
	if index < 0 or index >= evolution_choices.size():
		return
	var chosen: Dictionary = evolution_choices[index]
	var choice_id := String(chosen["id"])
	var buff_data: RunBuffData = chosen.get("resource")

	if buff_data and run_buff_manager:
		run_buff_manager.add_buff(buff_data)

	var current_stacks := 0
	if run_buff_manager:
		current_stacks = run_buff_manager._buff_stacks.get(choice_id, 0)

	if buff_data and (buff_data.max_stacks <= 0 or current_stacks >= buff_data.max_stacks):
		for i in range(available_equipment.size() - 1, -1, -1):
			if available_equipment[i].id == choice_id:
				available_equipment.remove_at(i)
				break

	var chosen_name := String(chosen["name"])
	evolution_stage += 1
	skill_difficulty_level = evolution_stage
	if collision_reward_resolver:
		collision_reward_resolver.skill_difficulty_level = skill_difficulty_level
	var step := run_balance.evolution_score_step if run_balance else 100000.0
	next_evolution_score = maxf(next_evolution_score + step, (reward_manager.score if reward_manager else next_evolution_score) + step)
	evolution_pending = false
	evolution_screen_active = false
	selected_equipment.append(choice_id)
	var enemy_speed_percent := int(round((_skill_enemy_speed_multiplier_fn.call() - 1.0) * 100.0))
	var wall_speed_percent := int(round((_skill_wall_speed_multiplier_fn.call() - 1.0) * 100.0))
	var timer_rate_percent := int(round((_skill_timer_rate_multiplier_fn.call() - 1.0) * 100.0))
	if fx_controller:
		fx_controller.add_floaty_text(chosen_name, player.position if player else Vector2.ZERO, Color(1.0, 0.86, 0.55))
		fx_controller.add_floaty_text("威胁升级：敌速 +%d%% / 墙速 +%d%% / 计时 +%d%%" % [enemy_speed_percent, wall_speed_percent, timer_rate_percent], (player.position if player else Vector2.ZERO) + Vector2(0.0, 28.0), Color(1.0, 0.34, 0.22))

func trigger_boss_fight() -> void:
	if boss_fight_active:
		return
	if spawn_director:
		spawn_director.clear_queues()
	if entity_container:
		for child in entity_container.get_children():
			child.queue_free()
	evolution_pending = true
	boss_fight_active = true
	if boss_controller:
		boss_controller.start_boss_fight(evolution_stage)

	if reward_manager:
		reward_manager.boss_fight_active = true
		reward_manager.fever_active = false
	if time_controller:
		time_controller.time_throttle = 0.0
		time_controller.throttle_velocity = 0.0
		time_controller.fast_overdrive_time = 0.0
	if player:
		player.time_throttle = 0.0
		player.active_mode = 1
		player.fast_overdrive_time = 0.0

	if hud and boss_controller and boss_controller.boss:
		hud.show_boss_health(true, boss_controller.boss.get_max_hp())
	boss_state_changed.emit(true)
