extends SceneTree

const ENTRYPOINTS_PATH := "res://data/_entrypoints/project_entrypoints_2d.tres"

var _failed := false
var _entrypoints: Resource


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_entrypoints = load(ENTRYPOINTS_PATH) as Resource
	_assert(_entrypoints != null, "project entrypoints should load")
	if _failed:
		return

	await _validate_plain_screen(&"title_screen_scene")
	await _validate_plain_screen(&"preparation_scene")
	await _validate_plain_screen(&"settings_scene")
	await _validate_upgrade_choice()
	await _validate_run_summary()
	await _validate_hud_pause_flow()

	if _failed:
		quit(1)
		return
	print("UI runtime smoke validation passed.")
	quit(0)


func _validate_plain_screen(property: StringName) -> void:
	var screen := _instantiate_entrypoint(property)
	if screen == null:
		return
	await process_frame
	screen.queue_free()


func _validate_upgrade_choice() -> void:
	var screen := _instantiate_entrypoint(&"upgrade_choice_scene")
	if screen == null:
		return
	var catalog := _entrypoints.get(&"content_catalog") as Resource
	_assert(catalog != null, "content catalog should load for upgrade choice smoke")
	if _failed:
		screen.queue_free()
		return
	var upgrades: Array = catalog.get(&"upgrades")
	_assert(not upgrades.is_empty(), "upgrade choice smoke needs at least one upgrade")
	if _failed:
		screen.queue_free()
		return
	screen.call("open", [upgrades[0]], 0.01, {"rerolls_remaining": 1})
	await create_timer(0.05).timeout
	_assert(screen.visible, "upgrade choice should be visible after open")
	screen.call("close", 0.01)
	await create_timer(0.08).timeout
	_assert(not screen.visible, "upgrade choice should hide after close")
	screen.queue_free()


func _validate_run_summary() -> void:
	var screen := _instantiate_entrypoint(&"run_summary_scene")
	if screen == null:
		return
	var summary := {
		"score": 1200,
		"distance_meters": 640.0,
		"duration": 42.0,
		"reason": "test",
		"route_segment": {
			"display_name": "Smoke Segment",
			"start_distance": 500.0,
			"end_distance": 1200.0,
		},
		"stats": {
			"kills": 3,
			"snap_uses": 1,
			"burst_uses": 1,
			"max_combo": 2,
		},
		"meta_gains": {},
	}
	screen.call("open", summary)
	await create_timer(0.05).timeout
	_assert(screen.visible, "run summary should be visible after open")
	if screen.has_method("_toggle_details"):
		screen.call("_toggle_details")
		await create_timer(0.05).timeout
		screen.call("_toggle_details")
		await create_timer(0.05).timeout
	screen.queue_free()


func _validate_hud_pause_flow() -> void:
	var hud := _instantiate_entrypoint(&"hud_scene")
	if hud == null:
		return
	await process_frame
	if hud.has_method("_show_pause_screen"):
		hud.call("_show_pause_screen")
		await create_timer(0.05).timeout
		_assert(_node_visible(hud, "PauseScreen"), "HUD pause screen should be visible after show")
	if hud.has_method("_open_pause_settings"):
		hud.call("_open_pause_settings")
		await create_timer(0.05).timeout
		_assert(_node_visible(hud, "PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel"), "HUD pause settings should be visible after open")
	if hud.has_method("_show_pause_main"):
		hud.call("_show_pause_main", false)
		await create_timer(0.05).timeout
		_assert(not _node_visible(hud, "PauseScreen/PauseCenter/PausePanel/Margin/VBox/SettingsPanel"), "HUD pause settings should hide after returning to pause")
	if hud.has_method("_hide_pause_screen"):
		hud.call("_hide_pause_screen")
		await create_timer(0.35).timeout
		_assert(not _node_visible(hud, "PauseScreen"), "HUD pause screen should hide after close")
	hud.queue_free()


func _instantiate_entrypoint(property: StringName) -> Node:
	var packed := _entrypoints.get(property) as PackedScene
	_assert(packed != null, "entrypoint '%s' should load" % String(property))
	if packed == null:
		return null
	var node := packed.instantiate()
	_assert(node != null, "entrypoint '%s' should instantiate" % String(property))
	if node != null:
		root.add_child(node)
	return node


func _node_visible(root_node: Node, path: NodePath) -> bool:
	var control := root_node.get_node_or_null(path) as CanvasItem
	return control != null and control.visible


func _assert(condition: bool, message: String) -> void:
	if condition:
		return
	_failed = true
	push_error(message)
