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
var current_pattern: int = 0
var sweeping_angle_offset: float = 0.0
var sweeping_direction: float = 1.0
var _pattern_collection: BossPatternCollection

# Laser attack state variables
var laser_active: bool = false
var laser_state: int = 0 # 0 = none, 1 = warning, 2 = firing
var laser_y: float = 0.0
var laser_timer: float = 0.0
var _laser_fire_duration: float = 0.8  # set by pattern data
var last_play_rect: Rect2
const LASER_THICKNESS: float = 40.0


func start_boss_fight(p_stage: int) -> void:
	stage = p_stage
	active = true
	current_pattern = 0
	minion_wave_cooldown = 2.5
	bullet_cooldown = 0.0
	energy_fragment_cooldown = 3.0
	laser_active = false
	laser_state = 0
	sweeping_angle_offset = 0.0
	sweeping_direction = 1.0

	_pattern_collection = load("res://data/boss/boss_patterns_stage%d.tres" % p_stage) as BossPatternCollection

	_spawn_boss()


func _spawn_boss() -> void:
	boss = boss_scene.instantiate()
	boss._init_for_stage(stage)
	boss.defeated.connect(_on_boss_defeated)
	boss.damaged.connect(_on_boss_damaged)
	boss.position = Vector2(1850.0, 360.0)
	entity_container.add_child(boss)


func _on_boss_damaged(current_hp: float, _max_hp: float) -> void:
	if fx_controller != null and fx_controller.hud != null:
		fx_controller.hud.update_boss_health(current_hp)


func stop_boss_fight() -> void:
	active = false
	laser_active = false
	laser_state = 0
	if boss != null and is_instance_valid(boss):
		boss.queue_free()
		boss = null
	if loot != null and is_instance_valid(loot):
		loot.queue_free()
		loot = null
	if fx_controller != null and fx_controller.hud != null:
		fx_controller.hud.show_boss_health(false)
	queue_redraw()


func update(delta: float, player_pos: Vector2, _fever_active: bool, _speed_mode: int, play_rect: Rect2) -> void:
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
	minion_wave_cooldown -= delta

	var bullet_rate := maxf(0.9 - float(stage) * 0.12, 0.3)
	if bullet_cooldown <= 0.0:
		bullet_cooldown = bullet_rate
		_spawn_bullet_wave(player_pos, play_rect)

	var minion_rate := maxf(6.5 - float(stage) * 0.8, 2.5)
	if minion_wave_cooldown <= 0.0:
		minion_wave_cooldown = minion_rate
		_spawn_minion_wave(play_rect)


func _spawn_bullet_wave(player_pos: Vector2, play_rect: Rect2) -> void:
	if entity_container == null or boss == null:
		return
	if _pattern_collection == null or _pattern_collection.patterns.is_empty():
		return

	var pattern: BossPatternData = _pattern_collection.patterns[current_pattern]
	_spawn_pattern(pattern, player_pos, play_rect)
	current_pattern = (current_pattern + 1) % _pattern_collection.patterns.size()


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
	var base_angle := -PI
	for i in range(pattern.bullet_count):
		var angle := base_angle + pattern.spread_angle * (float(i) / float(pattern.bullet_count - 1) - 0.5) if pattern.bullet_count > 1 else base_angle
		var bullet: BossBullet = bullet_scene.instantiate()
		bullet.position = boss.position + Vector2(-40.0, 0.0)
		bullet.velocity = Vector2.RIGHT.rotated(angle) * pattern.bullet_speed
		entity_container.add_child(bullet)


func _spawn_targeted_burst(pattern: BossPatternData, player_pos: Vector2) -> void:
	var dir_to_player := (player_pos - boss.position).normalized()
	var base_angle := dir_to_player.angle()
	for i in range(pattern.bullet_count):
		var bullet: BossBullet = bullet_scene.instantiate()
		bullet.position = boss.position + Vector2(-40.0, 0.0)
		var angle_offset := 0.08 * (float(i) - float(pattern.bullet_count - 1) * 0.5)
		var angle := base_angle + angle_offset
		var speed := pattern.bullet_speed * (1.0 + float(i) * 0.1)
		bullet.velocity = Vector2.RIGHT.rotated(angle) * speed
		entity_container.add_child(bullet)


func _spawn_sweeping_fan(pattern: BossPatternData) -> void:
	sweeping_angle_offset += pattern.sweep_speed * sweeping_direction
	if absf(sweeping_angle_offset) > pattern.sweep_arc:
		sweeping_direction *= -1.0
		sweeping_angle_offset = clampf(sweeping_angle_offset, -pattern.sweep_arc, pattern.sweep_arc)

	var base_angle := -PI + sweeping_angle_offset
	for i in range(pattern.bullet_count):
		var angle := base_angle + pattern.spread_angle * (float(i) / float(pattern.bullet_count - 1) - 0.5) if pattern.bullet_count > 1 else base_angle
		var bullet: BossBullet = bullet_scene.instantiate()
		bullet.position = boss.position + Vector2(-40.0, 0.0)
		bullet.velocity = Vector2.RIGHT.rotated(angle) * pattern.bullet_speed
		entity_container.add_child(bullet)


func _spawn_pattern_laser(pattern: BossPatternData) -> void:
	if boss == null or player == null:
		return
	laser_active = true
	laser_state = 1
	laser_timer = pattern.laser_warning_duration
	_laser_fire_duration = pattern.laser_fire_duration
	laser_y = player.position.y

	if fx_controller != null:
		fx_controller.add_floaty_text("!", boss.position + Vector2(-60.0, -40.0), Color(1.0, 0.2, 0.1))


func _update_laser(delta: float, player_pos: Vector2) -> void:
	if not laser_active:
		return
		
	laser_timer -= delta
	if laser_state == 1:
		# Warning phase
		if laser_timer <= 0.0:
			laser_state = 2 # fire!
			laser_timer = _laser_fire_duration
			if fx_controller != null:
				fx_controller.pulse(0.2, 10.0)
	elif laser_state == 2:
		# Firing phase - check collision with player
		if player != null and player.health_component != null and not player.health_component.is_invulnerable():
			if absf(player_pos.y - laser_y) < (LASER_THICKNESS * 0.5 + player.get_size().y * 0.5):
				if collision_reward_resolver != null:
					collision_reward_resolver._hit_hazard(null)
		
		if laser_timer <= 0.0:
			laser_active = false
			laser_state = 0


func _spawn_minion_wave(_play_rect: Rect2) -> void:
	if entity_container == null or boss == null:
		return

	var count := 2 + int(float(stage) / 2.0)
	for i in range(count):
		var minion := Hazard.new()
		minion.subtype = "grunt"
		minion.size = Vector2(66.0, 36.0)
		minion.speed_factor = 0.85 + float(stage) * 0.08
		minion.position = boss.position + Vector2(-80.0 - float(i) * 60.0, randf_range(-120.0, 120.0))
		entity_container.add_child(minion)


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

	if laser_state == 1:
		# Warning line: draw a thin dotted or semi-transparent red line
		var col := Color(1.0, 0.2, 0.1, 0.45 + 0.25 * sin(Time.get_ticks_msec() / 30.0))
		draw_line(Vector2(start_x, laser_y), Vector2(end_x, laser_y), col, 2.0)
		draw_line(Vector2(start_x, laser_y - 8.0), Vector2(end_x, laser_y - 8.0), col * 0.5, 1.0)
		draw_line(Vector2(start_x, laser_y + 8.0), Vector2(end_x, laser_y + 8.0), col * 0.5, 1.0)
	elif laser_state == 2:
		# Firing beam: draw a thick glowing laser beam
		var pulse := 0.85 + 0.15 * sin(Time.get_ticks_msec() / 15.0)
		var thickness := LASER_THICKNESS * pulse
		var beam_color := Color(1.0, 0.1, 0.05, 0.85)
		var core_color := Color(1.0, 0.9, 0.85, 0.95)
		# Outer beam
		draw_line(Vector2(start_x, laser_y), Vector2(end_x, laser_y), beam_color, thickness)
		draw_line(Vector2(start_x, laser_y), Vector2(end_x, laser_y), beam_color * 1.2, thickness * 0.6)
		# Inner core
		draw_line(Vector2(start_x, laser_y), Vector2(end_x, laser_y), core_color, thickness * 0.22)
