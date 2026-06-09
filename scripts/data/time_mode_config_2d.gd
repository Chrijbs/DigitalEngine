class_name TimeModeConfig2D
extends Resource

@export_group("World And Timer Scales")
@export var fast_world_scale := 3.0
@export var slow_world_scale := 0.52
@export var fast_timer_rate := 0.45
@export var slow_timer_rate := 2.0

@export_group("Throttle Feel")
@export var fast_launch_acceleration := 2.4
@export var fast_launch_max_speed := 1.75
@export var brake_force := 5.6
@export var throttle_coast_drag := 2.4
@export var time_throttle_return_speed := 2.2

@export_group("Overdrive")
@export_range(0.0, 0.99, 0.01) var fast_overdrive_charge_threshold := 0.55
@export var fast_overdrive_threshold := 0.72
@export var fast_overdrive_grace := 1.25
@export var fast_overdrive_ramp_seconds := 2.0
@export var fast_overdrive_recovery_speed := 1.35
@export var fast_overdrive_timer_rate := 6.0
@export var fast_overdrive_force_recovery_seconds := 5.0

@export_group("Slow Overload")
@export_range(0.0, 0.99, 0.01) var slow_overload_threshold := 0.72
@export var slow_overload_grace := 1.25
@export var slow_overload_ramp_seconds := 2.0
@export var slow_overload_recovery_speed := 1.35

@export_group("Time Snap")
@export var time_snap_duration := 1.0
@export var time_snap_cooldown := 8.0
@export_range(0.0, 1.0, 0.01) var time_snap_energy_cost_ratio := 0.5
@export var time_snap_engine_scale := 1.0
@export var time_snap_preserve_world_scale := true
@export var time_snap_invulnerable_seconds := 1.0
@export var time_snap_dash_duration := 0.7
@export var time_snap_dash_distance := 630.0
@export var time_snap_dash_max_distance := 1080.0
@export var time_snap_min_effective_distance := 90.0
@export_range(0.0, 1.0, 0.01) var time_snap_vertical_direction_weight := 0.45
@export var time_snap_home_suppression_seconds := 0.55

@export_group("Burst")
@export var time_burst_cooldown := 20.0
@export var time_burst_restore_full_health := true
