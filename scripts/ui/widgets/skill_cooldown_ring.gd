extends Control
class_name SkillCooldownRing

@export var snap_cooldown_frac: float = 0.0
@export var burst_cooldown_frac: float = 0.0
@export var snap_ready_color := Color(0.42, 0.82, 1.00)
@export var burst_ready_color := Color(1.00, 0.72, 0.18)

var _snap_ring: TextureProgressBar
var _burst_ring: TextureProgressBar

func _ready() -> void:
	var bars := get_children().filter(func(c): return c is TextureProgressBar)
	if bars.size() >= 2:
		_snap_ring = bars[0]
		_burst_ring = bars[1]
	elif bars.size() == 1:
		_snap_ring = bars[0]

func _process(_delta: float) -> void:
	if _snap_ring:
		_snap_ring.value = snap_cooldown_frac
		_snap_ring.tint_over = snap_ready_color if snap_cooldown_frac >= 1.0 else _snap_ring.tint_over
	if _burst_ring:
		_burst_ring.value = burst_cooldown_frac
		_burst_ring.tint_over = burst_ready_color if burst_cooldown_frac >= 1.0 else _burst_ring.tint_over
