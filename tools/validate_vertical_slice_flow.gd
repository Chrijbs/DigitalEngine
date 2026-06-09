extends SceneTree

const MAIN_SCENE_PATH := "res://scenes/main/main_2d.tscn"
const BASE_HUB_SCENE_PATH := "res://scenes/meta/base_hub_2d.tscn"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed := load(MAIN_SCENE_PATH) as PackedScene
	_assert(packed != null, "main scene should load")

	var game := packed.instantiate()
	_assert(game != null, "main scene should instantiate")
	root.add_child(game)
	await process_frame

	var progression: Node = game.get_node_or_null("Systems/ProgressionRepository")
	var run_loop: Node = game.get_node_or_null("Systems/RunLoop")
	var run_state: Node = game.get_node_or_null("Systems/RunState")
	var reward: Node = game.get_node_or_null("Systems/RewardSystem")
	var mission_system: Node = game.get_node_or_null("Systems/MissionSystem")
	var summary: Node = game.get_node_or_null("RunSummary")
	_assert(progression != null, "progression repository should exist")
	_assert(run_loop != null, "run loop should exist")
	_assert(run_state != null, "run state should exist")
	_assert(reward != null, "reward system should exist")
	_assert(mission_system != null, "mission system should exist")
	_assert(summary != null, "run summary should exist")

	if progression.has_method("reset_to_new_save"):
		progression.reset_to_new_save()
	if run_loop.has_method("start_run"):
		run_loop.start_run(true)
	await process_frame

	_assert(run_state.phase == RunState2D.Phase.TUTORIAL, "new save should start in tutorial")
	_assert(mission_system.active_missions.is_empty(), "tutorial run should not start missions")

	run_state.time_left = 91.0
	run_state.distance_meters = 42.0
	reward.score = 12345.0
	if reward.has_method("add_coins"):
		reward.add_coins(3)
	else:
		reward.coins = 3

	if game.has_method("_on_tutorial_completed"):
		game.call("_on_tutorial_completed")
	await process_frame

	_assert(bool(progression.tutorial_completed), "tutorial completion should persist")
	_assert(run_state.phase == RunState2D.Phase.PLAYING, "tutorial should flow into the first formal run")
	_assert(run_state.time_left > 88.0, "tutorial completion should not reset remaining time")
	_assert(run_state.distance_meters >= 42.0, "tutorial completion should not reset distance")
	_assert(float(reward.score) >= 12345.0, "tutorial completion should not reset score")
	_assert(int(reward.coins) >= 3, "tutorial completion should not reset collected coins")
	_assert(mission_system.active_missions.is_empty(), "first formal run after tutorial should still have no missions")

	run_state.finish(&"player_dead")
	await process_frame
	if "run_end_coordinator" in run_loop and run_loop.run_end_coordinator != null and run_loop.run_end_coordinator.has_method("_finish_sequence"):
		run_loop.run_end_coordinator.call("_finish_sequence", run_loop)
	elif run_loop.has_method("_finish_run_end_sequence"):
		run_loop.call("_finish_run_end_sequence")
	await process_frame

	_assert(progression.is_onboarding_hub_guidance_pending(), "first formal run should queue hub guidance")
	_assert(summary.visible, "first formal run should open summary")
	var base_button: Button = summary.base_button if "base_button" in summary else null
	var preparation_button: Button = summary.preparation_button if "preparation_button" in summary else null
	_assert(base_button != null and base_button.visible and not base_button.disabled, "summary should offer return to base")
	_assert(preparation_button != null and (not preparation_button.visible or preparation_button.disabled), "summary should block preparation while hub guidance is pending")

	if run_loop.has_method("start_run"):
		run_loop.start_run(false)
	await process_frame

	_assert(not progression.is_onboarding_hub_guidance_pending(), "second run should clear pending hub guidance")
	_assert(progression.is_onboarding_hub_guidance_completed(), "second run should mark hub guidance completed")
	_assert(not mission_system.active_missions.is_empty(), "second run should start persistent missions")
	for state in mission_system.active_missions:
		var mission: Resource = state.get("mission", null)
		_assert(mission != null and int(mission.get(&"difficulty")) == 1, "fresh low-level save should only receive difficulty I missions")

	game.queue_free()
	await process_frame
	await _validate_base_hub_launch_gate()
	print("Vertical slice flow validation passed.")
	quit(0)


func _validate_base_hub_launch_gate() -> void:
	var packed := load(BASE_HUB_SCENE_PATH) as PackedScene
	_assert(packed != null, "base hub scene should load")
	var hub := packed.instantiate()
	_assert(hub != null, "base hub scene should instantiate")
	root.add_child(hub)
	await process_frame
	var progression: Node = hub.get_node_or_null("ProgressionRepository")
	_assert(progression != null, "base hub progression repository should exist")
	if progression.has_method("reset_to_new_save"):
		progression.reset_to_new_save()
	progression.mark_tutorial_completed()
	progression.mark_onboarding_hub_guidance_pending()
	progression.record_run(5000, 20, {"score": 5000, "coins": 20, "settlement_coins": 20})
	_assert(bool(progression.get_pending_return_loot_state().get("claimable", false)), "base hub should have claimable return loot")
	hub.call("_refresh_prompt")
	await process_frame
	var action_label := hub.get_node_or_null("UI/Root/CommandStrip/Margin/HBox/TextStack/ActionLabel") as Label
	_assert(_next_hub_onboarding_action(hub) == &"collector", "hub onboarding should first point to collector recovery")
	_assert(_action_label_matches_next_onboarding_step(hub, action_label), "hub onboarding prompt should match configured collector step, got '%s'" % (action_label.text if action_label != null else "<missing>"))
	_assert(bool(hub.call("_launch_blocked_by_pending_return")), "launch should be blocked while return loot is unclaimed")
	hub.call("_show_launch_blocked_by_pending_return")
	await process_frame
	_assert(action_label != null and action_label.text == _status_text(hub, &"launch_blocked_title", "先回收物资"), "blocked launch should point the player to collector recovery, got '%s'" % (action_label.text if action_label != null else "<missing>"))
	progression.claim_return_loot()
	_assert(not bool(progression.get_pending_return_loot_state().get("claimable", false)), "claim should clear return loot")
	_assert(not bool(hub.call("_launch_blocked_by_pending_return")), "launch should be allowed after return loot claim")
	hub.call("_refresh_prompt")
	await process_frame
	_assert(_next_hub_onboarding_action(hub) == &"hangar", "hub onboarding should continue to hangar after collector claim")
	_assert(_action_label_matches_next_onboarding_step(hub, action_label), "hub onboarding prompt should match configured hangar step, got '%s'" % (action_label.text if action_label != null else "<missing>"))
	hub.call("_mark_onboarding_action_seen", &"hangar")
	hub.call("_mark_onboarding_action_seen", &"mission_board")
	hub.call("_mark_onboarding_action_seen", &"workshop")
	hub.call("_refresh_prompt")
	await process_frame
	_assert(_next_hub_onboarding_action(hub) == &"preparation", "hub onboarding should end by pointing to the launch platform")
	_assert(_action_label_matches_next_onboarding_step(hub, action_label), "hub onboarding prompt should match configured launch step, got '%s'" % (action_label.text if action_label != null else "<missing>"))
	hub.queue_free()
	await process_frame


func _next_hub_onboarding_action(hub: Node) -> StringName:
	if hub == null or not hub.has_method("_onboarding_next_step"):
		return &""
	var step: Dictionary = hub.call("_onboarding_next_step")
	return StringName(String(step.get("action", "")))


func _action_label_matches_next_onboarding_step(hub: Node, action_label: Label) -> bool:
	if hub == null or action_label == null or not hub.has_method("_onboarding_next_step"):
		return false
	if not _hub_onboarding_copy_configured(hub):
		_assert(false, "hub onboarding should use player-facing titles/prompts, not raw action ids")
		return false
	var step: Dictionary = hub.call("_onboarding_next_step")
	return action_label.text == String(step.get("title", ""))


func _hub_onboarding_copy_configured(hub: Node) -> bool:
	if hub == null or not ("config" in hub):
		return false
	var hub_config: Resource = hub.config
	if hub_config == null:
		return false
	var status_config := hub_config.get(&"status_ui_config") as Resource
	if status_config == null:
		return false
	var actions := status_config.get(&"onboarding_step_actions") as Array
	var titles := status_config.get(&"onboarding_step_titles") as PackedStringArray
	var prompts := status_config.get(&"onboarding_step_prompts") as PackedStringArray
	if titles.size() < actions.size() or prompts.size() < actions.size():
		return false
	for i in range(actions.size()):
		if titles[i] == String(actions[i]) or titles[i].strip_edges() == "" or prompts[i].strip_edges() == "":
			return false
	return true


func _status_text(hub: Node, property: StringName, fallback: String) -> String:
	if hub == null or not ("config" in hub):
		return fallback
	var hub_config: Resource = hub.config
	if hub_config == null:
		return fallback
	var status_config := hub_config.get(&"status_ui_config") as Resource
	if status_config == null:
		return fallback
	var value = status_config.get(property)
	return fallback if value == null else String(value)


func _assert(condition: bool, message: String) -> void:
	if condition:
		return
	push_error(message)
	quit(1)
