class_name HUDState
extends RefCounted

var time_left := 0.0
var score := 0.0
var best_score := 0.0
var coins := 0
var active_mode: TimeController.SpeedMode = TimeController.SpeedMode.NORMAL
var time_throttle := 0.0
var timer_rate := 0.0
var overdrive_pressure := 0.0
var score_multiplier := 0.0
var combo_stacks := 0
var max_combo_stacks := 0
var combo_timer := 0.0
var combo_window := 0.0
var combo_multiplier := 0.0
var process_delta := 0.0
var fever_active := false
var lives := 0
var max_lives := 0
var energy := 0.0
var max_energy := 0.0
var near_death_timer := 0.0