class_name SaveSlotScreen2D
extends Control

const SaveSlotManager2D := preload("res://scripts/meta/save_slot_manager_2d.gd")

@export var catalog: Resource = preload("res://data/content/content_catalog_2d.tres")
@export_file("*.tscn") var tutorial_scene_path := "res://scenes/main/main_2d.tscn"
@export_file("*.tscn") var preparation_scene_path := "res://scenes/ui/preparation_screen_2d.tscn"
@export_file("*.tscn") var title_scene_path := "res://scenes/ui/title_screen_2d.tscn"

@onready var progression: ProgressionRepository2D = $ProgressionRepository
@onready var title_label: Label = $SafeArea/Center/Panel/Margin/VBox/Title
@onready var subtitle_label: Label = $SafeArea/Center/Panel/Margin/VBox/Subtitle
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
	_refresh()
	_focus_first_available()


func _refresh() -> void:
	var new_mode := _mode == SaveSlotManager2D.MODE_NEW
	title_label.text = "开始新存档" if new_mode else "继续游戏"
	subtitle_label.text = "选择一个槽位。已有存档需要确认覆盖。" if new_mode else "选择一个已有存档继续。"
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
	confirm_body.text = "槽位 %d 已有存档。\n最高分 %06d，金币 %05d。\n确认后会用一个新存档覆盖它。" % [
		slot_index,
		int(summary.get("best_score", 0)),
		int(summary.get("currency", 0)),
	]
	confirm_overlay.show()
	confirm_cancel_button.grab_focus()


func _close_confirm() -> void:
	_pending_new_slot = 0
	confirm_overlay.hide()
	_focus_first_available()


func _confirm_new_slot() -> void:
	if _pending_new_slot <= 0:
		return
	_start_new_slot(_pending_new_slot)


func _format_slot_button(summary: Dictionary, new_mode: bool) -> String:
	var slot_index := int(summary.get("slot", 1))
	if not bool(summary.get("exists", false)):
		return "槽位 %d\n空存档\n%s" % [slot_index, "点击创建" if new_mode else "没有可继续的存档"]
	var tutorial := "教程完成" if bool(summary.get("tutorial_completed", false)) else "教程未完成"
	var action := "点击覆盖" if new_mode else "点击继续"
	return "槽位 %d\n最高分 %06d  金币 %05d\n%s / %s" % [
		slot_index,
		int(summary.get("best_score", 0)),
		int(summary.get("currency", 0)),
		tutorial,
		action,
	]


func _focus_first_available() -> void:
	for button in slot_buttons:
		if not button.disabled:
			button.grab_focus()
			return
	back_button.grab_focus()
