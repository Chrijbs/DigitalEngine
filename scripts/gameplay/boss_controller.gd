class_name BossController
extends Node2D

## Coordinates boss fight lifecycle: spawn, phases, victory, and cleanup.
## Connected from main.gd during boss_fight_active state.

@warning_ignore("unused_signal")
signal boss_defeated()
signal loot_collected()

const BossScript = preload("res://scripts/entities/boss.gd")
const BulletScript = preload("res://scripts/entities/boss_bullet.gd")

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
var laser_cooldown: float = 0.0
var energy_fragment_cooldown: float = 0.0
var stage: int = 0
var current_pattern: int = 0
var sweeping_angle_offset: float = 0.0
var sweeping_direction: float = 1.0

# Laser attack state variables
var laser_active: bool = false
var laser_state: int = 0 # 0 = none, 1 = warning, 2 = firing
var laser_y: float = 0.0
var laser_timer: float = 0.0
var last_play_rect: Rect2
const LASER_THICKNESS: float = 40.0


func start_boss_fight(p_stage: int) -> void:
	stage = p_stage
	active = true
	minion_wave_cooldown = 2.5
	bullet_cooldown = 0.0
	laser_cooldown = 8.0
	energy_fragment_cooldown = 3.0
	laser_active = false
	laser_state = 0

	_spawn_boss()


func _spawn_boss() -> void:
	boss = BossScript.new()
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
	laser_cooldown -= delta
	minion_wave_cooldown -= delta

	var bullet_rate := maxf(0.9 - float(stage) * 0.12, 0.3)
	if bullet_cooldown <= 0.0:
		bullet_cooldown = bullet_rate
		_spawn_bullet_wave(player_pos, play_rect)

	var laser_rate := maxf(8.0 - float(stage) * 1.0, 3.0)
	if laser_cooldown <= 0.0:
		laser_cooldown = laser_rate
		_spawn_laser(play_rect)

	var minion_rate := maxf(6.5 - float(stage) * 0.8, 2.5)
	if minion_wave_cooldown <= 0.0:
		minion_wave_cooldown = minion_rate
		_spawn_minion_wave(play_rect)


func _spawn_bullet_wave(player_pos: Vector2, play_rect: Rect2) -> void:
	if entity_container == null or boss == null:
		return

	match current_pattern:
		0:
			_pattern_fan_spread(player_pos, play_rect)
		1:
			_pattern_targeted_burst(player_pos, play_rect)
		2:
			_pattern_sweeping_fan(player_pos, play_rect)

	current_pattern = (current_pattern + 1) % 3


func _pattern_fan_spread(_player_pos: Vector2, _play_rect: Rect2) -> void:
	var count := 5 + stage * 2
	var spread := PI * 0.35
	var base_angle := -PI

	for i in range(count):
		var angle := base_angle + spread * (float(i) / float(count - 1) - 0.5)
		var bullet: BossBullet = BulletScript.new()
		bullet.position = boss.position + Vector2(-40.0, 0.0)
		bullet.velocity = Vector2.RIGHT.rotated(angle) * (220.0 + float(stage) * 30.0)
		entity_container.add_child(bullet)


func _pattern_targeted_burst(player_pos: Vector2, _play_rect: Rect2) -> void:
	# Calculate angle towards player
	var dir_to_player := (player_pos - boss.position).normalized()
	var base_angle := dir_to_player.angle()

	# Fire a tight 3-5 bullet stream with speed variations (staggered targeted burst)
	var count := 3 + stage
	for i in range(count):
		var bullet: BossBullet = BulletScript.new()
		bullet.position = boss.position + Vector2(-40.0, 0.0)
		# Spread angles slightly around the targeted direction
		var angle_offset := 0.08 * (float(i) - float(count - 1) * 0.5)
		var angle := base_angle + angle_offset
		# Vary speed to stagger them in a line/cluster
		var speed := (200.0 + float(stage) * 25.0) * (1.0 + float(i) * 0.1)
		bullet.velocity = Vector2.RIGHT.rotated(angle) * speed
		entity_container.add_child(bullet)


func _pattern_sweeping_fan(_player_pos: Vector2, _play_rect: Rect2) -> void:
	# Sweep the angle back and forth between -PI - 0.6 and -PI + 0.6
	sweeping_angle_offset += 0.15 * sweeping_direction
	if absf(sweeping_angle_offset) > 0.6:
		sweeping_direction *= -1.0
		sweeping_angle_offset = clampf(sweeping_angle_offset, -0.6, 0.6)

	var count := 3 + stage
	var spread := PI * 0.25
	var base_angle := -PI + sweeping_angle_offset

	for i in range(count):
		var angle := base_angle + spread * (float(i) / float(count - 1) - 0.5)
		var bullet: BossBullet = BulletScript.new()
		bullet.position = boss.position + Vector2(-40.0, 0.0)
		bullet.velocity = Vector2.RIGHT.rotated(angle) * (240.0 + float(stage) * 25.0)
		entity_container.add_child(bullet)


func _spawn_laser(_play_rect: Rect2) -> void:
	if boss == null or player == null:
		return
	laser_active = true
	laser_state = 1 # warning
	laser_timer = 1.0 # 1 second warning
	laser_y = player.position.y # Target the player's current Y position
	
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
			laser_timer = 0.8 # fires for 0.8 seconds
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
	loot = LootPickup.new()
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
