class_name TimeSkillSystem2D
extends Node

var config: Resource
var reward: Node
var time_mode: Node
var interaction: Node
var player: Node
var upgrade_system: Node
var feedback: Node
var audio: Node


func configure(p_config: Resource, refs: Dictionary) -> void:
	config = _resource_property(p_config, &"time_mode_config", p_config) as Resource
	reward = refs.get("reward")
	time_mode = refs.get("time_mode")
	interaction = refs.get("interaction")
	player = refs.get("player")
	upgrade_system = refs.get("upgrade_system")
	feedback = refs.get("feedback")
	audio = refs.get("audio")


func try_snap(play_rect := Rect2(), vertical_axis := 0.0) -> bool:
	if config == null or reward == null or time_mode == null:
		return false
	var cost: float = floor(reward.max_energy * _config_float(&"time_snap_energy_cost_ratio", 0.5))
	if time_mode.has_method("can_snap"):
		if not time_mode.can_snap(reward.energy, cost):
			_skill_denied()
			return false
	elif not time_mode.try_snap(reward.energy, reward.max_energy):
		_skill_denied()
		return false
	var dash_applied := false
	if player != null:
		if player.has_method("apply_safe_forward_dash"):
			dash_applied = bool(player.apply_safe_forward_dash(
				_config_float(&"time_snap_dash_duration", 0.7),
				_config_float(&"time_snap_dash_distance", 420.0),
				_config_float(&"time_snap_dash_max_distance", 720.0),
				play_rect,
				_snap_direction(vertical_axis),
				_config_float(&"time_snap_min_effective_distance", 90.0),
				_config_float(&"time_snap_home_suppression_seconds", 0.55)
			))
	if not dash_applied:
		_skill_denied()
		return false
	if time_mode.has_method("mark_snap_used"):
		time_mode.mark_snap_used()
	reward.energy -= cost
	if player != null and player.has_method("grant_invulnerability"):
		player.grant_invulnerability(_config_float(&"time_snap_invulnerable_seconds", 1.0))
	if reward.has_method("register_snap"):
		reward.register_snap(cost)
	if feedback != null:
		feedback.snap()
	if audio != null:
		audio.play_snap()
	return true


func trigger_burst(force := false) -> bool:
	if config == null or reward == null or interaction == null:
		return false
	if not force:
		if time_mode != null and time_mode.burst_cooldown_remaining > 0.0:
			_skill_denied()
			return false
		if reward.energy < reward.max_energy:
			_skill_denied()
			return false
	reward.energy = 0.0
	if config.time_burst_restore_full_health and player != null and player.has_method("restore_full_health"):
		player.restore_full_health()
	if time_mode != null:
		time_mode.mark_burst_used(force)
	if feedback != null:
		feedback.burst()
	if audio != null:
		audio.play_burst()
	var cleared_hazards: int = interaction.clear_hazards_for_burst()
	if reward.has_method("register_burst"):
		reward.register_burst(cleared_hazards, force)
	if _has_upgrade(&"burst_fever"):
		reward.fever_active = true
	if feedback != null and feedback.has_method("trigger_shockwave") and player != null:
		feedback.trigger_shockwave(player.position)
	return true


func _has_upgrade(upgrade_id: StringName) -> bool:
	return upgrade_system != null and upgrade_system.has_method("has_upgrade") and upgrade_system.has_upgrade(upgrade_id)


func _skill_denied() -> void:
	if feedback != null and feedback.has_method("skill_denied") and player != null and "position" in player:
		feedback.skill_denied(player.position)


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value


func _config_float(property: StringName, fallback: float) -> float:
	return float(_resource_property(config, property, fallback))


func _snap_direction(vertical_axis: float) -> Vector2:
	var y_weight := _config_float(&"time_snap_vertical_direction_weight", 0.45)
	var direction := Vector2(1.0, clampf(vertical_axis, -1.0, 1.0) * y_weight)
	if direction.length_squared() <= 0.001:
		return Vector2.RIGHT
	return direction.normalized()
