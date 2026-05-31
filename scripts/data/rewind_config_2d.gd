class_name RewindConfig2D
extends Resource

@export_group("History")
@export var history_seconds := 4.0
@export var rewind_seconds := 3.0
@export var offscreen_padding_seconds := 3.4
@export var minimum_offscreen_padding := 320.0

@export_group("Playback")
@export var slowdown_seconds := 0.18
@export var playback_seconds := 0.9
@export_range(1.0, 4.0, 0.05) var playback_ease_power := 2.0

@export_group("Penalty")
@export var score_penalty := 600.0
@export var post_rewind_invulnerable_seconds := 0.65

@export_group("Post Rewind Slow Motion")
@export var post_rewind_slow_motion_seconds := 0.35
@export_range(0.01, 1.0, 0.01) var post_rewind_slow_motion_time_scale := 0.35
@export var post_rewind_slow_motion_max_seconds := 0.35
