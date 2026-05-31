class_name SaveSlotManager2D
extends RefCounted

const SLOT_COUNT := 3
const MODE_NEW := "new"
const MODE_CONTINUE := "continue"
const ACTIVE_SLOT_PATH := "user://active_save_slot.cfg"
const SLOT_SCREEN_MODE_PATH := "user://save_slot_screen_mode.cfg"
const LEGACY_SLOT_PATH := "user://progression.cfg"
const SLOT_PATH_TEMPLATE := "user://progression_slot_%d.cfg"


static func slot_path(slot_index: int) -> String:
	slot_index = clampi(slot_index, 1, SLOT_COUNT)
	if slot_index == 1:
		return LEGACY_SLOT_PATH
	return SLOT_PATH_TEMPLATE % slot_index


static func active_slot_path() -> String:
	return slot_path(get_active_slot())


static func get_active_slot() -> int:
	var config_file := ConfigFile.new()
	if config_file.load(ACTIVE_SLOT_PATH) != OK:
		return 1
	return clampi(int(config_file.get_value("slot", "index", 1)), 1, SLOT_COUNT)


static func set_active_slot(slot_index: int) -> void:
	var config_file := ConfigFile.new()
	config_file.set_value("slot", "index", clampi(slot_index, 1, SLOT_COUNT))
	config_file.save(ACTIVE_SLOT_PATH)


static func set_slot_screen_mode(mode: String) -> void:
	var config_file := ConfigFile.new()
	config_file.set_value("screen", "mode", MODE_NEW if mode == MODE_NEW else MODE_CONTINUE)
	config_file.save(SLOT_SCREEN_MODE_PATH)


static func get_slot_screen_mode() -> String:
	var config_file := ConfigFile.new()
	if config_file.load(SLOT_SCREEN_MODE_PATH) != OK:
		return MODE_CONTINUE
	var mode := String(config_file.get_value("screen", "mode", MODE_CONTINUE))
	return MODE_NEW if mode == MODE_NEW else MODE_CONTINUE


static func any_slot_exists() -> bool:
	for slot_index in range(1, SLOT_COUNT + 1):
		if slot_exists(slot_index):
			return true
	return false


static func slot_exists(slot_index: int) -> bool:
	return FileAccess.file_exists(slot_path(slot_index))


static func get_slot_summary(slot_index: int) -> Dictionary:
	slot_index = clampi(slot_index, 1, SLOT_COUNT)
	var result := {
		"slot": slot_index,
		"exists": false,
		"path": slot_path(slot_index),
		"currency": 0,
		"best_score": 0,
		"tutorial_completed": false,
		"selected_player_variant_id": "standard",
		"equipped_skill_tree_count": 0,
		"updated_at_unix": 0,
	}
	if not slot_exists(slot_index):
		return result
	var config_file := ConfigFile.new()
	if config_file.load(slot_path(slot_index)) != OK:
		return result
	result["exists"] = true
	result["currency"] = int(config_file.get_value("progression", "currency", 0))
	result["best_score"] = int(config_file.get_value("progression", "best_score", 0))
	result["tutorial_completed"] = bool(config_file.get_value("progression", "tutorial_completed", false))
	result["selected_player_variant_id"] = String(config_file.get_value("progression", "selected_player_variant_id", "standard"))
	var equipped = config_file.get_value("progression", "equipped_skill_tree_ids", PackedStringArray())
	result["equipped_skill_tree_count"] = _packed_size(equipped)
	result["updated_at_unix"] = int(config_file.get_value("meta", "updated_at_unix", 0))
	return result


static func _packed_size(value: Variant) -> int:
	if value is PackedStringArray:
		return value.size()
	if value is Array:
		return value.size()
	return 0
