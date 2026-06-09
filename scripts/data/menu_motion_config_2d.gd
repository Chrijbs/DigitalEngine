class_name MenuMotionConfig2D
extends Resource

@export_group("Global")
@export var enabled := true
@export_range(0.0, 1.0, 0.01) var reduced_motion_multiplier := 1.0
@export_enum("linear", "sine", "quad", "cubic", "quart", "quint", "expo", "back") var default_transition := "cubic"
@export_enum("in", "out", "in_out") var default_ease := "out"

@export_group("Panels")
@export var panel_in_seconds := 0.18
@export var panel_out_seconds := 0.14
@export_range(0.8, 1.0, 0.001) var panel_scale_from := 0.985
@export var side_panel_in_seconds := 0.22
@export var side_panel_out_seconds := 0.16
@export var side_panel_offset_pixels := 36.0
@export var backdrop_fade_seconds := 0.16
@export var secondary_panel_in_seconds := 0.18
@export var secondary_panel_out_seconds := 0.14
@export var secondary_panel_offset_pixels := 120.0
@export var secondary_panel_delay_seconds := 0.11

@export_group("Content")
@export var content_switch_seconds := 0.14
@export_range(0.8, 1.0, 0.001) var content_switch_scale_from := 0.99

@export_group("Rows")
@export var row_enter_seconds := 0.12
@export var row_enter_stagger_seconds := 0.018
@export_range(0.8, 1.0, 0.001) var row_enter_scale_from := 0.985
@export var row_focus_seconds := 0.09
@export_range(1.0, 1.08, 0.001) var row_focus_scale := 1.012

@export_group("Feedback")
@export var button_press_seconds := 0.1
@export_range(0.9, 1.0, 0.001) var button_press_scale := 0.985
@export var success_pulse_seconds := 0.18
@export_range(1.0, 1.1, 0.001) var success_pulse_scale := 1.035
@export var invalid_pulse_seconds := 0.14
@export_range(1.0, 1.08, 0.001) var invalid_pulse_scale := 1.025

@export_group("Numbers")
@export var number_count_seconds := 0.45

@export_group("Existing Animation Compatibility")
@export var hub_focus_transition_seconds := 0.28
@export var loot_row_enter_seconds := 0.12
@export var loot_coin_count_seconds := 3.0
