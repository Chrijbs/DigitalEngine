class_name CheatApi2D
extends Node

var run_loop: Node


func bind(p_run_loop: Node) -> void:
	run_loop = p_run_loop


func trigger_time_burst() -> void:
	if run_loop != null and run_loop.has_method("trigger_time_burst"):
		run_loop.call("trigger_time_burst", true)


func add_score(amount: float) -> void:
	if run_loop != null and run_loop.has_method("add_score"):
		run_loop.call("add_score", amount)


func add_time(amount: float) -> void:
	if run_loop != null and run_loop.has_method("add_time"):
		run_loop.call("add_time", amount)


func fill_energy() -> void:
	if run_loop != null and run_loop.has_method("fill_energy"):
		run_loop.call("fill_energy")


func toggle_god_mode() -> void:
	if run_loop != null and run_loop.has_method("toggle_god_mode"):
		run_loop.call("toggle_god_mode")
