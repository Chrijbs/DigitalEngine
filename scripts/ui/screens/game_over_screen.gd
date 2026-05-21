extends Control
class_name GameOverScreen

@onready var score_label: Label = $CenterContainer/VBoxContainer/ScoreLabel
@onready var best_label: Label = $CenterContainer/VBoxContainer/BestLabel
@onready var prompt_label: Label = $CenterContainer/VBoxContainer/PromptLabel

var pulse_time := 0.0

func _process(delta: float) -> void:
	if visible:
		pulse_time += delta
		var alpha := 0.4 + 0.6 * (0.5 + 0.5 * sin(pulse_time * 5.0))
		if prompt_label != null:
			prompt_label.modulate.a = alpha

func set_scores(score_val: float, best_score_val: int) -> void:
	if score_label != null:
		score_label.text = "最终得分  %07d" % int(score_val)
	if best_label != null:
		best_label.text = "历史最高  %07d" % best_score_val
