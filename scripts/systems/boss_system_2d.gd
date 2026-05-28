class_name BossSystem2D
extends Node

signal boss_started(boss)
signal boss_finished(boss)

var catalog: Resource
var spawn_system: Node
var reward: Node
var run_state: Node
var current_boss: Resource
var boss_actor
var completed_boss_ids: Array[StringName] = []
var attack_timer := 0.0
var pattern_index := 0


func configure(p_catalog: Resource, refs: Dictionary) -> void:
	catalog = p_catalog
	spawn_system = refs.get("spawn_system")
	reward = refs.get("reward")
	run_state = refs.get("run_state")


func reset() -> void:
	current_boss = null
	boss_actor = null
	completed_boss_ids.clear()
	attack_timer = 0.0
	pattern_index = 0


func update(delta: float, play_rect: Rect2) -> void:
	if current_boss == null:
		_try_start_boss(play_rect)
		return
	if boss_actor == null or not is_instance_valid(boss_actor):
		_finish_boss()
		return
	attack_timer -= delta
	if attack_timer <= 0.0:
		_spawn_boss_attack(play_rect)


func damage_boss(amount: float) -> void:
	if boss_actor != null and is_instance_valid(boss_actor):
		if boss_actor.apply_damage(amount):
			_finish_boss()


func _try_start_boss(play_rect: Rect2) -> void:
	if catalog == null or reward == null:
		return
	var boss: Resource = catalog.find_boss_for_score(reward.score)
	if boss == null or completed_boss_ids.has(boss.id):
		return
	current_boss = boss
	run_state.start_boss()
	boss_actor = spawn_system.spawn_entity(boss.boss_entity.id, Vector2(play_rect.end.x - 180.0, play_rect.get_center().y))
	if boss_actor != null:
		boss_actor.health = boss.health
	pattern_index = 0
	attack_timer = _current_pattern().initial_delay if _current_pattern() != null else 0.0
	boss_started.emit(boss)


func _spawn_boss_attack(play_rect: Rect2) -> void:
	if spawn_system == null:
		return
	var pattern: Resource = _current_pattern()
	if pattern == null:
		return
	var lane_count: int = maxi(1, pattern.lane_count)
	for lane in pattern.lanes:
		spawn_system.spawn_entity(pattern.bullet_id, Vector2(play_rect.end.x + pattern.spawn_x_offset, lerpf(play_rect.position.y, play_rect.end.y, (float(lane) + 0.5) / float(lane_count))))
	pattern_index = (pattern_index + 1) % maxi(1, current_boss.patterns.size())
	attack_timer = pattern.attack_interval


func _current_pattern() -> Resource:
	if current_boss == null or current_boss.patterns.is_empty():
		return null
	return current_boss.patterns[pattern_index % current_boss.patterns.size()]


func _finish_boss() -> void:
	if current_boss == null:
		return
	completed_boss_ids.append(current_boss.id)
	if reward != null:
		reward.coins += current_boss.coin_reward
	if run_state != null:
		run_state.finish_boss()
	boss_finished.emit(current_boss)
	current_boss = null
	boss_actor = null
