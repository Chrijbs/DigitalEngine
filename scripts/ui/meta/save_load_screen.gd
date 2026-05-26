extends Control
class_name SaveLoadScreen

signal back_requested()
signal load_confirmed()

@export var slot_label_font_size := 14

@onready var slot_list: VBoxContainer = $DimPanel/Panel/MarginContainer/VBoxContainer/SlotList
@onready var load_button: Button = $DimPanel/Panel/MarginContainer/VBoxContainer/ButtonContainer/LoadButton
@onready var delete_button: Button = $DimPanel/Panel/MarginContainer/VBoxContainer/ButtonContainer/DeleteButton
@onready var back_button: Button = $DimPanel/Panel/MarginContainer/VBoxContainer/ButtonContainer/BackButton

const SAVE_PATH := "user://save_slot_1.cfg"

var _has_save: bool = false
var _save_data: Dictionary = {}


func _ready() -> void:
	back_button.pressed.connect(func() -> void: back_requested.emit())
	load_button.pressed.connect(_on_load_pressed)
	delete_button.pressed.connect(_on_delete_pressed)
	_refresh()


func _refresh() -> void:
	var config := ConfigFile.new()
	_has_save = config.load(SAVE_PATH) == OK

	for child in slot_list.get_children():
		if child != slot_list:
			child.queue_free()

	if _has_save:
		_save_data["best_score"] = config.get_value("save", "best_score", 0)
		_save_data["currency"] = config.get_value("save", "currency", 0)
		_save_data["date"] = config.get_value("save", "date", "Unknown")

		var score_label := Label.new()
		score_label.add_theme_font_size_override("font_size", slot_label_font_size)
		score_label.text = "Best Score: %d" % int(_save_data.get("best_score", 0))
		slot_list.add_child(score_label)

		var currency_label := Label.new()
		currency_label.add_theme_font_size_override("font_size", slot_label_font_size)
		currency_label.text = "Currency: %d" % int(_save_data.get("currency", 0))
		slot_list.add_child(currency_label)

		var date_label := Label.new()
		date_label.add_theme_font_size_override("font_size", slot_label_font_size)
		date_label.text = "Saved: %s" % str(_save_data.get("date", "Unknown"))
		slot_list.add_child(date_label)

		load_button.disabled = false
		delete_button.disabled = false
	else:
		var no_save_label := Label.new()
		no_save_label.add_theme_font_size_override("font_size", slot_label_font_size)
		no_save_label.text = "No save data found."
		slot_list.add_child(no_save_label)
		load_button.disabled = true
		delete_button.disabled = true


func _on_load_pressed() -> void:
	if not _has_save:
		return
	_load_progression()
	load_confirmed.emit()


func _on_delete_pressed() -> void:
	if not _has_save:
		return
	DirAccess.remove_absolute(SAVE_PATH)
	_has_save = false
	_save_data.clear()
	_refresh()


func save_to_slot() -> void:
	var progression = _progression()
	if progression == null:
		return

	var config := ConfigFile.new()
	config.set_value("save", "best_score", progression.best_score)
	config.set_value("save", "currency", progression.currency)
	config.set_value("save", "date", Time.get_datetime_string_from_system(false, true))
	config.set_value("progression", "currency", progression.currency)
	config.set_value("progression", "best_score", progression.best_score)
	config.set_value("progression", "selected_player_variant_id", progression.selected_player_variant_id)
	config.set_value("progression", "equipped_module_ids", progression.equipped_module_ids)
	config.set_value("progression", "owned_player_variant_ids", progression.owned_player_variant_ids)
	config.set_value("progression", "unlocked_module_ids", progression.unlocked_module_ids)
	config.set_value("progression", "unlocked_skill_node_ids", progression.unlocked_skill_node_ids)
	config.set_value("progression", "tutorial_completed", progression.tutorial_completed)
	config.save(SAVE_PATH)
	_has_save = true
	_refresh()


func _load_progression() -> void:
	var progression = _progression()
	if progression == null:
		return

	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	if config.has_section_key("progression", "currency"):
		progression.currency = int(config.get_value("progression", "currency"))
	if config.has_section_key("progression", "best_score"):
		progression.best_score = int(config.get_value("progression", "best_score"))
	if config.has_section_key("progression", "selected_player_variant_id"):
		progression.selected_player_variant_id = String(config.get_value("progression", "selected_player_variant_id", "standard"))
	if config.has_section_key("progression", "equipped_module_ids"):
		progression.equipped_module_ids = progression._to_packed_string_array(config.get_value("progression", "equipped_module_ids"))
	if config.has_section_key("progression", "owned_player_variant_ids"):
		progression.owned_player_variant_ids = progression._to_packed_string_array(config.get_value("progression", "owned_player_variant_ids"))
	if config.has_section_key("progression", "unlocked_module_ids"):
		progression.unlocked_module_ids = progression._to_packed_string_array(config.get_value("progression", "unlocked_module_ids"))
	if config.has_section_key("progression", "unlocked_skill_node_ids"):
		progression.unlocked_skill_node_ids = progression._to_packed_string_array(config.get_value("progression", "unlocked_skill_node_ids"))
	if config.has_section_key("progression", "tutorial_completed"):
		progression.tutorial_completed = bool(config.get_value("progression", "tutorial_completed", false))
	progression.save_state()


func _progression():
	return get_node_or_null("/root/Progression")


func open() -> void:
	_refresh()
	show()
	if _has_save:
		load_button.grab_focus()
	else:
		back_button.grab_focus()


func close() -> void:
	hide()
