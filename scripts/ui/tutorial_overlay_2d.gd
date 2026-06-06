class_name TutorialOverlay2D
extends CanvasLayer

@export var ui_text: Resource = preload("res://data/ui/tutorial_overlay_ui_text_default.tres")

@onready var root: Control = $Root
@onready var panel: Control = $Root/Panel
@onready var title_label: Label = $Root/Panel/Margin/VBox/Title
@onready var body_label: Label = $Root/Panel/Margin/VBox/Body
@onready var goal_label: Label = $Root/Panel/Margin/VBox/Goal
@onready var progress_bar: ProgressBar = $Root/Panel/Margin/VBox/Progress

var toast_timer := 0.0


func _ready() -> void:
	_set_mouse_passthrough(root)
	hide_step()


func _process(delta: float) -> void:
	if toast_timer <= 0.0:
		return
	toast_timer = maxf(0.0, toast_timer - delta)
	if toast_timer <= 0.0:
		hide_step()


func show_step(step: Resource, progress: float) -> void:
	if step == null:
		hide_step()
		return
	toast_timer = 0.0
	show()
	if panel != null:
		panel.show()
	_set_label(title_label, String(step.get(&"title") if step.get(&"title") != null else ""))
	_set_label(body_label, String(step.get(&"body") if step.get(&"body") != null else ""))
	_set_label(goal_label, String(step.get(&"goal_text") if step.get(&"goal_text") != null else ""))
	if progress_bar != null:
		progress_bar.value = clampf(progress, 0.0, 1.0) * 100.0


func show_completion(title: String, body: String) -> void:
	toast_timer = 0.0
	show()
	if panel != null:
		panel.show()
	_set_label(title_label, title)
	_set_label(body_label, body)
	_set_label(goal_label, _ui(&"completion_goal_text"))
	if progress_bar != null:
		progress_bar.value = 100.0


func show_mission_start(missions: Array) -> void:
	if missions.is_empty():
		return
	var body := ""
	for mission in missions:
		if not (mission is Dictionary):
			continue
		if not body.is_empty():
			body += "\n"
		body += _ui(&"mission_line_format") % [
			String(mission.get("difficulty_label", _ui(&"mission_difficulty_fallback"))),
			String(mission.get("title", "")),
		]
	_show_toast(_ui(&"mission_start_title"), body, _ui(&"mission_start_goal_text"), _ui_float(&"mission_start_duration"), 0.0)


func show_mission_completed(mission: Dictionary) -> void:
	var reward := int(mission.get("reward_coins", 0))
	_show_toast(
		_ui(&"mission_completed_title"),
		String(mission.get("title", "")),
		_ui(&"mission_completed_goal_format") % reward,
		_ui_float(&"mission_completed_duration"),
		100.0
	)


func hide_step() -> void:
	toast_timer = 0.0
	hide()
	if panel != null:
		panel.hide()


func _set_label(label: Label, text: String) -> void:
	if label != null:
		label.text = text


func _show_toast(title: String, body: String, goal: String, duration: float, progress: float) -> void:
	show()
	if panel != null:
		panel.show()
	_set_label(title_label, title)
	_set_label(body_label, body)
	_set_label(goal_label, goal)
	if progress_bar != null:
		progress_bar.value = clampf(progress, 0.0, 100.0)
	toast_timer = maxf(0.1, duration)


func _ui(property: StringName) -> String:
	if ui_text == null:
		return ""
	var value = ui_text.get(property)
	return "" if value == null else String(value)


func _ui_float(property: StringName) -> float:
	if ui_text == null:
		return 0.0
	var value = ui_text.get(property)
	return 0.0 if value == null else float(value)


func _set_mouse_passthrough(node: Node) -> void:
	if node is Control:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_set_mouse_passthrough(child)
