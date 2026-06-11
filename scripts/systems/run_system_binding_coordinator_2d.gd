class_name RunSystemBindingCoordinator2D
extends RefCounted


func bind_run(run_loop: Node, refs: Dictionary) -> void:
	run_loop.player = refs.get("player")
	run_loop.entity_container = refs.get("entity_container")
	run_loop.run_state = refs.get("run_state")
	run_loop.input = refs.get("input")
	run_loop.time_mode = refs.get("time_mode")
	run_loop.reward = refs.get("reward")
	run_loop.spawn = refs.get("spawn")
	run_loop.spawn_telegraph = refs.get("spawn_telegraph")
	run_loop.distance_system = refs.get("distance_system")
	run_loop.route_segment = refs.get("route_segment")
	run_loop.run_loot = refs.get("run_loot")
	run_loop.interaction = refs.get("interaction")
	run_loop.time_skill = refs.get("time_skill")
	run_loop.timeline_rewind = refs.get("timeline_rewind")
	run_loop.death_wall = refs.get("death_wall")
	run_loop.upgrade_system = refs.get("upgrade_system")
	run_loop.upgrade_choice = refs.get("upgrade_choice")
	run_loop.tutorial_system = refs.get("tutorial_system")
	run_loop.mission_system = refs.get("mission_system")
	run_loop.feedback = refs.get("feedback")
	run_loop.audio = refs.get("audio")
	run_loop.screen_effects = refs.get("screen_effects")
	run_loop.progression = refs.get("progression")
	run_loop._configure_subconfigs()
	run_loop.run_telemetry_debug.configure(run_loop.run_telemetry_config, run_loop.progression, run_loop.catalog)
	run_loop._prepare_loadout()

	run_loop.time_mode.configure(run_loop.config)
	if run_loop.time_mode.has_method("apply_run_modifiers"):
		run_loop.time_mode.apply_run_modifiers(run_loop._run_modifiers)
	if run_loop.distance_system != null and run_loop.distance_system.has_method("configure"):
		run_loop.distance_system.configure(run_loop.config, {
			"run_state": run_loop.run_state,
		})
		if run_loop.distance_system.has_method("apply_run_modifiers"):
			run_loop.distance_system.apply_run_modifiers(run_loop._run_modifiers)
	if run_loop.route_segment != null and run_loop.route_segment.has_method("configure"):
		run_loop.route_segment.configure(run_loop.config, {
			"run_state": run_loop.run_state,
			"route_map_config": run_loop._selected_route_map,
		})
	if run_loop.run_loot != null and run_loop.run_loot.has_method("configure"):
		run_loop.run_loot.configure(run_loop.config, {
			"run_state": run_loop.run_state,
			"route_segment": run_loop.route_segment,
		})
	run_loop.reward.configure(run_loop.config, run_loop._run_modifiers)
	if run_loop.reward.has_method("bind_upgrade_system"):
		run_loop.reward.bind_upgrade_system(run_loop.upgrade_system)
	run_loop.spawn.configure(run_loop.config, run_loop.catalog)
	if run_loop.spawn_telegraph != null and run_loop.spawn_telegraph.has_method("configure"):
		run_loop.spawn_telegraph.configure(run_loop.config)
	if run_loop.spawn.has_method("bind_upgrade_system"):
		run_loop.spawn.bind_upgrade_system(run_loop.upgrade_system)
	if run_loop.spawn.has_method("bind_route_segment"):
		run_loop.spawn.bind_route_segment(run_loop.route_segment)
	if run_loop.spawn.has_method("bind_entity_container"):
		run_loop.spawn.bind_entity_container(run_loop.entity_container)
	if run_loop.spawn.has_method("apply_run_modifiers"):
		run_loop.spawn.apply_run_modifiers(run_loop._run_modifiers)
	if run_loop.upgrade_system != null:
		run_loop.upgrade_system.configure(run_loop.config, run_loop.catalog, run_loop.reward, run_loop._allowed_skill_tree_ids)
		if run_loop.upgrade_system.has_method("apply_run_modifiers"):
			run_loop.upgrade_system.apply_run_modifiers(run_loop._run_modifiers)
	run_loop.interaction.configure(run_loop.config, {
		"player": run_loop.player,
		"reward": run_loop.reward,
		"run_state": run_loop.run_state,
		"time_mode": run_loop.time_mode,
		"spawn_system": run_loop.spawn,
		"upgrade_system": run_loop.upgrade_system,
		"feedback": run_loop.feedback,
		"audio": run_loop.audio,
		"entity_container": run_loop.entity_container,
	})
	if run_loop.interaction.has_method("apply_run_modifiers"):
		run_loop.interaction.apply_run_modifiers(run_loop._run_modifiers)
	if run_loop.time_skill != null:
		run_loop.time_skill.configure(run_loop.config, {
			"reward": run_loop.reward,
			"time_mode": run_loop.time_mode,
			"interaction": run_loop.interaction,
			"player": run_loop.player,
			"spawn_system": run_loop.spawn,
			"upgrade_system": run_loop.upgrade_system,
			"feedback": run_loop.feedback,
			"audio": run_loop.audio,
		})
	if run_loop.timeline_rewind != null:
		run_loop.timeline_rewind.configure(run_loop.config, {
			"player": run_loop.player,
			"entity_container": run_loop.entity_container,
			"spawn_system": run_loop.spawn,
			"reward": run_loop.reward,
		})
	if run_loop.death_wall != null:
		run_loop.death_wall.configure(run_loop.config)
		run_loop.death_wall.damage_dealt.connect(run_loop._on_death_wall_damage)
		run_loop.death_wall.pulse_requested.connect(run_loop._on_death_wall_pulse)
		run_loop.death_wall.particle_spawned.connect(run_loop._on_death_wall_particle)
	if run_loop.feedback != null:
		run_loop.feedback.configure(run_loop.config, {"screen_effects": run_loop.screen_effects})
	if run_loop.audio != null:
		run_loop.audio.configure(run_loop.catalog.audio if run_loop.catalog != null else null)
	if run_loop.player != null:
		run_loop.player.configure(run_loop.config, run_loop._player_data(), run_loop._selected_player_variant, run_loop._run_modifiers)
		if run_loop.player.has_method("bind_upgrade_system"):
			run_loop.player.bind_upgrade_system(run_loop.upgrade_system)
		run_loop.player.died.connect(run_loop._on_player_died)
	if run_loop.input != null:
		run_loop.input.snap_pressed.connect(run_loop._on_snap_pressed)
		run_loop.input.burst_pressed.connect(func(): run_loop.trigger_time_burst(false))
		if run_loop.input.has_signal("pressure_release_pressed"):
			run_loop.input.pressure_release_pressed.connect(run_loop._on_pressure_release_pressed)
		run_loop.input.pause_pressed.connect(run_loop.toggle_pause)
	if run_loop.spawn != null:
		run_loop.spawn.actor_spawned.connect(run_loop._on_actor_spawned)
		if run_loop.spawn_telegraph != null and run_loop.spawn.has_signal("spawn_telegraph_requested") and run_loop.spawn_telegraph.has_method("show_warning"):
			var warning_callback := Callable(run_loop.spawn_telegraph, "show_warning")
			if not run_loop.spawn.is_connected("spawn_telegraph_requested", warning_callback):
				run_loop.spawn.connect("spawn_telegraph_requested", warning_callback)
		if run_loop.spawn_telegraph != null and run_loop.spawn.has_signal("spawn_telegraphs_cleared") and run_loop.spawn_telegraph.has_method("reset"):
			var reset_callback := Callable(run_loop.spawn_telegraph, "reset")
			if not run_loop.spawn.is_connected("spawn_telegraphs_cleared", reset_callback):
				run_loop.spawn.connect("spawn_telegraphs_cleared", reset_callback)
	if run_loop.interaction != null:
		run_loop.interaction.fever_rewind_requested.connect(run_loop._on_fever_rewind_requested)
		if run_loop.interaction.has_signal("pickup_collected"):
			run_loop.interaction.pickup_collected.connect(run_loop._on_pickup_collected)
	if run_loop.time_mode != null:
		run_loop.time_mode.burst_requested.connect(run_loop.trigger_time_burst)
		if run_loop.time_mode.has_signal("fast_overdrive_forced_recovery"):
			run_loop.time_mode.fast_overdrive_forced_recovery.connect(run_loop._on_fast_overdrive_forced_recovery)
	if run_loop.reward != null:
		run_loop.reward.fever_changed.connect(run_loop._on_fever_changed)
	if run_loop.upgrade_system != null:
		run_loop.upgrade_system.upgrade_choices_ready.connect(run_loop._on_upgrade_choices_ready)
		run_loop.upgrade_system.upgrade_choices_rerolled.connect(run_loop._on_upgrade_choices_rerolled)
		run_loop.upgrade_system.upgrade_applied.connect(run_loop._on_upgrade_applied)
	if run_loop.upgrade_choice != null:
		run_loop.upgrade_choice.upgrade_selected.connect(run_loop._on_upgrade_selected)
		run_loop.upgrade_choice.reroll_requested.connect(run_loop._on_upgrade_reroll_requested)
	if run_loop.run_state != null:
		run_loop.run_state.run_finished.connect(run_loop._on_run_finished)
	if run_loop.tutorial_system != null and run_loop.tutorial_system.has_method("configure"):
		run_loop.tutorial_system.configure(run_loop.config, {
			"overlay": refs.get("tutorial_overlay"),
			"reward": run_loop.reward,
			"run_state": run_loop.run_state,
			"time_mode": run_loop.time_mode,
			"spawn": run_loop.spawn,
			"upgrade_system": run_loop.upgrade_system,
			"entity_container": run_loop.entity_container,
		})
	if run_loop.mission_system != null and run_loop.mission_system.has_method("configure"):
		run_loop.mission_system.configure(run_loop.config, {
			"reward": run_loop.reward,
			"progression": run_loop.progression,
			"run_state": run_loop.run_state,
			"route_segment": run_loop.route_segment,
			"run_loot": run_loop.run_loot,
		})
