extends Control
class_name ComboMeter

@export var combo_value: float = 0.0
@export var max_combo: int = 100
@export var fever_active := false
@export var combo_colors: Array[Color] = [
	Color(0.45, 0.48, 0.54),
	Color(0.22, 0.54, 1.00),
	Color(0.62, 0.24, 0.88),
	Color(0.98, 0.74, 0.18),
]
@export var fever_pulse_rate := 10.0

var _progress: ProgressBar
var _label: Label
var _time := 0.0

func _ready() -> void:
	_progress = get_node_or_null("ProgressBar")
	_label = get_node_or_null("Label")

func _process(delta: float) -> void:
	if not _progress:
		return
	_time += delta
	_progress.value = combo_value
	_progress.max_value = max_combo

	var frac := clampf(combo_value / float(max_combo), 0.0, 1.0)
	var color_idx := int(frac * (combo_colors.size() - 1))
	var t := frac * (combo_colors.size() - 1) - float(color_idx)
	var c0: Color = combo_colors[color_idx]
	var c1: Color = combo_colors[mini(color_idx + 1, combo_colors.size() - 1)]
	var tint := c0.lerp(c1, t)

	if fever_active:
		var pulse := (sin(_time * fever_pulse_rate) + 1.0) * 0.5
		tint = tint.lerp(Color.WHITE, pulse * 0.3)

	var sb := _progress.get_theme_stylebox("fill")
	if sb:
		sb.modulate_color = tint
