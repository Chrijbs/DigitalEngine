class_name TutorialOverlay2D
extends CanvasLayer

@onready var panel: Control = $Root/Panel
@onready var title_label: Label = $Root/Panel/Margin/VBox/Title
@onready var body_label: Label = $Root/Panel/Margin/VBox/Body
@onready var goal_label: Label = $Root/Panel/Margin/VBox/Goal
@onready var progress_bar: ProgressBar = $Root/Panel/Margin/VBox/Progress


func _ready() -> void:
	hide_step()


func show_step(step: Resource, progress: float) -> void:
	if step == null:
		hide_step()
		return
	show()
	if panel != null:
		panel.show()
	_set_label(title_label, String(step.get(&"title") if step.get(&"title") != null else ""))
	_set_label(body_label, String(step.get(&"body") if step.get(&"body") != null else ""))
	_set_label(goal_label, String(step.get(&"goal_text") if step.get(&"goal_text") != null else ""))
	if progress_bar != null:
		progress_bar.value = clampf(progress, 0.0, 1.0) * 100.0


func show_completion(title: String, body: String) -> void:
	show()
	if panel != null:
		panel.show()
	_set_label(title_label, title)
	_set_label(body_label, body)
	_set_label(goal_label, "即将开始正式游戏")
	if progress_bar != null:
		progress_bar.value = 100.0


func hide_step() -> void:
	hide()
	if panel != null:
		panel.hide()


func _set_label(label: Label, text: String) -> void:
	if label != null:
		label.text = text
