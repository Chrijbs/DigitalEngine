class_name SpawnDirector
extends Node

signal entity_spawned(entity: Node2D)
signal pattern_announced(pattern_name: String, duration: float)
signal particle_spawned(pos: Vector2, vel: Vector2, color: Color, life: float)

const VERTICAL_SLOTS := 6
const HAZARD := &"hazard"
const TIME_SHARD := &"time_shard"
const BOOST_GATE := &"boost_gate"
const COIN := &"coin"
const METEOR := &"meteor"
const BACK_TRACKER := &"back_tracker"
const LASER_SWEEP := &"laser_sweep"
const MIRROR_ENEMY := &"mirror_enemy"

# Entity scenes (exported for artist replaceability — catalog-driven)
@export var enemy_catalog: EnemyCatalog = preload("res://data/enemy_catalog.tres")

# Non-enemy entity scenes
@export var time_shard_scene: PackedScene = preload("res://scenes/entities/time_shard.tscn")
@export var boost_gate_scene: PackedScene = preload("res://scenes/entities/boost_gate.tscn")
@export var coin_scene: PackedScene = preload("res://scenes/entities/coin.tscn")

@export var config: SpawnConfig
@export var coin_config: CoinConfig
@export var fever_config: FeverConfig
@export var reward_manager: RewardManager
@export var run_buff_manager: RunBuffManager

var rng := RandomNumberGenerator.new()
var formations: Array = []
var pending_ships: Array = []

var current_formation_name := ""
var formation_cooldown := 1.5
var time_shard_spawn_timer := 3.4
var coin_pattern_timer := 4.0
var fever_coin_pattern_timer := 0.0
var backlash_spawn_multiplier := 1.0
var global_spawn_rate_multiplier := 1.0
var tutorial_mode := false
var tutorial_stage := 0

func _ready() -> void:
	rng.randomize()
	_init_formations()
	if reward_manager != null:
		reward_manager.time_backlash_entered.connect(_on_backlash_entered)
		reward_manager.time_backlash_ended.connect(_on_backlash_ended)

func reset(show_tutorial: bool) -> void:
	tutorial_mode = show_tutorial
	tutorial_stage = 0
	pending_ships.clear()
	current_formation_name = ""
	formation_cooldown = 1.5
	time_shard_spawn_timer = 3.4
	fever_coin_pattern_timer = 0.0
	backlash_spawn_multiplier = 1.0
	
	var min_spawn := 4.6
	var max_spawn := 7.2
	if coin_config != null:
		min_spawn = coin_config.coin_pattern_spawn_min
		max_spawn = coin_config.coin_pattern_spawn_max
	coin_pattern_timer = rng.randf_range(min_spawn, max_spawn)
	
	_select_next_formation(0.0, 0)

func end_tutorial_mode() -> void:
	tutorial_mode = false
	tutorial_stage = 0
	pending_ships.clear()
	current_formation_name = ""
	formation_cooldown = 0.8

func set_tutorial_stage(stage: int) -> void:
	if tutorial_stage == stage:
		return
	tutorial_stage = stage
	pending_ships.clear()
	current_formation_name = ""
	formation_cooldown = 0.35

func clear_queues() -> void:
	pending_ships.clear()
	current_formation_name = ""

func update(
	delta: float,
	survival_time: float,
	skill_difficulty_level: int,
	play_rect: Rect2,
	fever_active: bool,
	coin_value_multiplier: float
) -> void:
	# Update formation spawner
	for i in range(pending_ships.size() - 1, -1, -1):
		pending_ships[i]["delay"] = float(pending_ships[i]["delay"]) - delta
		if float(pending_ships[i]["delay"]) <= 0.0:
			_spawn_formation_ship(pending_ships[i], play_rect)
			pending_ships.remove_at(i)

	if pending_ships.is_empty():
		formation_cooldown -= delta * backlash_spawn_multiplier * global_spawn_rate_multiplier
		if formation_cooldown <= 0.0:
			_select_next_formation(survival_time, skill_difficulty_level, fever_active)

	# Update time shard spawner — suppressed during Backlash
	if not tutorial_mode and backlash_spawn_multiplier == 1.0:
		time_shard_spawn_timer -= delta
		if time_shard_spawn_timer <= 0.0:
			_spawn_time_shard(play_rect)
			var shard_min := 3.2
			var shard_max := 4.8
			if config != null:
				shard_min = config.time_shard_spawn_min
				shard_max = config.time_shard_spawn_max
			time_shard_spawn_timer = rng.randf_range(shard_min, shard_max)

	# Update coin pattern spawner
	var coin_pattern_min_time := 3.0
	if coin_config != null:
		coin_pattern_min_time = coin_config.coin_pattern_min_time
	
	if not tutorial_mode and survival_time >= coin_pattern_min_time and backlash_spawn_multiplier == 1.0:
		coin_pattern_timer -= delta
		if coin_pattern_timer <= 0.0:
			_spawn_coin_pattern(play_rect, coin_value_multiplier)
			var spawn_min := 4.6
			var spawn_max := 7.2
			if coin_config != null:
				spawn_min = coin_config.coin_pattern_spawn_min
				spawn_max = coin_config.coin_pattern_spawn_max
			coin_pattern_timer = rng.randf_range(spawn_min, spawn_max)

	# Update fever coin pattern spawner
	if not tutorial_mode and fever_active and backlash_spawn_multiplier == 1.0:
		fever_coin_pattern_timer -= delta
		if fever_coin_pattern_timer <= 0.0:
			var fever_pattern_amount := 8
			var fever_interval := 1.15
			if fever_config != null:
				fever_pattern_amount = fever_config.fever_coin_pattern_amount
				fever_interval = fever_config.fever_coin_pattern_interval
			_spawn_coin_ribbon(play_rect, coin_value_multiplier, fever_pattern_amount, true, survival_time)
			fever_coin_pattern_timer = fever_interval

func _select_next_formation(survival_time: float, skill_difficulty_level: int, fever_active: bool = false) -> void:
	if formations.is_empty():
		_init_formations()

	var source_formations: Array = _tutorial_formations() if tutorial_mode else formations
	if tutorial_mode:
		var stage_formations := source_formations.filter(func(f: Dictionary) -> bool:
			return int(f.get("stage", 0)) == tutorial_stage
		)
		if not stage_formations.is_empty():
			source_formations = stage_formations
	var eligible: Array = source_formations.filter(func(f: Dictionary) -> bool:
		return survival_time >= float(f.get("min_time", 0.0))
	)
	if eligible.is_empty():
		eligible = [source_formations[0]]

	var possible: Array = eligible.filter(func(f: Dictionary) -> bool:
		return String(f["name"]) != current_formation_name
	)
	if possible.is_empty():
		possible = eligible

	# If in Fever mode, filter out formations containing boost_gate or time_shard to focus on hazards
	if fever_active:
		var hazard_only_formations = possible.filter(func(f: Dictionary) -> bool:
			for ship in f.get("ships", []):
				var kind = String(ship.get("kind", "hazard"))
				if kind == "boost_gate" or kind == "time_shard":
					return false
			return true
		)
		if not hazard_only_formations.is_empty():
			possible = hazard_only_formations

	var chosen: Dictionary = possible[rng.randi() % possible.size()]
	current_formation_name = String(chosen["name"])
	pending_ships.clear()
	var delay_offsets: Dictionary = {}
	for ship in Array(chosen["ships"]):
		var delay: float = float(ship.get("delay", 0.0))
		var delay_key: String = "%.2f" % delay
		if not delay_offsets.has(delay_key):
			delay_offsets[delay_key] = 28.0
		pending_ships.append({
			"kind": String(ship.get("kind", "hazard")),
			"subtype": String(ship.get("subtype", "grunt")),
			"slot": int(ship["slot"]),
			"delay": delay,
			"spawn_offset": float(delay_offsets[delay_key]),
		})

	var spawn_gap_min := 2.15
	var spawn_gap_max := 3.25
	var gap_diff_reduction := 0.009
	var min_cooldown := 0.95
	var skill_gap_reduction_rate := 0.3
	if config != null:
		spawn_gap_min = config.formation_spawn_gap_min
		spawn_gap_max = config.formation_spawn_gap_max
		gap_diff_reduction = config.formation_gap_difficulty_reduction
		min_cooldown = config.formation_min_cooldown
		skill_gap_reduction_rate = config.skill_formation_gap_reduction_per_pick

	var base_gap := rng.randf_range(spawn_gap_min, spawn_gap_max)
	var difficulty_reduction := minf(0.7, survival_time * gap_diff_reduction)
	var skill_gap_reduction := float(skill_difficulty_level) * skill_gap_reduction_rate
	formation_cooldown = maxf(min_cooldown, base_gap - difficulty_reduction - skill_gap_reduction)
	if tutorial_mode:
		formation_cooldown = maxf(1.35, formation_cooldown + 0.25)
	
	if fever_active:
		# Speed up spawning by reducing the cooldown by 40% (1.67x spawn rate)
		formation_cooldown = maxf(0.5, formation_cooldown * 0.6)
	
	pattern_announced.emit(current_formation_name, 2.2)

func _spawn_formation_ship(ship_data: Dictionary, play_rect: Rect2) -> void:
	var spawn_kind: StringName = StringName(String(ship_data.get("kind", "hazard")))
	if spawn_kind == TIME_SHARD or spawn_kind == BOOST_GATE:
		_spawn_formation_pickup(ship_data, spawn_kind, play_rect)
		return
	if spawn_kind == METEOR or spawn_kind == BACK_TRACKER or spawn_kind == LASER_SWEEP or spawn_kind == MIRROR_ENEMY:
		_spawn_special_attack(ship_data, spawn_kind, play_rect)
		return

	var subtype: String = String(ship_data.get("subtype", "grunt"))
	var slot: int = int(ship_data["slot"])
	
	var lane_jitter := 0.0
	var col_jitter := 0.0
	if config != null:
		lane_jitter = config.formation_lane_jitter
		col_jitter = config.formation_column_jitter
		
	var base_y := _slot_y(slot, play_rect) + rng.randf_range(-lane_jitter, lane_jitter)
	var spawn_offset: float = float(ship_data.get("spawn_offset", 28.0))
	var spawn_x := play_rect.end.x + spawn_offset + rng.randf_range(-col_jitter, col_jitter)

	var entity := create_enemy(subtype, Vector2(spawn_x, base_y))
	if entity == null:
		return

	entity_spawned.emit(entity)

func create_enemy(subtype: String, spawn_position: Vector2) -> Hazard:
	var entity: Hazard = null
	var res_path := "res://data/enemies/%s.tres" % subtype
	var enemy_data: EnemyData = null
	if ResourceLoader.exists(res_path):
		enemy_data = load(res_path) as EnemyData

	if enemy_data and enemy_data.scene:
		entity = enemy_data.scene.instantiate() as Hazard
		if entity:
			_apply_enemy_data(entity, enemy_data)

	if entity == null:
		# Fallback: try catalog for scene lookup
		if enemy_catalog != null:
			var cat_entry := enemy_catalog.find(subtype)
			if cat_entry and cat_entry.scene:
				entity = cat_entry.scene.instantiate() as Hazard
				if entity != null:
					_apply_enemy_data(entity, cat_entry)
		# Ultimate fallback: default to grunt scene from catalog
		if entity == null and enemy_catalog != null:
			var fallback_entry := enemy_catalog.find("grunt")
			if fallback_entry and fallback_entry.scene:
				entity = fallback_entry.scene.instantiate() as Hazard
				if entity != null:
					_apply_enemy_data(entity, fallback_entry)

	if entity == null:
		push_error("SpawnDirector: could not create enemy subtype '%s'. Check data/enemies and enemy_catalog." % subtype)
		return null

	entity.position = spawn_position
	return entity

func _spawn_special_attack(ship_data: Dictionary, spawn_kind: StringName, play_rect: Rect2) -> void:
	var slot: int = int(ship_data.get("slot", 0))
	var y := _slot_y(slot, play_rect)
	var subtype := "grunt"
	var spawn_pos := Vector2(play_rect.end.x + 48.0, y)

	match spawn_kind:
		METEOR:
			subtype = "meteor"
			spawn_pos = Vector2(play_rect.end.x + 80.0, play_rect.position.y - 70.0)
		BACK_TRACKER:
			subtype = "back_tracker"
			spawn_pos = Vector2(play_rect.position.x - 70.0, y)
		LASER_SWEEP:
			subtype = "laser_sweep"
			var from_top := rng.randf() < 0.5
			spawn_pos = Vector2(play_rect.position.x + play_rect.size.x * 0.3, play_rect.position.y - 50.0 if from_top else play_rect.end.y + 50.0)
		MIRROR_ENEMY:
			subtype = "mirror_grunt"
			spawn_pos = Vector2(play_rect.position.x - 70.0, y)

	var entity := create_enemy(subtype, spawn_pos)
	if entity == null:
		return
	if spawn_kind == LASER_SWEEP:
		entity.size = Vector2(play_rect.size.x * 0.6, 44.0)
	if spawn_kind == MIRROR_ENEMY:
		entity.speed_factor = -rng.randf_range(0.6, 0.8)
	entity_spawned.emit(entity)

func _apply_enemy_data(entity: Hazard, enemy_data: EnemyData) -> void:
	entity.subtype = enemy_data.subtype
	entity.size = enemy_data.base_size
	entity.speed_factor = enemy_data.base_speed_factor

	var sprite := entity.get_node_or_null("VisualRoot/Sprite2D") as Sprite2D
	var scene_has_artist_texture := sprite != null and sprite.texture != null
	if not scene_has_artist_texture and enemy_data.texture != null:
		entity.texture = enemy_data.texture
	if enemy_data.material != null:
		entity.material = enemy_data.material

	var hb = entity.get_node_or_null("HitboxComponent") as HitboxComponent
	if hb:
		var shape_node = hb.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if shape_node and shape_node.shape is RectangleShape2D:
			shape_node.shape.size = enemy_data.base_size

func apply_runtime_enemy_modifiers(entity: Hazard) -> void:
	if entity == null or run_buff_manager == null:
		return
	if entity.subtype == "rusher" or entity.subtype == "missile":
		entity.speed_factor *= run_buff_manager.rusher_missile_speed_multiplier
		entity._missile_rush_speed *= run_buff_manager.rusher_missile_speed_multiplier
	if entity.subtype == "mirror_grunt" and entity.position.x < 960.0:
		entity.speed_factor = -absf(entity.speed_factor)

func _spawn_formation_pickup(spawn_data: Dictionary, spawn_kind: StringName, play_rect: Rect2) -> void:
	if backlash_spawn_multiplier > 1.0:
		return
	var slot: int = int(spawn_data["slot"])
	var spawn_offset: float = float(spawn_data.get("spawn_offset", 28.0))
	var center := Vector2(play_rect.end.x + spawn_offset, _slot_y(slot, play_rect))
	
	var entity: Node2D
	if spawn_kind == BOOST_GATE:
		entity = boost_gate_scene.instantiate()
	else:
		entity = time_shard_scene.instantiate()
		(entity as TimeShard).magnetized = true
	
	entity.position = center
	entity_spawned.emit(entity)

func _spawn_time_shard(play_rect: Rect2) -> void:
	var edge_bias := 0.7
	if config != null:
		edge_bias = config.time_shard_edge_bias
		
	var use_top := rng.randf() < 0.5
	var edge_y := lerpf(play_rect.position.y, play_rect.end.y, 1.0 - edge_bias if use_top else edge_bias)
	var y := clampf(edge_y + rng.randf_range(-42.0, 42.0), play_rect.position.y + 28.0, play_rect.end.y - 28.0)
	
	var entity := time_shard_scene.instantiate() as TimeShard
	entity.position = Vector2(play_rect.end.x + 44.0, y)
	entity.magnetized = false
	entity_spawned.emit(entity)

func spawn_time_shard_at(pos: Vector2, speed_fac: float, magnet: bool, ultimate: bool) -> void:
	var entity := time_shard_scene.instantiate() as TimeShard
	entity.position = pos
	entity.speed_factor = speed_fac
	entity.magnetized = magnet
	entity.ultimate_shard = ultimate
	entity_spawned.emit(entity)

func spawn_time_shard_at_deferred(pos: Vector2, speed_fac: float, magnet: bool, ultimate: bool) -> void:
	call_deferred("spawn_time_shard_at", pos, speed_fac, magnet, ultimate)

func spawn_coin_burst(center: Vector2, amount: int, coin_value_multiplier: float, speed_scale := 1.0, magnet_delay := -1.0) -> void:
	if coin_scene == null or amount <= 0:
		return

	var coin_base_val := 1
	var coin_burst_spd_range := Vector2(260.0, 620.0)
	var coin_burst_mag_delay := 0.42
	var text_color := Color(1.0, 0.86, 0.24)
	if coin_config != null:
		coin_base_val = coin_config.coin_base_value
		coin_burst_spd_range = coin_config.coin_burst_speed_range
		coin_burst_mag_delay = coin_config.coin_burst_magnet_delay
		text_color = coin_config.coin_text_color

	var value := maxi(1, int(round(float(coin_base_val) * coin_value_multiplier)))
	for i in range(amount):
		var coin := coin_scene.instantiate() as Coin
		if coin == null:
			continue
		var angle := rng.randf_range(-PI * 0.9, PI * 0.9)
		var speed := rng.randf_range(coin_burst_spd_range.x, coin_burst_spd_range.y) * speed_scale
		var initial_velocity := Vector2(cos(angle), sin(angle)) * speed
		initial_velocity.x -= speed * 0.55
		coin.value = value
		coin.position = center + Vector2(rng.randf_range(-10.0, 10.0), rng.randf_range(-10.0, 10.0))
		coin.magnet_delay = coin_burst_mag_delay if magnet_delay < 0.0 else magnet_delay
		coin.launch(initial_velocity)
		entity_spawned.emit(coin)

	for i in range(10):
		var particle_angle := float(i) / 10.0 * TAU
		var particle_velocity := Vector2(cos(particle_angle), sin(particle_angle)) * rng.randf_range(160.0, 320.0)
		particle_spawned.emit(center, particle_velocity, text_color, 0.42)

func spawn_coin_burst_deferred(center: Vector2, amount: int, coin_value_multiplier: float, speed_scale := 1.0, magnet_delay := -1.0) -> void:
	call_deferred("spawn_coin_burst", center, amount, coin_value_multiplier, speed_scale, magnet_delay)

func _spawn_coin_pattern(play_rect: Rect2, coin_value_multiplier: float) -> void:
	var roll := rng.randi_range(0, 2)
	var coin_pattern_amt := 9
	if coin_config != null:
		coin_pattern_amt = coin_config.coin_pattern_amount
	match roll:
		0:
			_spawn_coin_ribbon(play_rect, coin_value_multiplier, coin_pattern_amt, false, 0.0)
		1:
			_spawn_coin_arc(play_rect, coin_value_multiplier, coin_pattern_amt)
		_:
			_spawn_coin_diamond(play_rect, coin_value_multiplier, coin_pattern_amt)

func _spawn_coin_ribbon(play_rect: Rect2, coin_value_multiplier: float, amount: int, is_fever_pattern: bool, survival_time: float) -> void:
	amount = maxi(1, amount)
	var coin_base_val := 1
	if coin_config != null:
		coin_base_val = coin_config.coin_base_value
	var value := maxi(1, int(round(float(coin_base_val) * coin_value_multiplier)))
	var lane_height := play_rect.size.y / float(VERTICAL_SLOTS)
	var base_y := rng.randf_range(play_rect.position.y + lane_height * 1.2, play_rect.end.y - lane_height * 1.2)
	for i in range(amount):
		var x := play_rect.end.x + 70.0 + float(i % 4) * 46.0
		var wave_t := float(i) / maxf(1.0, float(amount - 1))
		var y := (play_rect.get_center().y if is_fever_pattern else base_y) + sin(wave_t * TAU + survival_time * 2.0) * lane_height * (1.8 if is_fever_pattern else 1.05)
		_spawn_coin_at(Vector2(x, clampf(y, play_rect.position.y + 28.0, play_rect.end.y - 28.0)), value, Vector2(-70.0, 0.0), 0.0)

func _spawn_coin_arc(play_rect: Rect2, coin_value_multiplier: float, amount: int) -> void:
	amount = maxi(3, amount)
	var coin_base_val := 1
	var spacing_y := 42.0
	if coin_config != null:
		coin_base_val = coin_config.coin_base_value
		spacing_y = coin_config.coin_pattern_spacing.y
	var value := maxi(1, int(round(float(coin_base_val) * coin_value_multiplier)))
	var center := Vector2(play_rect.end.x + 150.0, rng.randf_range(play_rect.position.y + 120.0, play_rect.end.y - 120.0))
	var radius := spacing_y * 1.8
	for i in range(amount):
		var t := float(i) / maxf(1.0, float(amount - 1))
		var angle := lerpf(-PI * 0.72, PI * 0.72, t)
		var pos := center + Vector2(cos(angle) * radius, sin(angle) * radius)
		_spawn_coin_at(pos, value, Vector2(-55.0, 0.0), 0.0)

func _spawn_coin_diamond(play_rect: Rect2, coin_value_multiplier: float, amount: int) -> void:
	var coin_base_val := 1
	var spacing := Vector2(46.0, 42.0)
	if coin_config != null:
		coin_base_val = coin_config.coin_base_value
		spacing = coin_config.coin_pattern_spacing
	var value := maxi(1, int(round(float(coin_base_val) * coin_value_multiplier)))
	var center := Vector2(play_rect.end.x + 150.0, rng.randf_range(play_rect.position.y + 115.0, play_rect.end.y - 115.0))
	var points := [
		Vector2(0.0, -spacing.y * 1.35),
		Vector2(spacing.x, 0.0),
		Vector2(0.0, spacing.y * 1.35),
		Vector2(-spacing.x, 0.0),
		Vector2.ZERO,
		Vector2(spacing.x * 2.0, 0.0),
		Vector2(spacing.x * 3.0, -spacing.y),
		Vector2(spacing.x * 3.0, spacing.y),
	]
	for i in range(mini(amount, points.size())):
		_spawn_coin_at(center + points[i], value, Vector2(-60.0, 0.0), 0.0)

func _spawn_coin_at(pos: Vector2, value: int, initial_velocity: Vector2, magnet_delay: float) -> void:
	var coin := coin_scene.instantiate() as Coin
	if coin == null:
		return
	coin.value = value
	coin.position = pos
	coin.magnet_delay = magnet_delay
	coin.launch(initial_velocity)
	entity_spawned.emit(coin)

func _slot_y(slot: int, play_rect: Rect2) -> float:
	var t := (float(slot) + 0.5) / float(VERTICAL_SLOTS)
	return lerpf(play_rect.position.y, play_rect.end.y, t)

func _load_waves_from_dir() -> Array:
	var result: Array = []
	var dir := DirAccess.open("res://data/waves/")
	if dir == null:
		push_warning("SpawnDirector: Cannot open res://data/waves/ — no waves loaded")
		return result
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if not dir.current_is_dir() and file_name.ends_with(".tres"):
			var wave_data := load("res://data/waves/".path_join(file_name)) as WaveData
			if wave_data:
				result.append(wave_data)
		file_name = dir.get_next()
	dir.list_dir_end()
	return result

func _tutorial_formations() -> Array:
	return [
		{
			"name": "教学：移动-中央通道",
			"stage": 0,
			"min_time": 0.0,
			"ships": [
				{"subtype": "grunt", "slot": 0, "delay": 0.0},
				{"subtype": "grunt", "slot": 5, "delay": 0.0},
				{"subtype": "grunt", "slot": 1, "delay": 0.75},
				{"subtype": "grunt", "slot": 4, "delay": 0.75},
			],
		},
		{
			"name": "教学：移动-上下切换",
			"stage": 0,
			"min_time": 0.0,
			"ships": [
				{"subtype": "grunt", "slot": 2, "delay": 0.0},
				{"subtype": "grunt", "slot": 3, "delay": 0.8},
				{"subtype": "grunt", "slot": 1, "delay": 1.6},
				{"subtype": "grunt", "slot": 4, "delay": 2.4},
			],
		},
		{
			"name": "教学：加速-安全奖励线",
			"stage": 1,
			"min_time": 0.0,
			"ships": [
				{"subtype": "blocker", "slot": 0, "delay": 0.0},
				{"subtype": "blocker", "slot": 5, "delay": 0.0},
				{"kind": "boost_gate", "slot": 2, "delay": 0.35},
				{"kind": "boost_gate", "slot": 3, "delay": 1.05},
				{"subtype": "grunt", "slot": 1, "delay": 1.55},
				{"subtype": "grunt", "slot": 4, "delay": 1.55},
			],
		},
		{
			"name": "教学：加速-追赶窗口",
			"stage": 1,
			"min_time": 0.0,
			"ships": [
				{"subtype": "grunt", "slot": 0, "delay": 0.0},
				{"subtype": "grunt", "slot": 1, "delay": 0.0},
				{"kind": "boost_gate", "slot": 4, "delay": 0.45},
				{"subtype": "grunt", "slot": 2, "delay": 1.1},
				{"subtype": "grunt", "slot": 3, "delay": 1.1},
			],
		},
		{
			"name": "教学：过载-安全观察",
			"stage": 2,
			"min_time": 0.0,
			"ships": [
				{"subtype": "grunt", "slot": 0, "delay": 0.0},
				{"subtype": "grunt", "slot": 5, "delay": 0.0},
				{"kind": "boost_gate", "slot": 2, "delay": 0.6},
				{"subtype": "grunt", "slot": 1, "delay": 1.4},
				{"subtype": "grunt", "slot": 4, "delay": 1.4},
			],
		},
		{
			"name": "教学：过载-松开加速",
			"stage": 2,
			"min_time": 0.0,
			"ships": [
				{"subtype": "blocker", "slot": 2, "delay": 0.0},
				{"subtype": "blocker", "slot": 3, "delay": 0.0},
				{"kind": "boost_gate", "slot": 1, "delay": 0.65},
				{"kind": "boost_gate", "slot": 4, "delay": 0.65},
				{"subtype": "grunt", "slot": 0, "delay": 1.45},
				{"subtype": "grunt", "slot": 5, "delay": 1.45},
			],
		},
		{
			"name": "教学：减速-时间碎片",
			"stage": 3,
			"min_time": 0.0,
			"ships": [
				{"subtype": "grunt", "slot": 0, "delay": 0.0},
				{"subtype": "grunt", "slot": 5, "delay": 0.0},
				{"kind": "time_shard", "slot": 2, "delay": 0.55},
				{"kind": "time_shard", "slot": 3, "delay": 1.25},
				{"subtype": "grunt", "slot": 1, "delay": 1.75},
				{"subtype": "grunt", "slot": 4, "delay": 1.75},
			],
		},
		{
			"name": "教学：减速-擦边窄门",
			"stage": 3,
			"min_time": 0.0,
			"ships": [
				{"subtype": "grunt", "slot": 2, "delay": 0.0},
				{"subtype": "grunt", "slot": 3, "delay": 0.55},
				{"kind": "time_shard", "slot": 1, "delay": 1.1},
				{"kind": "time_shard", "slot": 4, "delay": 1.1},
			],
		},
		{
			"name": "教学：Q冻结-密集墙",
			"stage": 4,
			"min_time": 0.0,
			"ships": [
				{"subtype": "blocker", "slot": 0, "delay": 0.0},
				{"subtype": "blocker", "slot": 1, "delay": 0.0},
				{"subtype": "blocker", "slot": 2, "delay": 0.0},
				{"subtype": "blocker", "slot": 4, "delay": 0.0},
				{"subtype": "blocker", "slot": 5, "delay": 0.0},
				{"subtype": "grunt", "slot": 3, "delay": 1.0},
			],
		},
		{
			"name": "教学：Q冻结-换道窗口",
			"stage": 4,
			"min_time": 0.0,
			"ships": [
				{"subtype": "grunt", "slot": 1, "delay": 0.0},
				{"subtype": "grunt", "slot": 2, "delay": 0.0},
				{"subtype": "grunt", "slot": 3, "delay": 0.85},
				{"subtype": "grunt", "slot": 4, "delay": 0.85},
				{"kind": "time_shard", "slot": 0, "delay": 1.45},
				{"kind": "time_shard", "slot": 5, "delay": 1.45},
			],
		},
		{
			"name": "教学：E清场-危险阵列",
			"stage": 5,
			"min_time": 0.0,
			"ships": [
				{"subtype": "blocker", "slot": 0, "delay": 0.0},
				{"subtype": "blocker", "slot": 1, "delay": 0.0},
				{"subtype": "blocker", "slot": 3, "delay": 0.0},
				{"subtype": "blocker", "slot": 4, "delay": 0.0},
				{"subtype": "blocker", "slot": 5, "delay": 0.0},
				{"subtype": "unstable", "slot": 2, "delay": 0.65},
			],
		},
		{
			"name": "教学：E清场-连续压力",
			"stage": 5,
			"min_time": 0.0,
			"ships": [
				{"subtype": "grunt", "slot": 0, "delay": 0.0},
				{"subtype": "grunt", "slot": 2, "delay": 0.0},
				{"subtype": "grunt", "slot": 4, "delay": 0.0},
				{"subtype": "grunt", "slot": 1, "delay": 0.75},
				{"subtype": "grunt", "slot": 3, "delay": 0.75},
				{"subtype": "grunt", "slot": 5, "delay": 0.75},
			],
		},
		{
			"name": "教学：濒死-碎片救援",
			"stage": 6,
			"min_time": 0.0,
			"ships": [
				{"subtype": "grunt", "slot": 0, "delay": 0.0},
				{"subtype": "grunt", "slot": 5, "delay": 0.0},
				{"kind": "time_shard", "slot": 2, "delay": 0.45},
				{"kind": "time_shard", "slot": 3, "delay": 0.95},
				{"kind": "time_shard", "slot": 2, "delay": 1.45},
			],
		},
		{
			"name": "教学：濒死-回到安全线",
			"stage": 6,
			"min_time": 0.0,
			"ships": [
				{"subtype": "grunt", "slot": 1, "delay": 0.0},
				{"subtype": "grunt", "slot": 4, "delay": 0.0},
				{"kind": "time_shard", "slot": 0, "delay": 0.75},
				{"kind": "time_shard", "slot": 5, "delay": 0.75},
				{"subtype": "grunt", "slot": 2, "delay": 1.5},
				{"subtype": "grunt", "slot": 3, "delay": 1.5},
			],
		},
	]

func _init_formations() -> void:
	formations = []
	var loaded_waves: Array = _load_waves_from_dir()
	loaded_waves.sort_custom(func(a, b): return a.min_time < b.min_time)

	for wave_data in loaded_waves:
		var ships_arr := []
		for el in wave_data.spawn_elements:
			ships_arr.append({
				"kind": el.kind,
				"subtype": el.subtype,
				"slot": el.slot,
				"delay": el.delay
			})
		formations.append({
			"name": wave_data.wave_name,
			"min_time": wave_data.min_time,
			"ships": ships_arr
		})

	if formations.is_empty():
		formations = [
			{
				"name": "双门阵",
				"min_time": 0.0,
				"ships": [
					{"subtype": "grunt", "slot": 1, "delay": 0.0},
					{"subtype": "grunt", "slot": 4, "delay": 0.0},
					{"kind": "boost_gate", "slot": 2, "delay": 0.34},
					{"kind": "time_shard", "slot": 3, "delay": 0.34},
				]
			}
		]

func _on_backlash_entered() -> void:
	if reward_manager != null:
		backlash_spawn_multiplier = reward_manager.time_backlash_spawn_rate_multiplier

func _on_backlash_ended() -> void:
	backlash_spawn_multiplier = 1.0
