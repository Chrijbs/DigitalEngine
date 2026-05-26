extends Node2D

enum SpeedMode { SLOW, NORMAL, FAST }

const SAVE_PATH := "user://time_throttle_traverse.cfg"
const VERTICAL_SLOTS := 6
const BossControllerScript := preload("res://scripts/gameplay/boss_controller.gd")
const RunBuffManagerScript := preload("res://scripts/gameplay/run_buff_manager.gd")
const VisualDirectorScript := preload("res://scripts/gameplay/visual_director.gd")
const TutorialControllerClass := preload("res://scripts/gameplay/tutorial_controller.gd")

@export_group("Configs")
@export var run_balance: RunBalanceConfig
@export var time_config: TimeConfig
@export var coin_config: CoinConfig
@export var fever_config: FeverConfig
@export var death_wall_config: DeathWallConfig
@export var spawn_config: SpawnConfig

# Backing variables initialized in _ready from configs
var start_time_seconds: float:
	get: return time_controller.start_time_seconds if time_controller != null else 60.0
	set(value): if time_controller != null: time_controller.start_time_seconds = value
var slow_timer_rate: float:
	get: return time_controller.slow_timer_rate if time_controller != null else 2.0
	set(value): if time_controller != null: time_controller.slow_timer_rate = value
var fast_timer_rate: float:
	get: return time_controller.fast_timer_rate if time_controller != null else 0.45
	set(value): if time_controller != null: time_controller.fast_timer_rate = value
var max_time_seconds: float:
	get: return time_controller.max_time_seconds if time_controller != null else 120.0
	set(value): if time_controller != null: time_controller.max_time_seconds = value
var time_throttle_acceleration: float
var time_throttle_return_speed: float
var fast_launch_acceleration: float
var fast_launch_max_speed: float
var brake_force: float
var throttle_coast_drag: float
var brake_forward_drift_speed: float
var brake_forward_drift_decay: float

var base_scroll_speed: float
var slow_world_scale: float
var fast_world_scale: float
var slow_score_multiplier: float
var fast_score_multiplier: float

var collision_penalty_seconds: float
var time_shard_bonus_seconds: float
var time_shard_bonus_reduction_per_skill: float
var time_shard_min_bonus_seconds: float
var boost_gate_bonus_seconds: float
var fast_collision_penalty_multiplier: float
var slow_collision_penalty_multiplier: float
var near_miss_gap: float
var normal_graze_distance: float
var slow_graze_distance: float
var near_miss_score: float
var near_miss_fast_time_bonus: float
var time_shard_spawn_min: float
var time_shard_spawn_max: float
var time_shard_edge_bias: float
var fast_combo_time_refund_per_stack: float
var perfect_column_time_bonus: float

var base_score_per_second: float

var coin_base_value: int
var coin_score_value: float
var coin_magnet_range: float
var coin_magnet_speed_multiplier: float
var coin_burst_speed_range: Vector2
var coin_burst_magnet_delay: float
var fast_graze_coin_min: int
var fast_graze_coin_max: int
var max_combo_coin_bonus: int
var unstable_kill_coin_amount: int
var coin_pattern_spawn_min: float
var coin_pattern_spawn_max: float
var coin_pattern_amount: int
var coin_pattern_min_time: float
var coin_pattern_spacing: Vector2
var coin_collect_pitch_base: float
var coin_collect_pitch_step: float
var coin_collect_pitch_max: float
var coin_text_color: Color

var fever_enter_combo_stacks: int
var fever_exit_combo_stacks: int
var fever_min_duration: float
var fever_coin_multiplier: float
var fever_score_multiplier: float
var fever_coin_magnet_bonus: float
var fever_coin_magnet_speed_multiplier: float
var fever_coin_pattern_interval: float
var fever_coin_pattern_amount: int
var fever_text_color: Color
var fever_overlay_alpha: float
var fever_speed_line_count: int
var fever_speed_line_alpha: float
var fever_exit_throttle: float

var gravity_resistance: float
var gravity_slingshot_multiplier: float

var combo_window_seconds: float
var combo_bonus_per_stack: float
var max_combo_stacks: int
var unstable_explosion_radius: float
var unstable_explosion_score: float

var difficulty_speed_growth: float
var hazard_width_range: Vector2
var hazard_height_range: Vector2
var hazard_speed_factor_range: Vector2
var formation_spawn_gap_min: float
var formation_spawn_gap_max: float
var formation_gap_difficulty_reduction: float
var formation_min_cooldown: float
var skill_formation_gap_reduction_per_pick: float
var formation_lane_jitter: float
var formation_column_jitter: float
var skill_enemy_speed_increase_per_pick: float
var skill_enemy_speed_max_multiplier: float
var skill_timer_rate_increase_per_pick: float
var skill_timer_rate_max_multiplier: float

var death_wall_slow_advance_speed: float
var death_wall_normal_advance_speed: float
var death_wall_fast_retreat_speed: float
var death_wall_contact_grace: float
var death_wall_damage_per_second: float
var death_wall_start_offset: float

var fast_overdrive_threshold: float
var fast_overdrive_grace: float
var fast_overdrive_damage_per_second: float
var fast_overdrive_hitbox_scale: float
var boost_burst_threshold: float

var evolution_score_step: float
var evolution_max_stages: int

var reset_progression_on_start: bool
var initial_currency_override: int

var play_area_margin_left: float
var play_area_margin_right: float
var play_area_top: float
var play_area_bottom_margin: float

var hazard_texture_scale: float
var time_shard_visual_size: Vector2
var boost_gate_visual_size: Vector2
var speed_effect_visual_size: Vector2

@export_group("素材")
@export var background_texture: Texture2D
@export var player_texture: Texture2D
@export var hazard_texture: Texture2D
@export var time_shard_texture: Texture2D
@export var boost_gate_texture: Texture2D
@export var speed_effect_texture: Texture2D

var particles: Array:
	get: return fx_controller.particles if fx_controller != null else []
	set(value): if fx_controller != null: fx_controller.particles = value
var pending_ships: Array:
	get: return spawn_director.pending_ships if spawn_director != null else []
var god_mode := false:
	get: return collision_reward_resolver.god_mode if collision_reward_resolver != null else false
	set(value): if collision_reward_resolver != null: collision_reward_resolver.god_mode = value
var cheat_console: CanvasLayer = null

var time_left: float:
	get: return time_controller.time_left if time_controller != null else 60.0
	set(value): if time_controller != null: time_controller.time_left = value
var score: float:
	get: return reward_manager.score if reward_manager != null else 0.0
	set(value): if reward_manager != null: reward_manager.score = value
var best_score := 0
var survival_time := 0.0
var combo_stacks: int:
	get: return reward_manager.combo_stacks if reward_manager != null else 0
	set(value): if reward_manager != null: reward_manager.combo_stacks = value
var combo_timer: float:
	get: return reward_manager.combo_timer if reward_manager != null else 0.0
	set(value): if reward_manager != null: reward_manager.combo_timer = value
var throttle_velocity: float:
	get: return time_controller.throttle_velocity if time_controller != null else 0.0
	set(value): if time_controller != null: time_controller.throttle_velocity = value

var player_position: Vector2:
	get: return player.position if player != null else Vector2.ZERO
	set(value): if player != null: player.position = value

var player_velocity: Vector2:
	get: return player.velocity if player != null else Vector2.ZERO
	set(value): if player != null: player.velocity = value

var invulnerable_time: float:
	get: return player.health_component.invulnerable_time if player != null and player.health_component != null else 0.0
	set(value):
		if player != null and player.health_component != null:
			player.health_component.invulnerable_time = value

var boost_catapult_time: float:
	get: return player.boost_catapult_time if player != null else 0.0
	set(value): if player != null: player.boost_catapult_time = value

var boost_catapult_velocity: float:
	get: return player.boost_catapult_velocity if player != null else 0.0
	set(value): if player != null: player.boost_catapult_velocity = value

var brake_drift_velocity: float:
	get: return player.brake_drift_velocity if player != null else 0.0
	set(value): if player != null: player.brake_drift_velocity = value

var time_throttle: float:
	get: return time_controller.time_throttle if time_controller != null else 0.0
	set(value): if time_controller != null: time_controller.time_throttle = value

var fast_overdrive_time: float:
	get: return time_controller.fast_overdrive_time if time_controller != null else 0.0
	set(value): if time_controller != null: time_controller.fast_overdrive_time = value

var active_mode: int:
	get: return time_controller.get_speed_mode() if time_controller != null else int(SpeedMode.NORMAL)
	set(value): if player != null: player.active_mode = value

var slow_player_speed_scale: float:
	get: return player.slow_speed_scale if player != null else 0.5
	set(value): if player != null: player.slow_speed_scale = value

var fast_player_speed_scale: float:
	get: return player.fast_speed_scale if player != null else 2.0
	set(value): if player != null: player.fast_speed_scale = value
var shake_time: float:
	get: return fx_controller.shake_time if fx_controller != null else 0.0
	set(value): if fx_controller != null: fx_controller.shake_time = value
var shake_strength: float:
	get: return fx_controller.shake_strength if fx_controller != null else 0.0
	set(value): if fx_controller != null: fx_controller.shake_strength = value
var tutorial_active := true
var tutorial_controller: TutorialController
var _tutorial_graze_this_frame := false
var _pending_tutorial := false
var preparation_active := false
var game_over := false
var paused := false
var lives: int:
	get: return player.health_component.lives if player != null and player.health_component != null else 3
	set(value):
		if player != null and player.health_component != null:
			player.health_component.lives = value
			player.health_component.lives_changed.emit(value, player.health_component.max_lives)

var max_lives: int:
	get: return player.health_component.max_lives if player != null and player.health_component != null else 3
	set(value):
		if player != null and player.health_component != null:
			player.health_component.max_lives = value
			player.health_component.lives_changed.emit(player.health_component.lives, value)

var current_formation_name := ""
var pattern_announcement_timer := 0.0

var energy := 0.0
var max_energy := 80.0
var shockwave_active: bool:
	get: return fx_controller.shockwave_active if fx_controller != null else false
	set(value): if fx_controller != null: fx_controller.shockwave_active = value
var shockwave_radius: float:
	get: return fx_controller.shockwave_radius if fx_controller != null else 0.0
	set(value): if fx_controller != null: fx_controller.shockwave_radius = value
var shockwave_center: Vector2:
	get: return fx_controller.shockwave_center if fx_controller != null else Vector2.ZERO
	set(value): if fx_controller != null: fx_controller.shockwave_center = value
var death_wall_x: float:
	get: return death_wall_controller.death_wall_x if death_wall_controller != null else -100.0
	set(value): if death_wall_controller != null: death_wall_controller.death_wall_x = value
var death_wall_contact_time: float:
	get: return death_wall_controller.death_wall_contact_time if death_wall_controller != null else 0.0
	set(value): if death_wall_controller != null: death_wall_controller.death_wall_contact_time = value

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
var run_modifiers
var earned_currency_this_run: int:
	get: return reward_manager.run_coins_collected if reward_manager != null else 0
	set(value): if reward_manager != null: reward_manager.run_coins_collected = value
var run_coins_collected: int:
	get: return reward_manager.run_coins_collected if reward_manager != null else 0
	set(value): if reward_manager != null: reward_manager.run_coins_collected = value
var run_recorded := false
var fever_active: bool:
	get: return reward_manager.fever_active if reward_manager != null else false
	set(value): if reward_manager != null: reward_manager.fever_active = value
var fever_elapsed: float:
	get: return reward_manager.fever_elapsed if reward_manager != null else 0.0
	set(value): if reward_manager != null: reward_manager.fever_elapsed = value

var coin_collect_pitch_steps: int:
	get: return fx_controller.coin_collect_pitch_steps if fx_controller != null else 0
	set(value): if fx_controller != null: fx_controller.coin_collect_pitch_steps = value
var coin_collect_pitch_timer: float:
	get: return fx_controller.coin_collect_pitch_timer if fx_controller != null else 0.0
	set(value): if fx_controller != null: fx_controller.coin_collect_pitch_timer = value
var time_shard_magnet_range := 100
var graze_gain_scale := 1.0
var unstable_radius_scale: float:
	get: return collision_reward_resolver.unstable_radius_scale if collision_reward_resolver != null else 1.0
	set(value): if collision_reward_resolver != null: collision_reward_resolver.unstable_radius_scale = value
var unstable_score_scale: float:
	get: return collision_reward_resolver.unstable_score_scale if collision_reward_resolver != null else 1.0
	set(value): if collision_reward_resolver != null: collision_reward_resolver.unstable_score_scale = value
var death_wall_fast_retreat_bonus := 0.0
var hit_flash_time: float:
	get: return fx_controller.hit_flash_time if fx_controller != null else 0.0
	set(value): if fx_controller != null: fx_controller.hit_flash_time = value

@onready var collect_sound: AudioStreamPlayer = $CollectSound
@onready var hit_sound: AudioStreamPlayer = $HitSound
@onready var player: Player = $Player
@onready var hud: HUD = $HUD
@onready var entity_container: Node2D = $EntityContainer
@onready var spawn_director: SpawnDirector = $SpawnDirector
@onready var reward_manager: RewardManager = $RewardManager
@onready var time_controller: TimeController = $TimeController
@onready var death_wall_controller: DeathWallController = $DeathWallController
@onready var fx_controller: FXController = $FXController
@onready var collision_reward_resolver: CollisionRewardResolver = $CollisionRewardResolver
@onready var interaction_manager: InteractionManager = $InteractionManager
var run_buff_manager: RunBuffManager

var visual_director: RefCounted

var boss_controller: BossController

@onready var default_font: Font = hud.time_label.get_theme_font(&"font")

var near_death_grace_timer: float:
	get: return time_controller.near_death_grace_timer if time_controller != null else 0.0
	set(value): if time_controller != null: time_controller.near_death_grace_timer = value
var rescue_flash_time: float:
	get: return fx_controller.rescue_flash_time if fx_controller != null else 0.0
	set(value): if fx_controller != null: fx_controller.rescue_flash_time = value
var rescue_slowmo_timer: float:
	get: return time_controller.rescue_slowmo_timer if time_controller != null else 0.0
	set(value): if time_controller != null: time_controller.rescue_slowmo_timer = value

var base_start_time_seconds: float:
	get: return time_controller.base_start_time_seconds if time_controller != null else 60.0
	set(value): if time_controller != null: time_controller.base_start_time_seconds = value
var base_max_time_seconds: float:
	get: return time_controller.base_max_time_seconds if time_controller != null else 120.0
	set(value): if time_controller != null: time_controller.base_max_time_seconds = value
var base_time_shard_bonus_seconds := 2.0
var base_time_shard_magnet_range := 220.0
var base_slow_timer_rate: float:
	get: return time_controller.base_slow_timer_rate if time_controller != null else 2.0
	set(value): if time_controller != null: time_controller.base_slow_timer_rate = value
var base_fast_score_multiplier := 3.0
var base_collision_penalty_seconds := 12.0
var base_score_rate := 28.0
var base_max_energy := 60.0
var base_player_move_speed := 600.0
var base_player_acceleration := 2000.0
var base_player_drag := 900.0
var base_player_collision_size := Vector2(52.0, 42.0)
var base_player_visual_size := Vector2(64.0, 52.0)
var base_player_slow_speed_scale := 0.5
var base_player_fast_speed_scale := 2.0

# Getter for entities returning child nodes of EntityContainer
var entities: Array:
	get: return entity_container.get_children() if entity_container != null else []

func _ready() -> void:
	run_buff_manager = RunBuffManagerScript.new()
	run_buff_manager.name = "RunBuffManager"
	add_child(run_buff_manager)
	_init_configs()
	# _apply_default_theme()  # TEMP: disabled to test if theme breaks heart visibility
	_apply_progression_reset()
	_apply_initial_currency_override()
	_capture_base_values()
	_load_best_score()

	if player != null and player.texture == null:
		player.texture = player_texture

	if player != null:
		player.hurtbox.hit_received.connect(_on_player_hit_received)
		player.graze_area.grazed.connect(_on_player_grazed)

	if hud != null:
		hud.meta_start_requested.connect(_on_meta_start_requested)
		hud.summary_restart_requested.connect(_on_summary_restart_requested)
		hud.summary_meta_requested.connect(_on_summary_meta_requested)
		if hud.evolution_screen != null:
			hud.evolution_screen.choice_selected.connect(_apply_evolution_choice)
		if time_controller != null and collision_reward_resolver != null:
			hud.setup_graphical_hud(time_controller, collision_reward_resolver)

	if reward_manager != null:
		reward_manager.fever_started.connect(_on_fever_started)
		reward_manager.fever_ended.connect(_on_fever_ended)

	if spawn_director != null:
		spawn_director.entity_spawned.connect(_on_entity_spawned)
		spawn_director.pattern_announced.connect(_on_pattern_announced)
		spawn_director.particle_spawned.connect(_on_particle_spawned)

	if time_controller != null:
		time_controller.player = player
		time_controller.time_snap_energy_consumed.connect(func(amount: float): energy = maxf(0.0, energy - amount))
	if death_wall_controller != null:
		death_wall_controller.damage_dealt.connect(func(amt): time_left -= amt)
		death_wall_controller.pulse_requested.connect(_on_pulse_requested)
		death_wall_controller.particle_spawned.connect(_on_particle_spawned)

	if fx_controller != null:
		fx_controller.collect_sound = collect_sound
		fx_controller.hit_sound = hit_sound
		fx_controller.hud = hud
		fx_controller.shake_target = self

	if interaction_manager != null:
		interaction_manager.player = player
		interaction_manager.entity_container = entity_container
		interaction_manager.spawn_director = spawn_director
		interaction_manager.reward_manager = reward_manager
		interaction_manager.time_controller = time_controller
		interaction_manager.fx_controller = fx_controller

	if run_buff_manager != null:
		run_buff_manager.player = player
		run_buff_manager.reward_manager = reward_manager
		run_buff_manager.time_controller = time_controller

	if collision_reward_resolver != null:
		collision_reward_resolver.player = player
		collision_reward_resolver.entity_container = entity_container
		collision_reward_resolver.spawn_director = spawn_director
		collision_reward_resolver.reward_manager = reward_manager
		collision_reward_resolver.time_controller = time_controller
		collision_reward_resolver.fx_controller = fx_controller
		collision_reward_resolver.skill_difficulty_level = skill_difficulty_level
		collision_reward_resolver.energy_changed.connect(func(gain): energy = minf(max_energy, energy + gain))
		collision_reward_resolver.hazard_hit_penalty.connect(func(): skill_difficulty_level = 0)
		collision_reward_resolver.interaction_manager = interaction_manager


	boss_controller = BossControllerScript.new()
	boss_controller.entity_container = entity_container
	boss_controller.player = player
	boss_controller.fx_controller = fx_controller
	boss_controller.spawn_director = spawn_director
	boss_controller.reward_manager = reward_manager
	boss_controller.time_controller = time_controller
	boss_controller.collision_reward_resolver = collision_reward_resolver
	boss_controller.loot_collected.connect(_on_loot_collected)
	add_child(boss_controller)
	if collision_reward_resolver != null:
		collision_reward_resolver.boss_controller = boss_controller

	visual_director = VisualDirectorScript.new()
	_configure_visual_director()

	tutorial_controller = TutorialControllerClass.new()
	tutorial_controller.name = "TutorialController"
	tutorial_controller.tutorial_completed.connect(_on_tutorial_completed)
	add_child(tutorial_controller)

	# Read tutorial flag from title screen (set before scene switch)
	var prog := _progression() as ProgressionState
	_pending_tutorial = prog.consume_launch_should_show_tutorial() if prog != null else false

	_reset_run(false)
	_open_preparation()

func _apply_default_theme() -> void:
	const ThemeBuilderScript := preload("res://scripts/ui/theme_builder.gd")
	var theme := ThemeBuilderScript.build_default_theme()
	if hud != null:
		for child in hud.get_children():
			if child is Control:
				child.theme = theme

func _init_configs() -> void:
	if run_balance == null or time_config == null or coin_config == null or fever_config == null or death_wall_config == null or spawn_config == null:
		push_error("_init_configs: one or more config resources is null. Verify the scene inspector.")
		return
	
	base_score_per_second = run_balance.base_score_per_second
	collision_penalty_seconds = run_balance.collision_penalty_seconds
	time_shard_bonus_seconds = run_balance.time_shard_bonus_seconds
	time_shard_bonus_reduction_per_skill = run_balance.time_shard_bonus_reduction_per_skill
	time_shard_min_bonus_seconds = run_balance.time_shard_min_bonus_seconds
	boost_gate_bonus_seconds = run_balance.boost_gate_bonus_seconds
	fast_collision_penalty_multiplier = run_balance.fast_collision_penalty_multiplier
	slow_collision_penalty_multiplier = run_balance.slow_collision_penalty_multiplier
	near_miss_gap = run_balance.near_miss_gap
	normal_graze_distance = run_balance.normal_graze_distance
	slow_graze_distance = run_balance.slow_graze_distance
	near_miss_score = run_balance.near_miss_score
	near_miss_fast_time_bonus = run_balance.near_miss_fast_time_bonus
	fast_combo_time_refund_per_stack = run_balance.fast_combo_time_refund_per_stack
	perfect_column_time_bonus = run_balance.perfect_column_time_bonus
	gravity_resistance = run_balance.gravity_resistance
	gravity_slingshot_multiplier = run_balance.gravity_slingshot_multiplier
	combo_window_seconds = run_balance.combo_window_seconds
	combo_bonus_per_stack = run_balance.combo_bonus_per_stack
	max_combo_stacks = run_balance.max_combo_stacks
	unstable_explosion_radius = run_balance.unstable_explosion_radius
	unstable_explosion_score = run_balance.unstable_explosion_score
	fast_overdrive_threshold = run_balance.fast_overdrive_threshold
	fast_overdrive_grace = run_balance.fast_overdrive_grace
	fast_overdrive_damage_per_second = run_balance.fast_overdrive_damage_per_second
	fast_overdrive_hitbox_scale = run_balance.fast_overdrive_hitbox_scale
	boost_burst_threshold = run_balance.boost_burst_threshold
	evolution_score_step = run_balance.evolution_score_step
	evolution_max_stages = run_balance.evolution_max_stages
	reset_progression_on_start = run_balance.reset_progression_on_start
	initial_currency_override = run_balance.initial_currency_override
	play_area_margin_left = run_balance.play_area_margin_left
	play_area_margin_right = run_balance.play_area_margin_right
	play_area_top = run_balance.play_area_top
	play_area_bottom_margin = run_balance.play_area_bottom_margin
	hazard_texture_scale = run_balance.hazard_texture_scale
	time_shard_visual_size = run_balance.time_shard_visual_size
	boost_gate_visual_size = run_balance.boost_gate_visual_size
	speed_effect_visual_size = run_balance.speed_effect_visual_size
	slow_world_scale = run_balance.slow_world_scale
	fast_world_scale = run_balance.fast_world_scale
	slow_score_multiplier = run_balance.slow_score_multiplier
	fast_score_multiplier = run_balance.fast_score_multiplier
	base_scroll_speed = run_balance.base_scroll_speed

	start_time_seconds = time_config.start_time_seconds
	slow_timer_rate = time_config.slow_timer_rate
	fast_timer_rate = time_config.fast_timer_rate
	max_time_seconds = time_config.max_time_seconds
	time_throttle_acceleration = time_config.time_throttle_acceleration
	time_throttle_return_speed = time_config.time_throttle_return_speed
	fast_launch_acceleration = time_config.fast_launch_acceleration
	fast_launch_max_speed = time_config.fast_launch_max_speed
	brake_force = time_config.brake_force
	throttle_coast_drag = time_config.throttle_coast_drag
	brake_forward_drift_speed = time_config.brake_forward_drift_speed
	brake_forward_drift_decay = time_config.brake_forward_drift_decay

	coin_base_value = coin_config.coin_base_value
	coin_score_value = coin_config.coin_score_value
	coin_magnet_range = coin_config.coin_magnet_range
	coin_magnet_speed_multiplier = coin_config.coin_magnet_speed_multiplier
	coin_burst_speed_range = coin_config.coin_burst_speed_range
	coin_burst_magnet_delay = coin_config.coin_burst_magnet_delay
	fast_graze_coin_min = coin_config.fast_graze_coin_min
	fast_graze_coin_max = coin_config.fast_graze_coin_max
	max_combo_coin_bonus = coin_config.max_combo_coin_bonus
	unstable_kill_coin_amount = coin_config.unstable_kill_coin_amount
	coin_pattern_spawn_min = coin_config.coin_pattern_spawn_min
	coin_pattern_spawn_max = coin_config.coin_pattern_spawn_max
	coin_pattern_amount = coin_config.coin_pattern_amount
	coin_pattern_min_time = coin_config.coin_pattern_min_time
	coin_pattern_spacing = coin_config.coin_pattern_spacing
	coin_collect_pitch_base = coin_config.coin_collect_pitch_base
	coin_collect_pitch_step = coin_config.coin_collect_pitch_step
	coin_collect_pitch_max = coin_config.coin_collect_pitch_max
	coin_text_color = coin_config.coin_text_color

	fever_enter_combo_stacks = fever_config.fever_enter_combo_stacks
	fever_exit_combo_stacks = fever_config.fever_exit_combo_stacks
	fever_min_duration = fever_config.fever_min_duration
	fever_coin_multiplier = fever_config.fever_coin_multiplier
	fever_score_multiplier = fever_config.fever_score_multiplier
	fever_coin_magnet_bonus = fever_config.fever_coin_magnet_bonus
	fever_coin_magnet_speed_multiplier = fever_config.fever_coin_magnet_speed_multiplier
	fever_coin_pattern_interval = fever_config.fever_coin_pattern_interval
	fever_coin_pattern_amount = fever_config.fever_coin_pattern_amount
	fever_text_color = fever_config.fever_text_color
	fever_overlay_alpha = fever_config.fever_overlay_alpha
	fever_speed_line_count = fever_config.fever_speed_line_count
	fever_speed_line_alpha = fever_config.fever_speed_line_alpha
	fever_exit_throttle = fever_config.fever_exit_throttle

	death_wall_slow_advance_speed = death_wall_config.death_wall_slow_advance_speed
	death_wall_normal_advance_speed = death_wall_config.death_wall_normal_advance_speed
	death_wall_fast_retreat_speed = death_wall_config.death_wall_fast_retreat_speed
	death_wall_contact_grace = death_wall_config.death_wall_contact_grace
	death_wall_damage_per_second = death_wall_config.death_wall_damage_per_second
	death_wall_start_offset = death_wall_config.death_wall_start_offset

	difficulty_speed_growth = spawn_config.difficulty_speed_growth
	hazard_width_range = spawn_config.hazard_width_range
	hazard_height_range = spawn_config.hazard_height_range
	hazard_speed_factor_range = spawn_config.hazard_speed_factor_range
	formation_spawn_gap_min = spawn_config.formation_spawn_gap_min
	formation_spawn_gap_max = spawn_config.formation_spawn_gap_max
	formation_gap_difficulty_reduction = spawn_config.formation_gap_difficulty_reduction
	formation_min_cooldown = spawn_config.formation_min_cooldown
	skill_formation_gap_reduction_per_pick = spawn_config.skill_formation_gap_reduction_per_pick
	formation_lane_jitter = spawn_config.formation_lane_jitter
	formation_column_jitter = spawn_config.formation_column_jitter
	skill_enemy_speed_increase_per_pick = spawn_config.skill_enemy_speed_increase_per_pick
	skill_enemy_speed_max_multiplier = spawn_config.skill_enemy_speed_max_multiplier
	skill_timer_rate_increase_per_pick = spawn_config.skill_timer_rate_increase_per_pick
	skill_timer_rate_max_multiplier = spawn_config.skill_timer_rate_max_multiplier
	time_shard_spawn_min = spawn_config.time_shard_spawn_min
	time_shard_spawn_max = spawn_config.time_shard_spawn_max
	time_shard_edge_bias = spawn_config.time_shard_edge_bias

func _on_entity_spawned(entity: Node2D) -> void:
	entity_container.add_child(entity)
	if entity.has_signal("collected"):
		entity.collected.connect(func(): _on_collectible_collected(entity))

func _on_pattern_announced(pattern_name: String, duration: float) -> void:
	current_formation_name = pattern_name
	if hud != null:
		hud.update_pattern_label(pattern_name, 1.0)
	pattern_announcement_timer = duration

func _on_particle_spawned(pos: Vector2, vel: Vector2, color: Color, life: float) -> void:
	if fx_controller != null:
		fx_controller.spawn_particle(pos, vel, color, life)

func _on_pulse_requested(duration: float, strength: float) -> void:
	if fx_controller != null:
		fx_controller.pulse(duration, strength)

func _on_fever_started() -> void:
	time_throttle = 1.0
	throttle_velocity = fast_launch_max_speed
	fast_overdrive_time = 0.0
	active_mode = SpeedMode.FAST
	player.fever_active = true
	if fx_controller != null:
		fx_controller.add_floaty_text("FEVER", player_position, fever_text_color)
		fx_controller.pulse(0.42, 18.0)

func _on_fever_ended() -> void:
	time_throttle = clampf(fever_exit_throttle, -1.0, 1.0)
	throttle_velocity = 0.0
	player.fever_active = false

func _process(delta: float) -> void:
	if preparation_active or paused or game_over or evolution_screen_active:
		_update_ui()
		queue_redraw()
		return

	# Boss entrance phase — stop spawning, wait for existing enemies to clear
	if boss_entrance_phase:
		if entity_container.get_child_count() == 0:
			_start_boss_fight()
			queue_redraw()
			return
		# Run normal game loop below, but spawn_director is gated

	# Decrement screen flash timer using real delta
	rescue_flash_time = maxf(rescue_flash_time - delta, 0.0)

	# Handle Near-Death Grace desaturation overlay and countdown
	var gameplay_delta := delta
	# Boss fight mode — skip normal gameplay systems
	if boss_controller != null and boss_controller.active:
		invulnerable_time = maxf(invulnerable_time - gameplay_delta, 0.0)
		hit_flash_time = maxf(hit_flash_time - gameplay_delta, 0.0)
		rescue_flash_time = maxf(rescue_flash_time - gameplay_delta, 0.0)
		if time_controller != null:
			time_controller.energy = energy
			time_controller.max_energy = max_energy
			time_controller.update(gameplay_delta, fever_active)
		var speed_mode := _get_speed_mode()
		_update_player(gameplay_delta)
		boss_controller.update(gameplay_delta, player_position, fever_active, speed_mode, _play_rect())
		
		# Update active entities (minions, coins, shards) so they move and clean up
		survival_time += gameplay_delta
		var _world_scale := _get_world_scale()
		var _difficulty := minf(1.6, 1.0 + survival_time * difficulty_speed_growth) * _get_skill_enemy_speed_multiplier()
		var _scroll_speed := base_scroll_speed * _world_scale * _difficulty
		var _normal_scroll_speed := base_scroll_speed * _difficulty
		_update_entities(gameplay_delta, _scroll_speed, _normal_scroll_speed)
		
		# Death wall is active during boss fights to prevent slow-mode cheese
		if death_wall_controller != null:
			var player_left_edge := player_position.x - _player_size().x * 0.5
			death_wall_controller.update(
				gameplay_delta,
				_play_rect(),
				speed_mode,
				time_throttle,
				death_wall_fast_retreat_bonus,
				player_left_edge,
				player_position,
				god_mode,
				near_death_grace_timer > 0.0,
				skill_difficulty_level
			)
		
		if fx_controller != null:
			fx_controller.update(gameplay_delta, fever_active, fast_overdrive_time, fast_overdrive_grace)
		_update_ui()
		queue_redraw()
		return

	if near_death_grace_timer > 0.0:
		near_death_grace_timer = maxf(near_death_grace_timer - delta, 0.0)
		if near_death_grace_timer <= 0.0:
			# Player failed to rescue themselves, die!
			time_left = 0.0
			_end_run()
			_update_ui()
			queue_redraw()
			return
	
	# Handle resurrection brief slow-motion
	if rescue_slowmo_timer > 0.0:
		rescue_slowmo_timer = maxf(rescue_slowmo_timer - delta, 0.0)
		gameplay_delta = delta * 0.15 # 15% speed slow-mo for recovery satisfaction

	if time_controller != null:
		time_controller.energy = energy
		time_controller.max_energy = max_energy
		time_controller.update(gameplay_delta, fever_active)
	active_mode = _get_speed_mode()
	if collision_reward_resolver != null:
		collision_reward_resolver.skill_difficulty_level = skill_difficulty_level

	var world_scale := _get_world_scale()
	var timer_rate := _get_total_timer_rate()
	var score_multiplier := _get_total_score_multiplier()
	var difficulty := minf(1.6, 1.0 + survival_time * difficulty_speed_growth) * _get_skill_enemy_speed_multiplier()
	var scroll_speed := base_scroll_speed * world_scale * difficulty
	var normal_scroll_speed := base_scroll_speed * difficulty

	survival_time += gameplay_delta
	time_left -= gameplay_delta * timer_rate
	if active_mode == SpeedMode.FAST and combo_stacks > 0:
		var flow_refund := minf(0.55, float(combo_stacks) * fast_combo_time_refund_per_stack)
		time_left = minf(time_left + gameplay_delta * flow_refund, max_time_seconds)
	score += gameplay_delta * base_score_per_second * score_multiplier * world_scale
	if not fever_active and fast_overdrive_time > fast_overdrive_grace:
		var overdrive_pressure := minf(2.0, fast_overdrive_time - fast_overdrive_grace)
		time_left -= fast_overdrive_damage_per_second * overdrive_pressure * gameplay_delta

	_update_player(gameplay_delta)
	if reward_manager != null:
		reward_manager.update(gameplay_delta, active_mode)
		if boss_entrance_phase and fever_active:
			fever_active = false
	if death_wall_controller != null:
		var player_left_edge := player_position.x - _player_size().x * 0.5
		death_wall_controller.update(
			gameplay_delta,
			_play_rect(),
			active_mode,
			time_throttle,
			death_wall_fast_retreat_bonus,
			player_left_edge,
			player_position,
			god_mode,
			near_death_grace_timer > 0.0,
			skill_difficulty_level
		)
	if fx_controller != null:
		fx_controller.update(gameplay_delta, fever_active, fast_overdrive_time, fast_overdrive_grace)
	if pattern_announcement_timer > 0.0:
		pattern_announcement_timer -= gameplay_delta
		hud.update_pattern_label(current_formation_name, minf(pattern_announcement_timer, 1.0))
	else:
		hud.update_pattern_label("", 0.0)
	if spawn_director != null and not boss_entrance_phase:
		if tutorial_active and tutorial_controller != null:
			spawn_director.set_tutorial_stage(tutorial_controller.current_stage)
		spawn_director.update(
			gameplay_delta,
			survival_time,
			skill_difficulty_level,
			_play_rect(),
			fever_active,
			_get_coin_value_multiplier()
		)
	_update_entities(gameplay_delta, scroll_speed, normal_scroll_speed)
	invulnerable_time = maxf(invulnerable_time - gameplay_delta, 0.0)
	hit_flash_time = maxf(hit_flash_time - gameplay_delta, 0.0)

	# Boss entrance phase transition — check if all enemies are cleared
	if boss_entrance_phase and entity_container.get_child_count() == 0:
		_start_boss_fight()
		_update_ui()
		queue_redraw()
		return

	_check_evolution()

	if time_left <= 0.0:
		_end_run()

	# Update interactive tutorial controller
	if tutorial_active and tutorial_controller != null:
		var player_pos := player.global_position if player != null else Vector2.ZERO
		tutorial_controller.update(delta, player_pos, active_mode, energy, max_energy, _tutorial_graze_this_frame)
		_tutorial_graze_this_frame = false
		var min_tutorial_energy := max_energy * tutorial_controller.get_min_energy_ratio()
		if energy < min_tutorial_energy:
			energy = min_tutorial_energy
		if spawn_director != null:
			spawn_director.set_tutorial_stage(tutorial_controller.current_stage)
			spawn_director.global_spawn_rate_multiplier = tutorial_controller.tutorial_spawn_rate_multiplier
	elif spawn_director != null and spawn_director.global_spawn_rate_multiplier != 1.0:
		spawn_director.global_spawn_rate_multiplier = 1.0

	_update_ui()
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if mouse_event.button_index != MOUSE_BUTTON_LEFT or not mouse_event.pressed:
			return
		if preparation_active and _is_preparation_start_click(mouse_event.position):
			get_viewport().set_input_as_handled()
			_on_meta_start_requested()
		elif game_over and _is_summary_restart_click(mouse_event.position):
			get_viewport().set_input_as_handled()
			_on_summary_restart_requested()
		elif game_over and _is_summary_meta_click(mouse_event.position):
			get_viewport().set_input_as_handled()
			_on_summary_meta_requested()
	elif event is InputEventKey:
		var key_event := event as InputEventKey
		if key_event.pressed and not key_event.echo and key_event.keycode == KEY_ESCAPE:
			if not preparation_active and not game_over and not evolution_screen_active:
				paused = not paused
				get_viewport().set_input_as_handled()
				_update_ui()
				return
		if preparation_active and key_event.pressed and not key_event.echo and (key_event.keycode == KEY_ENTER or key_event.keycode == KEY_KP_ENTER):
			get_viewport().set_input_as_handled()
			_on_meta_start_requested()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key: int = event.keycode
		var physical_key: int = event.physical_keycode

		if key == KEY_F3:
			_toggle_cheat_console()
			get_viewport().set_input_as_handled()
			return

		if preparation_active:
			return

		if tutorial_active and key == KEY_SPACE:
			if tutorial_controller != null:
				tutorial_controller.skip()
			else:
				_complete_tutorial()
			return

		if evolution_screen_active:
			if key == KEY_1:
				_apply_evolution_choice(0)
			elif key == KEY_2:
				_apply_evolution_choice(1)
			elif key == KEY_3:
				_apply_evolution_choice(2)
			return

		if physical_key == KEY_R and (paused or game_over):
			_reset_run()
		elif key == KEY_ESCAPE:
			if not game_over:
				paused = not paused
		elif key == KEY_Q:
			if not game_over and not paused:
				if time_controller != null:
					time_controller.try_time_snap()
				if tutorial_active and tutorial_controller != null:
					tutorial_controller.on_snap_used()
		elif key == KEY_E:
			if not game_over and not paused and energy >= max_energy:
				if collision_reward_resolver != null:
					energy = collision_reward_resolver.trigger_time_burst(energy, _play_rect())
				if tutorial_active and tutorial_controller != null:
					tutorial_controller.on_burst_used()

func _draw() -> void:
	if visual_director != null:
		visual_director.draw_frame(fever_active, time_throttle, survival_time)

	if rescue_flash_time > 0.0:
		var play := _play_rect()
		var flash_alpha := 0.55 * (rescue_flash_time / 0.45)
		draw_rect(play, Color(0.2, 1.0, 0.4, flash_alpha))

func _reset_run(show_tutorial := false) -> void:
	if EffectsManager != null:
		EffectsManager.reset_effects()

	boss_fight_active = false
	if boss_controller != null:
		boss_controller.stop_boss_fight()

	for child in entity_container.get_children():
		child.queue_free()
	
	if fx_controller != null:
		fx_controller.reset()
	pending_ships.clear()
	_reset_tunable_values()
	var progression = _progression()
	run_modifiers = progression.call("get_run_modifiers") if progression != null else null
	_apply_run_modifiers(run_modifiers)
	if interaction_manager != null:
		interaction_manager.reset_run()
	if run_buff_manager != null:
		run_buff_manager.reset_run()
	earned_currency_this_run = 0
	run_recorded = false
	survival_time = 0.0
	var start_pos := Vector2(_play_rect().position.x + 180.0, _play_rect().get_center().y)
	if player != null:
		player.reset(start_pos)
	if time_controller != null:
		time_controller.reset()
	preparation_active = false
	tutorial_active = show_tutorial
	game_over = false
	paused = false
	lives = max_lives
	pattern_announcement_timer = 0.0
	energy = 0.0
	max_energy = base_max_energy + run_modifiers.max_energy_bonus
	shockwave_active = false
	shockwave_radius = 0.0
	if death_wall_controller != null:
		death_wall_controller.reset(_play_rect())

	evolution_pending = false
	evolution_screen_active = false
	evolution_stage = 0
	skill_difficulty_level = 0
	if collision_reward_resolver != null:
		collision_reward_resolver.skill_difficulty_level = skill_difficulty_level
		collision_reward_resolver.reset()
	next_evolution_score = evolution_score_step
	available_equipment = _load_run_buffs_pool()
	selected_equipment.clear()
	time_shard_magnet_range = base_time_shard_magnet_range + run_modifiers.time_shard_magnet_add
	graze_gain_scale = run_modifiers.graze_gain_multiplier
	unstable_radius_scale = 1.0
	unstable_score_scale = 1.0
	death_wall_fast_retreat_bonus = 0.0
	near_death_grace_timer = 0.0
	rescue_slowmo_timer = 0.0
	
	if reward_manager != null:
		reward_manager.reset()
	if spawn_director != null:
		spawn_director.reset(show_tutorial)
	
	if hud != null:
		hud.update_pattern_label("", 0.0)

	_update_ui()
	queue_redraw()

func _capture_base_values() -> void:
	base_start_time_seconds = start_time_seconds
	base_max_time_seconds = max_time_seconds
	base_time_shard_bonus_seconds = time_shard_bonus_seconds
	base_slow_timer_rate = slow_timer_rate
	base_fast_score_multiplier = fast_score_multiplier
	base_collision_penalty_seconds = collision_penalty_seconds
	base_score_rate = base_score_per_second
	if player != null:
		base_player_move_speed = player.move_speed
		base_player_acceleration = player.acceleration
		base_player_drag = player.drag
		base_player_collision_size = player.collision_size
		base_player_visual_size = player.visual_size
		base_player_slow_speed_scale = player.slow_speed_scale
		base_player_fast_speed_scale = player.fast_speed_scale

func _reset_tunable_values() -> void:
	start_time_seconds = base_start_time_seconds
	max_time_seconds = base_max_time_seconds
	time_shard_bonus_seconds = base_time_shard_bonus_seconds
	slow_timer_rate = base_slow_timer_rate
	fast_score_multiplier = base_fast_score_multiplier
	collision_penalty_seconds = base_collision_penalty_seconds
	base_score_per_second = base_score_rate
	if player != null:
		player.move_speed = base_player_move_speed
		player.acceleration = base_player_acceleration
		player.drag = base_player_drag
		player.collision_size = base_player_collision_size
		player.visual_size = base_player_visual_size
		player.slow_speed_scale = base_player_slow_speed_scale
		player.fast_speed_scale = base_player_fast_speed_scale
		player.modulate = Color.WHITE
func _apply_run_modifiers(modifiers) -> void:
	if modifiers == null:
		return
	if time_controller != null:
		time_controller.apply_run_modifiers(modifiers)
	if reward_manager != null:
		reward_manager.run_modifiers = modifiers
	max_lives = maxi(1, modifiers.max_lives)
	max_time_seconds = base_max_time_seconds + modifiers.max_time_bonus
	time_shard_bonus_seconds = maxf(0.1, base_time_shard_bonus_seconds + modifiers.time_shard_bonus_add)
	slow_timer_rate = maxf(0.1, base_slow_timer_rate * modifiers.slow_timer_rate_multiplier)
	fast_score_multiplier = base_fast_score_multiplier + modifiers.fast_score_multiplier_add
	collision_penalty_seconds = base_collision_penalty_seconds * modifiers.collision_penalty_multiplier
	base_score_per_second = base_score_rate * modifiers.base_score_multiplier
	graze_gain_scale = modifiers.graze_gain_multiplier
	if player != null:
		player.move_speed = base_player_move_speed * modifiers.move_speed_multiplier
		player.acceleration = base_player_acceleration * modifiers.acceleration_multiplier
		player.drag = base_player_drag * modifiers.drag_multiplier
		player.collision_size = base_player_collision_size * modifiers.collision_size_multiplier
		player.visual_size = base_player_visual_size * modifiers.visual_size_multiplier
		player.slow_speed_scale = base_player_slow_speed_scale + modifiers.slow_speed_scale_bonus
		player.fast_speed_scale = base_player_fast_speed_scale + modifiers.fast_speed_scale_bonus
		player.modulate = modifiers.tint

func _open_preparation() -> void:
	preparation_active = true
	game_over = false
	paused = false
	evolution_pending = false
	evolution_screen_active = false
	if hud != null:
		hud.show_preparation_ui()
	queue_redraw()

func _progression():
	return get_node_or_null("/root/Progression")

func _load_run_buffs_pool() -> Array:
	var progression = _progression()
	if progression != null:
		return progression.call("get_run_buffs_pool")
	return []

func _apply_progression_reset() -> void:
	if not reset_progression_on_start:
		return
	var progression = _progression()
	if progression == null:
		return
	progression.call("reset_state")
	reset_progression_on_start = false

func _apply_initial_currency_override() -> void:
	if initial_currency_override < 0:
		return
	var progression = _progression()
	if progression == null:
		return
	progression.currency = initial_currency_override
	progression.changed.emit()

func _on_meta_start_requested() -> void:
	if not preparation_active:
		return
	if hud != null:
		hud.clear_overlay()
	if _pending_tutorial:
		_reset_run(true)
		if tutorial_controller != null:
			tutorial_controller.start()
		_pending_tutorial = false
	else:
		_reset_run(false)

func _on_tutorial_completed() -> void:
	_complete_tutorial()

func _complete_tutorial() -> void:
	tutorial_active = false
	if spawn_director != null:
		spawn_director.end_tutorial_mode()
	if hud != null and hud.tutorial_screen != null:
		hud.tutorial_screen.hide()
	var prog := _progression() as ProgressionState
	if prog != null:
		prog.should_show_tutorial = false
		prog.tutorial_completed = true
		prog.save_state()

func _on_summary_restart_requested() -> void:
	tutorial_active = false
	_reset_run(false)
	if hud != null and hud.tutorial_screen != null:
		hud.tutorial_screen.hide()

func _on_loot_collected() -> void:
	boss_fight_active = false
	evolution_screen_active = true
	evolution_choices = _roll_evolution_choices()
	if EffectsManager != null:
		EffectsManager.reset_effects()
	if fx_controller != null:
		fx_controller.shake_time = 0.0
		fx_controller.shake_strength = 0.0
		fx_controller.backlash_shake_intensity = 0.0
		fx_controller.backlash_vignette_intensity = 0.0

func _on_summary_meta_requested() -> void:
	_reset_run(false)
	_open_preparation()

func _is_preparation_start_click(mouse_position: Vector2) -> bool:
	if hud == null or hud.preparation_screen == null:
		return false
	var start_button := hud.preparation_screen.get_node_or_null("Panel/Margin/Root/Footer/StartButton") as Button
	if start_button == null or not start_button.is_visible_in_tree() or start_button.disabled:
		return false
	return start_button.get_global_rect().has_point(mouse_position)

func _is_summary_restart_click(mouse_position: Vector2) -> bool:
	var button := _summary_button("Panel/Margin/Root/Buttons/RestartButton")
	return button != null and button.is_visible_in_tree() and not button.disabled and button.get_global_rect().has_point(mouse_position)

func _is_summary_meta_click(mouse_position: Vector2) -> bool:
	var button := _summary_button("Panel/Margin/Root/Buttons/MetaButton")
	return button != null and button.is_visible_in_tree() and not button.disabled and button.get_global_rect().has_point(mouse_position)

func _summary_button(path: NodePath) -> Button:
	if hud == null or hud.run_summary_screen == null:
		return null
	return hud.run_summary_screen.get_node_or_null(path) as Button

func _end_run() -> void:
	game_over = true
	time_left = 0.0
	var score_int := int(score)
	var progression = _progression()
	if not run_recorded and progression != null:
		earned_currency_this_run = int(progression.call("record_run", score_int, run_coins_collected))
		run_recorded = true
	if progression != null:
		best_score = maxi(best_score, int(progression.best_score))
	if score_int > best_score:
		best_score = score_int
	_save_best_score()

func _update_player(delta: float) -> void:
	if player != null:
		var player_delta := delta
		if time_controller != null and time_controller.time_snap_active:
			var ts := Engine.time_scale
			player_delta = delta / (ts if ts > 0.001 else 0.05)
		player.update_movement(player_delta, _play_rect())

func _get_speed_mode() -> int:
	if time_controller != null:
		return time_controller.get_speed_mode()
	return SpeedMode.NORMAL

func _get_world_scale() -> float:
	if time_controller != null:
		return time_controller.get_world_scale()
	return 1.0

func _get_total_timer_rate() -> float:
	if time_controller != null:
		return time_controller.get_total_timer_rate(skill_difficulty_level)
	return 1.0

func _get_score_multiplier() -> float:
	if time_controller != null:
		return time_controller.get_score_multiplier()
	return 1.0

func _get_total_score_multiplier() -> float:
	if reward_manager != null:
		return reward_manager.get_total_score_multiplier(time_throttle)
	var fever_multiplier := fever_score_multiplier if fever_active else 1.0
	return _get_score_multiplier() * _get_combo_multiplier() * fever_multiplier

func _get_skill_enemy_speed_multiplier() -> float:
	var max_val := skill_enemy_speed_max_multiplier
	var level := float(skill_difficulty_level)
	return 1.0 + (max_val - 1.0) * (level / (level + 3.0))

func _get_skill_timer_rate_multiplier() -> float:
	if time_controller != null:
		return time_controller.get_skill_timer_rate_multiplier(skill_difficulty_level)
	return 1.0

func _get_combo_multiplier() -> float:
	if reward_manager != null:
		return reward_manager.get_combo_multiplier()
	return 1.0 + float(combo_stacks) * combo_bonus_per_stack



func _get_coin_magnet_range() -> float:
	var bonus := float(run_modifiers.coin_magnet_add) if run_modifiers != null else 0.0
	var fever_bonus := fever_coin_magnet_bonus if fever_active else 0.0
	return coin_magnet_range + bonus + fever_bonus

func _get_coin_magnet_speed_multiplier() -> float:
	return coin_magnet_speed_multiplier * (fever_coin_magnet_speed_multiplier if fever_active else 1.0)

func _get_coin_value_multiplier() -> float:
	if reward_manager != null:
		return reward_manager.get_coin_value_multiplier()
	var progression_multiplier := float(run_modifiers.coin_value_multiplier) if run_modifiers != null else 1.0
	var fever_bonus := float(run_modifiers.fever_coin_multiplier_add) if run_modifiers != null else 0.0
	var active_fever_multiplier := fever_coin_multiplier + fever_bonus if fever_active else 1.0
	return progression_multiplier * active_fever_multiplier

func _get_gravity_resistance() -> float:
	var bonus := float(run_modifiers.gravity_resistance) if run_modifiers != null else 0.0
	return clampf(gravity_resistance + bonus, 0.0, 0.9)

func _get_gravity_slingshot_multiplier() -> float:
	var bonus := float(run_modifiers.gravity_slingshot_multiplier) if run_modifiers != null else 1.0
	return gravity_slingshot_multiplier * bonus


func _update_entities(delta: float, scroll_speed: float, normal_scroll_speed: float) -> void:
	var is_slow_mode := active_mode == SpeedMode.SLOW
	var can_absorb_time_shards := is_slow_mode or fever_active

	var active_entities = entity_container.get_children()

	for entity in active_entities:
		if "hit" in entity and entity.hit:
			entity.queue_free()
			continue

		# Update node positions and internal logic
		if entity is Hazard:
			entity.update_entity(delta, scroll_speed, normal_scroll_speed, player_position)
			if entity is GravityHole:
				(entity as GravityHole).apply_gravity_to_player(player, active_mode, time_throttle, delta, _get_gravity_resistance(), _get_gravity_slingshot_multiplier())
		elif entity is TimeShard:
			entity.update_entity(delta, scroll_speed, player_position, can_absorb_time_shards, time_shard_magnet_range)
		elif entity is BoostGate:
			entity.update_entity(delta, scroll_speed)
		elif entity is Coin:
			(entity as Coin).update_entity(delta, scroll_speed, player_position, true, _get_coin_magnet_range(), _get_coin_magnet_speed_multiplier())

		# Check off-screen cleanup
		if not (entity is BossBullet) and (entity.position.x <= _play_rect().position.x - 180.0 or (entity is Coin and (entity as Coin).expired())):
			entity.queue_free()
			continue

		# Handle scoring for passed hazards
		if entity is Hazard and not entity.passed:
			var hazard := entity as Hazard
			var entity_half_width := hazard.size.x * 0.5
			if hazard.position.x + entity_half_width < player_position.x:
				hazard.passed = true
				if collision_reward_resolver != null:
					collision_reward_resolver.score_hazard_pass(hazard, skill_difficulty_level)

func _check_evolution() -> void:
	if tutorial_active:
		return
	if evolution_pending:
		return
	if evolution_stage >= evolution_max_stages:
		return
	if available_equipment.is_empty():
		return
	if score < next_evolution_score:
		return

	evolution_pending = true
	boss_entrance_phase = true
	preparation_active = false
	tutorial_active = false
	if spawn_director != null:
		spawn_director.clear_queues()

	# End fever if active, so the speed override doesn't persist through boss fight
	if fever_active:
		fever_active = false

func _start_boss_fight() -> void:
	boss_entrance_phase = false
	boss_fight_active = true
	if boss_controller != null:
		boss_controller.start_boss_fight(evolution_stage)

	# Reset time throttle and speed mode when boss fight starts
	fever_active = false
	if time_controller != null:
		time_controller.time_throttle = 0.0
		time_controller.throttle_velocity = 0.0
		time_controller.fast_overdrive_time = 0.0
	active_mode = SpeedMode.NORMAL
	if player != null:
		player.time_throttle = 0.0
		player.active_mode = 1
		player.fever_active = false
		player.fast_overdrive_time = 0.0

	if hud != null and boss_controller != null and boss_controller.boss != null:
		hud.show_boss_health(true, boss_controller.boss.get_max_hp())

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

func _apply_equipment_choice(index: int) -> void:
	var chosen: Dictionary = evolution_choices[index]
	var choice_id := String(chosen["id"])
	var buff_data: RunBuffData = chosen.get("resource")
	
	if buff_data != null and run_buff_manager != null:
		run_buff_manager.add_buff(buff_data)

	var current_stacks := 0
	if run_buff_manager != null:
		current_stacks = run_buff_manager._buff_stacks.get(choice_id, 0)

	if buff_data != null and (buff_data.max_stacks <= 0 or current_stacks >= buff_data.max_stacks):
		for i in range(available_equipment.size() - 1, -1, -1):
			if available_equipment[i].id == choice_id:
				available_equipment.remove_at(i)
				break

	var chosen_name := String(chosen["name"])
	evolution_stage += 1
	skill_difficulty_level = evolution_stage
	if collision_reward_resolver != null:
		collision_reward_resolver.skill_difficulty_level = skill_difficulty_level
	next_evolution_score += evolution_score_step
	evolution_pending = false
	evolution_screen_active = false
	selected_equipment.append(choice_id)
	var enemy_speed_percent := int(round((_get_skill_enemy_speed_multiplier() - 1.0) * 100.0))
	var wall_speed_percent := 0
	if death_wall_controller != null:
		wall_speed_percent = int(round((death_wall_controller.get_skill_death_wall_speed_multiplier(skill_difficulty_level) - 1.0) * 100.0))
	var timer_rate_percent := int(round((_get_skill_timer_rate_multiplier() - 1.0) * 100.0))
	if fx_controller != null:
		fx_controller.add_floaty_text(chosen_name, player_position, Color(1.0, 0.86, 0.55))
		fx_controller.add_floaty_text("威胁升级：敌速 +%d%% / 墙速 +%d%% / 计时 +%d%%" % [enemy_speed_percent, wall_speed_percent, timer_rate_percent], player_position + Vector2(0.0, 28.0), Color(1.0, 0.34, 0.22))

func _apply_evolution_choice(index: int) -> void:
	if index < 0 or index >= evolution_choices.size():
		return
	_apply_equipment_choice(index)

func _update_ui() -> void:
	if hud == null:
		return
		
	var overdrive_pressure := clampf((fast_overdrive_time - fast_overdrive_grace) / 2.0, 0.0, 1.0)
	if fever_active:
		overdrive_pressure = 0.0
	var timer_rate := _get_total_timer_rate()
	
	hud.update_time(time_left)
	hud.update_score(score, best_score)
	hud.update_coins(run_coins_collected)
	hud.update_mode(active_mode, time_throttle, timer_rate, overdrive_pressure, _get_score_multiplier())
	hud.update_combo(combo_stacks, max_combo_stacks, combo_timer, combo_window_seconds, _get_combo_multiplier(), get_process_delta_time(), fever_active)
	hud.update_hearts(lives, max_lives)
	hud.update_energy(energy, max_energy)
	hud.update_near_death(near_death_grace_timer)

	if preparation_active:
		if hud.active_overlay == "module_tree":
			hud.show_module_tree_ui()
		else:
			hud.show_preparation_ui()
	elif tutorial_active:
		if tutorial_controller != null:
			hud.show_tutorial_hint(tutorial_controller.get_hint(), tutorial_controller.current_stage)
	elif evolution_screen_active:
		hud.show_evolution_ui(evolution_choices)
	elif game_over:
		var progression = _progression()
		var total_currency := int(progression.currency) if progression != null else 0
		hud.show_run_summary_ui(score, best_score, earned_currency_this_run, total_currency)
	elif paused:
		hud.show_paused_ui()
	else:
		hud.clear_overlay()

func _configure_visual_director() -> void:
	if visual_director == null:
		return
	visual_director.configure(self, time_controller, spawn_director, death_wall_controller, fx_controller, player)
	visual_director._background_texture = background_texture
	visual_director._default_font = default_font
	visual_director._play_margin_left = play_area_margin_left
	visual_director._play_margin_right = play_area_margin_right
	visual_director._play_margin_top = play_area_top
	visual_director._play_margin_bottom = play_area_bottom_margin
	visual_director._vertical_slots = VERTICAL_SLOTS
	visual_director._death_wall_start_offset = death_wall_start_offset
	visual_director._death_wall_contact_grace = death_wall_contact_grace
	visual_director._fever_text_color = fever_text_color
	visual_director._fever_overlay_alpha = fever_overlay_alpha
	visual_director._fever_speed_line_count = fever_speed_line_count
	visual_director._fever_speed_line_alpha = fever_speed_line_alpha

func _play_rect() -> Rect2:
	var size := get_viewport_rect().size
	return Rect2(
		play_area_margin_left,
		play_area_top,
		size.x - play_area_margin_left - play_area_margin_right,
		size.y - play_area_top - play_area_bottom_margin
	)

func _player_size() -> Vector2:
	return player.get_size() if player != null else Vector2.ZERO

func _load_best_score() -> void:
	var config := ConfigFile.new()
	var err := config.load(SAVE_PATH)
	if err == OK:
		best_score = config.get_value("save", "best_score", 0)
	var progression = _progression()
	if progression != null:
		best_score = maxi(best_score, int(progression.best_score))

func _save_best_score() -> void:
	var config := ConfigFile.new()
	config.set_value("save", "best_score", best_score)
	config.save(SAVE_PATH)

func _on_player_hit_received(hitbox: HitboxComponent) -> void:
	if collision_reward_resolver != null:
		collision_reward_resolver.on_player_hit_received(hitbox)

func _on_player_grazed(hitbox: HitboxComponent) -> void:
	_tutorial_graze_this_frame = true
	if collision_reward_resolver != null:
		collision_reward_resolver.on_player_grazed(hitbox)

func _on_collectible_collected(entity: Node2D) -> void:
	if collision_reward_resolver != null:
		collision_reward_resolver.on_collectible_collected(entity)



func _toggle_cheat_console() -> void:
	if cheat_console == null:
		var cheat_scene := preload("res://scenes/ui/cheat_console.tscn")
		cheat_console = cheat_scene.instantiate()
		cheat_console.main_ref = self
		add_child(cheat_console)
	else:
		cheat_console.visible = not cheat_console.visible

# Backward compatibility wrappers for cheat console
func _add_floaty_text(p_text: String, p_pos: Vector2, p_color: Color) -> void:
	if fx_controller != null:
		fx_controller.add_floaty_text(p_text, p_pos, p_color)

func _trigger_time_burst() -> void:
	if collision_reward_resolver != null:
		energy = collision_reward_resolver.trigger_time_burst(energy, _play_rect())

func _select_next_formation() -> void:
	if spawn_director != null:
		spawn_director._select_next_formation(survival_time, skill_difficulty_level, fever_active)

func _trigger_boss_fight() -> void:
	if not boss_fight_active:
		if spawn_director != null:
			spawn_director.clear_queues()
		for child in entity_container.get_children():
			child.queue_free()
		evolution_pending = true
		boss_fight_active = true
		preparation_active = false
		tutorial_active = false
		paused = false
		if boss_controller != null:
			boss_controller.start_boss_fight(evolution_stage)

		# Reset time throttle and speed mode when boss fight starts
		fever_active = false
		if time_controller != null:
			time_controller.time_throttle = 0.0
			time_controller.throttle_velocity = 0.0
			time_controller.fast_overdrive_time = 0.0
		active_mode = SpeedMode.NORMAL
		if player != null:
			player.time_throttle = 0.0
			player.active_mode = 1
			player.fast_overdrive_time = 0.0

		if hud != null and boss_controller != null and boss_controller.boss != null:
			hud.show_boss_health(true, boss_controller.boss.get_max_hp())
