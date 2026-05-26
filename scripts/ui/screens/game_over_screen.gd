extends Control
class_name GameOverScreen

@onready var score_label: Label = $CenterContainer/VBoxContainer/ScoreLabel
@onready var best_label: Label = $CenterContainer/VBoxContainer/BestLabel
@onready var prompt_label: Label = $CenterContainer/VBoxContainer/PromptLabel

@export var pulse_min_alpha := 0.4
@export var pulse_max_alpha := 1.0
@export var pulse_frequency := 5.0

var pulse_time := 0.0

func _process(delta: float) -> void:
	if visible:
		pulse_time += delta
		var alpha := pulse_min_alpha + (pulse_max_alpha - pulse_min_alpha) * (0.5 + 0.5 * sin(pulse_time * pulse_frequency))
		if prompt_label != null:
			prompt_label.modulate.a = alpha

func set_scores(score_val: float, best_score_val: int) -> void:
	if score_label != null:
		score_label.text = "最终得分  %07d" % int(score_val)
	if best_label != null:
		best_label.text = "历史最高  %07d" % best_score_val
