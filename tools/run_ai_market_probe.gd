extends SceneTree

# Usage:
# D:/Godot/4.6/Godot_v4.6-stable_win64.exe --path D:/Projects/CAA/DigitalEngine/IndieGame/digital-engine --headless --script tools/run_ai_market_probe.gd -- --output D:/tmp/bot_runs.jsonl --runs-per-segment 2 --seconds 180

const MAIN_SCENE_PATH := "res://scenes/main/main_2d.tscn"
const DEFAULT_OUTPUT := "user://market_ai_bot_runs.jsonl"
const DEFAULT_SEGMENTS := [
	"low_patience_newcomer",
	"action_roguelite_player",
	"time_mechanic_player",
	"feel_sensitive_player",
	"content_sensitive_player",
	"creator_driven_player",
]
const SIM_STEP := 1.0 / 30.0
const SAMPLE_INTERVAL := 10.0
const FLUSH_EVERY_STEPS := 30

var _options := {
	"output": DEFAULT_OUTPUT,
	"runs_per_segment": 1,
	"seconds": 180.0,
	"segments": DEFAULT_SEGMENTS.duplicate(),
	"seed": 424242,
}
var _finish_reason := "running"
var _summary_from_signal := {}


func _initialize() -> void:
	_parse_args()
	call_deferred("_run")


func _run() -> void:
	var output_path := _resolve_output_path(String(_options.get("output", DEFAULT_OUTPUT)))
	if not _ensure_output_dir(output_path):
		quit(1)
		return
	var file := FileAccess.open(output_path, FileAccess.WRITE)
	if file == null:
		push_error("AI market probe cannot open output: %s" % output_path)
		quit(1)
		return

	print("=== DigitalEngine AI market probe ===")
	print("output=%s runs_per_segment=%d seconds=%.1f segments=%s" % [
		output_path,
		int(_options.runs_per_segment),
		float(_options.seconds),
		str(_options.segments),
	])

	var run_index := 0
	for segment_id in _options.segments:
		var profile := _bot_profile(String(segment_id))
		for local_index in range(int(_options.runs_per_segment)):
			var seed := int(_options.seed) + run_index * 7919 + local_index * 101
			var record := await _run_single(profile, seed, run_index)
			file.store_line(JSON.stringify(_to_json_safe(record)))
			file.flush()
			run_index += 1

	file.close()
	print("AI market probe wrote %d runs to %s" % [run_index, output_path])
	quit()


func _run_single(profile: Dictionary, seed: int, run_index: int) -> Dictionary:
	_finish_reason = "running"
	_summary_from_signal = {}
	var rng := RandomNumberGenerator.new()
	rng.seed = seed

	var packed_scene := load(MAIN_SCENE_PATH) as PackedScene
	if packed_scene == null:
		push_error("AI market probe cannot load %s" % MAIN_SCENE_PATH)
		return {"error": "cannot_load_main_scene", "segment_id": profile.id, "seed": seed}

	var game := packed_scene.instantiate()
	_prepare_progression(game)
	var run_loop: Node = game.get_node("Systems/RunLoop")
	run_loop.god_mode = bool(profile.get("god_mode", false))
	root.add_child(game)
	await process_frame

	var run_state: Node = game.get_node("Systems/RunState")
	var reward: Node = game.get_node("Systems/RewardSystem")
	var upgrade_system: Node = game.get_node("Systems/UpgradeSystem")
	var hud_presenter: Node = game.get_node("Systems/HudPresenter")
	var input: Node = game.get_node("Systems/InputController")
	var player: Node = game.get_node("World/Player")
	var entity_container: Node = game.get_node("World/EntityContainer")
	var time_skill: Node = game.get_node("Systems/TimeSkillSystem")
	var time_mode: Node = game.get_node("Systems/TimeModeController")

	run_loop.set_process(false)
	hud_presenter.set_process(false)
	input.set_process(false)
	input.gameplay_input_enabled = true

	run_state.run_finished.connect(func(reason: StringName): _finish_reason = String(reason))
	run_loop.run_summary_requested.connect(func(summary: Dictionary): _summary_from_signal = summary.duplicate(true))
	upgrade_system.upgrade_choices_ready.connect(_auto_pick_upgrade.bind(upgrade_system, profile))

	var samples: Array = []
	var bot_stats := _empty_bot_stats()
	var next_sample := SAMPLE_INTERVAL
	var step_count := 0
	var target_y: float = float(player.position.y)
	var max_seconds := float(profile.get("max_seconds", float(_options.seconds)))
	var first_time_control_at := -1.0
	var first_pickup_at := -1.0
	var first_hit_at := -1.0
	var previous_hits := 0.0
	var previous_pickups := 0.0
	var command_state := {
		"fast_hold": 0.0,
		"slow_hold": 0.0,
	}

	while run_state.phase != RunState2D.Phase.GAME_OVER and run_state.survival_time < max_seconds:
		var decision := _decide_input(profile, rng, game, target_y, command_state, SIM_STEP)
		target_y = float(decision.get("target_y", target_y))
		input.vertical_axis = float(decision.get("vertical_axis", 0.0))
		input.fast_pressed = bool(decision.get("fast_pressed", false))
		input.slow_pressed = bool(decision.get("slow_pressed", false))
		_update_bot_stats(bot_stats, decision, SIM_STEP)

		if (input.fast_pressed or input.slow_pressed) and first_time_control_at < 0.0:
			first_time_control_at = run_state.survival_time

		if bool(decision.get("try_burst", false)):
			bot_stats.burst_attempts += 1
			var before_uses := float(reward.get_run_stats().get("burst_uses", 0.0))
			run_loop.trigger_time_burst(false)
			if float(reward.get_run_stats().get("burst_uses", 0.0)) > before_uses:
				bot_stats.burst_successes += 1

		if bool(decision.get("try_snap", false)):
			bot_stats.snap_attempts += 1
			var before_snaps := float(reward.get_run_stats().get("snap_uses", 0.0))
			if time_skill != null and time_skill.has_method("try_snap"):
				time_skill.try_snap()
			if float(reward.get_run_stats().get("snap_uses", 0.0)) > before_snaps:
				bot_stats.snap_successes += 1

		run_loop._process(SIM_STEP)
		step_count += 1

		var stats: Dictionary = reward.get_run_stats()
		var hits := float(stats.get("hits_taken", 0.0))
		if hits > previous_hits and first_hit_at < 0.0:
			first_hit_at = run_state.survival_time
		previous_hits = hits
		var pickups := float(stats.get("coins_collected", 0.0)) + float(stats.get("time_shards_collected", 0.0)) + float(stats.get("boost_gates_collected", 0.0)) + float(stats.get("hearts_collected", 0.0))
		if pickups > previous_pickups and first_pickup_at < 0.0:
			first_pickup_at = run_state.survival_time
		previous_pickups = pickups

		while run_state.survival_time >= next_sample:
			samples.append(_sample_state(profile, run_state, reward, player, time_mode, entity_container))
			next_sample += SAMPLE_INTERVAL

		if step_count % FLUSH_EVERY_STEPS == 0:
			await process_frame

	if run_state.phase != RunState2D.Phase.GAME_OVER:
		_finish_reason = "bot_max_seconds"
		run_state.finish(&"bot_max_seconds")
		for i in range(90):
			run_loop._process(SIM_STEP)
			if not _summary_from_signal.is_empty():
				break
			await process_frame

	var summary := _summary_from_signal.duplicate(true)
	if summary.is_empty() and run_loop.has_method("_build_run_summary"):
		summary = run_loop._build_run_summary(StringName(_finish_reason))

	var record := {
		"schema_version": 1,
		"probe": "godot_ai_market_probe",
		"run_index": run_index,
		"recorded_at_unix": Time.get_unix_time_from_system(),
		"recorded_at_local": Time.get_datetime_string_from_system(false, true),
		"segment_id": String(profile.id),
		"segment_name": String(profile.name),
		"segment_profile": profile,
		"seed": seed,
		"max_seconds": max_seconds,
		"sim_step": SIM_STEP,
		"finish_reason": _finish_reason,
		"summary": summary,
		"bot_stats": bot_stats,
		"derived": {
			"first_time_control_at": first_time_control_at,
			"first_pickup_at": first_pickup_at,
			"first_hit_at": first_hit_at,
			"sample_count": samples.size(),
		},
		"samples": samples,
	}

	root.remove_child(game)
	game.free()
	await process_frame
	return record


func _decide_input(profile: Dictionary, rng: RandomNumberGenerator, game: Node, previous_target_y: float, command_state: Dictionary, delta: float) -> Dictionary:
	var run_state: Node = game.get_node("Systems/RunState")
	var reward: Node = game.get_node("Systems/RewardSystem")
	var player: Node = game.get_node("World/Player")
	var entity_container: Node = game.get_node("World/EntityContainer")
	var run_loop: Node = game.get_node("Systems/RunLoop")
	var play_rect: Rect2 = run_loop._play_rect()
	var lanes: Array = _lane_positions(play_rect, 6)
	var player_pos: Vector2 = player.position
	var scored: Array = _score_lanes(profile, rng, lanes, player_pos, entity_container)
	var best: Dictionary = scored[0]
	for item in scored:
		if float(item.score) > float(best.score):
			best = item

	var target_y := lerpf(previous_target_y, float(best.y), clampf(float(profile.retarget_speed), 0.0, 1.0))
	var jitter := rng.randf_range(-float(profile.lane_jitter), float(profile.lane_jitter))
	target_y = clampf(target_y + jitter, play_rect.position.y + 12.0, play_rect.end.y - 12.0)
	var delta_y := target_y - player_pos.y
	var axis := 0.0
	if absf(delta_y) > float(profile.deadzone_y):
		axis = signf(delta_y)

	var danger := float(best.danger)
	var pickup_interest := float(best.pickup_interest)
	var fast_pressed := false
	var slow_pressed := false
	var try_burst := false
	var try_snap := false
	var time_left := float(run_state.time_left)
	var energy := float(reward.energy)
	var max_energy := maxf(1.0, float(reward.max_energy))
	command_state.fast_hold = maxf(0.0, float(command_state.get("fast_hold", 0.0)) - delta)
	command_state.slow_hold = maxf(0.0, float(command_state.get("slow_hold", 0.0)) - delta)

	if float(command_state.slow_hold) > 0.0:
		slow_pressed = true
	elif float(command_state.fast_hold) > 0.0:
		fast_pressed = true
	elif danger >= float(profile.panic_danger):
		slow_pressed = rng.randf() < float(profile.slow_under_danger)
		try_burst = energy >= max_energy and rng.randf() < float(profile.burst_under_danger)
		try_snap = energy >= max_energy * 0.5 and rng.randf() < float(profile.snap_under_danger)
	elif danger >= float(profile.caution_danger):
		slow_pressed = rng.randf() < float(profile.slow_under_caution)
	else:
		var fast_chance := float(profile.fast_bias)
		if pickup_interest > 0.0:
			fast_chance *= float(profile.fast_when_chasing_pickups)
		if time_left < float(profile.low_time_threshold):
			fast_chance *= float(profile.fast_when_low_time)
		fast_pressed = rng.randf() < fast_chance
		if pickup_interest > float(profile.slow_pickup_interest):
			slow_pressed = rng.randf() < float(profile.slow_for_pickups)

	if fast_pressed and slow_pressed:
		if danger > pickup_interest:
			fast_pressed = false
		else:
			slow_pressed = false
	if fast_pressed and float(command_state.fast_hold) <= 0.0:
		command_state.fast_hold = rng.randf_range(float(profile.fast_hold_min), float(profile.fast_hold_max))
	if slow_pressed and float(command_state.slow_hold) <= 0.0:
		command_state.slow_hold = rng.randf_range(float(profile.slow_hold_min), float(profile.slow_hold_max))

	return {
		"target_y": target_y,
		"vertical_axis": axis,
		"fast_pressed": fast_pressed,
		"slow_pressed": slow_pressed,
		"try_burst": try_burst,
		"try_snap": try_snap,
		"danger": danger,
		"pickup_interest": pickup_interest,
	}


func _score_lanes(profile: Dictionary, rng: RandomNumberGenerator, lanes: Array, player_pos: Vector2, entity_container: Node) -> Array:
	var scored := []
	for lane_y in lanes:
		var score := -absf(float(lane_y) - player_pos.y) * float(profile.centering_weight) / 100.0
		var danger := 0.0
		var pickup_interest := 0.0
		for actor in entity_container.get_children():
			if actor == null or not ("data" in actor) or actor.data == null or not ("position" in actor):
				continue
			var offset: Vector2 = actor.position - player_pos
			if offset.x < -90.0 or offset.x > float(profile.lookahead_x):
				continue
			var y_distance := absf(actor.position.y - float(lane_y))
			var x_factor := 1.0 - clampf((offset.x + 90.0) / (float(profile.lookahead_x) + 90.0), 0.0, 1.0)
			var lane_factor := 1.0 / maxf(32.0, y_distance + 24.0)
			var kind := String(actor.data.kind)
			if kind == "hazard" or kind == "boss_bullet":
				var threat := float(profile.hazard_weight) * (0.35 + x_factor) * lane_factor * 100.0
				danger += threat
				score -= threat
			elif kind == "time_shard":
				var value := float(profile.time_shard_weight) * (0.4 + x_factor) * lane_factor * 100.0
				pickup_interest += value
				score += value
			elif kind == "boost_gate":
				var value := float(profile.boost_gate_weight) * (0.4 + x_factor) * lane_factor * 100.0
				pickup_interest += value
				score += value
			elif kind == "coin":
				var value := float(profile.coin_weight) * (0.4 + x_factor) * lane_factor * 100.0
				pickup_interest += value
				score += value
			elif kind == "heart":
				var value := float(profile.heart_weight) * (0.4 + x_factor) * lane_factor * 100.0
				pickup_interest += value
				score += value
		score += rng.randf_range(-float(profile.decision_noise), float(profile.decision_noise))
		scored.append({"y": float(lane_y), "score": score, "danger": danger, "pickup_interest": pickup_interest})
	return scored


func _lane_positions(play_rect: Rect2, lane_count: int) -> Array:
	var result := []
	for i in range(maxi(1, lane_count)):
		result.append(play_rect.position.y + (float(i) + 0.5) * play_rect.size.y / float(lane_count))
	return result


func _sample_state(profile: Dictionary, run_state: Node, reward: Node, player: Node, time_mode: Node, entity_container: Node) -> Dictionary:
	var stats: Dictionary = reward.get_run_stats()
	return {
		"t": run_state.survival_time,
		"time_left": run_state.time_left,
		"score": reward.score,
		"coins": reward.coins,
		"energy": reward.energy,
		"lives": player.lives if "lives" in player else 0,
		"player_y": player.position.y,
		"time_throttle": time_mode.time_throttle if "time_throttle" in time_mode else 0.0,
		"speed_mode": int(time_mode.speed_mode) if "speed_mode" in time_mode else 1,
		"hits_taken": float(stats.get("hits_taken", 0.0)),
		"coins_collected": float(stats.get("coins_collected", 0.0)),
		"time_shards_collected": float(stats.get("time_shards_collected", 0.0)),
		"burst_uses": float(stats.get("burst_uses", 0.0)),
		"snap_uses": float(stats.get("snap_uses", 0.0)),
		"active_actors": entity_container.get_child_count(),
		"segment_id": String(profile.id),
	}


func _empty_bot_stats() -> Dictionary:
	return {
		"seconds_fast_commanded": 0.0,
		"seconds_slow_commanded": 0.0,
		"seconds_normal_commanded": 0.0,
		"axis_active_seconds": 0.0,
		"hazard_avoidance_seconds": 0.0,
		"pickup_chase_seconds": 0.0,
		"burst_attempts": 0,
		"burst_successes": 0,
		"snap_attempts": 0,
		"snap_successes": 0,
	}


func _update_bot_stats(bot_stats: Dictionary, decision: Dictionary, delta: float) -> void:
	if bool(decision.fast_pressed):
		bot_stats.seconds_fast_commanded += delta
	elif bool(decision.slow_pressed):
		bot_stats.seconds_slow_commanded += delta
	else:
		bot_stats.seconds_normal_commanded += delta
	if absf(float(decision.vertical_axis)) > 0.01:
		bot_stats.axis_active_seconds += delta
	if float(decision.danger) > 1.2:
		bot_stats.hazard_avoidance_seconds += delta
	if float(decision.pickup_interest) > 0.8:
		bot_stats.pickup_chase_seconds += delta


func _bot_profile(segment_id: String) -> Dictionary:
	var base := {
		"id": segment_id,
		"name": segment_id,
		"max_seconds": float(_options.seconds),
		"lookahead_x": 760.0,
		"hazard_weight": 5.0,
		"coin_weight": 1.0,
		"time_shard_weight": 2.2,
		"boost_gate_weight": 2.4,
		"heart_weight": 2.5,
		"centering_weight": 0.35,
		"decision_noise": 0.08,
		"lane_jitter": 2.0,
		"deadzone_y": 14.0,
		"retarget_speed": 0.45,
		"fast_bias": 0.28,
		"fast_hold_min": 0.35,
		"fast_hold_max": 1.1,
		"fast_when_chasing_pickups": 1.1,
		"fast_when_low_time": 0.6,
		"low_time_threshold": 25.0,
		"caution_danger": 1.2,
		"panic_danger": 2.4,
		"slow_under_caution": 0.35,
		"slow_under_danger": 0.72,
		"slow_for_pickups": 0.1,
		"slow_hold_min": 0.22,
		"slow_hold_max": 0.7,
		"slow_pickup_interest": 2.6,
		"burst_under_danger": 0.62,
		"snap_under_danger": 0.42,
		"god_mode": false,
		"upgrade_preferences": [],
	}
	match segment_id:
		"low_patience_newcomer":
			base.name = "Low-patience newcomer"
			base.fast_bias = 0.42
			base.fast_hold_min = 0.28
			base.fast_hold_max = 0.85
			base.lookahead_x = 520.0
			base.hazard_weight = 3.6
			base.decision_noise = 0.28
			base.retarget_speed = 0.35
			base.slow_under_caution = 0.18
			base.slow_under_danger = 0.45
			base.upgrade_preferences = ["boost", "burst", "magnet", "slow"]
		"action_roguelite_player":
			base.name = "Action roguelite player"
			base.fast_bias = 0.5
			base.fast_hold_min = 0.45
			base.fast_hold_max = 1.35
			base.hazard_weight = 5.3
			base.coin_weight = 1.25
			base.time_shard_weight = 2.4
			base.retarget_speed = 0.62
			base.decision_noise = 0.12
			base.burst_under_danger = 0.75
			base.upgrade_preferences = ["burst", "slow", "boost", "magnet"]
		"time_mechanic_player":
			base.name = "Time mechanic player"
			base.fast_bias = 0.38
			base.fast_hold_min = 0.35
			base.fast_hold_max = 1.0
			base.slow_under_caution = 0.62
			base.slow_under_danger = 0.88
			base.slow_hold_min = 0.3
			base.slow_hold_max = 0.95
			base.slow_for_pickups = 0.32
			base.snap_under_danger = 0.72
			base.time_shard_weight = 3.0
			base.upgrade_preferences = ["slow", "time", "burst", "boost"]
		"feel_sensitive_player":
			base.name = "Feel-sensitive player"
			base.hazard_weight = 6.2
			base.lookahead_x = 840.0
			base.fast_bias = 0.22
			base.fast_hold_min = 0.25
			base.fast_hold_max = 0.75
			base.decision_noise = 0.03
			base.lane_jitter = 0.5
			base.retarget_speed = 0.7
			base.slow_under_caution = 0.48
			base.slow_under_danger = 0.85
			base.upgrade_preferences = ["slow", "boost", "burst", "magnet"]
		"content_sensitive_player":
			base.name = "Content-sensitive player"
			base.coin_weight = 2.2
			base.time_shard_weight = 2.8
			base.boost_gate_weight = 3.0
			base.fast_bias = 0.34
			base.fast_hold_min = 0.35
			base.fast_hold_max = 1.15
			base.fast_when_chasing_pickups = 1.25
			base.slow_for_pickups = 0.22
			base.upgrade_preferences = ["magnet", "time", "boost", "burst"]
		"creator_driven_player":
			base.name = "Creator-driven player"
			base.fast_bias = 0.62
			base.fast_hold_min = 0.55
			base.fast_hold_max = 1.65
			base.hazard_weight = 4.1
			base.coin_weight = 1.5
			base.decision_noise = 0.18
			base.slow_under_danger = 0.65
			base.burst_under_danger = 0.85
			base.upgrade_preferences = ["burst", "boost", "slow", "magnet"]
	return base


func _auto_pick_upgrade(options: Array, upgrade_system: Node, profile: Dictionary) -> void:
	if options.is_empty():
		return
	var preferences: Array = profile.get("upgrade_preferences", [])
	var selected: Resource = options[0] as Resource
	var selected_score := -999999.0
	for option in options:
		var upgrade := option as Resource
		if upgrade == null:
			continue
		var id := String(upgrade.get("id"))
		var score := 0.0
		for i in range(preferences.size()):
			if id.contains(String(preferences[i])):
				score += float(preferences.size() - i) * 10.0
		if score > selected_score:
			selected_score = score
			selected = upgrade
	if selected != null:
		upgrade_system.call_deferred("apply_upgrade", StringName(selected.get("id")))


func _prepare_progression(game: Node) -> void:
	var progression: Node = game.get_node("Systems/ProgressionRepository")
	progression.tutorial_completed = true
	progression.owned_player_variant_ids = PackedStringArray(["standard"])
	progression.selected_player_variant_id = "standard"
	progression.unlocked_skill_tree_ids = PackedStringArray(["slow", "burst", "magnet_economy", "boost_gate", "time_recovery"])
	progression.equipped_skill_tree_ids = PackedStringArray(["slow", "burst"])
	progression.unlocked_skill_tree_slot_count = 2
	progression.active_mission_ids = PackedStringArray(["collect_coins_i", "collect_time_shards_ii", "burst_clear_iii"])
	progression.mission_progress = {}


func _parse_args() -> void:
	var args := OS.get_cmdline_user_args()
	var i := 0
	while i < args.size():
		var arg := String(args[i])
		if arg == "--output" and i + 1 < args.size():
			_options.output = args[i + 1]
			i += 2
			continue
		if arg.begins_with("--output="):
			_options.output = arg.get_slice("=", 1)
		elif arg == "--runs-per-segment" and i + 1 < args.size():
			_options.runs_per_segment = int(args[i + 1])
			i += 2
			continue
		elif arg.begins_with("--runs-per-segment="):
			_options.runs_per_segment = int(arg.get_slice("=", 1))
		elif arg == "--seconds" and i + 1 < args.size():
			_options.seconds = float(args[i + 1])
			i += 2
			continue
		elif arg.begins_with("--seconds="):
			_options.seconds = float(arg.get_slice("=", 1))
		elif arg == "--seed" and i + 1 < args.size():
			_options.seed = int(args[i + 1])
			i += 2
			continue
		elif arg.begins_with("--seed="):
			_options.seed = int(arg.get_slice("=", 1))
		elif arg == "--segments" and i + 1 < args.size():
			_options.segments = _split_segments(String(args[i + 1]))
			i += 2
			continue
		elif arg.begins_with("--segments="):
			_options.segments = _split_segments(arg.get_slice("=", 1))
		i += 1


func _split_segments(text: String) -> Array:
	var result := []
	for part in text.split(",", false):
		var trimmed := String(part).strip_edges()
		if trimmed != "":
			result.append(trimmed)
	return result if not result.is_empty() else DEFAULT_SEGMENTS.duplicate()


func _resolve_output_path(path: String) -> String:
	if path.begins_with("user://") or path.begins_with("res://"):
		return ProjectSettings.globalize_path(path)
	return path


func _ensure_output_dir(path: String) -> bool:
	var dir := path.get_base_dir()
	if dir == "":
		return true
	var error := DirAccess.make_dir_recursive_absolute(dir)
	if error != OK:
		push_error("AI market probe cannot create output dir %s error=%s" % [dir, str(error)])
		return false
	return true


func _to_json_safe(value: Variant) -> Variant:
	if value == null:
		return null
	if value is Dictionary:
		var result := {}
		for key in value.keys():
			result[String(key)] = _to_json_safe(value[key])
		return result
	if value is Array:
		var array_result := []
		for item in value:
			array_result.append(_to_json_safe(item))
		return array_result
	if value is PackedStringArray:
		var string_array := []
		for item in value:
			string_array.append(String(item))
		return string_array
	if value is PackedInt32Array or value is PackedInt64Array or value is PackedFloat32Array or value is PackedFloat64Array:
		var number_array := []
		for item in value:
			number_array.append(item)
		return number_array
	if value is Vector2:
		return {"x": value.x, "y": value.y}
	if value is Vector2i:
		return {"x": value.x, "y": value.y}
	if value is Color:
		return {"r": value.r, "g": value.g, "b": value.b, "a": value.a}
	if value is StringName:
		return String(value)
	if value is Resource:
		return value.resource_path
	if value is Object:
		return str(value)
	return value
