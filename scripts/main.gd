extends Node2D

enum SpeedMode { SLOW, NORMAL, FAST }

const HAZARD := &"hazard"
const TIME_SHARD := &"time_shard"
const BOOST_GATE := &"boost_gate"
const SAVE_PATH := "user://time_throttle_traverse.cfg"
const VERTICAL_SLOTS := 6
const EquipmentLibraryScript := preload("res://scripts/equipment_library.gd")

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

@export_group("时间")
@export var start_time_seconds := 60.0
@export var slow_timer_rate := 1.35
@export var fast_timer_rate := 0.45
@export var max_time_seconds := 120.0
@export var time_throttle_acceleration := 2.8
@export var time_throttle_return_speed := 2.2
@export var fast_launch_acceleration := 2.4
@export var fast_launch_max_speed := 1.75
@export var brake_force := 5.6
@export var throttle_coast_drag := 2.4
@export var brake_forward_drift_speed := 280.0
@export var brake_forward_drift_decay := 600.0

@export_group("速度模式")
@export var base_scroll_speed := 360.0
@export var slow_world_scale := 0.52
@export var fast_world_scale := 3
@export var slow_score_multiplier := 0.45
@export var fast_score_multiplier := 3.0

@export_group("碰撞与奖励")
@export var collision_penalty_seconds := 12.0
@export var time_shard_bonus_seconds := 3.6
@export var boost_gate_bonus_seconds := 0.5
@export var fast_collision_penalty_multiplier := 1.85
@export var slow_collision_penalty_multiplier := 0.9
@export var near_miss_gap := 22.0
@export var normal_graze_distance := 38.0
@export var slow_graze_distance := 64.0
@export var near_miss_score := 90.0
@export var near_miss_fast_time_bonus := 0.1
@export var time_shard_spawn_min := 3.2
@export var time_shard_spawn_max := 4.8
@export var time_shard_edge_bias := 0.7
@export var slow_graze_time_bonus := 0.46
@export var fast_combo_time_refund_per_stack := 0.045
@export var perfect_column_time_bonus := 0.22

@export_group("得分")
@export var base_score_per_second := 28.0

@export_group("连锁")
@export var combo_window_seconds := 2.2
@export var combo_bonus_per_stack := 0.16
@export var max_combo_stacks := 12
@export var unstable_explosion_radius := 190.0
@export var unstable_explosion_score := 650.0

@export_group("生成与难度")
@export var difficulty_speed_growth := 0.024
@export var hazard_width_range := Vector2(70.0, 118.0)
@export var hazard_height_range := Vector2(34.0, 62.0)
@export var hazard_speed_factor_range := Vector2(0.88, 1.18)
@export var formation_spawn_gap_min := 2.15
@export var formation_spawn_gap_max := 3.25
@export var formation_gap_difficulty_reduction := 0.009
@export var formation_lane_jitter := 0.0
@export var formation_column_jitter := 0.0

@export_group("激光墙")
@export var death_wall_slow_advance_speed := 72.0
@export var death_wall_normal_advance_speed := 10.0
@export var death_wall_fast_retreat_speed := 175.0
@export var death_wall_contact_grace := 0.85
@export var death_wall_damage_per_second := 3.0
@export var death_wall_start_offset := 110.0

@export_group("高速过载")
@export var fast_overdrive_threshold := 0.72
@export var fast_overdrive_grace := 1.25
@export var fast_overdrive_damage_per_second := 4.5
@export var fast_overdrive_hitbox_scale := 0.22
@export var boost_burst_threshold := 0.68

@export_group("局内进化")
@export var evolution_score_step := 100000.0
@export var evolution_max_stages := 3

@export_group("游戏区域")
@export var play_area_margin_left := 96.0
@export var play_area_margin_right := 96.0
@export var play_area_top := 180.0
@export var play_area_bottom_margin := 110.0

@export_group("视觉尺寸")
@export var hazard_texture_scale := 1.15
@export var time_shard_visual_size := Vector2(42.0, 42.0)
@export var boost_gate_visual_size := Vector2(54.0, 54.0)
@export var speed_effect_visual_size := Vector2(42.0, 42.0)

@export_group("素材")
@export var background_texture: Texture2D
@export var player_texture: Texture2D
@export var hazard_texture: Texture2D
@export var time_shard_texture: Texture2D
@export var boost_gate_texture: Texture2D
@export var speed_effect_texture: Texture2D

var rng := RandomNumberGenerator.new()
var particles: Array = []
var floaty_texts: Array = []
var formations: Array = []
var pending_ships: Array = []

var time_left := start_time_seconds
var score := 0.0
var best_score := 0
var survival_time := 0.0
var combo_stacks := 0
var combo_timer := 0.0
var throttle_velocity := 0.0

var player_position: Vector2:
	get: return player.position if player != null else Vector2.ZERO
	set(value): if player != null: player.position = value

var player_velocity: Vector2:
	get: return player.velocity if player != null else Vector2.ZERO
	set(value): if player != null: player.velocity = value

var invulnerable_time: float:
	get: return player.invulnerable_time if player != null else 0.0
	set(value): if player != null: player.invulnerable_time = value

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
	get: return player.time_throttle if player != null else 0.0
	set(value): if player != null: player.time_throttle = value

var fast_overdrive_time: float:
	get: return player.fast_overdrive_time if player != null else 0.0
	set(value): if player != null: player.fast_overdrive_time = value

var active_mode: int:
	get: return player.active_mode if player != null else int(SpeedMode.NORMAL)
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
var game_over := false
var paused := false
var lives := 3

var current_formation_name := ""
var formation_cooldown := 1.5
var time_shard_spawn_timer := 3.4
var pattern_announcement_timer := 0.0

var energy := 0.0
var max_energy := 80.0
var shockwave_active := false
var shockwave_radius := 0.0
var shockwave_center := Vector2.ZERO
var death_wall_x := -100.0
var death_wall_contact_time := 0.0

var evolution_pending := false
var evolution_stage := 0
var next_evolution_score := 100000.0
var evolution_choices: Array = []
var available_equipment: Array = []
var selected_equipment: Array = []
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

@onready var default_font: Font = hud.overlay_label.get_theme_font(&"font")

var near_death_grace_timer := 0.0
var rescue_flash_time := 0.0
var rescue_slowmo_timer := 0.0

# Getter for entities returning child nodes of EntityContainer
var entities: Array:
	get: return entity_container.get_children() if entity_container != null else []

func _ready() -> void:
	rng.randomize()
	_load_best_score()
	_init_formations()

	if player != null and player.texture == null:
		player.texture = player_texture

	_reset_run(true)

func _process(delta: float) -> void:
	if tutorial_active or paused or game_over or evolution_pending:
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

	_update_time_throttle(gameplay_delta)
	active_mode = _get_speed_mode()

	var world_scale := _get_world_scale()
	var timer_rate := _get_timer_rate()
	var score_multiplier := _get_total_score_multiplier()
	var difficulty := minf(1.6, 1.0 + survival_time * difficulty_speed_growth)
	var scroll_speed := base_scroll_speed * world_scale * difficulty
	var normal_scroll_speed := base_scroll_speed * difficulty

	survival_time += gameplay_delta
	time_left -= gameplay_delta * timer_rate
	if active_mode == SpeedMode.FAST and combo_stacks > 0:
		var flow_refund := minf(0.55, float(combo_stacks) * fast_combo_time_refund_per_stack)
		time_left = minf(time_left + gameplay_delta * flow_refund, max_time_seconds)
	score += gameplay_delta * base_score_per_second * score_multiplier * world_scale
	if fast_overdrive_time > fast_overdrive_grace:
		var overdrive_pressure := minf(2.0, fast_overdrive_time - fast_overdrive_grace)
		time_left -= fast_overdrive_damage_per_second * overdrive_pressure * gameplay_delta

	_update_player(gameplay_delta)
	_update_combo(gameplay_delta)
	_update_death_wall(gameplay_delta)
	_update_fx(gameplay_delta)
	_update_formation_spawner(gameplay_delta)
	_update_time_shard_spawner(gameplay_delta)
	_update_entities(gameplay_delta, scroll_speed, normal_scroll_speed, score_multiplier)
	invulnerable_time = maxf(invulnerable_time - gameplay_delta, 0.0)
	hit_flash_time = maxf(hit_flash_time - gameplay_delta, 0.0)
	_update_screen_shake(gameplay_delta)
	_check_evolution()

	if time_left <= 0.0:
		_end_run()

	_update_ui()
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key: int = event.keycode
		var physical_key: int = event.physical_keycode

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

		if physical_key == KEY_R:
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
	_draw_floaty_texts()
	_draw_energy_bar()

	if hit_flash_time > 0.0:
		var play := _play_rect()
		var flash_alpha := 0.45 * (hit_flash_time / 0.25)
		draw_rect(play, Color(1.0, 0.1, 0.1, flash_alpha))

	if rescue_flash_time > 0.0:
		var play := _play_rect()
		var flash_alpha := 0.55 * (rescue_flash_time / 0.45)
		draw_rect(play, Color(0.2, 1.0, 0.4, flash_alpha))

func _reset_run(show_tutorial := false) -> void:
	for child in entity_container.get_children():
		child.queue_free()
	
	particles.clear()
	floaty_texts.clear()
	pending_ships.clear()
	time_left = start_time_seconds
	score = 0.0
	survival_time = 0.0
	var start_pos := Vector2(_play_rect().position.x + 180.0, _play_rect().get_center().y)
	if player != null:
		player.reset(start_pos)
	combo_stacks = 0
	combo_timer = 0.0
	throttle_velocity = 0.0
	shake_time = 0.0
	shake_strength = 0.0
	tutorial_active = show_tutorial
	game_over = false
	paused = false
	lives = 3
	current_formation_name = ""
	formation_cooldown = 1.5
	time_shard_spawn_timer = 3.4
	pattern_announcement_timer = 0.0
	energy = 0.0
	max_energy = 60.0
	shockwave_active = false
	shockwave_radius = 0.0
	death_wall_x = -100.0
	death_wall_contact_time = 0.0
	evolution_pending = false
	evolution_stage = 0
	next_evolution_score = evolution_score_step
	available_equipment = EquipmentLibraryScript.all_items()
	selected_equipment.clear()
	time_shard_magnet_range = 220.0
	graze_gain_scale = 1.0
	unstable_radius_scale = 1.0
	unstable_score_scale = 1.0
	death_wall_fast_retreat_bonus = 0.0
	hit_flash_time = 0.0
	near_death_grace_timer = 0.0
	rescue_flash_time = 0.0
	rescue_slowmo_timer = 0.0
	
	if hud != null:
		hud.update_pattern_label("", 0.0)

	if not show_tutorial:
		_select_next_formation()

	_update_ui()
	queue_redraw()

func _end_run() -> void:
	game_over = true
	time_left = 0.0
	if int(score) > best_score:
		best_score = int(score)
		_save_best_score()

func _update_time_throttle(delta: float) -> void:
	var fast_pressed := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	var slow_pressed := Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)

	if fast_pressed and not slow_pressed:
		throttle_velocity = minf(throttle_velocity + fast_launch_acceleration * delta, fast_launch_max_speed)
		time_throttle = minf(1.0, time_throttle + throttle_velocity * delta)
	elif slow_pressed and not fast_pressed:
		if time_throttle > 0.08:
			brake_drift_velocity = maxf(brake_drift_velocity, brake_forward_drift_speed * clampf(time_throttle, 0.0, 1.0))
		throttle_velocity = minf(throttle_velocity, 0.0)
		time_throttle = move_toward(time_throttle, -1.0, brake_force * delta)
	else:
		throttle_velocity = move_toward(throttle_velocity, 0.0, throttle_coast_drag * delta)
		time_throttle = move_toward(time_throttle, 0.0, time_throttle_return_speed * delta)

	time_throttle = clampf(time_throttle, -1.0, 1.0)

	if time_throttle > fast_overdrive_threshold:
		fast_overdrive_time += delta * ((time_throttle - fast_overdrive_threshold) / maxf(0.01, 1.0 - fast_overdrive_threshold))
	else:
		fast_overdrive_time = maxf(fast_overdrive_time - delta * 1.35, 0.0)

func _update_player(delta: float) -> void:
	if player != null:
		player.update_movement(delta, _play_rect())

func _get_speed_mode() -> int:
	if time_throttle > 0.25:
		return SpeedMode.FAST
	if time_throttle < -0.25:
		return SpeedMode.SLOW
	return SpeedMode.NORMAL

func _get_world_scale() -> float:
	if time_throttle > 0.0:
		return lerpf(1.0, fast_world_scale, time_throttle)
	if time_throttle < 0.0:
		return lerpf(1.0, slow_world_scale, -time_throttle)
	return 1.0

func _get_timer_rate() -> float:
	if time_throttle > 0.0:
		return lerpf(1.0, fast_timer_rate, time_throttle)
	if time_throttle < 0.0:
		return lerpf(1.0, slow_timer_rate, -time_throttle)
	return 1.0

func _get_score_multiplier() -> float:
	if time_throttle > 0.0:
		return lerpf(1.0, fast_score_multiplier, time_throttle)
	if time_throttle < 0.0:
		return lerpf(1.0, slow_score_multiplier, -time_throttle)
	return 1.0

func _get_total_score_multiplier() -> float:
	return _get_score_multiplier() * _get_combo_multiplier()

func _get_combo_multiplier() -> float:
	return 1.0 + float(combo_stacks) * combo_bonus_per_stack

func _update_combo(delta: float) -> void:
	if combo_stacks <= 0:
		combo_timer = 0.0
		return

	var drain := delta
	if active_mode == SpeedMode.SLOW:
		drain *= 1.9
	elif active_mode == SpeedMode.FAST:
		drain *= 0.65

	combo_timer -= drain
	if combo_timer <= 0.0:
		combo_stacks = maxi(0, combo_stacks - 1)
		combo_timer = combo_window_seconds if combo_stacks > 0 else 0.0

func _add_combo(amount: int) -> void:
	combo_stacks = mini(max_combo_stacks, combo_stacks + amount)
	combo_timer = combo_window_seconds

func _break_combo() -> void:
	combo_stacks = 0
	combo_timer = 0.0

func _update_death_wall(delta: float) -> void:
	var play := _play_rect()
	if death_wall_x == -100.0:
		death_wall_x = play.position.x - death_wall_start_offset

	if active_mode == SpeedMode.SLOW:
		death_wall_x += lerpf(death_wall_normal_advance_speed, death_wall_slow_advance_speed, -time_throttle) * delta
	elif active_mode == SpeedMode.FAST:
		death_wall_x = maxf(play.position.x - death_wall_start_offset, death_wall_x - (death_wall_fast_retreat_speed + death_wall_fast_retreat_bonus) * time_throttle * delta)
	else:
		death_wall_x += death_wall_normal_advance_speed * delta

	death_wall_x = clampf(death_wall_x, play.position.x - death_wall_start_offset, play.end.x)
	var player_left_edge := player_position.x - _player_size().x * 0.5
	if player_left_edge <= death_wall_x:
		death_wall_contact_time += delta
		var pressure := clampf(death_wall_contact_time / death_wall_contact_grace, 0.0, 1.0)
		_pulse(0.12, lerpf(3.0, 10.0, pressure))
		if death_wall_contact_time >= death_wall_contact_grace:
			time_left -= death_wall_damage_per_second * delta
		if rng.randf() < 0.35:
			_spawn_particle(player_position + Vector2(rng.randf_range(-12.0, 12.0), rng.randf_range(-12.0, 12.0)), Vector2(-rng.randf_range(80.0, 200.0), rng.randf_range(-60.0, 60.0)), Color(1.0, 0.2, 0.2, 0.9), 0.35)
	else:
		death_wall_contact_time = maxf(death_wall_contact_time - delta * 2.0, 0.0)

func _update_fx(delta: float) -> void:
	for p in particles:
		p["life"] = float(p["life"]) - delta
		p["pos"] = Vector2(p["pos"]) + Vector2(p["vel"]) * delta
	particles = particles.filter(func(p: Dictionary) -> bool: return float(p["life"]) > 0.0)

	for ft in floaty_texts:
		ft["life"] = float(ft["life"]) - delta
		ft["pos"] = Vector2(ft["pos"]) + Vector2(0.0, -45.0 * delta)
	floaty_texts = floaty_texts.filter(func(ft: Dictionary) -> bool: return float(ft["life"]) > 0.0)

	if shockwave_active:
		shockwave_radius += 2400.0 * delta
		if shockwave_radius >= 1200.0:
			shockwave_active = false

	if pattern_announcement_timer > 0.0:
		pattern_announcement_timer -= delta
		hud.update_pattern_label(current_formation_name, minf(pattern_announcement_timer, 1.0))
	else:
		hud.update_pattern_label("", 0.0)

func _update_formation_spawner(delta: float) -> void:
	for i in range(pending_ships.size() - 1, -1, -1):
		pending_ships[i]["delay"] = float(pending_ships[i]["delay"]) - delta
		if float(pending_ships[i]["delay"]) <= 0.0:
			_spawn_formation_ship(pending_ships[i])
			pending_ships.remove_at(i)

	if pending_ships.is_empty():
		formation_cooldown -= delta
		if formation_cooldown <= 0.0:
			_select_next_formation()

func _update_time_shard_spawner(delta: float) -> void:
	time_shard_spawn_timer -= delta

	if time_shard_spawn_timer <= 0.0:
		_spawn_time_shard()
		time_shard_spawn_timer = rng.randf_range(time_shard_spawn_min, time_shard_spawn_max)

func _spawn_formation_ship(ship_data: Dictionary) -> void:
	var spawn_kind: StringName = StringName(String(ship_data.get("kind", "hazard")))
	if spawn_kind == TIME_SHARD or spawn_kind == BOOST_GATE:
		_spawn_formation_pickup(ship_data, spawn_kind)
		return

	var play := _play_rect()
	var subtype: String = String(ship_data.get("subtype", "grunt"))
	var slot: int = int(ship_data["slot"])
	var base_y := _slot_y(slot) + rng.randf_range(-formation_lane_jitter, formation_lane_jitter)
	var spawn_offset: float = float(ship_data.get("spawn_offset", 28.0))
	var spawn_x := play.end.x + spawn_offset + rng.randf_range(-formation_column_jitter, formation_column_jitter)

	var entity: Hazard
	match subtype:
		"blocker":
			entity = BLOCKER_SCENE.instantiate() as Hazard
		"rusher":
			entity = RUSHER_SCENE.instantiate() as Hazard
		"anchor":
			entity = ANCHOR_SCENE.instantiate() as Hazard
		"unstable":
			entity = UNSTABLE_SCENE.instantiate() as Hazard
		"sinewave":
			entity = SINEWAVE_SCENE.instantiate() as Hazard
		"missile":
			entity = MISSILE_SCENE.instantiate() as Hazard
		_:
			entity = GRUNT_SCENE.instantiate() as Hazard

	entity.position = Vector2(spawn_x, base_y)
	entity_container.add_child(entity)

func _spawn_formation_pickup(spawn_data: Dictionary, spawn_kind: StringName) -> void:
	var play := _play_rect()
	var slot: int = int(spawn_data["slot"])
	var spawn_offset: float = float(spawn_data.get("spawn_offset", 28.0))
	var center := Vector2(play.end.x + spawn_offset, _slot_y(slot))
	
	var entity: Node2D
	if spawn_kind == BOOST_GATE:
		entity = BOOST_GATE_SCENE.instantiate()
	else:
		entity = TIME_SHARD_SCENE.instantiate()
		(entity as TimeShard).magnetized = true
	
	entity.position = center
	entity_container.add_child(entity)

func _spawn_time_shard() -> void:
	var play := _play_rect()
	var use_top := rng.randf() < 0.5
	var edge_y := lerpf(play.position.y, play.end.y, 1.0 - time_shard_edge_bias if use_top else time_shard_edge_bias)
	var y := clampf(edge_y + rng.randf_range(-42.0, 42.0), play.position.y + 28.0, play.end.y - 28.0)
	
	var entity := TIME_SHARD_SCENE.instantiate() as TimeShard
	entity.position = Vector2(play.end.x + 44.0, y)
	entity.magnetized = false
	entity_container.add_child(entity)

func _spawn_time_shard_at(pos: Vector2, speed_fac: float, magnet: bool, ultimate: bool) -> void:
	var entity := TIME_SHARD_SCENE.instantiate() as TimeShard
	entity.position = pos
	entity.speed_factor = speed_fac
	entity.magnetized = magnet
	entity.ultimate_shard = ultimate
	entity_container.add_child(entity)

func _select_next_formation() -> void:
	if formations.is_empty():
		_init_formations()

	var eligible: Array = formations.filter(func(f: Dictionary) -> bool:
		return survival_time >= float(f.get("min_time", 0.0))
	)
	if eligible.is_empty():
		eligible = [formations[0]]

	var possible: Array = eligible.filter(func(f: Dictionary) -> bool:
		return String(f["name"]) != current_formation_name
	)
	if possible.is_empty():
		possible = eligible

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

	var base_gap := rng.randf_range(formation_spawn_gap_min, formation_spawn_gap_max)
	var difficulty_reduction := minf(0.7, survival_time * formation_gap_difficulty_reduction)
	formation_cooldown = maxf(1.55, base_gap - difficulty_reduction)
	
	if hud != null:
		hud.update_pattern_label(current_formation_name, 1.0)
	pattern_announcement_timer = 2.2

func _init_formations() -> void:
	formations = [
		{
			"name": "双门阵",
			"min_time": 0.0,
			"ships": [
				{"subtype": "grunt", "slot": 1, "delay": 0.0},
				{"subtype": "grunt", "slot": 4, "delay": 0.0},
				{"kind": "boost_gate", "slot": 2, "delay": 0.34},
				{"kind": "time_shard", "slot": 3, "delay": 0.34},
				{"subtype": "grunt", "slot": 1, "delay": 0.72},
				{"subtype": "grunt", "slot": 4, "delay": 0.72},
			]
		},
		{
			"name": "波纹箭阵",
			"min_time": 4.0,
			"ships": [
				{"subtype": "sinewave", "slot": 2, "delay": 0.0},
				{"subtype": "sinewave", "slot": 3, "delay": 0.0},
				{"subtype": "sinewave", "slot": 1, "delay": 0.22},
				{"subtype": "sinewave", "slot": 4, "delay": 0.22},
				{"subtype": "grunt", "slot": 0, "delay": 0.44},
				{"subtype": "grunt", "slot": 5, "delay": 0.44},
			]
		},
		{
			"name": "上压墙",
			"min_time": 8.0,
			"ships": [
				{"subtype": "grunt", "slot": 0, "delay": 0.0},
				{"subtype": "grunt", "slot": 1, "delay": 0.0},
				{"subtype": "grunt", "slot": 2, "delay": 0.0},
				{"kind": "time_shard", "slot": 5, "delay": 0.36},
				{"subtype": "grunt", "slot": 3, "delay": 0.9},
				{"subtype": "grunt", "slot": 4, "delay": 0.9},
			]
		},
		{
			"name": "时空圆环",
			"min_time": 14.0,
			"ships": [
				{"subtype": "unstable", "slot": 1, "delay": 0.0},
				{"subtype": "unstable", "slot": 4, "delay": 0.0},
				{"subtype": "unstable", "slot": 0, "delay": 0.3},
				{"subtype": "unstable", "slot": 5, "delay": 0.3},
				{"kind": "time_shard", "slot": 2, "delay": 0.3},
				{"kind": "time_shard", "slot": 3, "delay": 0.3},
				{"subtype": "unstable", "slot": 1, "delay": 0.6},
				{"subtype": "unstable", "slot": 4, "delay": 0.6},
			]
		},
		{
			"name": "锚定柱",
			"min_time": 18.0,
			"ships": [
				{"subtype": "anchor", "slot": 2, "delay": 0.0},
				{"subtype": "anchor", "slot": 3, "delay": 0.0},
				{"kind": "time_shard", "slot": 1, "delay": 0.52},
				{"kind": "time_shard", "slot": 4, "delay": 0.52},
				{"subtype": "grunt", "slot": 0, "delay": 1.04},
				{"subtype": "grunt", "slot": 5, "delay": 1.04},
			]
		},
		{
			"name": "交错冲刺",
			"min_time": 24.0,
			"ships": [
				{"subtype": "rusher", "slot": 1, "delay": 0.0},
				{"subtype": "rusher", "slot": 4, "delay": 0.0},
				{"subtype": "rusher", "slot": 2, "delay": 0.5},
				{"subtype": "rusher", "slot": 3, "delay": 0.5},
				{"subtype": "rusher", "slot": 0, "delay": 1.0},
				{"subtype": "rusher", "slot": 5, "delay": 1.0},
			]
		},
		{
			"name": "连锁路",
			"min_time": 28.0,
			"ships": [
				{"subtype": "grunt", "slot": 0, "delay": 0.0},
				{"subtype": "grunt", "slot": 5, "delay": 0.0},
				{"subtype": "unstable", "slot": 2, "delay": 0.72},
				{"subtype": "unstable", "slot": 3, "delay": 0.72},
				{"kind": "time_shard", "slot": 2, "delay": 1.18},
				{"kind": "time_shard", "slot": 3, "delay": 1.18},
			]
		},
		{
			"name": "精确打击",
			"min_time": 32.0,
			"ships": [
				{"subtype": "missile", "slot": 2, "delay": 0.0},
				{"subtype": "missile", "slot": 3, "delay": 0.6},
				{"kind": "time_shard", "slot": 1, "delay": 0.6},
				{"kind": "time_shard", "slot": 4, "delay": 0.6},
			]
		},
		{
			"name": "冲刺排",
			"min_time": 38.0,
			"ships": [
				{"subtype": "rusher", "slot": 1, "delay": 0.0},
				{"subtype": "rusher", "slot": 4, "delay": 0.0},
				{"kind": "time_shard", "slot": 0, "delay": 0.3},
				{"kind": "time_shard", "slot": 5, "delay": 0.3},
				{"subtype": "rusher", "slot": 2, "delay": 0.5},
				{"subtype": "rusher", "slot": 3, "delay": 0.5},
			]
		},
		{
			"name": "冲刺夹击",
			"min_time": 42.0,
			"ships": [
				{"subtype": "rusher", "slot": 0, "delay": 0.0},
				{"subtype": "rusher", "slot": 1, "delay": 0.0},
				{"subtype": "rusher", "slot": 4, "delay": 0.0},
				{"subtype": "rusher", "slot": 5, "delay": 0.0},
				{"kind": "time_shard", "slot": 2, "delay": 0.6},
				{"kind": "time_shard", "slot": 3, "delay": 0.6},
			]
		},
		{
			"name": "多重弹道",
			"min_time": 48.0,
			"ships": [
				{"subtype": "missile", "slot": 0, "delay": 0.0},
				{"subtype": "missile", "slot": 2, "delay": 0.0},
				{"subtype": "missile", "slot": 5, "delay": 0.0},
				{"subtype": "blocker", "slot": 1, "delay": 0.8},
				{"subtype": "blocker", "slot": 4, "delay": 0.8},
			]
		},
		{
			"name": "外侧夹",
			"min_time": 55.0,
			"ships": [
				{"subtype": "blocker", "slot": 0, "delay": 0.0},
				{"subtype": "blocker", "slot": 5, "delay": 0.0},
				{"subtype": "anchor", "slot": 1, "delay": 0.95},
				{"subtype": "anchor", "slot": 4, "delay": 0.95},
				{"kind": "time_shard", "slot": 2, "delay": 1.25},
				{"kind": "time_shard", "slot": 3, "delay": 1.25},
			]
		},
		{
			"name": "弹射冲刺",
			"min_time": 10.0,
			"ships": [
				{"kind": "boost_gate", "slot": 2, "delay": 0.0},
				{"subtype": "grunt", "slot": 1, "delay": 0.30},
				{"subtype": "grunt", "slot": 3, "delay": 0.30},
				{"kind": "time_shard", "slot": 2, "delay": 0.60},
				{"kind": "time_shard", "slot": 2, "delay": 0.90},
			]
		},
	]

func _update_entities(delta: float, scroll_speed: float, normal_scroll_speed: float, score_multiplier: float) -> void:
	var player_rect := _player_rect()
	var is_slow_mode := active_mode == SpeedMode.SLOW
	var effective_player_rect := player_rect
	if is_slow_mode:
		effective_player_rect.size = Vector2(24.0, 18.0)
		effective_player_rect.position = player_position - effective_player_rect.size * 0.5

	var active_graze_distance := slow_graze_distance if is_slow_mode else normal_graze_distance

	# Iterate over a copy of children because we might queue_free some of them
	var active_entities = entity_container.get_children()

	for entity in active_entities:
		if entity.hit:
			entity.queue_free()
			continue

		# Update node positions and internal logic
		if entity is Hazard:
			entity.update_entity(delta, scroll_speed, normal_scroll_speed, player_position)
		elif entity is TimeShard:
			entity.update_entity(delta, scroll_speed, player_position, is_slow_mode, time_shard_magnet_range)
		elif entity is BoostGate:
			entity.update_entity(delta, scroll_speed)

		# Check off-screen cleanup
		if entity.position.x <= _play_rect().position.x - 180.0:
			entity.queue_free()
			continue

		var entity_rect: Rect2
		if entity is Hazard:
			entity_rect = (entity as Hazard).get_rect()
		elif entity is TimeShard:
			entity_rect = (entity as TimeShard).get_rect()
		elif entity is BoostGate:
			entity_rect = (entity as BoostGate).get_rect()

		if entity is Hazard:
			if not entity.hit and invulnerable_time <= 0.0 and entity_rect.intersects(effective_player_rect):
				entity.hit = true
				entity.passed = true
				_hit_hazard()
				entity.queue_free()
			elif not entity.passed and entity.position.x + entity_rect.size.x * 0.5 < player_position.x:
				entity.passed = true
				_score_hazard_pass(entity, score_multiplier)

			if not entity.hit and not entity.grazed:
				var player_size := Vector2(24.0, 18.0) if is_slow_mode else _player_size()
				var dist_x := maxf(0.0, absf(player_position.x - entity.position.x) - (player_size.x + entity.size.x) * 0.5)
				var dist_y := maxf(0.0, absf(player_position.y - entity.position.y) - (player_size.y + entity.size.y) * 0.5)
				var box_distance := Vector2(dist_x, dist_y).length()
				if box_distance <= active_graze_distance and box_distance > 0.0:
					entity.grazed = true
					_trigger_graze(entity, entity.position)
		else:
			# TimeShard or BoostGate
			if entity_rect.intersects(player_rect):
				if entity is TimeShard and active_mode != SpeedMode.SLOW and not entity.ultimate_shard:
					if not entity.locked_hint:
						entity.locked_hint = true
						_add_floaty_text("减速吸收", entity.position, Color(0.45, 0.78, 1.0))
					continue
				entity.hit = true
				entity.passed = true
				_collect_entity(entity, score_multiplier)
				entity.queue_free()

func _score_hazard_pass(entity: Hazard, score_multiplier: float) -> void:
	var pos := entity.position
	var size := entity.size
	var vertical_gap := absf(pos.y - player_position.y) - (size.y + _player_size().y) * 0.5
	if not entity.hit:
		time_left = minf(time_left + perfect_column_time_bonus, max_time_seconds)
	if vertical_gap < near_miss_gap:
		score += near_miss_score * score_multiplier
		if active_mode == SpeedMode.FAST:
			time_left = minf(time_left + near_miss_fast_time_bonus, max_time_seconds)
			_add_combo(1)

func _collect_entity(entity: Node2D, score_multiplier: float) -> void:
	if entity is TimeShard:
		time_left = minf(time_left + time_shard_bonus_seconds, max_time_seconds)
		score += 260.0 * score_multiplier
		_add_combo(1)
		_add_floaty_text("+TIME", entity.position, Color(0.25, 0.95, 1.0))
		_play_sound(collect_sound)
		_pulse(0.08, 2.0)
	elif entity is BoostGate:
		time_left = minf(time_left + 1.8, max_time_seconds)
		score += 500.0 * score_multiplier
		_add_combo(2)
		boost_catapult_time = 0.7
		boost_catapult_velocity = 950.0
		_add_floaty_text("BOOST!", entity.position, Color(1.0, 0.72, 0.18))
		_play_sound(collect_sound)
		_pulse(0.15, 6.0)

func _hit_hazard() -> void:
	if near_death_grace_timer > 0.0:
		return

	lives -= 1
	if lives <= 0:
		lives = 0
		near_death_grace_timer = 3.0
		_add_floaty_text("濒死挣扎!", player_position, Color(1.0, 0.2, 0.2))
		_play_sound(hit_sound)
		_pulse(0.5, 30.0)
		hit_flash_time = 0.3
	else:
		score = maxf(score - 120.0, 0.0)
		_break_combo()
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
	if is_slow:
		time_left = minf(time_left + slow_graze_time_bonus, max_time_seconds)
		_add_combo(1)
	score += (300.0 if is_slow else 190.0) * _get_total_score_multiplier()
	var text := "充能 +%d" % int(gain) if gain > 0.0 else "擦边得分"
	_add_floaty_text(text, at_position, Color(0.2, 1.0, 0.4) if is_slow else Color(1.0, 0.78, 0.25))

	var subtype: String = entity.subtype
	if subtype == "unstable" and active_mode == SpeedMode.FAST:
		entity.hit = true
		_trigger_unstable_explosion(at_position)
		entity.queue_free()

	var spark_count := 10 if is_slow else 6
	for i in range(spark_count):
		var angle := rng.randf_range(0.0, TAU)
		var speed := rng.randf_range(120.0, 280.0) if is_slow else rng.randf_range(90.0, 200.0)
		_spawn_particle(at_position, Vector2(cos(angle), sin(angle)) * speed, Color(0.1, 1.0, 0.45, 0.9), 0.45)

	if collect_sound != null:
		collect_sound.pitch_scale = 1.8 if is_slow else 1.5
		_play_sound(collect_sound)

func _trigger_unstable_explosion(center: Vector2) -> void:
	var radius := unstable_explosion_radius * unstable_radius_scale
	score += unstable_explosion_score * unstable_score_scale * _get_total_score_multiplier()
	_add_combo(3)
	_add_floaty_text("CHAIN!", center, Color(1.0, 0.55, 0.95))
	_pulse(0.22, 14.0)
	shockwave_active = true
	shockwave_radius = 0.0
	shockwave_center = center

	for entity in entities:
		if entity is Hazard and not entity.hit:
			var pos: Vector2 = entity.position
			if pos.distance_to(center) <= radius:
				entity.queue_free()
				_spawn_time_shard_at(pos, 0.18, true, false)
				for i in range(5):
					var angle := rng.randf_range(0.0, TAU)
					_spawn_particle(pos, Vector2(cos(angle), sin(angle)) * rng.randf_range(80.0, 180.0), Color(1.0, 0.45, 0.9, 0.85), 0.36)

func _trigger_time_burst() -> void:
	if near_death_grace_timer > 0.0:
		near_death_grace_timer = 0.0
		lives = 1
		_add_floaty_text("时空复苏!", player_position, Color(0.2, 1.0, 0.4))
		invulnerable_time = 1.5
		rescue_flash_time = 0.45
		rescue_slowmo_timer = 0.6

	energy = 0.0
	if hit_sound != null:
		hit_sound.pitch_scale = 0.55
		_play_sound(hit_sound)
	_pulse(0.75, 22.0)
	shockwave_active = true
	shockwave_radius = 0.0
	shockwave_center = player_position
	_add_floaty_text("TIME BURST!", player_position, Color(0.25, 0.95, 1.0))

	var play := _play_rect()
	for entity in entities:
		var pos: Vector2 = entity.position
		if pos.x > play.position.x - 50.0:
			if entity is Hazard:
				entity.queue_free()
				_spawn_time_shard_at(pos, 0.15, true, true)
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

	var ChosenName = String(chosen["name"])
	evolution_stage += 1
	next_evolution_score += evolution_score_step
	evolution_pending = false
	selected_equipment.append(choice_id)
	_add_floaty_text(ChosenName, player_position, Color(1.0, 0.86, 0.55))

func _apply_evolution_choice(index: int) -> void:
	if index < 0 or index >= evolution_choices.size():
		return
	_apply_equipment_choice(index)

func _update_ui() -> void:
	if hud == null:
		return
		
	var overdrive_pressure := clampf((fast_overdrive_time - fast_overdrive_grace) / 2.0, 0.0, 1.0)
	var timer_rate := _get_timer_rate()
	var score_multiplier := _get_total_score_multiplier()
	
	hud.update_time(time_left)
	hud.update_score(score, best_score)
	hud.update_mode(active_mode, time_throttle, timer_rate, overdrive_pressure, _get_score_multiplier())
	hud.update_combo(combo_stacks, max_combo_stacks, combo_timer, combo_window_seconds, _get_combo_multiplier(), get_process_delta_time())
	hud.update_hearts(lives)
	hud.update_near_death(near_death_grace_timer)

	if tutorial_active:
		hud.show_tutorial_ui()
	elif evolution_pending:
		hud.show_evolution_ui(evolution_choices)
	elif game_over:
		hud.show_game_over_ui(score)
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

func _draw_floaty_texts() -> void:
	for ft in floaty_texts:
		var alpha := clampf(float(ft["life"]) / float(ft["max_life"]), 0.0, 1.0)
		var base_color: Color = ft["color"]
		var c := Color(base_color.r, base_color.g, base_color.b, base_color.a * alpha)
		draw_string(default_font, Vector2(ft["pos"]), String(ft["text"]), HORIZONTAL_ALIGNMENT_CENTER, -1, 14, c)

func _draw_energy_bar() -> void:
	var play := _play_rect()
	var bar_rect := Rect2(play.position.x, play.end.y + 10.0, play.size.x, 8.0)
	draw_rect(bar_rect, Color(0.08, 0.1, 0.13, 0.9))
	draw_rect(bar_rect, Color(0.24, 0.28, 0.34, 0.4), false, 1.0)
	var fill_width := play.size.x * (energy / max_energy)
	var fill_color := Color(0.2, 1.0, 0.4) if energy < max_energy else Color(1.0, 0.8, 0.2)
	if energy >= max_energy:
		fill_color = Color(1.0, 1.0, 1.0) if int(Time.get_ticks_msec() / 150.0) % 2 == 0 else Color(0.25, 0.95, 1.0)
	draw_rect(Rect2(bar_rect.position, Vector2(fill_width, bar_rect.size.y)), fill_color)
	var label_text := "能量：%d%%  [ 擦边充能，满后按 E 释放时间爆发 ]" % int(energy)
	if energy >= max_energy:
		label_text = "能量：100%  [ 按 E 释放时间爆发 ]"
	draw_string(default_font, bar_rect.position + Vector2(10.0, -4.0), label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, fill_color)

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
	floaty_texts.append({
		"text": p_text,
		"pos": p_pos,
		"color": p_color,
		"life": 0.8,
		"max_life": 0.8,
	})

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
	if fast_overdrive_time > fast_overdrive_grace:
		var overdrive_pressure := clampf((fast_overdrive_time - fast_overdrive_grace) / 2.0, 0.0, 1.0)
		overdrive_shake = overdrive_pressure * 6.8

	var total_shake := base_shake + overdrive_shake
	if total_shake > 0.0:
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

func _save_best_score() -> void:
	var config := ConfigFile.new()
	config.set_value("save", "best_score", best_score)
	config.save(SAVE_PATH)
