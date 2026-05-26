# DEPRECATED: functionality moved to res://scenes/ui/widgets/energy_meter.tscn
extends Control
class_name PlayerPressureBar

@onready var throttle_fill_rect: ColorRect = $ThrottleFill
@onready var pressure_fill_rect: ColorRect = $PressureFill
@onready var marker: ColorRect = $Marker

const BAR_WIDTH := 76.0

func update_bar(time_throttle: float, fast_overdrive_time: float, fast_overdrive_grace: float, boost_burst_threshold: float) -> void:
	var pressure := clampf(fast_overdrive_time / maxf(0.01, fast_overdrive_grace + 2.0), 0.0, 1.0)
	var throttle_fill := clampf(time_throttle, 0.0, 1.0)
	
	# Determine fill color
	var fill_color := Color(1.0, 0.68, 0.18)
	if pressure > 0.58:
		fill_color = Color(1.0, 0.18, 0.12) # Red alert
	elif throttle_fill < boost_burst_threshold:
		fill_color = Color(1.0, 0.86, 0.32) # Standard yellow
		
	# Update widths and colors
	# Subtracting 2 to account for borders
	var fill_max_width := BAR_WIDTH - 2.0
	
	if throttle_fill_rect != null:
		throttle_fill_rect.size.x = fill_max_width * throttle_fill
		throttle_fill_rect.color = fill_color
		
	if pressure_fill_rect != null:
		pressure_fill_rect.size.x = fill_max_width * pressure
		
	if marker != null:
		# Position marker at the threshold percentage
		marker.position.x = 1.0 + fill_max_width * boost_burst_threshold
