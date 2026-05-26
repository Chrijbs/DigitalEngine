extends Control
class_name PulseLabel

@export var min_alpha := 0.4
@export var max_alpha := 1.0
@export var frequency := 5.0
@export var label_text: String = "":
	set(value):
		label_text = value
		if _label:
			_label.text = value

var _label: Label
var _time := 0.0

func _ready() -> void:
	_label = get_node_or_null("Label")
	if _label:
		_label.text = label_text

func _process(delta: float) -> void:
	if not _label:
		return
	_time += delta
	var a := lerpf(min_alpha, max_alpha, (sin(_time * frequency) + 1.0) * 0.5)
	_label.modulate.a = a
