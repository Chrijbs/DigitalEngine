class_name FeedbackVisualConfig2D
extends Resource

@export_group("Player Boost")
@export var boost_burst_threshold := 0.68
@export var flame_pulse_speed := 45.0
@export var flame_glow_color := Color(1.0, 0.58, 0.12, 1.0)
@export var flame_line_color := Color(1.0, 0.48, 0.08, 1.0)
@export var flame_burst_color := Color(1.0, 0.75, 0.22, 1.0)
@export var flame_burst_circle_color := Color(1.0, 0.74, 0.22, 1.0)
@export var fever_flame_rainbow_colors: Array[Color] = [
	Color(1.0, 0.18, 0.2, 1.0),
	Color(1.0, 0.62, 0.12, 1.0),
	Color(1.0, 0.95, 0.18, 1.0),
	Color(0.15, 0.95, 0.35, 1.0),
	Color(0.18, 0.68, 1.0, 1.0),
	Color(0.62, 0.32, 1.0, 1.0),
]
@export var fever_flame_color_cycle_speed := 7.0
@export var overdrive_flame_color := Color(1.0, 0.08, 0.04, 1.0)
@export var overdrive_flame_core_color := Color(1.0, 0.82, 0.24, 1.0)
@export var overdrive_flame_blend_seconds := 0.35
@export var overdrive_spark_color := Color(1.0, 0.18, 0.06, 1.0)
@export var overdrive_spark_core_color := Color(1.0, 0.9, 0.35, 1.0)
@export var overdrive_spark_count := 14
@export var overdrive_spark_cycle_speed := 20.0
@export var overdrive_spark_start_x := -72.0
@export var overdrive_spark_travel_px := 42.0
@export var overdrive_spark_min_length := 32.0
@export var overdrive_spark_max_length := 86.0
@export var overdrive_spark_y_spread := 54.0
@export var overdrive_spark_thickness := 5.0
@export var overdrive_spark_dot_radius := 5.0
@export var overdrive_spark_alpha_base := 0.42
@export var overdrive_spark_alpha_peak := 0.58
@export var overdrive_spark_core_alpha_base := 0.3
@export var overdrive_spark_core_alpha_peak := 0.7
@export var flame_glow_radius_base := 14.0
@export var flame_glow_radius_charge := 10.0
@export var flame_line_count := 3
@export var flame_line_thickness_base := 3.0
@export var flame_line_length_base := 20.0
@export var flame_line_length_charge := 34.0
@export var flame_line_start_x := -28.0
@export var flame_line_y_start := -10.0
@export var flame_line_y_step := 10.0
@export var flame_burst_line_count := 7
@export var flame_burst_line_thickness_base := 5.0
@export var flame_burst_line_start_x := -30.0
@export var flame_burst_length_base := 58.0
@export var flame_burst_length_charge := 82.0
@export var flame_burst_spread_base := 8.0
@export var flame_burst_circle_radius_base := 20.0
@export var flame_burst_circle_pulse_px := 9.0

@export_group("Player Slow Indicator")
@export var slow_indicator_radius := 40.0
@export var slow_indicator_outer_alpha_base := 0.1
@export var slow_indicator_alpha_percent := 0.08
@export var slow_indicator_ring_color := Color(0.18, 0.95, 0.42, 0.36)
@export var slow_indicator_ring_extra_alpha := 0.18
@export var slow_indicator_ring_thickness := 1.5
@export var slow_indicator_inner_circle_radius := 6.0
@export var slow_indicator_inner_circle_color := Color(0.2, 0.8, 1.0, 0.95)
@export var slow_indicator_dot_radius := 2.5
@export var slow_indicator_dot_color := Color(1.0, 1.0, 1.0, 1.0)

@export_group("Player Status Slots")
@export var status_slot_radius := 52.0
@export var status_slot_arc_degrees := 90.0
@export var status_slot_arc_points := 18
@export var status_slot_background_width := 3.0
@export var status_slot_fill_width := 5.0
@export var status_slot_background_color := Color(0.09, 0.15, 0.2, 0.48)
@export var status_slot_pressure_color := Color(0.0, 0.9, 0.62, 0.95)
@export var status_slot_ready_color := Color(1.0, 0.9, 0.28, 1.0)
@export var status_slot_shell_color := Color(0.42, 0.86, 1.0, 1.0)

@export_group("Player Invulnerability")
@export var invulnerable_blink_interval := 0.09
@export_range(0.0, 1.0, 0.01) var invulnerable_blink_low_alpha := 0.32
@export_range(0.0, 1.0, 0.01) var invulnerable_blink_high_alpha := 0.78

@export_group("Solid Sprite Tint")
@export var player_solid_tint_enabled := true
@export var player_solid_tint_color := Color(0.7490196, 0.96862745, 0.0, 1.0)
@export var enemy_solid_tint_enabled := true
@export var enemy_solid_tint_color := Color(0.6862745, 0.7490196, 0.8745098, 1.0)

@export_group("Player Tracker Lines")
@export var player_tracker_line_enabled := true
@export var player_tracker_line_color := Color(1.0, 0.0, 0.7529412, 1.0)
@export var player_tracker_line_width := 4.0
@export var player_tracker_line_use_play_rect := false

@export_group("Time Overlays")
@export var fast_overlay_color := Color(1.0, 0.42, 0.08, 1.0)
@export_range(0.0, 0.5, 0.01) var fast_overlay_alpha := 0.12
@export var fast_line_color := Color(1.0, 0.66, 0.2, 1.0)
@export var slow_overlay_color := Color(0.08, 0.42, 1.0, 1.0)
@export_range(0.0, 0.5, 0.01) var slow_overlay_alpha := 0.13
@export var slow_border_color := Color(0.28, 0.75, 1.0, 1.0)
@export var fever_overlay_alpha := 0.22
@export var fever_border_alpha := 0.45
@export var fever_border_pulse_alpha := 0.25
@export var fever_speed_line_count := 28
@export var fever_speed_line_alpha := 0.42

@export_group("Death Wall")
@export var death_wall_fill_color := Color(1.0, 0.15, 0.15, 0.14)
@export var death_wall_line_color := Color(1.0, 0.2, 0.2, 0.8)
@export var death_wall_secondary_line_color := Color(1.0, 0.4, 0.4, 0.35)
@export var death_wall_contact_fill_color := Color(1.0, 0.18, 0.12, 0.9)
@export var death_wall_contact_outline_color := Color(1.0, 0.55, 0.42, 0.45)
@export var death_wall_line_width := 5.0
@export var death_wall_secondary_line_width := 2.0
@export var death_wall_pulse_alpha := 0.04
@export var death_wall_contact_bar_width := 68.0
@export var death_wall_contact_bar_height := 5.0

@export_group("Entity Fallbacks")
@export var coin_outer_color := Color(1.0, 0.81, 0.24)
@export var coin_inner_color := Color(1.0, 0.95, 0.66)
@export var time_shard_color := Color(0.25, 0.95, 1.0, 1.0)
@export var heart_outer_color := Color(1.0, 0.16, 0.24, 1.0)
@export var heart_inner_color := Color(1.0, 0.66, 0.72, 1.0)
@export var boost_gate_color := Color(1.0, 0.72, 0.18, 0.9)
@export var gravity_outer_color := Color(0.388, 0.188, 1.0, 0.227)
@export var gravity_core_color := Color(0.086, 0.035, 0.122, 1.0)
@export var gravity_dot_color := Color(0.847, 0.765, 1.0, 1.0)
@export var unavailable_pickup_tint := Color(0.35, 0.35, 0.35, 1.0)
@export var missile_track_color := Color(1.0, 0.12, 0.25, 1.0)
@export var missile_lock_color := Color(1.0, 0.05, 0.05, 0.9)
@export var missile_lock_core_color := Color(1.0, 0.85, 0.85, 0.95)
@export var missile_warning_offscreen_padding := 96.0

@export_group("Floaty Text")
@export var hit_explosion_color := Color(1.0, 0.25, 0.2)
@export var time_shard_text_color := Color(0.25, 0.95, 1.0)
@export var boost_gate_text_color := Color(1.0, 0.72, 0.18)
@export var coin_text_color := Color(1.0, 0.86, 0.24)

@export_group("Skill Denied")
@export var skill_denied_color := Color(1.0, 0.18, 0.25, 0.74)
@export var skill_denied_ring_start_radius := 18.0
@export var skill_denied_ring_end_radius := 72.0
@export var skill_denied_ring_duration := 0.18
@export var skill_denied_ring_width := 3.0
@export var skill_denied_shake_duration := 0.06
@export var skill_denied_shake_amplitude := 2.2

@export_group("Low Time")
@export var near_death_threshold_ratio := 0.2
@export var near_death_threshold_seconds := 24.0
@export_range(0.0, 1.0, 0.01) var near_death_desaturation_max := 0.78

@export_group("Effects")
@export var hit_flash_color := Color(1.0, 0.15, 0.1, 0.55)
@export var burst_flash_color := Color(0.2, 0.95, 1.0, 0.45)
@export var snap_flash_color := Color(0.45, 0.78, 1.0, 0.34)
@export var fever_color := Color(1.0, 0.9, 0.25, 1.0)
@export var hit_flash_duration := 0.18
@export var burst_flash_duration := 0.28
@export var snap_flash_duration := 0.22
@export var rewind_flash_color := Color(0.45, 0.78, 1.0, 0.36)
@export var rewind_flash_duration := 0.22
@export var fever_flash_color := Color(1.0, 0.9, 0.2, 0.25)
@export var fever_flash_duration := 0.25
@export var overdrive_break_flash_color := Color(1.0, 0.22, 0.04, 0.62)
@export var overdrive_break_flash_duration := 0.32
@export var overdrive_break_sweep_color := Color(1.0, 0.38, 0.08, 0.7)
@export var overdrive_break_ring_color := Color(1.0, 0.18, 0.04, 0.58)
@export var burst_shatter_color := Color(0.5, 0.85, 1.0)
@export var shockwave_color := Color(0.25, 0.95, 1.0, 0.8)
@export var shockwave_speed := 2400.0
@export var shockwave_max_radius := 1200.0

@export_group("Effect Rings")
@export var hit_ring_color := Color(1.0, 0.12, 0.08, 0.55)
@export var hit_ring_start_radius := 280.0
@export var hit_ring_end_radius := 920.0
@export var hit_ring_duration := 0.32
@export var hit_ring_width := 7.0
@export var overdrive_break_ring_start_radius := 120.0
@export var overdrive_break_ring_end_radius_scale := 0.72
@export var overdrive_break_ring_duration := 0.34
@export var overdrive_break_ring_width := 8.0
@export var explosion_ring_alpha := 0.72
@export var explosion_ring_start_radius := 18.0
@export var explosion_ring_end_radius := 135.0
@export var explosion_ring_duration := 0.26
@export var explosion_ring_width := 5.0
@export var burst_shatter_ring_start_radius := 20.0
@export var burst_shatter_ring_end_radius := 180.0
@export var burst_shatter_ring_duration := 0.3
@export var burst_shatter_ring_width := 5.0
@export var collect_ring_alpha := 0.62
@export var collect_ring_start_radius := 10.0
@export var collect_ring_end_radius := 64.0
@export var collect_ring_duration := 0.2
@export var collect_ring_width := 3.0
@export var graze_slow_ring_color := Color(0.35, 0.95, 1.0, 0.52)
@export var graze_fast_ring_color := Color(1.0, 0.72, 0.18, 0.42)
@export var graze_ring_start_radius := 20.0
@export var graze_ring_end_radius := 92.0
@export var graze_ring_duration := 0.18
@export var graze_ring_width := 2.5
@export var shockwave_ring_start_radius := 28.0
@export var shockwave_ring_end_radius := 360.0
@export var shockwave_ring_duration := 0.42
@export var shockwave_ring_width := 8.0
@export var ring_inner_offset := 14.0
@export var ring_inner_alpha_scale := 0.35
@export var ring_inner_width_scale := 0.45
@export var ring_arc_points := 80

@export_group("Effect Sweeps And Streaks")
@export var rewind_sweep_color := Color(0.42, 0.82, 1.0, 0.48)
@export var rewind_sweep_duration := 0.36
@export var rewind_sweep_angle_degrees := 180.0
@export var burst_sweep_color := Color(0.35, 0.95, 1.0, 0.62)
@export var burst_sweep_duration := 0.38
@export var burst_sweep_angle_degrees := 18.0
@export var snap_sweep_color := Color(0.4, 0.75, 1.0, 0.45)
@export var snap_sweep_duration := 0.28
@export var snap_sweep_angle_degrees := -10.0
@export var fever_sweep_color := Color(1.0, 0.76, 0.16, 0.5)
@export var fever_sweep_duration := 0.42
@export var fever_sweep_angle_degrees := 0.0
@export var overdrive_break_sweep_duration := 0.34
@export var overdrive_break_sweep_angle_degrees := 0.0
@export var screen_sweep_line_count := 8
@export var screen_sweep_start_x_min_ratio := 0.05
@export var screen_sweep_start_x_max_ratio := 0.35
@export var screen_sweep_length_min_ratio := 0.28
@export var screen_sweep_length_max_ratio := 0.52
@export var radial_streak_angle_jitter := 0.12
@export var streak_move_speed := 240.0
@export var streak_width_min := 2.0
@export var streak_width_max := 5.0
@export var death_wall_streak_velocity_length_scale := 0.16
@export var death_wall_streak_min_length := 18.0
@export var death_wall_streak_max_length := 52.0
@export var explosion_streak_alpha := 0.55
@export var explosion_streak_count := 10
@export var explosion_streak_length := 52.0
@export var explosion_streak_duration := 0.22
@export var burst_shatter_streak_color := Color(0.55, 0.95, 1.0, 0.58)
@export var burst_shatter_streak_count := 14
@export var burst_shatter_streak_length := 78.0
@export var burst_shatter_streak_duration := 0.26
@export var collect_streak_alpha := 0.48
@export var collect_streak_count := 6
@export var collect_streak_length := 30.0
@export var collect_streak_duration := 0.18
@export var boost_gate_streak_alpha := 0.72
@export var boost_gate_streak_length := 130.0
@export var boost_gate_streak_duration := 0.22
@export var graze_slow_particle_amount := 12
@export var graze_fast_particle_amount := 8
@export var graze_streak_length := 76.0
@export var graze_streak_duration := 0.16
@export var shockwave_streak_color := Color(0.45, 0.95, 1.0, 0.5)
@export var shockwave_streak_count := 24
@export var shockwave_streak_length := 170.0
@export var shockwave_streak_duration := 0.32
@export var shockwave_draw_arc_points := 64
@export var shockwave_draw_width := 4.0
@export var shockwave_trail_offset := 20.0
@export var shockwave_trail_alpha_scale := 0.4
@export var shockwave_trail_width := 2.0

@export_group("Burst Shatter Particles")
@export var burst_shatter_particle_amount := 30
@export var burst_shatter_particle_lifetime := 0.35
@export var burst_shatter_particle_spread := 360.0
@export var burst_shatter_initial_velocity_min := 200.0
@export var burst_shatter_initial_velocity_max := 450.0
@export var burst_shatter_damping_min := 160.0
@export var burst_shatter_damping_max := 280.0
@export var burst_shatter_scale_amount_min := 2.0
@export var burst_shatter_scale_amount_max := 6.0

@export_group("Screen Shake")
@export var hit_shake_duration := 0.16
@export var hit_shake_amplitude := 12.0
@export var burst_shake_duration := 0.36
@export var burst_shake_amplitude := 36.0
@export var snap_shake_duration := 0.12
@export var snap_shake_amplitude := 5.0
@export var overdrive_break_shake_duration := 0.42
@export var overdrive_break_shake_amplitude := 30.0
@export var rewind_shake_duration := 0.18
@export var rewind_shake_amplitude := 8.0
@export var fever_shake_duration := 0.24
@export var fever_shake_amplitude := 4.0
@export var overdrive_shake_amplitude := 6.8
@export var fever_idle_shake_amplitude := 4.0
@export var shake_frequency := 20.0

@export_group("Hit Stop")
@export var hit_stop_duration := 0.12
@export var hit_stop_time_scale := 0.0
@export var burst_hit_stop_duration := 0.08
@export var burst_hit_stop_time_scale := 0.12
@export var overdrive_break_hit_stop_duration := 0.1
@export_range(0.01, 1.0, 0.01) var overdrive_break_hit_stop_time_scale := 0.18

@export_group("Run End")
@export var run_end_sequence_duration := 2.0
@export_range(0.01, 1.0, 0.01) var run_end_time_scale := 0.22
@export_range(0.0, 1.0, 0.01) var run_end_target_saturation := 0.0

@export_group("Screen Shader Feedback")
@export var snap_freeze_enabled := false
@export var snap_freeze_decay_rate := 4.0
@export var backlash_decay_rate := 4.0

@export_group("World Pixelize")
@export_range(0.0, 0.1, 0.001) var world_pixel_transparent_luma_cutoff := 0.012
@export_range(0.0001, 0.1, 0.001) var world_pixel_transparent_luma_softness := 0.01
