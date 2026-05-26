extends Control
class_name ModeIndicator

@export var active_mode: int = 0
@export var throttle: float = 0.0
@export var mode_normal_color := Color(0.86, 0.90, 0.96)
@export var mode_slow_color := Color(0.50, 0.75, 1.00)
@export var mode_fast_color := Color(1.00, 0.68, 0.26)
@export var mode_inactive_alpha := 0.2

var _icons: Array[TextureRect] = []

func _ready() -> void:
	for child in get_children():
		if child is TextureRect:
			_icons.append(child)

func _process(_delta: float) -> void:
	for i in _icons.size():
		if not is_instance_valid(_icons[i]):
			continue
		if i == active_mode:
			_icons[i].modulate.a = 1.0
			match i:
				0: _icons[i].modulate = Color(mode_normal_color, 1.0)
				1: _icons[i].modulate = Color(mode_slow_color, 1.0)
				2: _icons[i].modulate = Color(mode_fast_color, 1.0)
		else:
			_icons[i].modulate.a = mode_inactive_alpha
