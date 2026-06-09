class_name RunStartCoordinator2D
extends RefCounted


func start_run(run_loop: Node, show_tutorial := false) -> void:
	run_loop.run_end_coordinator.reset()
	run_loop.upgrade_presentation_coordinator.reset()
	var should_complete_onboarding_guidance: bool = bool(run_loop._should_complete_onboarding_hub_guidance(show_tutorial))
	if run_loop.run_telemetry_debug != null:
		run_loop.run_telemetry_debug.reset_run()
	if run_loop.screen_effects != null and run_loop.screen_effects.has_method("reset_run_end_sequence"):
		run_loop.screen_effects.reset_run_end_sequence()
	if run_loop.mission_system != null and run_loop.mission_system.has_method("flush_progress"):
		run_loop.mission_system.flush_progress()
	for child in run_loop.entity_container.get_children():
		child.queue_free()
	run_loop.run_state.reset(run_loop.config, show_tutorial, run_loop._run_modifiers)
	if run_loop.distance_system != null and run_loop.distance_system.has_method("reset"):
		run_loop.distance_system.reset()
	if run_loop.route_segment != null and run_loop.route_segment.has_method("reset"):
		run_loop.route_segment.reset()
	if run_loop.run_loot != null and run_loop.run_loot.has_method("reset"):
		run_loop.run_loot.reset()
	run_loop.time_mode.reset()
	run_loop.reward.reset()
	if run_loop.upgrade_system != null:
		run_loop.upgrade_system.reset()
	if run_loop.spawn_telegraph != null and run_loop.spawn_telegraph.has_method("reset"):
		run_loop.spawn_telegraph.reset()
	run_loop.spawn.reset()
	run_loop.interaction.reset()
	if run_loop.timeline_rewind != null:
		run_loop.timeline_rewind.reset()
	if run_loop.death_wall != null:
		run_loop.death_wall.reset(run_loop._play_rect())
	if run_loop.tutorial_system != null:
		if show_tutorial and run_loop.tutorial_system.has_method("start"):
			run_loop.tutorial_system.start()
		elif run_loop.tutorial_system.has_method("stop"):
			run_loop.tutorial_system.stop()
	if run_loop.mission_system != null:
		if show_tutorial and run_loop.mission_system.has_method("stop"):
			run_loop.mission_system.stop()
		elif run_loop.mission_system.has_method("start_run"):
			run_loop.mission_system.start_run()
	if should_complete_onboarding_guidance:
		run_loop.progression.complete_onboarding_hub_guidance()
	run_loop.input.gameplay_input_enabled = true
	run_loop.player.reset(Vector2(run_loop._play_rect().position.x + run_loop._player_float(&"player_home_x", 180.0), run_loop._play_rect().get_center().y))
