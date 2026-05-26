extends Control
class_name EnergyMeter

@export var energy: float = 0.0
@export var max_energy: float = 100.0
@export var burst_cooldown_ready := false
@export var energy_low_color := Color(0.28, 0.30, 0.34)
@export var energy_mid_color := Color(0.42, 0.82, 1.00)
@export var energy_full_color := Color(1.00, 0.72, 0.18)

var _progress: ProgressBar
var _label: Label

func _ready() -> void:
	_progress = get_node_or_null("ProgressBar")
	_label = get_node_or_null("Label")

func _process(_delta: float) -> void:
	if not _progress:
		return
	_progress.value = energy
	_progress.max_value = max_energy
	var frac := energy / max_energy if max_energy > 0 else 0.0
	var tint: Color
	if frac < 0.5:
		tint = energy_low_color
	elif frac < 0.99:
		tint = energy_mid_color
	else:
		tint = energy_full_color
	_progress.get_theme_stylebox("fill").modulate_color = tint if _progress.get_theme_stylebox("fill") else null
