class_name BossController
extends Node2D

## Coordinates boss fight lifecycle: spawn, phases, victory, and cleanup.
## Connected from main.gd during boss_fight_active state.

@warning_ignore("unused_signal")
signal boss_defeated()
signal loot_collected()

@export var boss_scene: PackedScene = preload("res://scenes/entities/boss.tscn")
@export var bullet_scene: PackedScene = preload("res://scenes/entities/boss_bullet.tscn")
@export var loot_scene: PackedScene = preload("res://scenes/entities/loot_pickup.tscn")
@export var boss_balance_config: BossBalanceConfig

@export_group("Laser Visuals")
@export var laser_warning_color := Color(1.0, 0.2, 0.1, 0.45)
@export var laser_warning_pulse_speed := 30.0
@export var laser_beam_outer_color := Color(1.0, 0.1, 0.05, 0.85)
@export var laser_beam_core_color := Color(1.0, 0.9, 0.85, 0.95)
@export var laser_beam_pulse_speed := 15.0
@export var laser_beam_mid_thickness_ratio := 0.6
@export var laser_beam_core_thickness_ratio := 0.22

var boss: Boss
var loot: LootPickup
var entity_container: Node2D
var player: Player
var fx_controller: FXController
var spawn_director: SpawnDirector
var reward_manager: RewardManager
var time_controller: TimeController
var collision_reward_resolver: CollisionRewardResolver

var active: bool = false
var minion_wave_cooldown: float = 0.0
var bullet_cooldown: float = 0.0
var energy_fragment_cooldown: float = 0.0
var stage: int = 0
var attack_stage: int = 0
var current_pattern: int = 0
var sweeping_angle_offset: float = 0.0
var sweeping_direction: float = 1.0
var _active_patterns: Array[BossPatternData] = []

# Laser attack state variables — now multi-band zone system
var laser_active: bool = false
var laser_state: int = 0 # 0 = none, 1 = warning, 2 = firing
var laser_warning_timer: float = 0.0
var laser_fire_timer: float = 0.0
var _laser_fire_duration: float = 0.8
var laser_bands: Array = [] # Array[Dictionary]: {y, dir, speed}
var laser_sweep_speed_base := 60.0
var laser_elapsed := 0.0
var last_play_rect: Rect2


func _get_laser_thickness() -> float:
	return boss_balance_config.laser_thickness if boss_balance_config != null else 40.0


func start_boss_fight(p_stage: int, pattern_stage := -1) -> void:
	stage = p_stage
	var pattern_source_stage := p_stage if pattern_stage < 0 else pattern_stage
	attack_stage = pattern_source_stage
	active = true
	current_pattern = 0
	minion_wave_cooldown = 2.5
	if attack_stage < 2:
		minion_wave_cooldown = boss_balance_config.stage1_minion_cooldown if boss_balance_config != null else 9999.0
	bullet_cooldown = 0.0
	energy_fragment_cooldown = 3.0
	laser_active = false
	laser_state = 0
	laser_bands.clear()
	sweeping_angle_offset = 0.0
	sweeping_direction = 1.0

	_active_patterns.clear()
	for s in range(pattern_source_stage + 1):
		var path := "res://data/boss/boss_patterns_stage%d.tres" % s
		if ResourceLoader.exists(path):
			var pc := load(path) as BossPatternCollection
			if pc != null:
				_active_patterns.append_array(pc.patterns)

	_spawn_boss()


func _spawn_boss() -> void:
	boss = boss_scene.instantiate()
	boss._init_for_stage(stage)
	boss.defeated.connect(_on_boss_defeated)
	boss.damaged.connect(_on_boss_damaged)
	boss.position = Vector2(boss_balance_config.boss_spawn_x if boss_balance_config != null else 1850.0, 360.0)
	entity_container.add_child(boss)


func _on_boss_damaged(current_hp: float, _max_hp: float) -> void:
	if fx_controller != null and fx_controller.hud != null:
		fx_controller.hud.update_boss_health(current_hp)


func stop_boss_fight() -> void:
	laser_active = false
	laser_state = 0
	laser_bands.clear()
	if boss != null and is_instance_valid(boss):
		boss.queue_free()
		boss = null
	if loot != null and is_instance_valid(loot):
		loot.queue_free()
		loot = null
	if fx_controller != null and fx_controller.hud != null:
		fx_controller.hud.show_boss_health(false)
	queue_redraw()


func update(delta: float, player_pos: Vector2, _fever_active: bool, _speed_mode: TimeController.SpeedMode, play_rect: Rect2) -> void:
	if not active:
		return
	if boss == null or not is_instance_valid(boss):
		_update_loot(delta, player_pos)
		queue_redraw()
		return

	last_play_rect = play_rect
	boss.update_boss(delta, player_pos)

	if not boss.alive:
		_update_loot(delta, player_pos)
		return

	if not boss.arrived:
		return

	# Proximity graze damage is removed, boss only takes damage from bullet graze and bursts.

	_update_attacks(delta, player_pos, play_rect)
	_update_laser(delta, player_pos)
	# _update_energy_fragments(delta, player_pos, play_rect)
	queue_redraw()


func _update_attacks(delta: float, player_pos: Vector2, play_rect: Rect2) -> void:
	bullet_cooldown -= delta

	var stage_density := 1.0 + float(attack_stage) * 0.4
	var bullet_rate := maxf(0.9 - float(attack_stage) * 0.12, 0.25) / stage_density
	if bullet_cooldown <= 0.0:
		bullet_cooldown = bullet_rate
		_spawn_bullet_wave(player_pos, play_rect)

	if attack_stage >= 2:
		minion_wave_cooldown -= delta
	if attack_stage >= 2 and minion_wave_cooldown <= 0.0:
		minion_wave_cooldown = boss_balance_config.stage2_minion_cooldown if boss_balance_config != null else 4.0
		_spawn_minion_wave(play_rect)


func _spawn_bullet_wave(player_pos: Vector2, play_rect: Rect2) -> void:
	if entity_container == null or boss == null:
		return
	if _active_patterns.is_empty():
		return

	# Filter out laser patterns if laser is already active
	var available_patterns := _active_patterns
	if laser_active:
		available_patterns = _active_patterns.filter(func(p): return p.pattern_type != BossPatternData.PatternType.LASER)

	if available_patterns.is_empty():
		return

	var pattern: BossPatternData = available_patterns.pick_random()
	_spawn_pattern(pattern, player_pos, play_rect)


func _spawn_pattern(pattern: BossPatternData, player_pos: Vector2, _play_rect: Rect2) -> void:
	match pattern.pattern_type:
		BossPatternData.PatternType.FAN_SPREAD:
			_spawn_fan_spread(pattern)
		BossPatternData.PatternType.TARGETED_BURST:
			_spawn_targeted_burst(pattern, player_pos)
		BossPatternData.PatternType.SWEEPING_FAN:
			_spawn_sweeping_fan(pattern)
		BossPatternData.PatternType.LASER:
			_spawn_pattern_laser(pattern)


func _spawn_fan_spread(pattern: BossPatternData) -> void:
	var mult := _bullet_count_multiplier()
	var count := pattern.bullet_count * mult
	var base_angle := -PI
	for i in range(count):
		var angle := base_angle + pattern.spread_angle * (float(i) / float(count - 1) - 0.5) if count > 1 else base_angle
		var bullet: BossBullet = bullet_scene.instantiate()
		bullet.position = boss.position + Vector2(-40.0, 0.0)
		bullet.velocity = Vector2.RIGHT.rotated(angle) * pattern.bullet_speed
		entity_container.add_child(bullet)


func _spawn_targeted_burst(pattern: BossPatternData, player_pos: Vector2) -> void:
	var mult := _bullet_count_multiplier()
	var count := pattern.bullet_count * mult
	var dir_to_player := (player_pos - boss.position).normalized()
	var base_angle := dir_to_player.angle()
	for i in range(count):
		var bullet: BossBullet = bullet_scene.instantiate()
		bullet.position = boss.position + Vector2(-40.0, 0.0)
		var angle_offset := 0.08 * (float(i) - float(count - 1) * 0.5)
		var angle := base_angle + angle_offset
		var speed := pattern.bullet_speed * (1.0 + float(i) * 0.1)
		bullet.velocity = Vector2.RIGHT.rotated(angle) * speed
		entity_container.add_child(bullet)


func _spawn_sweeping_fan(pattern: BossPatternData) -> void:
	var mult := _bullet_count_multiplier()
	var count := pattern.bullet_count * mult
	sweeping_angle_offset += pattern.sweep_speed * sweeping_direction
	if absf(sweeping_angle_offset) > pattern.sweep_arc:
		sweeping_direction *= -1.0
		sweeping_angle_offset = clampf(sweeping_angle_offset, -pattern.sweep_arc, pattern.sweep_arc)

	var base_angle := -PI + sweeping_angle_offset
	for i in range(count):
		var angle := base_angle + pattern.spread_angle * (float(i) / float(count - 1) - 0.5) if count > 1 else base_angle
		var bullet: BossBullet = bullet_scene.instantiate()
		bullet.position = boss.position + Vector2(-40.0, 0.0)
		bullet.velocity = Vector2.RIGHT.rotated(angle) * pattern.bullet_speed
		entity_container.add_child(bullet)


func _spawn_pattern_laser(pattern: BossPatternData) -> void:
	if boss == null:
		return
	laser_active = true
	laser_state = 1
	laser_warning_timer = pattern.laser_warning_duration
	_laser_fire_duration = pattern.laser_fire_duration
	laser_elapsed = 0.0
	laser_bands.clear()

	var play_rect := last_play_rect
	var top_edge := play_rect.position.y
	var bottom_edge := play_rect.end.y

	laser_bands.append({"y": top_edge, "graze_cooldown": 0.0})
	laser_bands.append({"y": bottom_edge, "graze_cooldown": 0.0})

	if fx_controller != null:
		fx_controller.add_floaty_text("!", boss.position + Vector2(-60.0, -40.0), Color(1.0, 0.2, 0.1))


func _update_laser(delta: float, player_pos: Vector2) -> void:
	if not laser_active:
		return

	var play_rect := last_play_rect
	var play_h := play_rect.size.y if play_rect.size.y > 0 else 620.0
	var top_edge := play_rect.position.y
	var bottom_edge := play_rect.end.y

	if laser_state == 1:
		# Warning phase
		laser_warning_timer -= delta
		if laser_bands.size() >= 2:
			laser_bands[0]["y"] = top_edge
			laser_bands[1]["y"] = bottom_edge
		if laser_warning_timer <= 0.0:
			laser_state = 2 # fire!
			laser_fire_timer = _laser_fire_duration
			laser_elapsed = 0.0
			if fx_controller != null:
				fx_controller.pulse(0.2, 10.0)
	elif laser_state == 2:
		# Firing phase — move bands, check collisions
		laser_fire_timer -= delta
		laser_elapsed += delta
		
		var center_y := play_rect.position.y + play_h * 0.5
		var target_a := center_y - play_h / 6.0
		var target_b := center_y + play_h / 6.0
		var progress := clampf(laser_elapsed / _laser_fire_duration, 0.0, 1.0)

		if laser_bands.size() >= 2:
			laser_bands[0]["y"] = lerp(top_edge, target_a, progress)
			laser_bands[1]["y"] = lerp(bottom_edge, target_b, progress)

		for band in laser_bands:
			var b := band as Dictionary
			b["graze_cooldown"] = maxf(0.0, float(b.get("graze_cooldown", 0.0)) - delta)

			if player != null and player.health_component != null and not player.health_component.is_invulnerable():
				var laser_y: float = b["y"]
				var player_y: float = player_pos.y
				var half_thickness := _get_laser_thickness() * 0.5

				# Get speed mode to determine sizes and graze distances
				var is_slow_mode := false
				if time_controller != null:
					is_slow_mode = time_controller.get_speed_mode() == TimeController.SpeedMode.SLOW
				
				var player_half_h := 9.0 if is_slow_mode else player.get_size().y * 0.5
				
				# Get active graze distance
				var active_graze_distance := 38.0
				if player.run_balance != null:
					active_graze_distance = player.run_balance.slow_graze_distance if is_slow_mode else player.run_balance.normal_graze_distance

				var dist := absf(player_y - laser_y)
				var collision_dist := half_thickness + player_half_h
				var graze_dist := collision_dist + active_graze_distance

				if dist < collision_dist:
					if collision_reward_resolver != null:
						collision_reward_resolver._hit_hazard(null)
				elif dist < graze_dist and float(b.get("graze_cooldown", 0.0)) <= 0.0:
					b["graze_cooldown"] = 0.25
					if collision_reward_resolver != null:
						collision_reward_resolver.trigger_laser_graze(player_pos)

		if laser_fire_timer <= 0.0:
			laser_active = false
			laser_state = 0
			laser_bands.clear()


func _spawn_minion_wave(_play_rect: Rect2) -> void:
	if entity_container == null or boss == null or spawn_director == null:
		return

	var count := randi_range(1, 2)
	var minion_size := boss_balance_config.minion_size if boss_balance_config != null else Vector2(66.0, 36.0)
	var minion_speed := boss_balance_config.minion_speed_base if boss_balance_config != null else 0.85
	for i in range(count):
		var spawn_pos := Vector2(_play_rect.end.x + 60.0 + float(i) * 48.0, randf_range(_play_rect.position.y + 60.0, _play_rect.end.y - 60.0))
		var subtype := String(["grunt", "rusher", "missile"].pick_random())
		var minion := spawn_director.create_enemy(subtype, spawn_pos)
		if minion == null:
			continue
		entity_container.add_child(minion)
		minion.size = minion_size
		minion.speed_factor = minion_speed + float(stage) * 0.08
		spawn_director.apply_runtime_enemy_modifiers(minion)
		_sync_minion_hitbox(minion)


func _bullet_count_multiplier() -> int:
	return 2


func _sync_minion_hitbox(minion: Hazard) -> void:
	var hb := minion.get_node_or_null("HitboxComponent") as HitboxComponent
	if hb == null:
		return
	var shape_node := hb.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node != null and shape_node.shape is RectangleShape2D:
		(shape_node.shape as RectangleShape2D).size = minion.size


func _update_energy_fragments(delta: float, _player_pos: Vector2, play_rect: Rect2) -> void:
	energy_fragment_cooldown -= delta
	if energy_fragment_cooldown <= 0.0:
		energy_fragment_cooldown = maxf(4.0 - float(stage) * 0.3, 1.8)
		if spawn_director != null:
			var y := randf_range(play_rect.position.y + 40.0, play_rect.end.y - 40.0)
			var x := play_rect.position.x + play_rect.size.x * 0.65
			spawn_director.spawn_time_shard_at(Vector2(x, y), 1.0, true, false)


func _on_boss_defeated() -> void:
	loot = loot_scene.instantiate()
	loot.position = boss.position
	loot.collected.connect(_on_loot_collected)
	entity_container.add_child(loot)

	if fx_controller != null and boss != null:
		fx_controller.trigger_shockwave(boss.position)
		fx_controller.add_floaty_text("BOSS DEFEATED!", boss.position, Color(1.0, 0.9, 0.2))
		fx_controller.pulse(0.5, 30.0)
		if fx_controller.hud != null:
			fx_controller.hud.show_boss_health(false)

	boss.queue_free()
	boss = null
	laser_active = false
	laser_state = 0
	laser_bands.clear()
	queue_redraw()

	# Mark all boss bullets as dying — they fade out and become harmless
	if entity_container != null:
		for child in entity_container.get_children():
			if child is BossBullet:
				child.mark_dying()


func _update_loot(delta: float, player_pos: Vector2) -> void:
	if loot == null or not is_instance_valid(loot):
		return

	loot.update_pickup(delta, player_pos)

	if loot.check_collected(player_pos):
		_on_loot_collected()


func _on_loot_collected() -> void:
	if loot != null and is_instance_valid(loot):
		loot.queue_free()
		loot = null
	active = false
	queue_redraw()
	loot_collected.emit()


func _draw() -> void:
	if not active or not laser_active:
		return

	var start_x := last_play_rect.position.x
	var end_x := last_play_rect.end.x

	for band in laser_bands:
		var y: float = band["y"]
		if laser_state == 1:
			var pulse_alpha := laser_warning_color.a + 0.25 * sin(Time.get_ticks_msec() / laser_warning_pulse_speed)
			var col := Color(laser_warning_color.r, laser_warning_color.g, laser_warning_color.b, pulse_alpha)
			draw_line(Vector2(start_x, y), Vector2(end_x, y), col, 2.0)
			draw_line(Vector2(start_x, y - 8.0), Vector2(end_x, y - 8.0), col * 0.5, 1.0)
			draw_line(Vector2(start_x, y + 8.0), Vector2(end_x, y + 8.0), col * 0.5, 1.0)
		elif laser_state == 2:
			var pulse := 0.85 + 0.15 * sin(Time.get_ticks_msec() / laser_beam_pulse_speed)
			var thickness := _get_laser_thickness() * pulse
			var beam_color := laser_beam_outer_color
			var core_color := laser_beam_core_color
			draw_line(Vector2(start_x, y), Vector2(end_x, y), beam_color, thickness)
			draw_line(Vector2(start_x, y), Vector2(end_x, y), beam_color * 1.2, thickness * laser_beam_mid_thickness_ratio)
			draw_line(Vector2(start_x, y), Vector2(end_x, y), core_color, thickness * laser_beam_core_thickness_ratio)
