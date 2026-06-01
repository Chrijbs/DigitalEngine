extends SceneTree

# Usage on macOS:
# HOME=$(mktemp -d) /Applications/Godot.app/Contents/MacOS/Godot --path . --headless --script tools/run_balance_probe.gd

const MAIN_SCENE_PATH := "res://scenes/main/main_2d.tscn"
const SAMPLE_SECONDS := [60.0, 180.0, 300.0, 480.0, 600.0]
const SIM_STEP := 1.0 / 30.0
const FLUSH_EVERY_STEPS := 30

var _finish_reason := "未结束"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed_scene := load(MAIN_SCENE_PATH) as PackedScene
	if packed_scene == null:
		push_error("Balance probe cannot load %s" % MAIN_SCENE_PATH)
		quit(1)
		return

	var game := packed_scene.instantiate()
	_prepare_progression(game)
	var run_loop: Node = game.get_node("Systems/RunLoop")
	run_loop.god_mode = true
	root.add_child(game)
	await process_frame

	var run_state: Node = game.get_node("Systems/RunState")
	var reward: Node = game.get_node("Systems/RewardSystem")
	var upgrade_system: Node = game.get_node("Systems/UpgradeSystem")
	var hud_presenter: Node = game.get_node("Systems/HudPresenter")
	var input: Node = game.get_node("Systems/InputController")

	run_loop.set_process(false)
	hud_presenter.set_process(false)
	input.set_process(false)
	run_state.run_finished.connect(func(reason: StringName): _finish_reason = String(reason))
	upgrade_system.upgrade_choices_ready.connect(_auto_pick_upgrade.bind(upgrade_system))

	run_state.max_time = 999.0
	run_state.start_time = 999.0
	run_state.time_left = 999.0

	print("=== DigitalEngine 运行平衡探针 ===")
	print("模式: 无输入 / 无敌 / 自动选择第一个升级。建议用临时 HOME 运行，避免写入真实 user:// 存档。")
	var sample_index := 0
	var step_count := 0
	while sample_index < SAMPLE_SECONDS.size() and run_state.phase != RunState2D.Phase.GAME_OVER:
		run_loop._process(SIM_STEP)
		step_count += 1
		while sample_index < SAMPLE_SECONDS.size() and run_state.survival_time >= SAMPLE_SECONDS[sample_index]:
			_print_sample(SAMPLE_SECONDS[sample_index], run_state, reward, upgrade_system)
			sample_index += 1
		if step_count % FLUSH_EVERY_STEPS == 0:
			await process_frame

	if run_state.phase == RunState2D.Phase.GAME_OVER:
		print("提前结束: reason=%s survival=%.1fs" % [_finish_reason, run_state.survival_time])
	_print_final(reward, upgrade_system)
	root.remove_child(game)
	game.free()
	await process_frame
	quit()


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


func _auto_pick_upgrade(options: Array, upgrade_system: Node) -> void:
	if options.is_empty():
		return
	var upgrade := options[0] as Resource
	if upgrade == null:
		return
	upgrade_system.call_deferred("apply_upgrade", StringName(upgrade.get("id")))


func _print_sample(sample_second: float, run_state: Node, reward: Node, upgrade_system: Node) -> void:
	var stats: Dictionary = reward.get_run_stats()
	var elapsed := maxf(1.0, run_state.survival_time)
	var minutes := elapsed / 60.0
	var upgrade_progress: Dictionary = upgrade_system.get_progress_state(reward.score)
	print(
		"%dm: score=%d avg_score_per_min=%d level=%d upgrade_progress=%d%% coins=%d coin_income_per_min=%.1f shards=%d shard_income_per_min=%.1f time_from_shards=%.1f death_reason=%s"
		% [
			int(round(sample_second / 60.0)),
			int(round(reward.score)),
			int(round(reward.score / minutes)),
			int(upgrade_progress.get("level", 0)),
			int(round(float(upgrade_progress.get("progress", 0.0)) * 100.0)),
			int(reward.coins),
			float(stats.get("coin_value_collected", 0.0)) / minutes,
			int(stats.get("time_shards_collected", 0.0)),
			float(stats.get("time_shards_collected", 0.0)) / minutes,
			float(stats.get("time_gained_shards", 0.0)),
			_finish_reason,
		]
	)


func _print_final(reward: Node, upgrade_system: Node) -> void:
	var stats: Dictionary = reward.get_run_stats()
	var penalties := float(stats.get("score_hit_penalty", 0.0)) + float(stats.get("score_rewind_penalty", 0.0))
	print("--- score breakdown ---")
	print(
		"passive=%d fast=%d slow=%d normal=%d coin=%d shard=%d boost_gate=%d graze=%d hazards=%d near_miss=%d penalties=%d"
		% [
			int(round(float(stats.get("score_passive", 0.0)))),
			int(round(float(stats.get("score_fast_mode", 0.0)))),
			int(round(float(stats.get("score_slow_mode", 0.0)))),
			int(round(float(stats.get("score_normal_mode", 0.0)))),
			int(round(float(stats.get("score_coin", 0.0)))),
			int(round(float(stats.get("score_time_shard", 0.0)))),
			int(round(float(stats.get("score_boost_gate", 0.0)))),
			int(round(float(stats.get("score_graze", 0.0)))),
			int(round(float(stats.get("score_hazard_destroy", 0.0)))),
			int(round(float(stats.get("score_near_miss", 0.0)))),
			int(round(penalties)),
		]
	)
	print("--- economy and survival ---")
	print(
		"coins=%d coin_value=%d shards=%d time_from_shards=%.1f boost_gates=%d hits=%d burst_uses=%d burst_cleared=%d upgrades=%d"
		% [
			int(reward.coins),
			int(round(float(stats.get("coin_value_collected", 0.0)))),
			int(stats.get("time_shards_collected", 0.0)),
			float(stats.get("time_gained_shards", 0.0)),
			int(stats.get("boost_gates_collected", 0.0)),
			int(stats.get("hits_taken", 0.0)),
			int(stats.get("burst_uses", 0.0)),
			int(stats.get("burst_hazards_cleared", 0.0)),
			int(upgrade_system.level),
		]
	)
