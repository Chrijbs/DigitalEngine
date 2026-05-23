class_name BossController
extends Node

## Coordinates boss fight lifecycle: spawn, phases, victory, and cleanup.
## Connected from main.gd during boss_fight_active state.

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

var active: bool = false
var minion_wave_cooldown: float = 0.0
var bullet_cooldown: float = 0.0
var laser_cooldown: float = 0.0
var energy_fragment_cooldown: float = 0.0
var stage: int = 0


func start_boss_fight(p_stage: int) -> void:
	stage = p_stage
	active = true
	minion_wave_cooldown = 2.5
	bullet_cooldown = 0.0
	laser_cooldown = 8.0
	energy_fragment_cooldown = 3.0

	_spawn_boss()


func _spawn_boss() -> void:
	boss = BossScript.new()
	boss._init_for_stage(stage)
	boss.defeated.connect(_on_boss_defeated)
	boss.position = Vector2(1200.0, 360.0)
	entity_container.add_child(boss)


func stop_boss_fight() -> void:
	active = false
	if boss != null and is_instance_valid(boss):
		boss.queue_free()
		boss = null
	if loot != null and is_instance_valid(loot):
		loot.queue_free()
		loot = null


func update(delta: float, player_pos: Vector2, fever_active: bool, speed_mode: int, play_rect: Rect2) -> void:
	if not active:
		return
	if boss == null or not is_instance_valid(boss):
		return

	boss.update_boss(delta, player_pos)

	if not boss.alive:
		_update_loot(delta, player_pos)
		return

	if not boss.arrived:
		return

	# Graze damage
	if fever_active or boss.is_in_graze_range(player_pos):
		boss.apply_graze_damage(speed_mode, fever_active, delta)

	_update_attacks(delta, player_pos, play_rect)
	_update_energy_fragments(delta, player_pos, play_rect)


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

	var count := 5 + stage * 2
	var spread := PI * 0.35
	var base_angle := -PI

	for i in range(count):
		var angle := base_angle + spread * (float(i) / float(count - 1) - 0.5)
		var bullet: BossBullet = BulletScript.new()
		bullet.position = boss.position + Vector2(-40.0, 0.0)
		bullet.velocity = Vector2.RIGHT.rotated(angle) * (220.0 + float(stage) * 30.0)
		bullet.lifetime = 4.0
		entity_container.add_child(bullet)


func _spawn_laser(play_rect: Rect2) -> void:
	if fx_controller != null and boss != null:
		fx_controller.add_floaty_text("!", boss.position + Vector2(-60.0, -40.0), Color(1.0, 0.2, 0.1))


func _spawn_minion_wave(play_rect: Rect2) -> void:
	if entity_container == null or boss == null:
		return

	var count := 2 + int(stage / 2)
	for i in range(count):
		var minion := Hazard.new()
		minion.subtype = "grunt"
		minion.size = Vector2(66.0, 36.0)
		minion.speed_factor = 0.85 + float(stage) * 0.08
		minion.position = boss.position + Vector2(-80.0 - float(i) * 60.0, randf_range(-120.0, 120.0))
		entity_container.add_child(minion)
		# Ensure it gets a hitbox
		minion._ready()


func _update_energy_fragments(delta: float, player_pos: Vector2, play_rect: Rect2) -> void:
	energy_fragment_cooldown -= delta
	if energy_fragment_cooldown <= 0.0:
		energy_fragment_cooldown = maxf(4.0 - float(stage) * 0.3, 1.8)
		if spawn_director != null:
			var y := randf_range(play_rect.position.y + 40.0, play_rect.end.y - 40.0)
			var x := play_rect.position.x + play_rect.size.x * 0.65
			spawn_director.spawn_time_shard_at(Vector2(x, y))


func _on_boss_defeated() -> void:
	loot = LootPickup.new()
	loot.position = boss.position
	loot.collected.connect(_on_loot_collected)
	entity_container.add_child(loot)

	if fx_controller != null and boss != null:
		fx_controller.trigger_shockwave(boss.position)
		fx_controller.add_floaty_text("BOSS DEFEATED!", boss.position, Color(1.0, 0.9, 0.2))
		fx_controller.pulse(0.5, 30.0)

	boss.queue_free()
	boss = null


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
	loot_collected.emit()