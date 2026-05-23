extends Node2D

enum SpeedMode { SLOW, NORMAL, FAST }

const HAZARD := &"hazard"
const TIME_SHARD := &"time_shard"
const BOOST_GATE := &"boost_gate"
const COIN := &"coin"
const SAVE_PATH := "user://time_throttle_traverse.cfg"
const VERTICAL_SLOTS := 6
const EquipmentLibraryScript := preload("res://scripts/equipment_library.gd")
const EnemyDataClass := preload("res://scripts/data/enemy_data.gd")
const WaveDataClass := preload("res://scripts/data/wave_data.gd")
const WaveSpawnElementClass := preload("res://scripts/data/wave_spawn_element.gd")

# Preload entity scenes for spawning
const GRUNT_SCENE := preload("res://scenes/entities/grunt.tscn")
const BLOCKER_SCENE := preload("res://scenes/entities/blocker.tscn")
const RUSHER_SCENE := preload("res://scenes/entities/rusher.tscn")
const ANCHOR_SCENE := preload("res://scenes/entities/anchor.tscn")
const UNSTABLE_SCENE := preload("res://scenes/entities/unstable.tscn")
const TIME_SHARD_SCENE := preload("res://scenes/entities/time_shard.tscn")
const BOOST_GATE_SCENE := preload("res://scenes/entities/boost_gate.tscn")
const SINEWAVE_SCENE := preload("res://scenes/entities/sinewave.tscn")
const MISSILE_SCENE := preload("res://scenes/entities/missile.tscn")
const GRAVITY_HOLE_SCENE := preload("res://scenes/entities/gravity_hole.tscn")
const COIN_SCENE := preload("res://scenes/entities/coin.tscn")
const FLOATY_TEXT_SCENE := preload("res://scenes/ui/floaty_text.tscn")

# Preload visual juice particle scenes
const PARTICLES_EXPLOSION_SCENE := preload("res://scenes/ui/particles_explosion.tscn")
const PARTICLES_COLLECT_SCENE := preload("res://scenes/ui/particles_collect.tscn")
const PARTICLES_GRAZE_SCENE := preload("res://scenes/ui/particles_graze.tscn")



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
var time_throttle_acceleration := 2.8
var time_throttle_return_speed := 2.2
var fast_launch_acceleration := 2.4
var fast_launch_max_speed := 1.75
var brake_force := 5.6
var throttle_coast_drag := 2.4
var brake_forward_drift_speed := 400.0
var brake_forward_drift_decay := 600.0

var base_scroll_speed := 360.0
var slow_world_scale := 0.52
var fast_world_scale := 3.0
var slow_score_multiplier := 0.45
var fast_score_multiplier := 3.0

var collision_penalty_seconds := 12.0
var time_shard_bonus_seconds := 2.0
var time_shard_bonus_reduction_per_skill := 0.5
var time_shard_min_bonus_seconds := 0.5
var boost_gate_bonus_seconds := 0.5
var fast_collision_penalty_multiplier := 1.85
var slow_collision_penalty_multiplier := 0.9
var near_miss_gap := 22.0
var normal_graze_distance := 38.0
var slow_graze_distance := 64.0
var near_miss_score := 90.0
var near_miss_fast_time_bonus := 0.1
var time_shard_spawn_min := 3.2
var time_shard_spawn_max := 4.8
var time_shard_edge_bias := 0.7
var fast_combo_time_refund_per_stack := 0.045
var perfect_column_time_bonus := 0.22

var base_score_per_second := 28.0

var coin_base_value := 1
var coin_score_value := 35.0
var coin_magnet_range := 160.0
var coin_magnet_speed_multiplier := 1.0
var coin_burst_speed_range := Vector2(260.0, 620.0)
var coin_burst_magnet_delay := 0.42
var fast_graze_coin_min := 4
var fast_graze_coin_max := 7
var max_combo_coin_bonus := 7
var unstable_kill_coin_amount := 1
var coin_pattern_spawn_min := 4.6
var coin_pattern_spawn_max := 7.2
var coin_pattern_amount := 9
var coin_pattern_min_time := 3.0
var coin_pattern_spacing := Vector2(46.0, 42.0)
var coin_collect_pitch_base := 1.0
var coin_collect_pitch_step := 0.06
var coin_collect_pitch_max := 1.75
var coin_text_color := Color(1.0, 0.86, 0.24)

var fever_enter_combo_stacks := 12
var fever_exit_combo_stacks := 10
var fever_min_duration := 3.0
var fever_coin_multiplier := 2.0
var fever_score_multiplier := 1.25
var fever_coin_magnet_bonus := 120.0
var fever_coin_magnet_speed_multiplier := 1.4
var fever_coin_pattern_interval := 1.15
var fever_coin_pattern_amount := 8
var fever_text_color := Color(1.0, 0.72, 0.18)
var fever_overlay_alpha := 0.22
var fever_speed_line_count := 28
var fever_speed_line_alpha := 0.42
var fever_exit_throttle := 0.0

var gravity_resistance := 0.0
var gravity_slingshot_multiplier := 1.0

var combo_window_seconds := 2.2
var combo_bonus_per_stack := 0.16
var max_combo_stacks := 12
var unstable_explosion_radius := 190.0
var unstable_explosion_score := 650.0

var difficulty_speed_growth := 0.024
var hazard_width_range := Vector2(70.0, 118.0)
var hazard_height_range := Vector2(34.0, 62.0)
var hazard_speed_factor_range := Vector2(0.88, 1.18)
var formation_spawn_gap_min := 2.15
var formation_spawn_gap_max := 3.25
var formation_gap_difficulty_reduction := 0.009
var formation_min_cooldown := 0.95
var skill_formation_gap_reduction_per_pick := 0.3
var formation_lane_jitter := 0.0
var formation_column_jitter := 0.0
var skill_enemy_speed_increase_per_pick := 0.28
var skill_enemy_speed_max_multiplier := 1.55
var skill_timer_rate_increase_per_pick := 0.5
var skill_timer_rate_max_multiplier := 3.0

var death_wall_slow_advance_speed := 72.0
var death_wall_normal_advance_speed := 10.0
var death_wall_fast_retreat_speed := 175.0
var death_wall_contact_grace := 0.85
var death_wall_damage_per_second := 3.0
var death_wall_start_offset := 110.0
var skill_death_wall_speed_increase_per_pick := 0.36
var skill_death_wall_speed_max_multiplier := 1.75

var fast_overdrive_threshold := 0.72
var fast_overdrive_grace := 1.25
var fast_overdrive_damage_per_second := 4.5
var fast_overdrive_hitbox_scale := 0.22
var boost_burst_threshold := 0.68

var evolution_score_step := 100000.0
var evolution_max_stages := 3

var reset_progression_on_start := false
var initial_currency_override := -1

var play_area_margin_left := 96.0
var play_area_margin_right := 96.0
var play_area_top := 180.0
var play_area_bottom_margin := 110.0

var hazard_texture_scale := 1.15
var time_shard_visual_size := Vector2(42.0, 42.0)
var boost_gate_visual_size := Vector2(54.0, 54.0)
var speed_effect_visual_size := Vector2(42.0, 42.0)

@export_group("素材")
@export var background_texture: Texture2D
@export var player_texture: Texture2D
@export var hazard_texture: Texture2D
@export var time_shard_texture: Texture2D
@export var boost_gate_texture: Texture2D
@export var speed_effect_texture: Texture2D

var rng := RandomNumberGenerator.new()
var particles: Array = []
var pending_ships: Array:
	get: return spawn_director.pending_ships if spawn_director != null else []
var god_mode := false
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
var shake_time := 0.0
var shake_strength := 0.0
var tutorial_active := true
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
var shockwave_active := false
var shockwave_radius := 0.0
var shockwave_center := Vector2.ZERO
var death_wall_x: float:
	get: return death_wall_controller.death_wall_x if death_wall_controller != null else -100.0
	set(value): if death_wall_controller != null: death_wall_controller.death_wall_x = value
var death_wall_contact_time: float:
	get: return death_wall_controller.death_wall_contact_time if death_wall_controller != null else 0.0
	set(value): if death_wall_controller != null: death_wall_controller.death_wall_contact_time = value

var evolution_pending := false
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

var coin_collect_pitch_steps := 0
var coin_collect_pitch_timer := 0.0
var time_shard_magnet_range := 100
var graze_gain_scale := 1.0
var unstable_radius_scale := 1.0
var unstable_score_scale := 1.0
var death_wall_fast_retreat_bonus := 0.0
var hit_flash_time := 0.0

@onready var collect_sound: AudioStreamPlayer = $CollectSound
@onready var hit_sound: AudioStreamPlayer = $HitSound
@onready var player: Player = $Player
@onready var hud: HUD = $HUD
@onready var entity_container: Node2D = $EntityContainer
@onready var spawn_director: SpawnDirector = $SpawnDirector
@onready var reward_manager: RewardManager = $RewardManager
@onready var time_controller: TimeController = $TimeController
@onready var death_wall_controller: DeathWallController = $DeathWallController

@onready var default_font: Font = hud.time_label.get_theme_font(&"font")

var near_death_grace_timer: float:
	get: return time_controller.near_death_grace_timer if time_controller != null else 0.0
	set(value): if time_controller != null: time_controller.near_death_grace_timer = value
var rescue_flash_time := 0.0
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
	rng.randomize()
	_init_configs()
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

	if reward_manager != null:
		reward_manager.fever_started.connect(_on_fever_started)
		reward_manager.fever_ended.connect(_on_fever_ended)

	if spawn_director != null:
		spawn_director.entity_spawned.connect(_on_entity_spawned)
		spawn_director.pattern_announced.connect(_on_pattern_announced)
		spawn_director.particle_spawned.connect(_on_particle_spawned)

	if time_controller != null:
		time_controller.player = player
	if death_wall_controller != null:
		death_wall_controller.damage_dealt.connect(func(amt): time_left -= amt)
		death_wall_controller.pulse_requested.connect(_pulse)
		death_wall_controller.particle_spawned.connect(_spawn_particle)

	_reset_run(true)
	_open_preparation()

func _init_configs() -> void:
	if run_balance != null:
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

	if time_config != null:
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

	if coin_config != null:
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

	if fever_config != null:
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

	if death_wall_config != null:
		death_wall_slow_advance_speed = death_wall_config.death_wall_slow_advance_speed
		death_wall_normal_advance_speed = death_wall_config.death_wall_normal_advance_speed
		death_wall_fast_retreat_speed = death_wall_config.death_wall_fast_retreat_speed
		death_wall_contact_grace = death_wall_config.death_wall_contact_grace
		death_wall_damage_per_second = death_wall_config.death_wall_damage_per_second
		death_wall_start_offset = death_wall_config.death_wall_start_offset
		skill_death_wall_speed_increase_per_pick = death_wall_config.skill_death_wall_speed_increase_per_pick
		skill_death_wall_speed_max_multiplier = death_wall_config.skill_death_wall_speed_max_multiplier

	if spawn_config != null:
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
	_spawn_particle(pos, vel, color, life)

func _on_fever_started() -> void:
	time_throttle = 1.0
	throttle_velocity = fast_launch_max_speed
	fast_overdrive_time = 0.0
	active_mode = SpeedMode.FAST
	_add_floaty_text("FEVER", player_position, fever_text_color)
	_pulse(0.42, 18.0)

func _on_fever_ended() -> void:
	time_throttle = clampf(fever_exit_throttle, -1.0, 1.0)
	throttle_velocity = 0.0

func _process(delta: float) -> void:
	if preparation_active or tutorial_active or paused or game_over or evolution_pending:
		_update_ui()
		queue_redraw()
		return

	# Decrement screen flash timer using real delta
	rescue_flash_time = maxf(rescue_flash_time - delta, 0.0)

	# Handle Near-Death Grace desaturation overlay and countdown
	var gameplay_delta := delta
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
		time_controller.update(gameplay_delta, fever_active)
	active_mode = _get_speed_mode()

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
	_update_fx(gameplay_delta)
	if spawn_director != null:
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
	_update_screen_shake(gameplay_delta)
	_check_evolution()

	if time_left <= 0.0:
		_end_run()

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
			_reset_run(false)
			return

		if evolution_pending:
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
			if not game_over and not tutorial_active:
				paused = not paused
		elif key == KEY_E:
			if not game_over and not tutorial_active and not paused and energy >= max_energy:
				_trigger_time_burst()

func _draw() -> void:
	_draw_background()
	_draw_time_overlay()
	_draw_play_area()
	_draw_formation_preview()
	_draw_death_wall()
	_draw_particles()
	_draw_shockwave()

	if hit_flash_time > 0.0:
		var play := _play_rect()
		var flash_alpha := 0.45 * (hit_flash_time / 0.25)
		draw_rect(play, Color(1.0, 0.1, 0.1, flash_alpha))

	if rescue_flash_time > 0.0:
		var play := _play_rect()
		var flash_alpha := 0.55 * (rescue_flash_time / 0.45)
		draw_rect(play, Color(0.2, 1.0, 0.4, flash_alpha))

func _reset_run(show_tutorial := false) -> void:
	if EffectsManager != null:
		EffectsManager.reset_effects()

	for child in entity_container.get_children():
		child.queue_free()
	
	particles.clear()
	pending_ships.clear()
	_reset_tunable_values()
	var progression = _progression()
	run_modifiers = progression.call("get_run_modifiers") if progression != null else null
	_apply_run_modifiers(run_modifiers)
	earned_currency_this_run = 0
	run_recorded = false
	survival_time = 0.0
	var start_pos := Vector2(_play_rect().position.x + 180.0, _play_rect().get_center().y)
	if player != null:
		player.reset(start_pos)
	if time_controller != null:
		time_controller.reset()
	shake_time = 0.0
	shake_strength = 0.0
	position = Vector2.ZERO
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
	evolution_stage = 0
	skill_difficulty_level = 0
	next_evolution_score = evolution_score_step
	available_equipment = EquipmentLibraryScript.all_items()
	selected_equipment.clear()
	time_shard_magnet_range = base_time_shard_magnet_range + run_modifiers.time_shard_magnet_add
	graze_gain_scale = run_modifiers.graze_gain_multiplier
	unstable_radius_scale = 1.0
	unstable_score_scale = 1.0
	death_wall_fast_retreat_bonus = 0.0
	hit_flash_time = 0.0
	near_death_grace_timer = 0.0
	rescue_flash_time = 0.0
	rescue_slowmo_timer = 0.0
	coin_collect_pitch_steps = 0
	coin_collect_pitch_timer = 0.0
	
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
	tutorial_active = false
	game_over = false
	paused = false
	evolution_pending = false
	if hud != null:
		hud.show_preparation_ui()
	queue_redraw()

func _progression():
	return get_node_or_null("/root/Progression")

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
	_reset_run(true)

func _on_summary_restart_requested() -> void:
	_reset_run(false)

func _on_summary_meta_requested() -> void:
	_reset_run(false)
	_open_preparation()

func _is_preparation_start_click(mouse_position: Vector2) -> bool:
	if hud == null or hud.preparation_screen == null:
		return false
	var start_button := hud.preparation_screen.get_node_or_null("Panel/Margin/Root/Footer/StartButton") as Button
	if start_button == null or not start_button.visible or start_button.disabled:
		return false
	return start_button.get_global_rect().has_point(mouse_position)

func _is_summary_restart_click(mouse_position: Vector2) -> bool:
	var button := _summary_button("Panel/Margin/Root/Buttons/RestartButton")
	return button != null and button.visible and not button.disabled and button.get_global_rect().has_point(mouse_position)

func _is_summary_meta_click(mouse_position: Vector2) -> bool:
	var button := _summary_button("Panel/Margin/Root/Buttons/MetaButton")
	return button != null and button.visible and not button.disabled and button.get_global_rect().has_point(mouse_position)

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
		player.update_movement(delta, _play_rect())

func _get_speed_mode() -> int:
	if time_controller != null:
		return time_controller.get_speed_mode()
	return SpeedMode.NORMAL

func _get_world_scale() -> float:
	if time_controller != null:
		return time_controller.get_world_scale()
	return 1.0

func _get_timer_rate() -> float:
	if time_controller != null:
		return time_controller.get_timer_rate()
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

func _get_skill_death_wall_speed_multiplier() -> float:
	var max_val := skill_death_wall_speed_max_multiplier
	var level := float(skill_difficulty_level)
	return 1.0 + (max_val - 1.0) * (level / (level + 3.0))

func _get_skill_timer_rate_multiplier() -> float:
	if time_controller != null:
		return time_controller.get_skill_timer_rate_multiplier(skill_difficulty_level)
	return 1.0

func _can_boost_absorb_time_shards() -> bool:
	return boost_catapult_time > 0.0

func _get_time_shard_bonus_seconds() -> float:
	var reduced_bonus := time_shard_bonus_seconds - float(skill_difficulty_level) * time_shard_bonus_reduction_per_skill
	return maxf(time_shard_min_bonus_seconds, reduced_bonus)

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



func _update_fx(delta: float) -> void:
	coin_collect_pitch_timer = maxf(coin_collect_pitch_timer - delta, 0.0)
	if coin_collect_pitch_timer <= 0.0:
		coin_collect_pitch_steps = 0

	for p in particles:
		p["life"] = float(p["life"]) - delta
		p["pos"] = Vector2(p["pos"]) + Vector2(p["vel"]) * delta
	particles = particles.filter(func(p: Dictionary) -> bool: return float(p["life"]) > 0.0)

	if shockwave_active:
		shockwave_radius += 2400.0 * delta
		if shockwave_radius >= 1200.0:
			shockwave_active = false

	if pattern_announcement_timer > 0.0:
		pattern_announcement_timer -= delta
		hud.update_pattern_label(current_formation_name, minf(pattern_announcement_timer, 1.0))
	else:
		hud.update_pattern_label("", 0.0)

func _get_fast_graze_coin_amount() -> int:
	var ratio := clampf(float(combo_stacks) / maxf(1.0, float(max_combo_stacks)), 0.0, 1.0)
	var base_amount := rng.randi_range(fast_graze_coin_min, fast_graze_coin_max)
	return base_amount + int(round(float(max_combo_coin_bonus) * ratio))

func _update_entities(delta: float, scroll_speed: float, normal_scroll_speed: float) -> void:
	var is_slow_mode := active_mode == SpeedMode.SLOW
	var can_absorb_time_shards := is_slow_mode or _can_boost_absorb_time_shards()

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
		if entity.position.x <= _play_rect().position.x - 180.0 or (entity is Coin and (entity as Coin).expired()):
			entity.queue_free()
			continue

		# Handle scoring for passed hazards
		if entity is Hazard and not entity.passed:
			var hazard := entity as Hazard
			var entity_half_width := hazard.size.x * 0.5
			if hazard.position.x + entity_half_width < player_position.x:
				hazard.passed = true
				_score_hazard_pass(hazard)

func _score_hazard_pass(entity: Hazard) -> void:
	var pos := entity.position
	var size := entity.size
	var vertical_gap := absf(pos.y - player_position.y) - (size.y + _player_size().y) * 0.5
	if not entity.hit:
		time_left = minf(time_left + perfect_column_time_bonus, max_time_seconds)
	if vertical_gap < near_miss_gap:
		if reward_manager != null:
			reward_manager.register_near_miss(active_mode == SpeedMode.FAST)
		if active_mode == SpeedMode.FAST:
			time_left = minf(time_left + near_miss_fast_time_bonus, max_time_seconds)

func _collect_entity(entity: Node2D) -> void:
	if entity is TimeShard:
		var shard_bonus := _get_time_shard_bonus_seconds()
		time_left = minf(time_left + shard_bonus, max_time_seconds)
		if reward_manager != null:
			reward_manager.register_time_shard_collected(time_throttle)
		_add_floaty_text("+%.1fs" % shard_bonus, entity.position, Color(0.25, 0.95, 1.0))
		if collect_sound != null:
			collect_sound.pitch_scale = 1.0
		_play_sound(collect_sound)
		_pulse(0.08, 2.0)
		
		# Spawn cyan collection particles
		if PARTICLES_COLLECT_SCENE != null:
			var p = PARTICLES_COLLECT_SCENE.instantiate() as CPUParticles2D
			p.position = entity.position
			add_child(p)
	elif entity is BoostGate:
		time_left = minf(time_left + 1.8, max_time_seconds)
		if reward_manager != null:
			reward_manager.register_boost_gate_collected(time_throttle)
		boost_catapult_time = 0.7
		boost_catapult_velocity = 950.0
		_add_floaty_text("BOOST!", entity.position, Color(1.0, 0.72, 0.18))
		if collect_sound != null:
			collect_sound.pitch_scale = 1.0
		_play_sound(collect_sound)
		_pulse(0.15, 6.0)
		
		# Spawn orange explosion particles
		if PARTICLES_EXPLOSION_SCENE != null:
			var p = PARTICLES_EXPLOSION_SCENE.instantiate() as CPUParticles2D
			p.position = entity.position
			p.color = Color(1.0, 0.72, 0.18)
			add_child(p)
	elif entity is Coin:
		var coin := entity as Coin
		var collected_value := maxi(0, coin.value)
		if reward_manager != null:
			reward_manager.register_coin_collected(collected_value, time_throttle)
		earned_currency_this_run = run_coins_collected
		_add_floaty_text("+%d" % collected_value, entity.position, coin_text_color)
		if collect_sound != null:
			coin_collect_pitch_steps += 1
			coin_collect_pitch_timer = 0.35
			collect_sound.pitch_scale = minf(coin_collect_pitch_max, coin_collect_pitch_base + float(coin_collect_pitch_steps) * coin_collect_pitch_step)
		_play_sound(collect_sound)
		if PARTICLES_COLLECT_SCENE != null:
			var p_coin = PARTICLES_COLLECT_SCENE.instantiate() as CPUParticles2D
			p_coin.position = entity.position
			add_child(p_coin)


func _hit_hazard(hitbox: HitboxComponent = null) -> void:
	if god_mode:
		return
	if near_death_grace_timer > 0.0:
		return

	lives -= 1
	
	# Apply visual juice hit-flash shader to player
	if player != null:
		player.flash(0.3 if lives <= 0 else 0.25)

	# Apply screen shake and hit stop via EffectsManager
	if EffectsManager != null:
		if lives <= 0:
			EffectsManager.shake(0.5, 20.0)
			EffectsManager.hit_stop(0.18)
		else:
			EffectsManager.shake(0.35, 12.0)
			EffectsManager.hit_stop(0.12)

	# Spawn explosion particles at player position
	if PARTICLES_EXPLOSION_SCENE != null:
		var p = PARTICLES_EXPLOSION_SCENE.instantiate() as CPUParticles2D
		p.position = player_position
		p.color = Color(1.0, 0.25, 0.2)
		add_child(p)

	if lives <= 0:
		lives = 0
		near_death_grace_timer = 3.0
		_add_floaty_text("濒死挣扎!", player_position, Color(1.0, 0.2, 0.2))
		_play_sound(hit_sound)
		_pulse(0.5, 30.0)
		hit_flash_time = 0.3
	else:
		if reward_manager != null:
			reward_manager.register_hazard_hit()
		invulnerable_time = 0.9
		hit_flash_time = 0.25
		_play_sound(hit_sound)
		_pulse(0.48, 28.0)


func _trigger_graze(entity: Hazard, at_position: Vector2) -> void:
	if near_death_grace_timer > 0.0:
		near_death_grace_timer = 0.0
		lives = 1
		_add_floaty_text("极限生还!", player_position, Color(0.2, 1.0, 0.4))
		invulnerable_time = 1.2
		rescue_flash_time = 0.45
		rescue_slowmo_timer = 0.6

	var is_slow := active_mode == SpeedMode.SLOW
	var base_gain := 0.0
	match active_mode:
		SpeedMode.SLOW:
			base_gain = 8.0
		SpeedMode.NORMAL:
			base_gain = 16.0
		SpeedMode.FAST:
			base_gain = 24.0
	var gain := base_gain * graze_gain_scale
	if gain > 0.0:
		energy = minf(max_energy, energy + gain)

	if reward_manager != null:
		reward_manager.register_graze(is_slow, active_mode == SpeedMode.FAST)

	if active_mode == SpeedMode.FAST:
		if spawn_director != null:
			spawn_director.spawn_coin_burst_deferred(at_position, _get_fast_graze_coin_amount(), _get_coin_value_multiplier(), 1.15, coin_burst_magnet_delay)
		_pulse(0.12, 4.5)

	var text := "充能 +%d" % int(gain) if gain > 0.0 else "擦边得分"
	_add_floaty_text(text, at_position, Color(0.2, 1.0, 0.4) if is_slow else Color(1.0, 0.78, 0.25))

	var subtype: String = entity.subtype
	if subtype == "unstable" and active_mode == SpeedMode.FAST:
		entity.hit = true
		_trigger_unstable_explosion(at_position)
		entity.queue_free()

	# Trigger camera micro-shake
	if EffectsManager != null:
		EffectsManager.shake(0.12, 4.0)

	# Spawn CPUParticles2D graze sparks
	if PARTICLES_GRAZE_SCENE != null:
		var gp = PARTICLES_GRAZE_SCENE.instantiate() as CPUParticles2D
		gp.position = at_position
		gp.amount = 12 if is_slow else 8
		add_child(gp)

	# Flash hazard visual when grazed as visual feedback
	if entity != null and entity.has_method("flash"):
		entity.flash(0.15)

	if collect_sound != null:
		collect_sound.pitch_scale = 1.8 if is_slow else 1.5
		_play_sound(collect_sound)


func _trigger_unstable_explosion(center: Vector2) -> void:
	var radius := unstable_explosion_radius * unstable_radius_scale
	if reward_manager != null:
		reward_manager.register_unstable_explosion(time_throttle)
		if unstable_score_scale != 1.0:
			var base_reward := unstable_explosion_score
			reward_manager.score += base_reward * (unstable_score_scale - 1.0) * reward_manager.get_total_score_multiplier(time_throttle)
		reward_manager.add_combo(3)
		
	_add_floaty_text("CHAIN!", center, Color(1.0, 0.55, 0.95))
	_pulse(0.22, 14.0)
	
	if EffectsManager != null:
		EffectsManager.shake(0.4, 15.0)
		EffectsManager.hit_stop(0.08)

	# Spawn a big pink/purple explosion at center
	if PARTICLES_EXPLOSION_SCENE != null:
		var p_center = PARTICLES_EXPLOSION_SCENE.instantiate() as CPUParticles2D
		p_center.position = center
		p_center.color = Color(1.0, 0.35, 0.8)
		p_center.amount = 30
		p_center.scale_amount_max = 12.0
		add_child(p_center)

	shockwave_active = true
	shockwave_radius = 0.0
	shockwave_center = center

	for entity in entities:
		if entity is Hazard and not entity.hit:
			var pos: Vector2 = entity.position
			if pos.distance_to(center) <= radius:
				entity.queue_free()
				if spawn_director != null:
					spawn_director.spawn_time_shard_at_deferred(pos, 0.18, true, false)
					spawn_director.spawn_coin_burst_deferred(pos, unstable_kill_coin_amount, _get_coin_value_multiplier())
				
				# Spawn smaller pink explosion particles at destroyed hazard position
				if PARTICLES_EXPLOSION_SCENE != null:
					var p = PARTICLES_EXPLOSION_SCENE.instantiate() as CPUParticles2D
					p.position = pos
					p.color = Color(1.0, 0.45, 0.9)
					p.amount = 12
					add_child(p)


func _trigger_time_burst() -> void:
	if near_death_grace_timer > 0.0:
		near_death_grace_timer = 0.0
		lives = 1
		_add_floaty_text("时空复苏!", player_position, Color(0.2, 1.0, 0.4))
		invulnerable_time = 1.5
		rescue_flash_time = 0.45
		rescue_slowmo_timer = 0.6

	energy = 0.0
	lives = max_lives
	if hit_sound != null:
		hit_sound.pitch_scale = 0.55
		_play_sound(hit_sound)
	_pulse(0.75, 22.0)
	
	if EffectsManager != null:
		EffectsManager.shake(0.6, 25.0)
		EffectsManager.hit_stop(0.15)

	# Spawn a big cyan explosion at player position
	if PARTICLES_EXPLOSION_SCENE != null:
		var p_player = PARTICLES_EXPLOSION_SCENE.instantiate() as CPUParticles2D
		p_player.position = player_position
		p_player.color = Color(0.25, 0.95, 1.0)
		p_player.amount = 40
		p_player.scale_amount_max = 14.0
		add_child(p_player)

	shockwave_active = true
	shockwave_radius = 0.0
	shockwave_center = player_position
	_add_floaty_text("TIME BURST!", player_position, Color(0.25, 0.95, 1.0))
	_add_floaty_text("♥♥♥ 生命恢复", player_position + Vector2(0.0, -38.0), Color(1.0, 0.35, 0.35))

	var play := _play_rect()
	for entity in entities:
		var pos: Vector2 = entity.position
		if pos.x > play.position.x - 50.0:
			if entity is Hazard:
				entity.queue_free()
				if spawn_director != null:
					spawn_director.spawn_time_shard_at(pos, 0.15, true, true)
				
				# Spawn cyan explosion at destroyed hazard position
				if PARTICLES_EXPLOSION_SCENE != null:
					var p_haz = PARTICLES_EXPLOSION_SCENE.instantiate() as CPUParticles2D
					p_haz.position = pos
					p_haz.color = Color(0.25, 0.95, 1.0)
					p_haz.amount = 15
					add_child(p_haz)
			elif entity is TimeShard and not entity.hit:
				entity.magnetized = true
				entity.ultimate_shard = true


func _check_evolution() -> void:
	if evolution_pending:
		return
	if evolution_stage >= evolution_max_stages:
		return
	if available_equipment.is_empty():
		return
	if score < next_evolution_score:
		return

	evolution_pending = true
	evolution_choices = _roll_evolution_choices()
	_pulse(0.28, 9.0)

func _roll_evolution_choices() -> Array:
	var pool := available_equipment.duplicate()
	pool.shuffle()
	var count := mini(3, pool.size())
	var choices: Array = []
	for i in range(count):
		var item: Dictionary = pool[i]
		var display_item := item.duplicate()
		display_item["name"] = "%d %s" % [i + 1, String(item["name"])]
		choices.append(display_item)
	return choices

func _apply_equipment_choice(index: int) -> void:
	var chosen: Dictionary = evolution_choices[index]
	var choice_id := String(chosen["id"])
	match choice_id:
		"engine":
			fast_score_multiplier += 0.45
			death_wall_fast_retreat_bonus += 34.0
		"phase":
			graze_gain_scale += 0.28
			near_miss_gap += 4.0
			slow_player_speed_scale = minf(0.9, slow_player_speed_scale + 0.04)
		"capacitor":
			time_shard_bonus_seconds += 0.9
			max_energy += 20.0
		"brake":
			brake_forward_drift_speed = maxf(120.0, brake_forward_drift_speed - 45.0)
			slow_timer_rate = maxf(1.25, slow_timer_rate - 0.18)
		"chain":
			unstable_radius_scale += 0.24
			unstable_score_scale += 0.35
		"armor":
			fast_overdrive_grace += 0.45
			collision_penalty_seconds = maxf(5.0, collision_penalty_seconds - 1.5)
		"collector":
			time_shard_magnet_range += 45
			slow_player_speed_scale = minf(0.92, slow_player_speed_scale + 0.05)

	for i in range(available_equipment.size() - 1, -1, -1):
		if String(available_equipment[i]["id"]) == choice_id:
			available_equipment.remove_at(i)
			break

	var chosen_name := String(chosen["name"])
	evolution_stage += 1
	skill_difficulty_level = evolution_stage
	next_evolution_score += evolution_score_step
	evolution_pending = false
	selected_equipment.append(choice_id)
	var enemy_speed_percent := int(round((_get_skill_enemy_speed_multiplier() - 1.0) * 100.0))
	var wall_speed_percent := int(round((_get_skill_death_wall_speed_multiplier() - 1.0) * 100.0))
	var timer_rate_percent := int(round((_get_skill_timer_rate_multiplier() - 1.0) * 100.0))
	_add_floaty_text(chosen_name, player_position, Color(1.0, 0.86, 0.55))
	_add_floaty_text("威胁升级：敌速 +%d%% / 墙速 +%d%% / 计时 +%d%%" % [enemy_speed_percent, wall_speed_percent, timer_rate_percent], player_position + Vector2(0.0, 28.0), Color(1.0, 0.34, 0.22))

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
	var score_multiplier := _get_total_score_multiplier()
	
	hud.update_time(time_left)
	hud.update_score(score, best_score)
	hud.update_coins(run_coins_collected)
	hud.update_mode(active_mode, time_throttle, timer_rate, overdrive_pressure, _get_score_multiplier())
	hud.update_combo(combo_stacks, max_combo_stacks, combo_timer, combo_window_seconds, _get_combo_multiplier(), get_process_delta_time(), fever_active)
	hud.update_hearts(lives, max_lives)
	hud.update_energy(energy, max_energy)
	hud.update_near_death(near_death_grace_timer)

	if preparation_active:
		hud.show_preparation_ui()
	elif tutorial_active:
		hud.show_tutorial_ui()
	elif evolution_pending:
		hud.show_evolution_ui(evolution_choices)
	elif game_over:
		var progression = _progression()
		var total_currency := int(progression.currency) if progression != null else 0
		hud.show_run_summary_ui(score, best_score, earned_currency_this_run, total_currency)
	elif paused:
		hud.show_paused_ui()
	else:
		hud.clear_overlay()

func _draw_background() -> void:
	var size := get_viewport_rect().size
	if background_texture != null:
		draw_texture_rect(background_texture, Rect2(Vector2.ZERO, size), true, Color(0.7, 0.75, 0.95, 1.0))
	else:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.022, 0.028, 0.043))

	var play := _play_rect()
	draw_rect(Rect2(0.0, play.position.y - 34.0, size.x, play.size.y + 68.0), Color(0.04, 0.048, 0.065))

	var speed_offset := fmod(survival_time * _get_world_scale() * 120.0, 180.0)
	for i in range(10):
		var x := size.x - fmod(speed_offset + float(i) * 180.0, size.x + 260.0)
		draw_line(Vector2(x, play.position.y - 22.0), Vector2(x - 90.0, play.position.y - 22.0), Color(0.18, 0.28, 0.38, 0.3), 2.0)
		draw_line(Vector2(x + 40.0, play.end.y + 22.0), Vector2(x - 50.0, play.end.y + 22.0), Color(0.18, 0.28, 0.38, 0.3), 2.0)

	for i in range(7):
		var y := lerpf(play.position.y, play.end.y, float(i) / 6.0)
		draw_line(Vector2(play.position.x, y), Vector2(play.end.x, y), Color(0.16, 0.2, 0.26, 0.32), 1.0)

func _draw_time_overlay() -> void:
	var size := get_viewport_rect().size
	if fever_active:
		draw_rect(Rect2(Vector2.ZERO, size), Color(fever_text_color.r, fever_text_color.g, fever_text_color.b, fever_overlay_alpha))
		var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 55.0)
		var border_alpha := 0.45 + 0.25 * pulse
		draw_rect(Rect2(Vector2.ZERO, size), Color(fever_text_color.r, fever_text_color.g, fever_text_color.b, border_alpha), false, 8.0)
		for i in range(fever_speed_line_count):
			var y := fmod(float(i) * 42.0 + survival_time * 980.0, size.y + 160.0) - 80.0
			var x_offset := fmod(float(i) * 97.0 + survival_time * 680.0, size.x + 260.0)
			draw_line(
				Vector2(size.x - x_offset + 180.0, y),
				Vector2(size.x - x_offset - 170.0, y + 34.0),
				Color(fever_text_color.r, fever_text_color.g, fever_text_color.b, fever_speed_line_alpha),
				3.0
			)
	if time_throttle > 0.02:
		var a := 0.12 * time_throttle
		draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 0.42, 0.08, a))
		for i in range(12):
			var y := fmod(float(i) * 70.0 + survival_time * 360.0 * time_throttle, size.y + 120.0) - 60.0
			draw_line(Vector2(size.x, y), Vector2(0.0, y + 80.0), Color(1.0, 0.66, 0.2, 0.18 * time_throttle), 2.0)
	elif time_throttle < -0.02:
		var slow := -time_throttle
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.42, 1.0, 0.13 * slow))
		var play := _play_rect()
		for i in range(4):
			var inset := float(i) * 8.0
			draw_rect(play.grow(inset), Color(0.28, 0.75, 1.0, 0.08 * slow), false, 1.0)

func _draw_play_area() -> void:
	var play := _play_rect()
	draw_rect(play, Color(0.08, 0.095, 0.12, 0.82))
	draw_rect(Rect2(play.position, Vector2(play.size.x, 3.0)), Color(0.28, 0.38, 0.48, 0.75))
	draw_rect(Rect2(Vector2(play.position.x, play.end.y - 3.0), Vector2(play.size.x, 3.0)), Color(0.28, 0.38, 0.48, 0.75))

func _draw_formation_preview() -> void:
	if pending_ships.is_empty():
		return
	var play := _play_rect()
	var min_y := play.end.y
	var max_y := play.position.y
	for ship in pending_ships:
		var sy := _slot_y(int(ship["slot"]))
		min_y = minf(min_y, sy)
		max_y = maxf(max_y, sy)
	var x := play.end.x - 5.0
	var col := Color(1.0, 0.7, 0.25, 0.35)
	draw_line(Vector2(x, min_y - 18.0), Vector2(x, max_y + 18.0), col, 3.0)
	draw_line(Vector2(x - 5.0, min_y - 18.0), Vector2(x + 2.0, min_y - 18.0), col, 2.0)
	draw_line(Vector2(x - 5.0, max_y + 18.0), Vector2(x + 2.0, max_y + 18.0), col, 2.0)

func _draw_death_wall() -> void:
	var play := _play_rect()
	if death_wall_x <= play.position.x - death_wall_start_offset + 2.0:
		return
	var pulse := sin(Time.get_ticks_msec() / 150.0)
	draw_rect(Rect2(play.position.x, play.position.y, death_wall_x - play.position.x, play.size.y), Color(1.0, 0.15, 0.15, 0.14 + 0.04 * pulse))
	draw_line(Vector2(death_wall_x, play.position.y), Vector2(death_wall_x, play.end.y), Color(1.0, 0.2, 0.2, 0.8), 5.0)
	draw_line(Vector2(death_wall_x - 3.0, play.position.y), Vector2(death_wall_x - 3.0, play.end.y), Color(1.0, 0.4, 0.4, 0.35), 2.0)
	if death_wall_contact_time > 0.0:
		var pressure := clampf(death_wall_contact_time / death_wall_contact_grace, 0.0, 1.0)
		var warning_y := player_position.y - 42.0
		draw_rect(Rect2(player_position.x - 34.0, warning_y, 68.0 * pressure, 5.0), Color(1.0, 0.18, 0.12, 0.9))
		draw_rect(Rect2(player_position.x - 34.0, warning_y, 68.0, 5.0), Color(1.0, 0.55, 0.42, 0.45), false, 1.0)
	if player_position.x - death_wall_x < 180.0:
		draw_string(default_font, Vector2(death_wall_x + 12.0, play.get_center().y), "时间崩塌", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1.0, 0.25, 0.25, 0.9))

func _draw_particles() -> void:
	for p in particles:
		var alpha := clampf(float(p["life"]) / float(p["max_life"]), 0.0, 1.0)
		var base_color: Color = p["color"]
		var c := Color(base_color.r, base_color.g, base_color.b, base_color.a * alpha)
		draw_circle(Vector2(p["pos"]), 3.0, c)

func _draw_shockwave() -> void:
	if not shockwave_active:
		return
	var pulse_color := Color(0.25, 0.95, 1.0, 0.8 * (1.0 - shockwave_radius / 1200.0))
	draw_arc(shockwave_center, shockwave_radius, 0.0, TAU, 64, pulse_color, 4.0)
	draw_arc(shockwave_center, maxf(0.0, shockwave_radius - 20.0), 0.0, TAU, 64, Color(pulse_color.r, pulse_color.g, pulse_color.b, pulse_color.a * 0.4), 2.0)

func _play_rect() -> Rect2:
	var size := get_viewport_rect().size
	return Rect2(
		play_area_margin_left,
		play_area_top,
		size.x - play_area_margin_left - play_area_margin_right,
		size.y - play_area_top - play_area_bottom_margin
	)

func _slot_y(slot: int) -> float:
	var play := _play_rect()
	var t := (float(slot) + 0.5) / float(VERTICAL_SLOTS)
	return lerpf(play.position.y, play.end.y, t)

func _player_size() -> Vector2:
	return player.get_size() if player != null else Vector2.ZERO

func _player_rect() -> Rect2:
	return player.get_rect() if player != null else Rect2()

func _add_floaty_text(p_text: String, p_pos: Vector2, p_color: Color) -> void:
	if hud != null and FLOATY_TEXT_SCENE != null:
		var ft = FLOATY_TEXT_SCENE.instantiate() as FloatyText
		hud.add_child(ft)
		ft.setup(p_text, p_color, p_pos)

func _spawn_particle(p_pos: Vector2, p_vel: Vector2, p_color: Color, p_life: float) -> void:
	particles.append({
		"pos": p_pos,
		"vel": p_vel,
		"color": p_color,
		"life": p_life,
		"max_life": p_life,
	})

func _pulse(duration: float, strength: float) -> void:
	shake_time = maxf(shake_time, duration)
	shake_strength = maxf(shake_strength, strength)

func _update_screen_shake(delta: float) -> void:
	var base_shake := 0.0
	if shake_time > 0.0:
		shake_time -= delta
		base_shake = shake_strength * clampf(shake_time / 0.16, 0.0, 1.0)

	var overdrive_shake := 0.0
	if not fever_active and fast_overdrive_time > fast_overdrive_grace:
		var overdrive_pressure := clampf((fast_overdrive_time - fast_overdrive_grace) / 2.0, 0.0, 1.0)
		overdrive_shake = overdrive_pressure * 6.8
	elif fever_active:
		overdrive_shake = 4.0

	var total_shake := base_shake + overdrive_shake
	# Feed main's shake into EffectsManager so both sources combine correctly
	if EffectsManager != null:
		EffectsManager.extra_shake_amplitude = total_shake
	elif total_shake > 0.0:
		position = Vector2(rng.randf_range(-total_shake, total_shake), rng.randf_range(-total_shake, total_shake))
	else:
		position = Vector2.ZERO

func _play_sound(sound_player: AudioStreamPlayer) -> void:
	if sound_player == null or sound_player.stream == null:
		return
	sound_player.stop()
	sound_player.play()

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
	var entity = hitbox.owner_entity
	if entity != null and "hit" in entity and not entity.hit:
		entity.hit = true
		if "passed" in entity:
			entity.passed = true
		_hit_hazard(hitbox)
		entity.queue_free()

func _on_player_grazed(hitbox: HitboxComponent) -> void:
	var entity = hitbox.owner_entity
	if entity != null and "grazed" in entity and not entity.grazed:
		entity.grazed = true
		_trigger_graze(entity, entity.position)

func _on_collectible_collected(entity: Node2D) -> void:
	if entity is TimeShard:
		var is_slow_mode := active_mode == SpeedMode.SLOW
		var can_absorb_time_shards := is_slow_mode or _can_boost_absorb_time_shards()
		if not can_absorb_time_shards and not entity.ultimate_shard:
			if not entity.locked_hint:
				entity.locked_hint = true
				_add_floaty_text("减速吸收", entity.position, Color(0.45, 0.78, 1.0))
			return
	
	if entity != null and "hit" in entity and not entity.hit:
		entity.hit = true
		if "passed" in entity:
			entity.passed = true
		_collect_entity(entity)
		entity.queue_free()

func _toggle_cheat_console() -> void:
	if cheat_console == null:
		var cheat_script := preload("res://scripts/ui/cheat_console.gd")
		cheat_console = cheat_script.new()
		cheat_console.main_ref = self
		add_child(cheat_console)
	else:
		cheat_console.visible = not cheat_console.visible
