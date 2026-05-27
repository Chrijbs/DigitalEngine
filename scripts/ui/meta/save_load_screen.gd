extends Control
class_name SaveLoadScreen

signal back_requested()
signal load_confirmed()

const SAVE_SLOT_PATH := "user://save_slot_1.cfg"

@export var slot_label_font_size := 14

@onready var slot_list: VBoxContainer = $DimPanel/Panel/MarginContainer/VBoxContainer/SlotList
@onready var load_button: Button = $DimPanel/Panel/MarginContainer/VBoxContainer/ButtonContainer/LoadButton
@onready var delete_button: Button = $DimPanel/Panel/MarginContainer/VBoxContainer/ButtonContainer/DeleteButton
@onready var back_button: Button = $DimPanel/Panel/MarginContainer/VBoxContainer/ButtonContainer/BackButton


func _ready() -> void:
	back_button.pressed.connect(func() -> void: back_requested.emit())
	load_button.pressed.connect(_on_load_pressed)
	delete_button.pressed.connect(_on_delete_pressed)
	_refresh()


func _progression() -> ProgressionState:
	return get_node_or_null("/root/Progression") as ProgressionState


func _refresh() -> void:
	for child in slot_list.get_children():
		if child != slot_list:
			child.queue_free()

	var has_data := FileAccess.file_exists(SAVE_SLOT_PATH)
	
	if has_data:
		var config := ConfigFile.new()
		var err := config.load(SAVE_SLOT_PATH)
		if err == OK:
			var best_score := int(config.get_value("progression", "best_score", 0))
			var currency := int(config.get_value("progression", "currency", 0))
			var date := String(config.get_value("progression", "date", ""))

			var score_label := Label.new()
			score_label.add_theme_font_size_override("font_size", slot_label_font_size)
			score_label.text = "Best Score: %d" % best_score
			slot_list.add_child(score_label)

			var currency_label := Label.new()
			currency_label.add_theme_font_size_override("font_size", slot_label_font_size)
			currency_label.text = "Currency: %d" % currency
			slot_list.add_child(currency_label)

			if not date.is_empty():
				var date_label := Label.new()
				date_label.add_theme_font_size_override("font_size", slot_label_font_size)
				date_label.text = "Saved: %s" % date
				slot_list.add_child(date_label)

			load_button.disabled = false
			delete_button.disabled = false
		else:
			has_data = false

	if not has_data:
		var no_save_label := Label.new()
		no_save_label.add_theme_font_size_override("font_size", slot_label_font_size)
		no_save_label.text = "No save data found."
		slot_list.add_child(no_save_label)
		load_button.disabled = true
		delete_button.disabled = true


func _on_load_pressed() -> void:
	if not FileAccess.file_exists(SAVE_SLOT_PATH):
		return
	
	var config := ConfigFile.new()
	var err := config.load(SAVE_SLOT_PATH)
	if err != OK:
		return
	
	var prog := _progression()
	if prog != null:
		prog.currency = int(config.get_value("progression", "currency", 0))
		prog.best_score = int(config.get_value("progression", "best_score", 0))
		prog.selected_player_variant_id = String(config.get_value("progression", "selected_player_variant_id", "standard"))
		prog.equipped_module_ids = String(config.get_value("progression", "equipped_module_ids", [])).split(",", false)
		prog.owned_player_variant_ids = String(config.get_value("progression", "owned_player_variant_ids", ["standard"])).split(",", false)
		prog.unlocked_module_ids = String(config.get_value("progression", "unlocked_module_ids", [])).split(",", false)
		prog.tutorial_completed = bool(config.get_value("progression", "tutorial_completed", false))
		prog.save_state()
	
	load_confirmed.emit()


func _on_delete_pressed() -> void:
	if FileAccess.file_exists(SAVE_SLOT_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_SLOT_PATH))
	_refresh()


func save_to_slot() -> void:
	var prog := _progression()
	if prog == null:
		return
	
	var config := ConfigFile.new()
	config.set_value("progression", "currency", prog.currency)
	config.set_value("progression", "best_score", prog.best_score)
	config.set_value("progression", "selected_player_variant_id", prog.selected_player_variant_id)
	config.set_value("progression", "equipped_module_ids", ",".join(prog.equipped_module_ids))
	config.set_value("progression", "owned_player_variant_ids", ",".join(prog.owned_player_variant_ids))
	config.set_value("progression", "unlocked_module_ids", ",".join(prog.unlocked_module_ids))
	config.set_value("progression", "tutorial_completed", prog.tutorial_completed)
	config.set_value("progression", "date", Time.get_datetime_string_from_system(false, true))
	config.save(SAVE_SLOT_PATH)
	
	# Also update progression's own date for display
	prog.last_saved_date = Time.get_datetime_string_from_system(false, true)
	_refresh()


func open() -> void:
	_refresh()
	show()
	if load_button.disabled:
		back_button.grab_focus()
	else:
		load_button.grab_focus()


func close() -> void:
	hide()