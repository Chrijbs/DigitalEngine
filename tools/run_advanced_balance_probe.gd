extends SceneTree

# Usage on macOS:
# tmp_home=$(mktemp -d)
# HOME="$tmp_home" /Applications/Godot.app/Contents/MacOS/Godot --path . --headless --script tools/run_advanced_balance_probe.gd -- --runs=3 --seconds=360
# rm -rf "$tmp_home"

const MAIN_SCENE_PATH := "res://scenes/main/main_2d.tscn"
const DEFAULT_SIM_STEP := 1.0 / 30.0
const DEFAULT_RUN_SECONDS := 360.0
const DEFAULT_RUNS_PER_PROFILE := 3
const DEFAULT_FLUSH_EVERY_STEPS := 30
const BASE_SEED := 4202601
const PICKUP_KINDS := ["coin", "time_shard", "heart", "boost_gate"]

var _run_seconds := DEFAULT_RUN_SECONDS
var _runs_per_profile := DEFAULT_RUNS_PER_PROFILE
var _profile_filters: Array[String] = []
var _base_seed := BASE_SEED
var _sim_step := DEFAULT_SIM_STEP
var _flush_every_steps := DEFAULT_FLUSH_EVERY_STEPS
var _jsonl_output_path := ""
var _jsonl_append := false
var _active_metrics: Dictionary


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_parse_args()
	var packed_scene := load(MAIN_SCENE_PATH) as PackedScene
	if packed_scene == null:
		push_error("Advanced balance probe cannot load %s" % MAIN_SCENE_PATH)
		quit(1)
		return

	print("=== DigitalEngine 高级平衡探针 ===")
	print("模型: 真实主场景 / 模拟玩家输入 / 非无敌 / 自动选择第一个升级。")
	print("说明: 玩家能力参数只定义反应、风险偏好和目标倾向；拾取、碰撞、Fever、Burst 等结果来自真实运行统计。")
	print("参数: profiles=%s runs_per_profile=%d seconds=%.0f step=%.3f flush_every=%d" % [_profile_names(), _runs_per_profile, _run_seconds, _sim_step, _flush_every_steps])
	_print_model_basis()
	_prepare_jsonl_output()

	var summaries: Array = []
	for profile in _profiles():
		if not _profile_allowed(profile):
			continue
		var profile_runs: Array = []
		for run_index in range(_runs_per_profile):
			var seed := _base_seed + int(profile.get("seed_offset", 0)) + run_index * 101
			var summary := await _simulate_run(packed_scene, profile, seed)
			_write_jsonl_record(profile, run_index + 1, summary)
			profile_runs.append(summary)
			_print_run_line(profile, run_index + 1, summary)
		var aggregate := _aggregate_profile(profile, profile_runs)
		summaries.append(aggregate)
		_print_profile_report(aggregate)

	print("=== 探针完成 ===")
	print("建议: 如果要做正式调参判断，把 --runs 提高到 10+；当前默认值用于本地快速回归。")
	quit()


func _parse_args() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--runs="):
			_runs_per_profile = maxi(1, int(arg.get_slice("=", 1)))
		elif arg.begins_with("--seconds="):
			_run_seconds = maxf(30.0, float(arg.get_slice("=", 1)))
		elif arg.begins_with("--profile="):
			_profile_filters = [arg.get_slice("=", 1)]
		elif arg.begins_with("--profiles="):
			_profile_filters = _split_csv(arg.get_slice("=", 1))
		elif arg.begins_with("--seed="):
			_base_seed = int(arg.get_slice("=", 1))
		elif arg.begins_with("--base-seed="):
			_base_seed = int(arg.get_slice("=", 1))
		elif arg.begins_with("--sim-step="):
			_sim_step = clampf(float(arg.get_slice("=", 1)), 1.0 / 60.0, 1.0 / 10.0)
		elif arg.begins_with("--step="):
			_sim_step = clampf(float(arg.get_slice("=", 1)), 1.0 / 60.0, 1.0 / 10.0)
		elif arg.begins_with("--flush-every-steps="):
			_flush_every_steps = maxi(1, int(arg.get_slice("=", 1)))
		elif arg.begins_with("--jsonl="):
			_jsonl_output_path = arg.get_slice("=", 1)
		elif arg == "--jsonl-append":
			_jsonl_append = true


func _split_csv(value: String) -> Array[String]:
	var result: Array[String] = []
	for raw_item in value.split(",", false):
		var item := raw_item.strip_edges()
		if item != "":
			result.append(item)
	return result


func _profile_allowed(profile: Dictionary) -> bool:
	return _profile_filters.is_empty() or _profile_filters.has(String(profile.get("id", "")))


func _prepare_jsonl_output() -> void:
	if _jsonl_output_path == "" or _jsonl_append:
		return
	var file := FileAccess.open(_jsonl_output_path, FileAccess.WRITE)
	if file == null:
		push_error("Cannot open JSONL output %s. Error: %s" % [_jsonl_output_path, str(FileAccess.get_open_error())])
		quit(1)
		return
	file.close()


func _profiles() -> Array:
	return [
		{
			"id": "cautious",
			"name": "谨慎玩家",
			"reaction": 0.42,
			"skill": 0.58,
			"pickup_desire": 0.48,
			"slow_pickup_desire": 0.30,
			"graze_desire": 0.04,
			"fast_desire": 0.18,
			"fast_target_ratio": 0.58,
			"fast_burst_min": 0.70,
			"fast_burst_max": 1.10,
			"fast_overdrive_release_ratio": 0.78,
			"fast_danger_cutoff": 1.0,
			"fast_route_bonus": 0.03,
			"slow_pickup_threshold": 0.72,
			"slow_pickup_time_cap": 0.78,
			"slow_danger_threshold": 2.25,
			"burst_desire": 0.42,
			"danger_aversion": 1.35,
			"noise_px": 58.0,
			"seed_offset": 0,
		},
		{
			"id": "standard",
			"name": "标准玩家",
			"reaction": 0.22,
			"skill": 0.86,
			"pickup_desire": 0.68,
			"slow_pickup_desire": 0.42,
			"graze_desire": 0.13,
			"fast_desire": 0.58,
			"fast_target_ratio": 0.72,
			"fast_burst_min": 0.85,
			"fast_burst_max": 1.35,
			"fast_overdrive_release_ratio": 0.98,
			"fast_danger_cutoff": 1.35,
			"fast_route_bonus": 0.05,
			"slow_pickup_threshold": 0.70,
			"slow_pickup_time_cap": 0.82,
			"slow_danger_threshold": 2.35,
			"burst_desire": 0.62,
			"danger_aversion": 1.15,
			"noise_px": 24.0,
			"seed_offset": 10000,
		},
		{
			"id": "aggressive",
			"name": "激进玩家",
			"reaction": 0.20,
			"skill": 0.88,
			"pickup_desire": 0.84,
			"slow_pickup_desire": 0.54,
			"graze_desire": 0.28,
			"fast_desire": 0.78,
			"fast_target_ratio": 0.80,
			"fast_burst_min": 0.95,
			"fast_burst_max": 1.55,
			"fast_overdrive_release_ratio": 1.08,
			"fast_danger_cutoff": 1.7,
			"fast_route_bonus": 0.08,
			"slow_pickup_threshold": 0.86,
			"slow_pickup_time_cap": 0.66,
			"slow_danger_threshold": 3.15,
			"burst_desire": 0.80,
			"danger_aversion": 0.72,
			"noise_px": 22.0,
			"seed_offset": 20000,
		},
	]


func _profile_names() -> String:
	var names: Array[String] = []
	for profile in _profiles():
		if _profile_allowed(profile):
			names.append(String(profile.get("name", profile.get("id", ""))))
	return ", ".join(names)


func _print_model_basis() -> void:
	var config := load("res://data/config/game_config_2d.tres") as Resource
	var player_config: Resource = _resource_property(config, &"player_tuning_config", null) as Resource
	var pickup_config: Resource = _resource_property(config, &"pickup_spawn_config", null) as Resource
	var time_config: Resource = _resource_property(config, &"time_mode_config", null) as Resource
	var run_config: Resource = _resource_property(config, &"run_balance_config", null) as Resource
	print("--- 模型依据（读取当前资源）---")
	print(
		"player_speed=%.0f collision=%s slow_collision=%s coin_magnet=%.0f shard_magnet=%.0f start_time=%.0f max_time=%.0f"
		% [
			_res_float(player_config, &"player_move_speed", 600.0),
			str(_res_vector2(player_config, &"player_collision_size", Vector2(52.0, 42.0))),
			str(_res_vector2(player_config, &"player_slow_collision_size", Vector2(24.0, 18.0))),
			_res_float(pickup_config, &"coin_magnet_range", 160.0),
			_res_float(pickup_config, &"time_shard_magnet_range", 220.0),
			_res_float(run_config, &"start_time_seconds", 90.0),
			_res_float(run_config, &"max_time_seconds", 200.0),
		]
	)
	print(
		"fast_world=%.2f slow_world=%.2f slow_overload_grace=%.2f burst_cooldown=%.1f"
		% [
			_res_float(time_config, &"fast_world_scale", 3.0),
			_res_float(time_config, &"slow_world_scale", 0.52),
			_res_float(time_config, &"slow_overload_grace", 1.25),
			_res_float(time_config, &"time_burst_cooldown", 20.0),
		]
	)


func _simulate_run(packed_scene: PackedScene, profile: Dictionary, seed: int) -> Dictionary:
	var game := packed_scene.instantiate()
	_prepare_progression(game)
	var run_loop: Node = game.get_node("Systems/RunLoop")
	run_loop.god_mode = false
	root.add_child(game)
	await process_frame

	var refs := _refs(game)
	if not _missing_required_refs(refs).is_empty():
		root.remove_child(game)
		game.queue_free()
		await process_frame
		return {
			"profile": String(profile.get("id", "")),
			"profile_name": String(profile.get("name", "")),
			"seed": seed,
			"survival_time": 0.0,
			"finished": true,
			"reason": "probe_missing_refs",
			"score": 0.0,
			"coins": 0,
			"time_left": 0.0,
			"upgrade_count": 0,
			"spawned": {},
			"pickups_spawned": 0,
			"pickups_collected": 0.0,
			"hazards_spawned": 0,
			"stats": {},
			"fever_entries": 0,
			"bot_behavior": {},
		}
	_seed_runtime(refs, seed)
	_disable_runtime_process(refs)
	_connect_probe_signals(refs)

	var rng := RandomNumberGenerator.new()
	rng.seed = seed + 4049
	var pilot_memory := _new_pilot_memory()
	var step_count := 0

	while refs.run_state.phase != RunState2D.Phase.GAME_OVER and refs.run_state.survival_time < _run_seconds:
		_drive_pilot(profile, refs, pilot_memory, rng, _sim_step)
		refs.run_loop._process(_sim_step)
		_manual_interactions(refs, pilot_memory)
		_flush_queued_entities(refs)
		_update_velocity_memory(refs, pilot_memory)
		step_count += 1
		if step_count % _flush_every_steps == 0:
			await process_frame

	_flush_pilot_memory(pilot_memory)
	var summary := _build_summary(profile, seed, refs, pilot_memory)
	root.remove_child(game)
	game.queue_free()
	await process_frame
	return summary


func _prepare_progression(game: Node) -> void:
	var progression: Node = game.get_node("Systems/ProgressionRepository")
	progression.tutorial_completed = true
	progression.owned_player_variant_ids = PackedStringArray(["standard"])
	progression.selected_player_variant_id = "standard"
	progression.unlocked_skill_tree_ids = PackedStringArray(["slow", "burst"])
	progression.equipped_skill_tree_ids = PackedStringArray(["slow", "burst"])
	progression.unlocked_skill_tree_slot_count = 2
	progression.active_mission_ids = PackedStringArray(["collect_coins_i", "collect_time_shards_ii", "burst_clear_iii"])
	progression.mission_progress = {}


func _refs(game: Node) -> Dictionary:
	var refs := {
		"game": game,
		"run_loop": game.get_node("Systems/RunLoop"),
		"run_state": game.get_node("Systems/RunState"),
		"reward": game.get_node("Systems/RewardSystem"),
		"upgrade_system": game.get_node("Systems/UpgradeSystem"),
		"hud_presenter": game.get_node("Systems/HudPresenter"),
		"input": game.get_node("Systems/InputController"),
		"time_mode": game.get_node("Systems/TimeModeController"),
		"spawn": game.get_node("Systems/SpawnSystem"),
		"interaction": game.get_node("Systems/InteractionSystem"),
		"time_skill": game.get_node("Systems/TimeSkillSystem"),
		"player": _node_from_property_or_path(game, &"player", [
			"WorldPixelLayer/SubViewport/World/Player",
			"World/Player",
		]),
		"entity_container": _node_from_property_or_path(game, &"entity_container", [
			"WorldPixelLayer/SubViewport/World/EntityContainer",
			"World/EntityContainer",
		]),
	}
	var missing := _missing_required_refs(refs)
	if not missing.is_empty():
		push_error("Advanced balance probe missing required refs: %s" % ", ".join(missing))
		quit(1)
	return refs


func _node_from_property_or_path(root_node: Node, property: StringName, paths: Array[String]) -> Node:
	var direct = root_node.get(property)
	if direct is Node:
		return direct
	for path in paths:
		var node := root_node.get_node_or_null(path)
		if node != null:
			return node
	return null


func _missing_required_refs(refs: Dictionary) -> Array[String]:
	var missing: Array[String] = []
	for key in ["run_loop", "run_state", "reward", "upgrade_system", "hud_presenter", "input", "time_mode", "spawn", "interaction", "time_skill", "player", "entity_container"]:
		if refs.get(key) == null:
			missing.append(key)
	return missing


func _seed_runtime(refs: Dictionary, seed: int) -> void:
	var spawn: Node = refs.spawn
	if "rng" in spawn:
		spawn.rng.seed = seed
	if "scheduler" in spawn and spawn.scheduler != null and "rng" in spawn.scheduler:
		spawn.scheduler.rng.seed = seed + 17
	if "request_builder" in spawn and spawn.request_builder != null and "rng" in spawn.request_builder:
		spawn.request_builder.rng.seed = seed + 31


func _disable_runtime_process(refs: Dictionary) -> void:
	refs.run_loop.set_process(false)
	refs.hud_presenter.set_process(false)
	refs.input.set_process(false)


func _connect_probe_signals(refs: Dictionary) -> void:
	_active_metrics = _new_metrics()
	refs.spawn.actor_spawned.connect(_on_probe_actor_spawned)
	refs.reward.fever_changed.connect(_on_probe_fever_changed)
	refs.upgrade_system.upgrade_choices_ready.connect(_auto_pick_upgrade.bind(refs.upgrade_system))
	refs.run_state.run_finished.connect(_on_probe_run_finished)


func _new_metrics() -> Dictionary:
	return {
		"spawned": {},
		"fever_entries": 0,
		"run_finished_reason": "未结束",
	}


func _new_pilot_memory() -> Dictionary:
	return {
		"overlaps": {},
		"previous_positions": {},
		"velocities": {},
		"fast_burst_timer": 0.0,
		"fast_rest_timer": 0.0,
		"burst_check": 0.0,
		"snap_check": 0.0,
		"fast_was_pressed": false,
		"fast_segment_count": 0,
		"fast_release_count": 0,
		"fast_current_segment": 0.0,
		"fast_segment_seconds": 0.0,
	}


func _on_probe_actor_spawned(actor) -> void:
	var kind := _actor_kind(actor)
	if kind == "":
		return
	var spawned: Dictionary = _active_metrics.get("spawned", {})
	spawned[kind] = int(spawned.get(kind, 0)) + 1
	_active_metrics["spawned"] = spawned


func _on_probe_fever_changed(active: bool) -> void:
	if active:
		_active_metrics["fever_entries"] = int(_active_metrics.get("fever_entries", 0)) + 1


func _on_probe_run_finished(reason: StringName) -> void:
	_active_metrics["run_finished_reason"] = String(reason)


func _auto_pick_upgrade(options: Array, upgrade_system: Node) -> void:
	if options.is_empty():
		return
	var upgrade := options[0] as Resource
	if upgrade == null:
		return
	upgrade_system.call_deferred("apply_upgrade", StringName(upgrade.get("id")))


func _drive_pilot(profile: Dictionary, refs: Dictionary, memory: Dictionary, rng: RandomNumberGenerator, delta: float) -> void:
	var input: Node = refs.input
	if not input.gameplay_input_enabled:
		input.vertical_axis = 0.0
		input.fast_pressed = false
		input.slow_pressed = false
		return

	var decision := _choose_target(profile, refs, memory, rng)
	var player: Node2D = refs.player
	var target_y := float(decision.get("target_y", player.position.y))
	var deadzone := 8.0 + float(profile.get("noise_px", 0.0)) * 0.08
	var axis := 0.0
	if target_y < player.position.y - deadzone:
		axis = -1.0
	elif target_y > player.position.y + deadzone:
		axis = 1.0
	input.vertical_axis = axis
	input.slow_pressed = _should_slow(profile, refs, decision, memory)
	input.fast_pressed = _should_fast(profile, refs, decision, memory, rng, delta)
	_record_fast_segment(memory, input.fast_pressed, delta)
	_try_tools(profile, refs, decision, memory, rng, delta)


func _record_fast_segment(memory: Dictionary, fast_pressed: bool, delta: float) -> void:
	var was_pressed := bool(memory.get("fast_was_pressed", false))
	if fast_pressed:
		if not was_pressed:
			memory["fast_segment_count"] = int(memory.get("fast_segment_count", 0)) + 1
		memory["fast_current_segment"] = float(memory.get("fast_current_segment", 0.0)) + delta
	elif was_pressed:
		memory["fast_release_count"] = int(memory.get("fast_release_count", 0)) + 1
		memory["fast_segment_seconds"] = float(memory.get("fast_segment_seconds", 0.0)) + float(memory.get("fast_current_segment", 0.0))
		memory["fast_current_segment"] = 0.0
	memory["fast_was_pressed"] = fast_pressed


func _flush_pilot_memory(memory: Dictionary) -> void:
	if not bool(memory.get("fast_was_pressed", false)):
		return
	memory["fast_segment_seconds"] = float(memory.get("fast_segment_seconds", 0.0)) + float(memory.get("fast_current_segment", 0.0))
	memory["fast_current_segment"] = 0.0
	memory["fast_was_pressed"] = false


func _choose_target(profile: Dictionary, refs: Dictionary, memory: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var player: Node2D = refs.player
	var play_rect: Rect2 = refs.run_loop._play_rect()
	var candidates := _lane_candidates(play_rect)
	candidates.append(player.position.y)
	candidates.append(play_rect.get_center().y)
	for actor in _actors(refs):
		var kind := _actor_kind(actor)
		if PICKUP_KINDS.has(kind):
			candidates.append(actor.position.y)
		elif kind == "hazard" and rng.randf() < float(profile.get("graze_desire", 0.0)):
			candidates.append_array(_graze_candidates(actor, refs, play_rect))

	var best_y := player.position.y
	var best_score := -INF
	var best_danger := 0.0
	var best_pickup_kind := ""
	for candidate in candidates:
		var y := clampf(float(candidate) + rng.randf_range(-float(profile.get("noise_px", 0.0)), float(profile.get("noise_px", 0.0))) * 0.15, play_rect.position.y + 18.0, play_rect.end.y - 18.0)
		var danger := _danger_at_y(y, profile, refs, memory)
		var pickup := _pickup_value_at_y(y, profile, refs, memory)
		var center_bias := absf(y - play_rect.get_center().y) / maxf(1.0, play_rect.size.y)
		var score: float = pickup.value * float(profile.get("pickup_desire", 0.5)) - danger * float(profile.get("danger_aversion", 1.0)) - center_bias * 0.12
		if score > best_score:
			best_score = score
			best_y = y
			best_danger = danger
			best_pickup_kind = pickup.kind
	return {
		"target_y": best_y,
		"score": best_score,
		"danger": best_danger,
		"pickup_kind": best_pickup_kind,
	}


func _lane_candidates(play_rect: Rect2) -> Array:
	var result := []
	var lane_count := 6
	for i in range(lane_count):
		var t := (float(i) + 0.5) / float(lane_count)
		result.append(lerpf(play_rect.position.y, play_rect.end.y, t))
	return result


func _graze_candidates(actor, refs: Dictionary, play_rect: Rect2) -> Array:
	var result := []
	var player_half := _player_half_size(refs).y
	var hazard_half := _actor_half_size(actor).y
	var graze_distance: float = refs.player.slow_graze_distance if refs.time_mode.time_throttle < -0.25 else refs.player.normal_graze_distance
	var clearance: float = player_half + hazard_half + graze_distance * 0.72
	result.append(clampf(actor.position.y - clearance, play_rect.position.y + 18.0, play_rect.end.y - 18.0))
	result.append(clampf(actor.position.y + clearance, play_rect.position.y + 18.0, play_rect.end.y - 18.0))
	return result


func _danger_at_y(y: float, profile: Dictionary, refs: Dictionary, memory: Dictionary) -> float:
	var player: Node2D = refs.player
	var horizon := lerpf(0.9, 1.55, float(profile.get("skill", 0.7)))
	var reaction := float(profile.get("reaction", 0.3))
	var risk := 0.0
	for actor in _actors(refs):
		if _actor_kind(actor) != "hazard":
			continue
		var t := _time_to_player_x(actor, player, memory)
		if t < 0.0 or t > horizon:
			continue
		var velocity: Vector2 = _actor_velocity(actor, memory)
		var predicted_y: float = actor.position.y + velocity.y * t
		var vertical_clearance: float = absf(y - predicted_y) - (_player_half_size(refs).y + _actor_half_size(actor).y)
		if vertical_clearance <= 0.0:
			risk += 4.0 * (1.0 - t / horizon * 0.65) * (1.0 + maxf(0.0, reaction - t) * 2.0)
		elif vertical_clearance < refs.player.normal_graze_distance:
			risk += 0.5 * (1.0 - vertical_clearance / maxf(1.0, refs.player.normal_graze_distance))
	return risk


func _pickup_value_at_y(y: float, profile: Dictionary, refs: Dictionary, memory: Dictionary) -> Dictionary:
	var player: Node2D = refs.player
	var best_value := 0.0
	var best_kind := ""
	for actor in _actors(refs):
		var kind := _actor_kind(actor)
		if not PICKUP_KINDS.has(kind):
			continue
		var t := _time_to_player_x(actor, player, memory)
		if t < -0.15 or t > 2.5:
			continue
		var reach_time := maxf(0.0, t - float(profile.get("reaction", 0.3)))
		var mode_scale := 1.0
		if refs.time_mode.time_throttle < -0.25:
			mode_scale = refs.player.slow_speed_scale
		elif refs.time_mode.time_throttle > 0.25:
			mode_scale = refs.player.fast_speed_scale
		var vertical_reach: float = refs.player.move_speed * mode_scale * reach_time * float(profile.get("skill", 0.7))
		var magnet_bonus := _pickup_assist_radius(kind, refs)
		var vertical_distance := absf(actor.position.y - player.position.y)
		if vertical_distance > vertical_reach + magnet_bonus + 48.0:
			continue
		var target_distance := absf(y - actor.position.y)
		var lane_fit := maxf(0.0, 1.0 - target_distance / maxf(1.0, magnet_bonus + 90.0))
		var value := _pickup_weight(kind, refs) * lane_fit * maxf(0.0, 1.0 - maxf(0.0, t) / 2.7)
		if kind == "time_shard" or kind == "heart":
			value *= float(profile.get("slow_pickup_desire", 0.5))
		if value > best_value:
			best_value = value
			best_kind = kind
	return {"value": best_value, "kind": best_kind}


func _pickup_weight(kind: String, refs: Dictionary) -> float:
	match kind:
		"coin":
			return 1.0
		"time_shard":
			var time_ratio: float = refs.run_state.time_left / maxf(1.0, refs.run_state.max_time)
			return lerpf(4.2, 2.2, clampf(time_ratio, 0.0, 1.0))
		"heart":
			return 4.8 if refs.player.lives < refs.player.max_lives else 0.45
		"boost_gate":
			return 2.6
	return 0.0


func _pickup_assist_radius(kind: String, refs: Dictionary) -> float:
	var pickup_config: Resource = _resource_property(refs.run_loop.config, &"pickup_spawn_config", null) as Resource
	match kind:
		"coin":
			return _res_float(pickup_config, &"coin_magnet_range", 160.0)
		"time_shard", "heart":
			return _res_float(pickup_config, &"time_shard_magnet_range", 220.0)
		"boost_gate":
			return 58.0
	return 0.0


func _should_slow(profile: Dictionary, refs: Dictionary, decision: Dictionary, memory: Dictionary) -> bool:
	var danger := float(decision.get("danger", 0.0))
	var slow_pickup_pressure := _slow_pickup_pressure(profile, refs, memory)
	var time_ratio: float = refs.run_state.time_left / maxf(1.0, refs.run_state.max_time)
	var time_allows_slow_pickup := time_ratio <= float(profile.get("slow_pickup_time_cap", 0.75))
	var wants_slow_pickup := time_allows_slow_pickup and slow_pickup_pressure > float(profile.get("slow_pickup_threshold", 0.72)) and float(profile.get("slow_pickup_desire", 0.0)) > 0.34
	var needs_defense := danger > float(profile.get("slow_danger_threshold", lerpf(2.2, 1.1, float(profile.get("skill", 0.7)))))
	if refs.time_mode.slow_overload_time > _time_float(refs, &"slow_overload_grace", 1.25) * 0.7 and danger < 2.8 and slow_pickup_pressure < 0.75:
		return false
	return wants_slow_pickup or needs_defense


func _should_fast(profile: Dictionary, refs: Dictionary, decision: Dictionary, memory: Dictionary, rng: RandomNumberGenerator, delta: float) -> bool:
	var slow_pickup_pressure := _slow_pickup_pressure(profile, refs, memory)
	if float(decision.get("danger", 0.0)) > float(profile.get("fast_danger_cutoff", 1.35)):
		memory["fast_burst_timer"] = 0.0
		memory["fast_rest_timer"] = maxf(float(memory.get("fast_rest_timer", 0.0)), 0.18)
		return false
	if refs.time_mode.fast_overdrive_time > _time_float(refs, &"fast_overdrive_grace", 1.25) * float(profile.get("fast_overdrive_release_ratio", 0.98)):
		memory["fast_burst_timer"] = 0.0
		memory["fast_rest_timer"] = maxf(float(memory.get("fast_rest_timer", 0.0)), 0.3)
		return false
	if slow_pickup_pressure > maxf(0.62, float(profile.get("slow_pickup_threshold", 0.48)) + 0.18):
		memory["fast_burst_timer"] = 0.0
		memory["fast_rest_timer"] = maxf(float(memory.get("fast_rest_timer", 0.0)), 0.14)
		return false
	var burst_timer := maxf(0.0, float(memory.get("fast_burst_timer", 0.0)) - delta)
	var rest_timer := maxf(0.0, float(memory.get("fast_rest_timer", 0.0)) - delta)
	if burst_timer > 0.0:
		memory["fast_burst_timer"] = burst_timer
		memory["fast_rest_timer"] = rest_timer
		return true
	if rest_timer > 0.0:
		memory["fast_burst_timer"] = 0.0
		memory["fast_rest_timer"] = rest_timer
		return false
	var target_ratio := clampf(float(profile.get("fast_target_ratio", 0.58)), 0.1, 0.9)
	var current_ratio := _current_fast_ratio(refs)
	var ratio_gap := target_ratio - current_ratio
	var route_bonus := float(profile.get("fast_route_bonus", 0.05)) if String(decision.get("pickup_kind", "")) == "coin" or String(decision.get("pickup_kind", "")) == "boost_gate" else 0.0
	var should_start := ratio_gap > -route_bonus
	if not should_start:
		should_start = rng.randf() < float(profile.get("fast_desire", 0.35)) * 0.18
	if not should_start:
		return false
	var burst_duration := rng.randf_range(float(profile.get("fast_burst_min", 0.6)), float(profile.get("fast_burst_max", 1.05)))
	var rest_duration := burst_duration * (1.0 - target_ratio) / maxf(0.1, target_ratio)
	rest_duration *= rng.randf_range(0.55, 1.25)
	memory["fast_burst_timer"] = burst_duration
	memory["fast_rest_timer"] = rest_duration
	return true


func _current_fast_ratio(refs: Dictionary) -> float:
	var stats: Dictionary = refs.reward.get_run_stats()
	var fast_seconds := float(stats.get("seconds_fast", 0.0))
	var total_seconds := fast_seconds + float(stats.get("seconds_slow", 0.0)) + float(stats.get("seconds_normal", 0.0))
	if total_seconds <= 0.0:
		return 0.0
	return fast_seconds / total_seconds


func _slow_pickup_pressure(profile: Dictionary, refs: Dictionary, memory: Dictionary) -> float:
	var best := 0.0
	var player: Node2D = refs.player
	for actor in _actors(refs):
		var kind := _actor_kind(actor)
		if kind != "time_shard" and kind != "heart":
			continue
		var t := _time_to_player_x(actor, player, memory)
		if t < -0.08 or t > 1.15:
			continue
		var reach_time := maxf(0.0, t - float(profile.get("reaction", 0.3)))
		var reach: float = refs.player.move_speed * reach_time * float(profile.get("skill", 0.7)) + _pickup_assist_radius(kind, refs)
		if absf(actor.position.y - player.position.y) > reach + 36.0:
			continue
		best = maxf(best, 1.0 - maxf(0.0, t) / 1.15)
	return best


func _try_tools(profile: Dictionary, refs: Dictionary, decision: Dictionary, memory: Dictionary, rng: RandomNumberGenerator, delta: float) -> void:
	memory["burst_check"] = maxf(0.0, float(memory.get("burst_check", 0.0)) - delta)
	memory["snap_check"] = maxf(0.0, float(memory.get("snap_check", 0.0)) - delta)
	var danger := float(decision.get("danger", 0.0))
	if float(memory.get("burst_check", 0.0)) <= 0.0:
		memory["burst_check"] = 0.4
		if refs.reward.energy >= refs.reward.max_energy and refs.time_mode.burst_cooldown_remaining <= 0.0:
			var visible_hazards := _visible_hazard_count(refs)
			var pressure := clampf((danger + float(visible_hazards) * 0.12) / 4.0, 0.0, 1.0)
			if rng.randf() < pressure * float(profile.get("burst_desire", 0.5)):
				refs.run_loop.trigger_time_burst(false)
	if float(memory.get("snap_check", 0.0)) <= 0.0:
		memory["snap_check"] = 0.25
		var snap_cost: float = refs.reward.max_energy * _time_float(refs, &"time_snap_energy_cost_ratio", 0.5)
		if danger > 3.0 and refs.reward.energy >= snap_cost and refs.time_mode.snap_cooldown_remaining <= 0.0:
			if rng.randf() < float(profile.get("skill", 0.7)) * 0.45:
				refs.time_skill.try_snap()


func _visible_hazard_count(refs: Dictionary) -> int:
	var count := 0
	var player_x: float = refs.player.position.x
	for actor in _actors(refs):
		if _actor_kind(actor) == "hazard" and actor.position.x > player_x - 120.0:
			count += 1
	return count


func _manual_interactions(refs: Dictionary, memory: Dictionary) -> void:
	var current_overlaps := {}
	for actor in _actors(refs):
		var id: int = actor.get_instance_id()
		var collision_overlap := _player_actor_overlap(refs, actor, false)
		if collision_overlap:
			current_overlaps[id] = true
			if not Dictionary(memory.get("overlaps", {})).has(id):
				refs.interaction.call("_on_player_area_entered", actor)
		elif _actor_kind(actor) == "hazard" and _player_actor_overlap(refs, actor, true):
			refs.interaction.call("_on_player_grazed", actor)
	memory["overlaps"] = current_overlaps


func _player_actor_overlap(refs: Dictionary, actor, graze := false) -> bool:
	if actor == null or not is_instance_valid(actor):
		return false
	var player: Node2D = refs.player
	var player_half := _player_half_size(refs)
	if graze:
		var graze_distance: float = player.slow_graze_distance if refs.time_mode.time_throttle < -0.25 else player.normal_graze_distance
		player_half += Vector2(graze_distance, graze_distance)
	var actor_half := _actor_half_size(actor)
	return absf(player.position.x - actor.position.x) <= player_half.x + actor_half.x and absf(player.position.y - actor.position.y) <= player_half.y + actor_half.y


func _update_velocity_memory(refs: Dictionary, memory: Dictionary) -> void:
	var previous: Dictionary = memory.get("previous_positions", {})
	var velocities: Dictionary = memory.get("velocities", {})
	var next_previous := {}
	for actor in _actors(refs):
		var id: int = actor.get_instance_id()
		var pos: Vector2 = actor.position
		if previous.has(id):
			velocities[id] = (pos - previous[id]) / _sim_step
		next_previous[id] = pos
	memory["previous_positions"] = next_previous
	memory["velocities"] = velocities


func _build_summary(profile: Dictionary, seed: int, refs: Dictionary, memory: Dictionary) -> Dictionary:
	var stats: Dictionary = refs.reward.get_run_stats()
	var spawned: Dictionary = _active_metrics.get("spawned", {})
	var pickups_spawned := 0
	var pickups_collected := 0.0
	for kind in PICKUP_KINDS:
		pickups_spawned += int(spawned.get(kind, 0))
		pickups_collected += _collected_for_kind(kind, stats)
	return {
		"profile": String(profile.get("id", "")),
		"profile_name": String(profile.get("name", "")),
		"seed": seed,
		"survival_time": refs.run_state.survival_time,
		"finished": refs.run_state.phase == RunState2D.Phase.GAME_OVER,
		"reason": String(_active_metrics.get("run_finished_reason", "未结束")),
		"score": refs.reward.score,
		"coins": refs.reward.coins,
		"time_left": refs.run_state.time_left,
		"upgrade_count": refs.upgrade_system.level,
		"spawned": spawned.duplicate(true),
		"pickups_spawned": pickups_spawned,
		"pickups_collected": pickups_collected,
		"hazards_spawned": int(spawned.get("hazard", 0)),
		"stats": stats,
		"fever_entries": int(_active_metrics.get("fever_entries", 0)),
		"bot_behavior": _bot_behavior_summary(memory),
	}


func _bot_behavior_summary(memory: Dictionary) -> Dictionary:
	var fast_segments := int(memory.get("fast_segment_count", 0))
	var fast_segment_seconds := float(memory.get("fast_segment_seconds", 0.0))
	return {
		"fast_segments": fast_segments,
		"fast_releases": int(memory.get("fast_release_count", 0)),
		"fast_segment_seconds": fast_segment_seconds,
		"avg_fast_segment_seconds": _ratio(fast_segment_seconds, float(fast_segments)),
	}


func _write_jsonl_record(profile: Dictionary, run_index: int, summary: Dictionary) -> void:
	if _jsonl_output_path == "":
		return
	if not FileAccess.file_exists(_jsonl_output_path):
		var created := FileAccess.open(_jsonl_output_path, FileAccess.WRITE)
		if created != null:
			created.close()
	var file := FileAccess.open(_jsonl_output_path, FileAccess.READ_WRITE)
	if file == null:
		push_error("Cannot append JSONL output %s. Error: %s" % [_jsonl_output_path, str(FileAccess.get_open_error())])
		return
	file.seek_end()
	file.store_line(JSON.stringify(_jsonl_record(profile, run_index, summary)))
	file.close()


func _jsonl_record(profile: Dictionary, run_index: int, summary: Dictionary) -> Dictionary:
	var profile_id := String(profile.get("id", ""))
	var seed := int(summary.get("seed", 0))
	return {
		"record_schema": "advanced_balance_probe.v1",
		"run_id": "advanced_%s_%d_%d" % [profile_id, seed, run_index],
		"segment_id": profile_id,
		"segment_name": String(profile.get("name", profile_id)),
		"seed": seed,
		"run_index": run_index,
		"finish_reason": String(summary.get("reason", "未结束")),
		"summary": {
			"survival_time": float(summary.get("survival_time", 0.0)),
			"finished": bool(summary.get("finished", false)),
			"reason": String(summary.get("reason", "未结束")),
			"score": float(summary.get("score", 0.0)),
			"coins": int(summary.get("coins", 0)),
			"time_left": float(summary.get("time_left", 0.0)),
			"upgrade_count": int(summary.get("upgrade_count", 0)),
			"run_stats": summary.get("stats", {}),
			"spawned": summary.get("spawned", {}),
			"pickups_spawned": int(summary.get("pickups_spawned", 0)),
			"pickups_collected": float(summary.get("pickups_collected", 0.0)),
			"hazards_spawned": int(summary.get("hazards_spawned", 0)),
			"fever_entries": int(summary.get("fever_entries", 0)),
			"bot_behavior": summary.get("bot_behavior", {}),
		},
		"derived": {
			"first_time_control_at": -1.0,
			"first_pickup_at": -1.0,
			"first_hit_at": -1.0,
		},
		"bot_stats": {
			"profile_parameters": profile.duplicate(true),
			"sim_step": _sim_step,
			"flush_every_steps": _flush_every_steps,
			"source_script": "tools/run_advanced_balance_probe.gd",
		},
		"samples": [],
	}


func _aggregate_profile(profile: Dictionary, runs: Array) -> Dictionary:
	var aggregate := {
		"profile": profile,
		"runs": runs,
		"count": runs.size(),
		"survival_sum": 0.0,
		"completed_count": 0,
		"score_sum": 0.0,
		"time_left_sum": 0.0,
		"spawned": {},
		"stats": {},
		"fever_entries": 0,
		"finished_count": 0,
		"hit_run_count": 0,
		"fever_run_count": 0,
		"rewind_run_count": 0,
		"bot_behavior": {},
	}
	for run in runs:
		aggregate.survival_sum += float(run.get("survival_time", 0.0))
		aggregate.score_sum += float(run.get("score", 0.0))
		aggregate.time_left_sum += float(run.get("time_left", 0.0))
		if not bool(run.get("finished", false)):
			aggregate.completed_count += 1
		else:
			aggregate.finished_count += 1
		var stats: Dictionary = run.get("stats", {})
		if float(stats.get("hits_taken", 0.0)) > 0.0:
			aggregate.hit_run_count += 1
		if int(run.get("fever_entries", 0)) > 0:
			aggregate.fever_run_count += 1
		if float(stats.get("fever_rewinds", 0.0)) > 0.0:
			aggregate.rewind_run_count += 1
		aggregate.fever_entries += int(run.get("fever_entries", 0))
		_merge_counts(aggregate.spawned, run.get("spawned", {}))
		_merge_float_counts(aggregate.stats, stats)
		_merge_float_counts(aggregate.bot_behavior, run.get("bot_behavior", {}))
	return aggregate


func _print_run_line(profile: Dictionary, index: int, summary: Dictionary) -> void:
	var stats: Dictionary = summary.get("stats", {})
	var pickup_rate := _ratio(float(summary.get("pickups_collected", 0.0)), float(summary.get("pickups_spawned", 0)))
	print(
		"%s #%d seed=%d survival=%.1fs score=%d pickup=%.1f%% hits=%d fever=%d rewinds=%d reason=%s"
		% [
			String(profile.get("name", "")),
			index,
			int(summary.get("seed", 0)),
			float(summary.get("survival_time", 0.0)),
			int(round(float(summary.get("score", 0.0)))),
			pickup_rate * 100.0,
			int(stats.get("hits_taken", 0.0)),
			int(summary.get("fever_entries", 0)),
			int(stats.get("fever_rewinds", 0.0)),
			String(summary.get("reason", "未结束")),
		]
	)


func _print_profile_report(aggregate: Dictionary) -> void:
	var profile: Dictionary = aggregate.profile
	var count := maxf(1.0, float(aggregate.count))
	var stats: Dictionary = aggregate.stats
	var spawned: Dictionary = aggregate.spawned
	var hazards_spawned := float(spawned.get("hazard", 0))
	var hits := float(stats.get("hits_taken", 0.0))
	var fever_rewinds := float(stats.get("fever_rewinds", 0.0))
	var total_pickups_spawned := 0.0
	var total_pickups_collected := 0.0
	for kind in PICKUP_KINDS:
		total_pickups_spawned += float(spawned.get(kind, 0))
		total_pickups_collected += _collected_for_kind(kind, stats)
	print("--- %s 汇总 ---" % String(profile.get("name", "")))
	print(
		"完成%.0fs概率=%.1f%% 平均生存=%.1fs 平均分=%d 平均剩余时间=%.1f"
		% [
			_run_seconds,
			_ratio(float(aggregate.completed_count), count) * 100.0,
			float(aggregate.survival_sum) / count,
			int(round(float(aggregate.score_sum) / count)),
			float(aggregate.time_left_sum) / count,
		]
	)
	print(
		"拾取总率=%.1f%% coin=%.1f%% shard=%.1f%% heart=%.1f%% boost_gate=%.1f%%"
		% [
			_ratio(total_pickups_collected, total_pickups_spawned) * 100.0,
			_pickup_rate("coin", spawned, stats) * 100.0,
			_pickup_rate("time_shard", spawned, stats) * 100.0,
			_pickup_rate("heart", spawned, stats) * 100.0,
			_pickup_rate("boost_gate", spawned, stats) * 100.0,
		]
	)
	print(
		"撞击: 有撞击run=%.1f%% 每100敌人撞击=%.2f 平均每run撞击=%.2f hazards_spawned/run=%.1f"
		% [
			_ratio(float(aggregate.hit_run_count), count) * 100.0,
			_ratio(hits, hazards_spawned) * 100.0,
			hits / count,
			hazards_spawned / count,
		]
	)
	print(
		"Fever: 触发run=%.1f%% 平均触发/run=%.2f 回溯run=%.1f%% 回溯/触发=%.1f%%"
		% [
			_ratio(float(aggregate.fever_run_count), count) * 100.0,
			float(aggregate.fever_entries) / count,
			_ratio(float(aggregate.rewind_run_count), count) * 100.0,
			_ratio(fever_rewinds, float(aggregate.fever_entries)) * 100.0,
		]
	)
	var seconds := maxf(1.0, float(stats.get("seconds_fast", 0.0)) + float(stats.get("seconds_slow", 0.0)) + float(stats.get("seconds_normal", 0.0)))
	print(
		"行为: fast=%.1f%% slow=%.1f%% normal=%.1f%% grazes/run=%.1f burst/run=%.1f snap/run=%.1f"
		% [
			float(stats.get("seconds_fast", 0.0)) / seconds * 100.0,
			float(stats.get("seconds_slow", 0.0)) / seconds * 100.0,
			float(stats.get("seconds_normal", 0.0)) / seconds * 100.0,
			float(stats.get("grazes_total", 0.0)) / count,
			float(stats.get("burst_uses", 0.0)) / count,
			float(stats.get("snap_uses", 0.0)) / count,
		]
	)
	var bot_behavior: Dictionary = aggregate.bot_behavior
	var fast_segments := float(bot_behavior.get("fast_segments", 0.0))
	print(
		"模拟输入: fast按下/run=%.1f fast松开/run=%.1f 平均每段fast=%.2fs"
		% [
			fast_segments / count,
			float(bot_behavior.get("fast_releases", 0.0)) / count,
			_ratio(float(bot_behavior.get("fast_segment_seconds", 0.0)), fast_segments),
		]
	)


func _collected_for_kind(kind: String, stats: Dictionary) -> float:
	match kind:
		"coin":
			return float(stats.get("coins_collected", 0.0))
		"time_shard":
			return float(stats.get("time_shards_collected", 0.0))
		"heart":
			return float(stats.get("hearts_collected", 0.0))
		"boost_gate":
			return float(stats.get("boost_gates_collected", 0.0))
	return 0.0


func _pickup_rate(kind: String, spawned: Dictionary, stats: Dictionary) -> float:
	return _ratio(_collected_for_kind(kind, stats), float(spawned.get(kind, 0)))


func _merge_counts(target: Dictionary, source: Dictionary) -> void:
	for key in source.keys():
		target[key] = int(target.get(key, 0)) + int(source[key])


func _merge_float_counts(target: Dictionary, source: Dictionary) -> void:
	for key in source.keys():
		target[key] = float(target.get(key, 0.0)) + float(source[key])


func _ratio(numerator: float, denominator: float) -> float:
	if denominator <= 0.0:
		return 0.0
	return numerator / denominator


func _actors(refs: Dictionary) -> Array:
	var result := []
	if refs.entity_container == null:
		return result
	for child in refs.entity_container.get_children():
		if child != null and is_instance_valid(child) and not child.is_queued_for_deletion() and child.has_method("update_actor"):
			result.append(child)
	return result


func _flush_queued_entities(refs: Dictionary) -> void:
	if refs.entity_container == null:
		return
	for child in refs.entity_container.get_children():
		if child != null and is_instance_valid(child) and child.is_queued_for_deletion():
			refs.entity_container.remove_child(child)
			child.free()


func _actor_kind(actor) -> String:
	if actor == null or not ("data" in actor) or actor.data == null:
		return ""
	var kind := String(actor.data.kind)
	if kind == "boss_bullet":
		return "hazard"
	return kind


func _actor_half_size(actor) -> Vector2:
	if actor == null or not ("data" in actor) or actor.data == null or actor.data.collision == null:
		return Vector2(24.0, 24.0)
	var collision: Resource = actor.data.collision
	if String(collision.get("shape_type")) == "Circle":
		var radius := float(collision.get("radius")) if collision.get("radius") != null else 24.0
		return Vector2(radius, radius)
	var size: Vector2 = collision.get("size") if collision.get("size") != null else Vector2(48.0, 32.0)
	return size * 0.5


func _player_half_size(refs: Dictionary) -> Vector2:
	var size: Vector2 = refs.player.get_active_collision_size() if refs.player.has_method("get_active_collision_size") else Vector2(52.0, 42.0)
	return size * 0.5


func _time_to_player_x(actor, player: Node2D, memory: Dictionary) -> float:
	var velocity := _actor_velocity(actor, memory)
	if actor.position.x >= player.position.x:
		var closing := maxf(1.0, -velocity.x + maxf(0.0, player.velocity.x))
		return (actor.position.x - player.position.x) / closing
	var reverse_closing := maxf(1.0, velocity.x - minf(0.0, player.velocity.x))
	return (player.position.x - actor.position.x) / reverse_closing


func _actor_velocity(actor, memory: Dictionary) -> Vector2:
	var velocities: Dictionary = memory.get("velocities", {})
	var id: int = actor.get_instance_id()
	if velocities.has(id):
		return velocities[id]
	var data = actor.data if actor != null and "data" in actor else null
	var movement: Resource = data.movement if data != null and data.movement != null else null
	var speed_factor := float(movement.get("speed_factor")) if movement != null and movement.get("speed_factor") != null else 1.0
	return Vector2(-360.0 * speed_factor, 0.0)


func _time_float(refs: Dictionary, property: StringName, fallback: float) -> float:
	var time_config: Resource = _resource_property(refs.run_loop.config, &"time_mode_config", null) as Resource
	return _res_float(time_config, property, fallback)


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value


func _res_float(resource: Resource, property: StringName, fallback: float) -> float:
	return float(_resource_property(resource, property, fallback))


func _res_vector2(resource: Resource, property: StringName, fallback: Vector2) -> Vector2:
	var value = _resource_property(resource, property, fallback)
	return value if value is Vector2 else fallback
