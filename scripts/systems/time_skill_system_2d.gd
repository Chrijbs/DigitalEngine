class_name TimeSkillSystem2D
extends Node

var config: Resource
var reward: Node
var time_mode: Node
var interaction: Node
var player: Node
var feedback: Node
var audio: Node


func configure(p_config: Resource, refs: Dictionary) -> void:
	config = p_config
	reward = refs.get("reward")
	time_mode = refs.get("time_mode")
	interaction = refs.get("interaction")
	player = refs.get("player")
	feedback = refs.get("feedback")
	audio = refs.get("audio")


func try_snap() -> bool:
	if config == null or reward == null or time_mode == null:
		return false
	if not time_mode.try_snap(reward.energy, reward.max_energy):
		return false
	var cost: float = floor(reward.energy * config.time_snap_energy_cost_ratio)
	reward.energy -= cost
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
			return false
		if reward.energy < reward.max_energy:
			return false
	reward.energy = 0.0
	if player != null and player.has_method("restore_full_health"):
		player.restore_full_health()
	if time_mode != null:
		time_mode.mark_burst_used(force)
	if feedback != null:
		feedback.burst()
	if audio != null:
		audio.play_burst()
	interaction.clear_hazards_for_burst()
	if feedback != null and feedback.has_method("trigger_shockwave") and player != null:
		feedback.trigger_shockwave(player.position)
	return true
