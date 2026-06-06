class_name TimelineRewindSystem2D
extends Node

signal rewind_started()
signal rewind_finished()

enum Phase { IDLE, SLOWDOWN, PLAYBACK }

var config: Resource
var rewind_config: Resource
var player: Node
var entity_container: Node2D
var spawn_system: Node
var reward: Node

var _phase := Phase.IDLE
var _clock := 0.0
var _phase_timer := 0.0
var _history: Array[Dictionary] = []
var _start_time := 0.0
var _target_time := 0.0
var _absent_actor_ids := {}
var _collected_actor_ids := {}
var _last_ticks_msec := 0.0


func configure(p_config: Resource, refs: Dictionary) -> void:
	config = p_config
	rewind_config = config.rewind_config if config != null else null
	player = refs.get("player")
	entity_container = refs.get("entity_container")
	spawn_system = refs.get("spawn_system")
	reward = refs.get("reward")


func reset() -> void:
	_phase = Phase.IDLE
	_clock = 0.0
	_phase_timer = 0.0
	_history.clear()
	_absent_actor_ids.clear()
	_collected_actor_ids.clear()


func is_rewinding() -> bool:
	return _phase != Phase.IDLE


func capture(delta: float) -> void:
	if is_rewinding() or rewind_config == null:
		return
	_clock += delta
	_history.append(_make_snapshot(_clock))
	var keep_after: float = _clock - rewind_config.history_seconds
	while _history.size() > 1 and float(_history.front().get("time", 0.0)) < keep_after:
		_history.pop_front()


func request_rewind() -> bool:
	if is_rewinding() or rewind_config == null or _history.is_empty():
		return false
	_start_time = _clock
	_target_time = maxf(_history.front().get("time", 0.0), _start_time - rewind_config.rewind_seconds)
	_phase = Phase.SLOWDOWN
	_phase_timer = 0.0
	_last_ticks_msec = float(Time.get_ticks_msec())
	_absent_actor_ids.clear()
	if reward != null and reward.has_method("register_fever_rewind"):
		reward.register_fever_rewind()
	rewind_started.emit()
	return true


func mark_collected_actor(actor) -> void:
	var actor_id := _actor_timeline_id(actor)
	if actor_id == 0:
		return
	_collected_actor_ids[actor_id] = true


func update_rewind(_delta: float) -> void:
	if _phase == Phase.IDLE or rewind_config == null:
		return
	var delta := _real_delta()
	match _phase:
		Phase.SLOWDOWN:
			_phase_timer += delta
			if _phase_timer >= rewind_config.slowdown_seconds:
				_phase = Phase.PLAYBACK
				_phase_timer = 0.0
		Phase.PLAYBACK:
			_phase_timer += delta
			var progress := clampf(_phase_timer / maxf(0.01, rewind_config.playback_seconds), 0.0, 1.0)
			var eased := pow(progress, rewind_config.playback_ease_power)
			var sample_time := lerpf(_start_time, _target_time, eased)
			_apply_sample(sample_time, progress >= 1.0)
			if progress >= 1.0:
				_finish_rewind()


func _make_snapshot(time_value: float) -> Dictionary:
	var actors := {}
	for actor in _actors():
		if actor.has_method("get_timeline_state"):
			var state: Dictionary = actor.get_timeline_state()
			var actor_id := int(state.get("timeline_id", actor.get_instance_id()))
			actors[actor_id] = state
	var player_state := {}
	if player != null and player.has_method("get_timeline_state"):
		player_state = player.get_timeline_state()
	return {
		"time": time_value,
		"player": player_state,
		"actors": actors,
	}


func _apply_sample(sample_time: float, final_sample: bool) -> void:
	var pair := _find_sample_pair(sample_time)
	if pair.is_empty():
		return
	var previous: Dictionary = pair[0]
	var next: Dictionary = pair[1]
	var t := _sample_blend(previous, next, sample_time)
	_apply_player_state(previous, next, t)
	_apply_actor_states(previous, next, t, final_sample)


func _apply_player_state(previous: Dictionary, next: Dictionary, t: float) -> void:
	if player == null or not player.has_method("apply_timeline_state"):
		return
	var previous_state: Dictionary = previous.get("player", {})
	var next_state: Dictionary = next.get("player", previous_state)
	if previous_state.is_empty():
		return
	player.apply_timeline_state(_blend_state(previous_state, next_state, t))


func _apply_actor_states(previous: Dictionary, next: Dictionary, t: float, final_sample: bool) -> void:
	var previous_actors: Dictionary = previous.get("actors", {})
	var next_actors: Dictionary = next.get("actors", previous_actors)
	_revive_missing_actors(previous_actors, next_actors)
	for actor in _actors():
		var actor_id := _actor_timeline_id(actor)
		var has_previous := previous_actors.has(actor_id)
		var has_next := next_actors.has(actor_id)
		if not has_previous and not has_next:
			_absent_actor_ids[actor_id] = actor
			actor.visible = false
			if "monitoring" in actor:
				actor.monitoring = false
			continue
		var previous_state: Dictionary = previous_actors.get(actor_id, next_actors.get(actor_id, {}))
		var next_state: Dictionary = next_actors.get(actor_id, previous_state)
		if actor.has_method("apply_timeline_state"):
			actor.apply_timeline_state(_blend_state(previous_state, next_state, t))
		actor.visible = true
		_absent_actor_ids.erase(actor_id)
		if "monitoring" in actor:
			actor.monitoring = true
	if final_sample:
		for actor_id in _absent_actor_ids.keys():
			var actor = _absent_actor_ids[actor_id]
			if is_instance_valid(actor):
				actor.queue_free()


func _revive_missing_actors(previous_actors: Dictionary, next_actors: Dictionary) -> void:
	if spawn_system == null:
		return
	var actor_map := _actor_map()
	for actor_id in _timeline_actor_ids(previous_actors, next_actors):
		if actor_map.has(actor_id):
			continue
		if _collected_actor_ids.has(actor_id):
			continue
		var state: Dictionary = previous_actors.get(actor_id, next_actors.get(actor_id, {}))
		var entity_id := StringName(state.get("entity_id", &""))
		if entity_id == &"":
			continue
		var rewind_position: Vector2 = state.get("position", Vector2.ZERO)
		var actor = spawn_system.spawn_entity(entity_id, rewind_position)
		if actor == null:
			continue
		if "timeline_id" in actor:
			actor.timeline_id = int(actor_id)
		if actor.has_method("apply_timeline_state"):
			actor.apply_timeline_state(state)
		actor.visible = true
		if "monitoring" in actor:
			actor.monitoring = true


func _timeline_actor_ids(previous_actors: Dictionary, next_actors: Dictionary) -> Array:
	var result: Array = []
	for actor_id in previous_actors.keys():
		result.append(actor_id)
	for actor_id in next_actors.keys():
		if not result.has(actor_id):
			result.append(actor_id)
	return result


func _actor_map() -> Dictionary:
	var result := {}
	for actor in _actors():
		result[_actor_timeline_id(actor)] = actor
	return result


func _actor_timeline_id(actor) -> int:
	if actor != null and actor.has_method("ensure_timeline_id"):
		return actor.ensure_timeline_id()
	if actor != null and "timeline_id" in actor and actor.timeline_id != 0:
		return int(actor.timeline_id)
	return actor.get_instance_id() if actor != null else 0


func _finish_rewind() -> void:
	_phase = Phase.IDLE
	_phase_timer = 0.0
	if player != null and player.has_method("grant_invulnerability") and rewind_config != null:
		player.grant_invulnerability(rewind_config.post_rewind_invulnerable_seconds)
	rewind_finished.emit()


func _find_sample_pair(sample_time: float) -> Array:
	if _history.is_empty():
		return []
	if sample_time <= float(_history.front().get("time", 0.0)):
		return [_history.front(), _history.front()]
	for i in range(1, _history.size()):
		if sample_time <= float(_history[i].get("time", 0.0)):
			return [_history[i - 1], _history[i]]
	return [_history.back(), _history.back()]


func _sample_blend(previous: Dictionary, next: Dictionary, sample_time: float) -> float:
	var previous_time := float(previous.get("time", sample_time))
	var next_time := float(next.get("time", sample_time))
	if is_equal_approx(previous_time, next_time):
		return 0.0
	return clampf((sample_time - previous_time) / (next_time - previous_time), 0.0, 1.0)


func _blend_state(previous: Dictionary, next: Dictionary, t: float) -> Dictionary:
	var result := previous.duplicate(true)
	if previous.has("position") and next.has("position"):
		result["position"] = (previous["position"] as Vector2).lerp(next["position"] as Vector2, t)
	if previous.has("velocity") and next.has("velocity"):
		result["velocity"] = (previous["velocity"] as Vector2).lerp(next["velocity"] as Vector2, t)
	for key in next.keys():
		if not result.has(key):
			result[key] = next[key]
	return result


func _actors() -> Array:
	var result: Array = []
	if entity_container == null:
		return result
	for child in entity_container.get_children():
		if child != null and child.has_method("update_actor"):
			result.append(child)
	return result


func _real_delta() -> float:
	var now := float(Time.get_ticks_msec())
	var delta := (now - _last_ticks_msec) / 1000.0
	_last_ticks_msec = now
	return minf(maxf(delta, 0.0), 0.15)
