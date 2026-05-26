# DEPRECATED: This state machine is bypassed in favor of main.gd's boolean-based
# state tracking (evolution_pending, boss_entrance_phase, boss_fight_active, etc.).
# Keeping this file for potential future refactoring.
extends Node

signal state_changed(old_state: int, new_state: int)

enum State {
	MENU,
	PREPARATION,
	GAMEPLAY,
	GAMEOVER
}

var current_state: int = State.MENU

func change_state(new_state: int) -> void:
	var old_state := current_state
	current_state = new_state
	state_changed.emit(old_state, new_state)

func transition_to_scene(target_scene_path: String) -> void:
	var transition_layer = get_node_or_null("/root/TransitionLayer")
	if transition_layer != null and transition_layer.has_method("fade_to_black"):
		await transition_layer.fade_to_black()
		get_tree().change_scene_to_file(target_scene_path)
		await transition_layer.fade_from_black()
	else:
		get_tree().change_scene_to_file(target_scene_path)
