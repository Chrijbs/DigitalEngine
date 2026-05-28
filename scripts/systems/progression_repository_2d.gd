class_name ProgressionRepository2D
extends Node

signal changed()

const SAVE_PATH := "user://progression.cfg"

var catalog: Resource
var currency := 0
var best_score := 0
var tutorial_completed := false
var unlocked_module_ids: PackedStringArray = []
var owned_player_variant_ids: PackedStringArray = ["standard"]
var selected_player_variant_id := "standard"


func configure(p_catalog: Resource) -> void:
	catalog = p_catalog
	load_state()


func load_state() -> void:
	var config_file := ConfigFile.new()
	if config_file.load(SAVE_PATH) != OK:
		return
	currency = int(config_file.get_value("progression", "currency", currency))
	best_score = int(config_file.get_value("progression", "best_score", best_score))
	tutorial_completed = bool(config_file.get_value("progression", "tutorial_completed", tutorial_completed))
	unlocked_module_ids = _to_packed(config_file.get_value("progression", "unlocked_module_ids", unlocked_module_ids))
	owned_player_variant_ids = _to_packed(config_file.get_value("progression", "owned_player_variant_ids", owned_player_variant_ids))
	selected_player_variant_id = String(config_file.get_value("progression", "selected_player_variant_id", selected_player_variant_id))


func save_state() -> void:
	var config_file := ConfigFile.new()
	config_file.set_value("progression", "currency", currency)
	config_file.set_value("progression", "best_score", best_score)
	config_file.set_value("progression", "tutorial_completed", tutorial_completed)
	config_file.set_value("progression", "unlocked_module_ids", unlocked_module_ids)
	config_file.set_value("progression", "owned_player_variant_ids", owned_player_variant_ids)
	config_file.set_value("progression", "selected_player_variant_id", selected_player_variant_id)
	config_file.save(SAVE_PATH)
	changed.emit()


func record_run(score: int, coins: int) -> void:
	currency += maxi(0, coins)
	best_score = maxi(best_score, score)
	save_state()


func _to_packed(value: Variant) -> PackedStringArray:
	if value is PackedStringArray:
		return value
	var result := PackedStringArray()
	if value is Array:
		for item in value:
			result.append(String(item))
	return result
