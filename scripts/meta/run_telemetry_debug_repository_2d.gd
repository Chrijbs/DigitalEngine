class_name RunTelemetryDebugRepository2D
extends RefCounted

const SaveSlotManager2D := preload("res://scripts/meta/save_slot_manager_2d.gd")

var telemetry_config: Resource
var progression: Node
var catalog: Resource
var last_write_path := ""
var last_error := OK

var _spawned_by_kind := {}
var _spawned_by_id := {}


func configure(p_config: Resource, p_progression: Node, p_catalog: Resource) -> void:
	telemetry_config = p_config
	progression = p_progression
	catalog = p_catalog
	reset_run()


func reset_run() -> void:
	_spawned_by_kind.clear()
	_spawned_by_id.clear()


func register_actor_spawned(actor: Node) -> void:
	if actor == null or not ("data" in actor):
		return
	var data: Resource = actor.data
	if data == null:
		return
	var kind := String(_resource_property(data, &"kind", "unknown"))
	var id := String(_resource_property(data, &"id", "unknown"))
	_increment(_spawned_by_kind, kind)
	_increment(_spawned_by_id, id)


func record_run(summary: Dictionary, context: Dictionary = {}) -> bool:
	last_error = OK
	last_write_path = ""
	if not _should_record(context):
		return false
	var survival_time := float(summary.get("survival_time", 0.0))
	if survival_time < _config_float(&"min_survival_seconds", 3.0):
		return false
	var path := _history_path(_slot_index())
	if not _ensure_output_dir():
		return false
	var file := _open_append(path)
	if file == null:
		last_error = FileAccess.get_open_error()
		push_warning("Run telemetry could not open '%s' for writing. Error: %s" % [path, str(last_error)])
		return false
	var record := _build_record(summary, context, _slot_index())
	file.store_line(JSON.stringify(_to_json_safe(record)))
	file.close()
	last_write_path = path
	if _config_bool(&"print_saved_path", true):
		print("Debug run telemetry saved: %s" % ProjectSettings.globalize_path(path))
	return true


func get_history_path(slot_index: int = 0) -> String:
	var resolved_slot := _slot_index() if slot_index <= 0 else slot_index
	return _history_path(resolved_slot)


func _should_record(context: Dictionary) -> bool:
	if telemetry_config == null:
		return false
	if not _config_bool(&"enabled", true):
		return false
	if _config_bool(&"debug_builds_only", true) and not OS.is_debug_build():
		return false
	if not _config_bool(&"record_headless_runs", false) and DisplayServer.get_name() == "headless":
		return false
	if bool(context.get("god_mode", false)) and not _config_bool(&"record_god_mode_runs", false):
		return false
	return true


func _build_record(summary: Dictionary, context: Dictionary, slot_index: int) -> Dictionary:
	var run_payload := summary.duplicate(true)
	if not _config_bool(&"include_run_stats", true):
		run_payload.erase("run_stats")
	var record := {
		"schema_version": _config_int(&"schema_version", 1),
		"recorded_at_unix": Time.get_unix_time_from_system(),
		"recorded_at_local": Time.get_datetime_string_from_system(false, true),
		"slot_index": slot_index,
		"run": run_payload,
		"context": context.duplicate(true),
	}
	if _config_bool(&"include_spawn_counts", true):
		record["spawned"] = {
			"by_kind": _spawned_by_kind.duplicate(true),
			"by_id": _spawned_by_id.duplicate(true),
		}
	if _config_bool(&"include_loadout", true):
		record["loadout"] = _loadout_snapshot(context)
	if _config_bool(&"include_progression_snapshot", true):
		record["progression"] = _progression_snapshot()
	if _config_bool(&"include_engine_snapshot", true):
		record["environment"] = _environment_snapshot()
	return record


func _loadout_snapshot(context: Dictionary) -> Dictionary:
	var snapshot := {
		"selected_player_variant_id": String(context.get("selected_player_variant_id", "")),
		"equipped_skill_tree_ids": [],
		"allowed_skill_tree_ids": context.get("allowed_skill_tree_ids", []),
	}
	if progression != null:
		if "selected_player_variant_id" in progression:
			snapshot["selected_player_variant_id"] = String(progression.selected_player_variant_id)
		if progression.has_method("get_equipped_skill_tree_ids"):
			snapshot["equipped_skill_tree_ids"] = _packed_to_array(progression.get_equipped_skill_tree_ids())
	return snapshot


func _progression_snapshot() -> Dictionary:
	if progression == null:
		return {}
	var snapshot := {}
	if "currency" in progression:
		snapshot["currency"] = int(progression.currency)
	if "best_score" in progression:
		snapshot["best_score"] = int(progression.best_score)
	if "tutorial_completed" in progression:
		snapshot["tutorial_completed"] = bool(progression.tutorial_completed)
	if "permanent_upgrade_levels" in progression:
		snapshot["permanent_upgrade_levels"] = progression.permanent_upgrade_levels.duplicate(true)
	if progression.has_method("get_active_mission_ids"):
		snapshot["active_mission_ids"] = _packed_to_array(progression.get_active_mission_ids())
	return snapshot


func _environment_snapshot() -> Dictionary:
	return {
		"project_version": String(ProjectSettings.get_setting("application/config/version", "")),
		"godot_version": Engine.get_version_info(),
		"debug_build": OS.is_debug_build(),
		"display_server": DisplayServer.get_name(),
	}


func _ensure_output_dir() -> bool:
	var dir := _output_dir()
	if dir == "":
		return false
	var error := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	if error != OK:
		last_error = error
		push_warning("Run telemetry could not create '%s'. Error: %s" % [dir, str(error)])
		return false
	return true


func _open_append(path: String) -> FileAccess:
	if FileAccess.file_exists(path):
		var existing := FileAccess.open(path, FileAccess.READ_WRITE)
		if existing != null:
			existing.seek_end()
		return existing
	return FileAccess.open(path, FileAccess.WRITE)


func _history_path(slot_index: int) -> String:
	var template := String(_config_value(&"file_template", "slot_%d_runs.jsonl"))
	var file_name := template % slot_index if template.contains("%d") else template
	var dir := _output_dir()
	if not dir.ends_with("/"):
		dir += "/"
	return dir + file_name


func _output_dir() -> String:
	return String(_config_value(&"output_dir", "user://debug_run_history")).strip_edges()


func _slot_index() -> int:
	if progression != null and "save_slot_index" in progression and int(progression.save_slot_index) > 0:
		return clampi(int(progression.save_slot_index), 1, SaveSlotManager2D.SLOT_COUNT)
	return SaveSlotManager2D.get_active_slot()


func _increment(target: Dictionary, key: String) -> void:
	target[key] = int(target.get(key, 0)) + 1


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value


func _config_value(property: StringName, fallback: Variant) -> Variant:
	if telemetry_config == null:
		return fallback
	var value = telemetry_config.get(property)
	return fallback if value == null else value


func _config_bool(property: StringName, fallback: bool) -> bool:
	return bool(_config_value(property, fallback))


func _config_int(property: StringName, fallback: int) -> int:
	return int(_config_value(property, fallback))


func _config_float(property: StringName, fallback: float) -> float:
	return float(_config_value(property, fallback))


func _packed_to_array(value: Variant) -> Array:
	var result: Array = []
	if value is PackedStringArray:
		for item in value:
			result.append(String(item))
	elif value is Array:
		for item in value:
			result.append(_to_json_safe(item))
	return result


func _to_json_safe(value: Variant) -> Variant:
	if value == null:
		return null
	if value is Dictionary:
		var result: Dictionary = {}
		for key in value.keys():
			result[String(key)] = _to_json_safe(value[key])
		return result
	if value is Array:
		var array_result: Array = []
		for item in value:
			array_result.append(_to_json_safe(item))
		return array_result
	if value is PackedStringArray:
		return _packed_to_array(value)
	if value is PackedInt32Array or value is PackedInt64Array or value is PackedFloat32Array or value is PackedFloat64Array:
		var number_array: Array = []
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
