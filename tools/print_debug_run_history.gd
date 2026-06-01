extends SceneTree

const DEFAULT_GAME_CONFIG := preload("res://data/config/game_config_2d.tres")
const SaveSlotManager2D := preload("res://scripts/meta/save_slot_manager_2d.gd")


func _init() -> void:
	var args := _parse_args()
	var slot := clampi(int(args.get("slot", SaveSlotManager2D.get_active_slot())), 1, SaveSlotManager2D.SLOT_COUNT)
	var limit := maxi(1, int(args.get("limit", 10)))
	var path := String(args.get("path", _history_path(slot)))
	_print_history(path, limit)
	quit()


func _parse_args() -> Dictionary:
	var result := {}
	for arg in OS.get_cmdline_user_args():
		if not arg.begins_with("--"):
			continue
		var pair := arg.substr(2).split("=", false, 1)
		if pair.size() == 2:
			result[pair[0]] = pair[1]
	return result


func _history_path(slot: int) -> String:
	var telemetry_config: Resource = DEFAULT_GAME_CONFIG.get(&"run_telemetry_config") as Resource
	var output_dir := "user://debug_run_history"
	var file_template := "slot_%d_runs.jsonl"
	if telemetry_config != null:
		var configured_dir = telemetry_config.get(&"output_dir")
		if configured_dir != null:
			output_dir = String(configured_dir)
		var configured_template = telemetry_config.get(&"file_template")
		if configured_template != null:
			file_template = String(configured_template)
	var file_name := file_template % slot if file_template.contains("%d") else file_template
	if not output_dir.ends_with("/"):
		output_dir += "/"
	return output_dir + file_name


func _print_history(path: String, limit: int) -> void:
	print("Debug run history path: %s" % ProjectSettings.globalize_path(path))
	if not FileAccess.file_exists(path):
		print("No debug run history found.")
		return
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		print("Could not open history file. Error: %s" % str(FileAccess.get_open_error()))
		return
	var lines: Array[String] = []
	while not file.eof_reached():
		var line := file.get_line().strip_edges()
		if line != "":
			lines.append(line)
	file.close()
	print("Total records: %d" % lines.size())
	var start := maxi(0, lines.size() - limit)
	for index in range(start, lines.size()):
		var parsed = JSON.parse_string(lines[index])
		if not (parsed is Dictionary):
			continue
		_print_record(index + 1, parsed)


func _print_record(index: int, record: Dictionary) -> void:
	var run_value = record.get("run", {})
	var run: Dictionary = run_value if run_value is Dictionary else {}
	var stats_value = run.get("run_stats", {})
	var stats: Dictionary = stats_value if stats_value is Dictionary else {}
	var spawned_value = record.get("spawned", {})
	var spawned: Dictionary = spawned_value if spawned_value is Dictionary else {}
	var spawned_by_kind_value = spawned.get("by_kind", {})
	var spawned_by_kind: Dictionary = spawned_by_kind_value if spawned_by_kind_value is Dictionary else {}
	var survival := float(run.get("survival_time", 0.0))
	var fast_seconds := float(stats.get("seconds_fast", 0.0))
	var slow_seconds := float(stats.get("seconds_slow", 0.0))
	var active_seconds := maxf(0.001, fast_seconds + slow_seconds + float(stats.get("seconds_normal", 0.0)))
	var fast_pct := fast_seconds / active_seconds * 100.0
	var slow_pct := slow_seconds / active_seconds * 100.0
	print(
		"#%d %s score=%d survival=%.1fs reason=%s coins=%d shards=%d hearts=%d hazards_spawned=%d hits=%d fast=%.1f%% slow=%.1f%%" % [
			index,
			String(record.get("recorded_at_local", "")),
			int(round(float(run.get("score", 0.0)))),
			survival,
			String(run.get("reason", "")),
			int(run.get("coins", 0)),
			int(round(float(stats.get("time_shards_collected", 0.0)))),
			int(round(float(stats.get("hearts_collected", 0.0)))),
			int(spawned_by_kind.get("hazard", 0)),
			int(round(float(stats.get("hits_taken", 0.0)))),
			fast_pct,
			slow_pct,
		]
	)
