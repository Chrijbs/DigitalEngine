# DEPRECATED: replaced by res://scenes/ui/widgets/energy_meter.tscn
extends Control
class_name EnergyBar

@onready var progress_bar: ProgressBar = $VBoxContainer/ProgressBar
@onready var label: Label = $VBoxContainer/Label
@onready var fill_style: StyleBoxFlat = progress_bar.get_theme_stylebox("fill") as StyleBoxFlat

func update_energy(energy: float, max_energy: float) -> void:
	if progress_bar == null or label == null:
		return
		
	progress_bar.max_value = max_energy
	progress_bar.value = energy
	
	var is_max := energy >= max_energy
	var fill_color := Color(0.2, 1.0, 0.4) if not is_max else Color(1.0, 0.8, 0.2)
	
	if is_max:
		# Flashing effect when energy is full
		var pulse := int(Time.get_ticks_msec() / 150.0) % 2 == 0
		fill_color = Color(1.0, 1.0, 1.0) if pulse else Color(0.25, 0.95, 1.0)
		
	# Apply stylebox color overrides if custom flat style is used, otherwise use modulate
	if fill_style != null:
		fill_style.bg_color = fill_color
	else:
		progress_bar.modulate = fill_color
		
	# Update label text and color
	var text_percent := int((energy / max_energy) * 100.0)
	if is_max:
		label.text = "能量：100%  [ 按 E 释放时间爆发 ]"
	else:
		label.text = "能量：%d%%  [ 擦边充能，满后按 E 释放时间爆发 ]" % text_percent
		
	label.add_theme_color_override("font_color", fill_color)
