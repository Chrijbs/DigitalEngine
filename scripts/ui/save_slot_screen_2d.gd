class_name SaveSlotScreen2D
extends Control

const MenuMotion := preload("res://scripts/ui/menu_motion_2d.gd")

@export var catalog: Resource = preload("res://data/content/content_catalog_2d.tres")
@export var ui_text: Resource = preload("res://data/ui/save_slot_ui_text_default.tres")
@export var menu_motion_config: Resource = preload("res://data/ui/menu_motion_default.tres")
@export_file("*.tscn") var tutorial_scene_path := "res://scenes/main/main_2d.tscn"
@export_file("*.tscn") var preparation_scene_path := "res://scenes/ui/preparation_screen_2d.tscn"
@export_file("*.tscn") var title_scene_path := "res://scenes/ui/title_screen_2d.tscn"

@onready var progression: ProgressionRepository2D = $ProgressionRepository
@onready var slot_buttons: Array[Button] = [
	$SafeArea/Center/Panel/Margin/VBox/SlotList/Slot1,
	$SafeArea/Center/Panel/Margin/VBox/SlotList/Slot2,
	$SafeArea/Center/Panel/Margin/VBox/SlotList/Slot3,
]
@onready var back_button: Button = $SafeArea/Center/Panel/Margin/VBox/ButtonRow/BackButton
@onready var confirm_overlay: Control = $ConfirmOverlay
@onready var confirm_body: Label = $ConfirmOverlay/Center/Panel/Margin/VBox/Body
@onready var confirm_cancel_button: Button = $ConfirmOverlay/Center/Panel/Margin/VBox/ButtonRow/CancelButton
@onready var confirm_button: Button = $ConfirmOverlay/Center/Panel/Margin/VBox/ButtonRow/ConfirmButton

var _mode := SaveSlotManager2D.MODE_CONTINUE
var _pending_new_slot := 0


func _ready() -> void:
	_mode = SaveSlotManager2D.get_slot_screen_mode()
	for i in range(slot_buttons.size()):
		slot_buttons[i].pressed.connect(_select_slot.bind(i + 1))
	back_button.pressed.connect(func(): get_tree().change_scene_to_file(title_scene_path))
	confirm_cancel_button.pressed.connect(_close_confirm)
	confirm_button.pressed.connect(_confirm_new_slot)
	confirm_overlay.hide()
	_wire_motion()
	_refresh()
	call_deferred("_play_entry_motion")
	_release_default_focus()


func _refresh() -> void:
	var new_mode := _mode == SaveSlotManager2D.MODE_NEW
	for i in range(slot_buttons.size()):
		var slot_index := i + 1
		var summary := SaveSlotManager2D.get_slot_summary(slot_index)
		var exists := bool(summary.get("exists", false))
		var button := slot_buttons[i]
		button.text = _format_slot_button(summary, new_mode)
		button.disabled = (not new_mode) and not exists


func _select_slot(slot_index: int) -> void:
	var summary := SaveSlotManager2D.get_slot_summary(slot_index)
	var exists := bool(summary.get("exists", false))
	if _mode == SaveSlotManager2D.MODE_NEW:
		if exists:
			_open_confirm(slot_index, summary)
		else:
			_start_new_slot(slot_index)
		return
	if not exists:
		return
	_continue_slot(slot_index, summary)


func _start_new_slot(slot_index: int) -> void:
	SaveSlotManager2D.set_active_slot(slot_index)
	progression.set_save_slot(slot_index)
	progression.configure(catalog)
	progression.reset_to_new_save()
	get_tree().change_scene_to_file(tutorial_scene_path)


func _continue_slot(slot_index: int, summary: Dictionary) -> void:
	SaveSlotManager2D.set_active_slot(slot_index)
	if bool(summary.get("tutorial_completed", false)):
		get_tree().change_scene_to_file(preparation_scene_path)
	else:
		get_tree().change_scene_to_file(tutorial_scene_path)


func _open_confirm(slot_index: int, summary: Dictionary) -> void:
	_pending_new_slot = slot_index
	confirm_body.text = _ui(&"overwrite_confirm_format") % [
		slot_index,
		int(summary.get("best_score", 0)),
		int(summary.get("currency", 0)),
	]
	confirm_overlay.show()
	MenuMotion.panel_in(self, confirm_overlay, menu_motion_config)
	call_deferred("_release_ui_focus")


func _close_confirm() -> void:
	_pending_new_slot = 0
	MenuMotion.panel_out(self, confirm_overlay, menu_motion_config)
	_release_default_focus()


func _confirm_new_slot() -> void:
	if _pending_new_slot <= 0:
		return
	_start_new_slot(_pending_new_slot)


func _format_slot_button(summary: Dictionary, new_mode: bool) -> String:
	var slot_index := int(summary.get("slot", 1))
	if not bool(summary.get("exists", false)):
		return _ui(&"empty_slot_format") % [
			slot_index,
			_ui(&"empty_new_hint") if new_mode else _ui(&"empty_continue_hint"),
			_ui(&"click_create_text") if new_mode else _ui(&"choose_other_slot_text"),
		]
	var tutorial := _ui(&"tutorial_completed_text") if bool(summary.get("tutorial_completed", false)) else _ui(&"tutorial_incomplete_text")
	var action := _ui(&"click_overwrite_text") if new_mode else _ui(&"click_continue_text")
	var updated := _format_updated_at(int(summary.get("updated_at_unix", 0)))
	return _ui(&"existing_slot_format") % [
		slot_index,
		tutorial,
		int(summary.get("best_score", 0)),
		int(summary.get("currency", 0)),
		_slot_ship_name(summary),
		int(summary.get("equipped_skill_tree_count", 0)),
		updated,
		action,
	]


func _release_default_focus() -> void:
	call_deferred("_release_ui_focus")


func _format_updated_at(unix_time: int) -> String:
	if unix_time <= 0:
		return _ui(&"unknown_updated_time_text")
	var date := Time.get_datetime_dict_from_unix_time(unix_time)
	return _ui(&"updated_at_format") % [
		int(date.get("year", 0)),
		int(date.get("month", 0)),
		int(date.get("day", 0)),
		int(date.get("hour", 0)),
		int(date.get("minute", 0)),
	]


func _slot_ship_name(summary: Dictionary) -> String:
	var id := StringName(String(summary.get("selected_player_variant_id", _ui(&"default_ship_text"))))
	var variant: Resource = catalog.find_player_variant(id) if catalog != null and catalog.has_method("find_player_variant") else null
	if variant != null:
		var display = variant.get(&"display_name")
		if display != null:
			return String(display)
	return String(id)


func _ui(property: StringName) -> String:
	if ui_text == null:
		return ""
	var value = ui_text.get(property)
	return "" if value == null else String(value)


func _release_ui_focus() -> void:
	get_viewport().gui_release_focus()


func _wire_motion() -> void:
	for button in slot_buttons:
		MenuMotion.wire_button(self, button, menu_motion_config)
	for button in [back_button, confirm_cancel_button, confirm_button]:
		MenuMotion.wire_button(self, button, menu_motion_config)


func _play_entry_motion() -> void:
	for i in range(slot_buttons.size()):
		MenuMotion.row_enter(self, slot_buttons[i], menu_motion_config, i)
