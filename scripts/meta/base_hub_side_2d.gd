class_name BaseHubSide2D
extends Node2D

@export var config: BaseHubConfig2D
@export var catalog: ContentCatalog2D
@export var hangar_screen_scene: PackedScene = preload("res://scenes/ui/hub_hangar_screen_2d.tscn")
@export var core_screen_scene: PackedScene = preload("res://scenes/ui/hub_core_screen_2d.tscn")
@export var workshop_screen_scene: PackedScene = preload("res://scenes/ui/hub_workshop_screen_2d.tscn")
@export var mission_board_screen_scene: PackedScene = preload("res://scenes/ui/hub_mission_board_screen_2d.tscn")
@export var loot_reveal_screen_scene: PackedScene = preload("res://scenes/ui/loot_reveal_screen_2d.tscn")
@export var progression_path: NodePath = ^"ProgressionRepository"
@export var player_path: NodePath = ^"Player"
@export var camera_path: NodePath = ^"Camera"
@export var background_rect_path: NodePath = ^"BackgroundLayer/Background"
@export var map_path: NodePath = ^"Map/Ground"
@export var facility_focus_effect_path: NodePath = ^"FacilityFocusEffect"
@export var terminal_host_path: NodePath = ^"UI/Root/TerminalHost"
@export var terminal_overlay_path: NodePath = ^"TerminalOverlay"
@export var world_feedback_path: NodePath = ^"WorldFeedback"
@export var status_ui_path: NodePath = ^"StatusUI"
@export var hub_cheat_panel_path: NodePath = ^"HubCheatPanel"
@export var system_menu_path: NodePath = ^"SystemMenu"

@onready var progression: ProgressionRepository2D = get_node_or_null(progression_path) as ProgressionRepository2D
@onready var player: Node = get_node_or_null(player_path)
@onready var camera: Camera2D = get_node_or_null(camera_path) as Camera2D
@onready var background_rect: ColorRect = get_node_or_null(background_rect_path) as ColorRect
@onready var ground: TileMapLayer = get_node_or_null(map_path) as TileMapLayer
@onready var facility_focus_effect: Node = get_node_or_null(facility_focus_effect_path)
@onready var terminal_host: Control = get_node_or_null(terminal_host_path) as Control
@onready var terminal_overlay: Node = get_node_or_null(terminal_overlay_path)
@onready var world_feedback: Node = get_node_or_null(world_feedback_path)
@onready var status_ui: Node = get_node_or_null(status_ui_path)
@onready var hub_cheat_panel: Node = get_node_or_null(hub_cheat_panel_path)
@onready var system_menu: Node = get_node_or_null(system_menu_path)

var _focused: BaseHubInteractable2D
var _focus_candidates: Array[BaseHubInteractable2D] = []
var _active_terminal: Control
var _active_loot_reveal: Control
var _terminal_focus: BaseHubInteractable2D
var _debug_camera_focus: BaseHubInteractable2D
var _debug_camera_focus_timer := 0.0
var _terminal_cache := {}
var _terminal_prewarm_queue: Array[Dictionary] = []
var _onboarding_seen_actions := {}


func _ready() -> void:
	if progression != null:
		progression.configure(catalog)
		if not progression.changed.is_connected(_on_progression_changed):
			progression.changed.connect(_on_progression_changed)
	_configure_background()
	_configure_map()
	_configure_player()
	_configure_camera(true)
	_connect_interactables()
	_refresh_interactable_facility_visuals()
	if terminal_overlay != null:
		terminal_overlay.configure(config)
	if world_feedback != null:
		world_feedback.configure(self, progression, config, catalog)
		if world_feedback.has_signal("return_loot_collected") and not world_feedback.is_connected("return_loot_collected", _on_return_loot_collected):
			world_feedback.connect("return_loot_collected", _on_return_loot_collected)
		if world_feedback.has_method("start_pending_mission_reward_feedback"):
			world_feedback.start_pending_mission_reward_feedback(player)
	if status_ui != null:
		status_ui.configure(self, progression, config)
	_configure_hub_cheat_panel()
	_configure_system_menu()
	_refresh_status()
	_refresh_prompt()
	_start_terminal_prewarm()


func _physics_process(delta: float) -> void:
	if _debug_camera_focus_timer > 0.0:
		_debug_camera_focus_timer = maxf(0.0, _debug_camera_focus_timer - delta)
		if _debug_camera_focus_timer <= 0.0:
			_debug_camera_focus = null
	_update_focused_interactable()
	_update_camera(delta)
	if terminal_overlay != null:
		terminal_overlay.update_panel_position(_active_terminal, _terminal_focus)
	if world_feedback != null and world_feedback.update_collector(delta, _active_terminal, _focused, player):
		_refresh_status()
		_refresh_prompt()
	if world_feedback != null and world_feedback.has_method("update_ground_tokens"):
		if world_feedback.update_ground_tokens(delta, player):
			_refresh_status()


func _input(event: InputEvent) -> void:
	if _is_system_menu_open():
		return
	if _active_loot_reveal != null:
		_handle_loot_reveal_input(event)
		return
	if not _is_interaction_key_event(event):
		return
	var viewport := get_viewport()
	if viewport != null:
		viewport.set_input_as_handled()
	if _active_terminal != null:
		_close_terminal()
	else:
		_activate_focused()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var viewport := get_viewport()
		if event.keycode == KEY_QUOTELEFT and OS.is_debug_build():
			if viewport != null:
				viewport.set_input_as_handled()
			_toggle_hub_cheat_panel()
			return
		if _is_system_menu_open():
			if event.keycode == KEY_ESCAPE:
				if viewport != null:
					viewport.set_input_as_handled()
				_close_system_menu()
			return
		if _active_loot_reveal != null:
			if event.keycode == KEY_ESCAPE:
				if viewport != null:
					viewport.set_input_as_handled()
				_close_loot_reveal()
			return
		if _active_terminal != null:
			if event.keycode == KEY_ESCAPE:
				if viewport != null:
					viewport.set_input_as_handled()
				_close_terminal()
			return
		match event.keycode:
			KEY_ESCAPE:
				if viewport != null:
					viewport.set_input_as_handled()
				_open_system_menu()


func _is_interaction_key_event(event: InputEvent) -> bool:
	return event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE


func _configure_background() -> void:
	if background_rect != null:
		background_rect.color = _resource_color(_map_config(), &"background_color", Color.BLACK)


func _configure_map() -> void:
	if ground == null:
		return
	var tile_set := _resource_property(_map_config(), &"tile_set", null) as TileSet
	if tile_set != null:
		ground.tile_set = tile_set


func _configure_player() -> void:
	if player == null:
		return
	var variant := progression.get_selected_player_variant() if progression != null else null
	if player.has_method("configure"):
		player.configure(config, variant)


func _connect_interactables() -> void:
	for node in get_tree().get_nodes_in_group("base_hub_interactable"):
		var interactable := node as BaseHubInteractable2D
		if interactable == null:
			continue
		if not interactable.focus_entered.is_connected(_on_focus_entered):
			interactable.focus_entered.connect(_on_focus_entered)
		if not interactable.focus_exited.is_connected(_on_focus_exited):
			interactable.focus_exited.connect(_on_focus_exited)


func _refresh_interactable_facility_visuals() -> void:
	for node in get_tree().get_nodes_in_group("base_hub_interactable"):
		var interactable := node as BaseHubInteractable2D
		if interactable == null:
			continue
		interactable.set_facility_level(_facility_level_for_interactable(interactable))


func _facility_level_for_interactable(interactable: BaseHubInteractable2D) -> int:
	if progression == null or interactable == null or not progression.has_method("get_facility_level"):
		return 0
	var station_id := StringName(String(_resource_property(interactable.station, &"id", "")))
	if station_id == &"":
		return 0
	return int(progression.get_facility_level(station_id))


func _on_focus_entered(interactable: BaseHubInteractable2D) -> void:
	if interactable == null or _focus_candidates.has(interactable):
		return
	_focus_candidates.append(interactable)
	_update_focused_interactable()


func _on_focus_exited(interactable: BaseHubInteractable2D) -> void:
	_focus_candidates.erase(interactable)
	if interactable != null and interactable.action() == "collector" and world_feedback != null:
		world_feedback.reset_collector()
	_update_focused_interactable()


func _update_focused_interactable() -> void:
	var next_focus := _nearest_focus_candidate()
	if next_focus == _focused:
		return
	if _focused != null and is_instance_valid(_focused):
		_focused.set_focus_active(false)
	_focused = next_focus
	if _focused != null and is_instance_valid(_focused):
		_focused.set_focus_active(true)
	_refresh_prompt()


func _nearest_focus_candidate() -> BaseHubInteractable2D:
	_prune_focus_candidates()
	if _focus_candidates.is_empty():
		return null
	if player == null or not (player is Node2D):
		return _focus_candidates[0]
	var player_position := (player as Node2D).global_position
	var nearest: BaseHubInteractable2D = null
	var nearest_distance := INF
	for candidate in _focus_candidates:
		if candidate == null or not is_instance_valid(candidate):
			continue
		var distance := candidate.global_position.distance_squared_to(player_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = candidate
	return nearest


func _prune_focus_candidates() -> void:
	for i in range(_focus_candidates.size() - 1, -1, -1):
		var candidate := _focus_candidates[i]
		if candidate == null or not is_instance_valid(candidate):
			_focus_candidates.remove_at(i)


func _on_progression_changed() -> void:
	if world_feedback != null:
		world_feedback.update_hangar_preview()
		world_feedback.refresh()
	_refresh_interactable_facility_visuals()
	_refresh_status()
	_refresh_prompt()


func _configure_hub_cheat_panel() -> void:
	if hub_cheat_panel == null:
		return
	if not OS.is_debug_build():
		if hub_cheat_panel.has_method("hide_panel"):
			hub_cheat_panel.hide_panel()
		return
	_connect_hub_cheat_signal("mission_coins_requested", _on_hub_cheat_mission_coins_requested)
	_connect_hub_cheat_signal("collector_coins_requested", _on_hub_cheat_collector_coins_requested)
	_connect_hub_cheat_signal("collector_cargo_requested", _on_hub_cheat_collector_cargo_requested)
	_connect_hub_cheat_signal("loot_reveal_requested", _on_hub_cheat_loot_reveal_requested)
	_connect_hub_cheat_signal("camera_focus_requested", _on_hub_cheat_camera_focus_requested)
	_connect_hub_cheat_signal("clear_fx_requested", _on_hub_cheat_clear_fx_requested)


func _configure_system_menu() -> void:
	if system_menu == null:
		return
	if system_menu.has_signal("closed") and not system_menu.is_connected("closed", _on_system_menu_closed):
		system_menu.connect("closed", _on_system_menu_closed)
	if system_menu.has_signal("title_requested") and not system_menu.is_connected("title_requested", _on_system_menu_title_requested):
		system_menu.connect("title_requested", _on_system_menu_title_requested)


func _open_system_menu() -> void:
	if system_menu == null:
		return
	_set_player_input_enabled(false)
	if system_menu.has_method("open"):
		system_menu.call("open")
	_refresh_status()
	_refresh_prompt()


func _close_system_menu() -> void:
	if system_menu != null and system_menu.has_method("close"):
		system_menu.call("close")


func _is_system_menu_open() -> bool:
	return system_menu != null and system_menu.has_method("is_open") and bool(system_menu.call("is_open"))


func _on_system_menu_closed() -> void:
	if _active_terminal == null and _active_loot_reveal == null:
		_set_player_input_enabled(true)
	_refresh_status()
	_refresh_prompt()


func _on_system_menu_title_requested() -> void:
	get_tree().change_scene_to_file(_scene_path(&"title_scene_path"))


func _set_player_input_enabled(enabled: bool) -> void:
	if player != null and player.has_method("set_input_enabled"):
		player.set_input_enabled(enabled)


func _connect_hub_cheat_signal(signal_name: StringName, callable: Callable) -> void:
	if hub_cheat_panel == null or not hub_cheat_panel.has_signal(signal_name):
		return
	if not hub_cheat_panel.is_connected(signal_name, callable):
		hub_cheat_panel.connect(signal_name, callable)


func _toggle_hub_cheat_panel() -> void:
	if hub_cheat_panel != null and hub_cheat_panel.has_method("toggle"):
		hub_cheat_panel.toggle()


func _on_hub_cheat_mission_coins_requested(amount: int) -> void:
	if world_feedback != null and world_feedback.has_method("debug_spawn_mission_reward_tokens"):
		world_feedback.debug_spawn_mission_reward_tokens(player, amount)


func _on_hub_cheat_collector_coins_requested() -> void:
	if world_feedback != null and world_feedback.has_method("debug_spawn_collector_tokens"):
		world_feedback.debug_spawn_collector_tokens(player, &"coin", 20)


func _on_hub_cheat_collector_cargo_requested() -> void:
	if world_feedback != null and world_feedback.has_method("debug_spawn_collector_tokens"):
		world_feedback.debug_spawn_collector_tokens(player, &"cargo", 18)


func _on_hub_cheat_loot_reveal_requested() -> void:
	_open_loot_reveal({
		"settlement_coins": 888,
		"route_loot": [
			_debug_material_item(&"scrap", 5),
			_debug_material_item(&"data_core", 1),
		],
	})


func _on_hub_cheat_camera_focus_requested() -> void:
	_debug_camera_focus = _collector_interactable()
	_debug_camera_focus_timer = 2.0 if _debug_camera_focus != null else 0.0


func _on_hub_cheat_clear_fx_requested() -> void:
	if world_feedback != null and world_feedback.has_method("debug_clear_fx"):
		world_feedback.debug_clear_fx()


func _on_return_loot_collected(payload: Dictionary) -> void:
	_mark_onboarding_action_seen(&"collector")
	var route_items: Array = payload.get("route_loot", []) if payload.get("route_loot", []) is Array else []
	var settlement_coins := int(payload.get("settlement_coins", 0))
	if route_items.is_empty() and settlement_coins <= 0:
		_refresh_prompt()
		return
	_open_loot_reveal(payload)


func _activate_focused() -> void:
	if _focused == null:
		return
	match _focused.action():
		"start_run":
			get_tree().change_scene_to_file(_target_scene(_focused, &"main_scene_path"))
		"core":
			_open_terminal(&"core", core_screen_scene)
		"hangar":
			_open_terminal(&"hangar", hangar_screen_scene)
		"workshop":
			_open_terminal(&"workshop", workshop_screen_scene)
		"mission_board":
			_open_terminal(&"mission_board", mission_board_screen_scene)
		"collector":
			pass
		"preparation":
			if _launch_blocked_by_pending_return():
				_show_launch_blocked_by_pending_return()
				return
			get_tree().change_scene_to_file(_target_scene(_focused, &"preparation_scene_path"))
		"title":
			get_tree().change_scene_to_file(_target_scene(_focused, &"title_scene_path"))
		_:
			push_warning("BaseHubSide2D: unsupported station action '%s'." % _focused.action())


func _handle_loot_reveal_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var viewport := get_viewport()
	if event.keycode == KEY_SPACE:
		if viewport != null:
			viewport.set_input_as_handled()
	elif event.keycode == KEY_ESCAPE:
		if viewport != null:
			viewport.set_input_as_handled()
		_close_loot_reveal()


func _open_loot_reveal(payload: Dictionary) -> void:
	if loot_reveal_screen_scene == null or terminal_host == null:
		return
	_close_loot_reveal(false)
	var reveal := loot_reveal_screen_scene.instantiate() as Control
	if reveal == null:
		push_error("BaseHubSide2D: loot reveal scene root must be Control.")
		return
	_active_loot_reveal = reveal
	terminal_host.add_child(reveal)
	terminal_host.mouse_filter = Control.MOUSE_FILTER_PASS
	reveal.show()
	reveal.move_to_front()
	if reveal.has_signal("closed") and not reveal.is_connected("closed", _on_loot_reveal_closed):
		reveal.connect("closed", _on_loot_reveal_closed)
	if reveal.has_method("open_return_loot"):
		reveal.open_return_loot(payload, catalog)
	_set_player_input_enabled(false)
	_refresh_status()
	_refresh_prompt()


func _close_loot_reveal(emit_close := true) -> void:
	if _active_loot_reveal == null:
		return
	var reveal := _active_loot_reveal
	if emit_close and reveal.has_method("close"):
		reveal.close()
		return
	_active_loot_reveal = null
	if reveal.is_inside_tree():
		reveal.queue_free()
	if terminal_host != null and _active_terminal == null:
		terminal_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_set_player_input_enabled(true)
	_refresh_status()
	_refresh_prompt()


func _on_loot_reveal_closed() -> void:
	var reveal := _active_loot_reveal
	_active_loot_reveal = null
	if reveal != null and reveal.is_inside_tree():
		reveal.queue_free()
	if terminal_host != null and _active_terminal == null:
		terminal_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_set_player_input_enabled(true)
	_refresh_status()
	_refresh_prompt()


func _configure_camera(snap_to_player := false) -> void:
	if camera == null:
		return
	camera.enabled = true
	camera.make_current()
	camera.zoom = _resource_vector2(_camera_config(), &"zoom", camera.zoom)
	camera.position_smoothing_enabled = false
	if _resource_bool(_camera_config(), &"limits_enabled", false):
		var margin := _resource_float(_camera_config(), &"limit_margin", 0.0)
		var padding_left := _resource_float(_camera_config(), &"limit_padding_left", 0.0)
		var padding_top := _resource_float(_camera_config(), &"limit_padding_top", 0.0)
		var padding_right := _resource_float(_camera_config(), &"limit_padding_right", 0.0)
		var padding_bottom := _resource_float(_camera_config(), &"limit_padding_bottom", 0.0)
		var map_size := _resource_vector2i(_map_config(), &"map_size", Vector2i.ZERO)
		var tile_size := _resource_vector2i(_map_config(), &"tile_size", Vector2i.ZERO)
		var world_size := Vector2(map_size * tile_size)
		camera.limit_left = int(round(-margin - padding_left))
		camera.limit_top = int(round(-margin - padding_top))
		camera.limit_right = int(round(world_size.x + margin + padding_right))
		camera.limit_bottom = int(round(world_size.y + margin + padding_bottom))
	else:
		camera.limit_left = -10000000
		camera.limit_top = -10000000
		camera.limit_right = 10000000
		camera.limit_bottom = 10000000
	if snap_to_player:
		camera.global_position = _camera_target_position()


func _update_camera(delta: float) -> void:
	if camera == null or player == null:
		return
	var focus := _active_camera_focus()
	var target := _camera_target_position(focus)
	var speed := _resource_float(_camera_config(), &"follow_speed", 0.0)
	if _is_terminal_camera_focus(focus):
		speed = _resource_float(_camera_config(), &"terminal_follow_speed", speed)
	elif focus != null:
		speed = _resource_float(_camera_config(), &"focus_transition_speed", speed)
	if speed <= 0.0 or delta <= 0.0:
		camera.global_position = target
		camera.zoom = _camera_target_zoom(focus)
		return
	var position_weight := 1.0 - exp(-speed * delta)
	camera.global_position = camera.global_position.lerp(target, clampf(position_weight, 0.0, 1.0))
	var zoom_speed := _resource_float(_camera_config(), &"focus_transition_speed", speed)
	if _is_terminal_camera_focus(focus):
		zoom_speed = _resource_float(_camera_config(), &"terminal_zoom_speed", zoom_speed)
	var zoom_weight := 1.0 - exp(-zoom_speed * delta)
	camera.zoom = camera.zoom.lerp(_camera_target_zoom(focus), clampf(zoom_weight, 0.0, 1.0))


func _camera_target_position(focus: BaseHubInteractable2D = null) -> Vector2:
	if focus != null and is_instance_valid(focus):
		return focus.focus_camera_position()
	var offset := _resource_vector2(_camera_config(), &"follow_offset", Vector2.ZERO)
	return player.global_position + offset if player != null else global_position + offset


func _camera_target_zoom(focus: BaseHubInteractable2D = null) -> Vector2:
	var default_zoom := _resource_vector2(_camera_config(), &"zoom", Vector2.ONE)
	if _is_terminal_camera_focus(focus):
		return focus.terminal_camera_zoom(default_zoom)
	if _uses_hover_camera_zoom(focus):
		return focus.focus_camera_zoom(default_zoom)
	return default_zoom


func _active_camera_focus() -> BaseHubInteractable2D:
	if _debug_camera_focus_timer > 0.0 and _debug_camera_focus != null and is_instance_valid(_debug_camera_focus):
		return _debug_camera_focus
	if _terminal_focus != null and is_instance_valid(_terminal_focus):
		return _terminal_focus
	if _active_loot_reveal != null and _focused != null and is_instance_valid(_focused) and _focused.action() == "collector":
		return _focused
	if _active_terminal == null and _focused != null and is_instance_valid(_focused):
		return _focused
	return null


func _is_terminal_camera_focus(focus: BaseHubInteractable2D) -> bool:
	return focus != null and _terminal_focus != null and is_instance_valid(_terminal_focus) and focus == _terminal_focus


func _uses_hover_camera_zoom(focus: BaseHubInteractable2D) -> bool:
	return focus != null and is_instance_valid(focus) and focus.uses_hover_camera_zoom()


func _collector_interactable() -> BaseHubInteractable2D:
	return get_node_or_null("Interactables/Collector") as BaseHubInteractable2D


func _open_terminal(cache_key: StringName, scene: PackedScene) -> void:
	if scene == null or terminal_host == null or terminal_overlay == null:
		return
	_close_terminal(false)
	_mark_onboarding_action_seen(cache_key)
	_terminal_focus = _focused
	terminal_overlay.set_closing(false)
	var terminal := _get_or_create_terminal(cache_key, scene)
	if terminal == null:
		push_error("BaseHubSide2D: terminal scene root must be Control.")
		_terminal_focus = null
		return
	terminal_host.mouse_filter = Control.MOUSE_FILTER_PASS
	_active_terminal = terminal
	terminal.show()
	terminal.move_to_front()
	terminal_overlay.prepare_terminal(terminal, _terminal_focus)
	if terminal.has_method("set_terminal_active"):
		terminal.set_terminal_active(true)
	_set_player_input_enabled(false)
	if terminal_overlay.use_split_layout():
		terminal_overlay.call_deferred("play_open_animation", terminal)
	_refresh_status()
	_refresh_prompt()


func _close_terminal(animate := true) -> void:
	if _active_terminal == null:
		return
	_set_facility_focus_world_desaturation(false)
	var terminal := _active_terminal
	var should_animate: bool = terminal_overlay != null and animate and terminal_overlay.use_split_layout() and _resource_float(_terminal_layout_config(), &"local_terminal_slide_seconds", 0.24) > 0.0
	if should_animate:
		if terminal_overlay.is_closing():
			return
		terminal_overlay.set_closing(true)
		# Keep camera focus stable until the terminal panel finishes sliding out.
		terminal_overlay.play_close_animation(terminal, _finish_close_terminal.bind(terminal))
		return
	_finish_close_terminal(terminal)


func _finish_close_terminal(terminal: Control) -> void:
	if terminal == null:
		return
	if terminal_overlay != null:
		terminal_overlay.kill_transition()
	if _active_terminal != terminal:
		if terminal.is_inside_tree():
			if _is_cached_terminal(terminal):
				if terminal.has_method("set_terminal_active"):
					terminal.set_terminal_active(false)
				terminal.hide()
			else:
				terminal.queue_free()
		return
	_active_terminal = null
	_terminal_focus = null
	_set_facility_focus_world_desaturation(false)
	if terminal_overlay != null:
		terminal_overlay.set_closing(false)
	if terminal.is_inside_tree():
		if _is_cached_terminal(terminal):
			if terminal.has_method("set_terminal_active"):
				terminal.set_terminal_active(false)
			terminal.hide()
		else:
			terminal.queue_free()
	if terminal_host != null:
		terminal_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_set_player_input_enabled(true)
	if world_feedback != null:
		world_feedback.refresh()
	_refresh_status()
	_refresh_prompt()


func _refresh_status() -> void:
	if status_ui != null:
		status_ui.refresh_status(_active_terminal)


func _refresh_prompt() -> void:
	if status_ui != null:
		if _try_show_onboarding_prompt():
			return
		status_ui.refresh_prompt(_active_terminal, _focused)


func _start_terminal_prewarm() -> void:
	if terminal_host == null:
		return
	_terminal_prewarm_queue = [
		{"key": &"core", "scene": core_screen_scene},
		{"key": &"hangar", "scene": hangar_screen_scene},
		{"key": &"workshop", "scene": workshop_screen_scene},
		{"key": &"mission_board", "scene": mission_board_screen_scene},
	]
	call_deferred("_prewarm_next_terminal")


func _prewarm_next_terminal() -> void:
	if _terminal_prewarm_queue.is_empty():
		return
	var spec: Dictionary = _terminal_prewarm_queue.pop_front()
	_get_or_create_terminal(StringName(spec.get("key", &"")), spec.get("scene", null) as PackedScene)
	call_deferred("_prewarm_next_terminal")


func _get_or_create_terminal(cache_key: StringName, scene: PackedScene) -> Control:
	if cache_key != &"" and _terminal_cache.has(cache_key):
		var cached := _terminal_cache[cache_key] as Control
		if cached != null and is_instance_valid(cached):
			return cached
	if scene == null or terminal_host == null:
		return null
	var terminal := scene.instantiate() as Control
	if terminal == null:
		return null
	terminal.visible = false
	terminal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	terminal_host.add_child(terminal)
	if terminal.has_method("bind"):
		terminal.bind(progression, catalog)
	if terminal.has_method("set_terminal_active"):
		terminal.set_terminal_active(false)
	if terminal.has_signal("closed") and not terminal.is_connected("closed", _close_terminal):
		terminal.connect("closed", _close_terminal)
	if terminal.has_signal("left_tab_changed") and not terminal.is_connected("left_tab_changed", _on_terminal_left_tab_changed):
		terminal.connect("left_tab_changed", _on_terminal_left_tab_changed.bind(terminal))
	if cache_key != &"":
		_terminal_cache[cache_key] = terminal
	return terminal


func _is_cached_terminal(terminal: Control) -> bool:
	for cached in _terminal_cache.values():
		if cached == terminal:
			return true
	return false


func _on_terminal_left_tab_changed(tab_id: String, terminal: Control) -> void:
	if terminal != _active_terminal:
		return
	_set_facility_focus_world_desaturation(tab_id == "facility")


func _set_facility_focus_world_desaturation(enabled: bool) -> void:
	if facility_focus_effect == null:
		return
	if facility_focus_effect.has_method("set_focus_source"):
		facility_focus_effect.set_focus_source(_facility_focus_source_sprite(), enabled, _player_focus_source_sprite())


func _try_show_onboarding_prompt() -> bool:
	if status_ui == null or _active_terminal != null or _active_loot_reveal != null:
		return false
	if not _onboarding_guidance_pending():
		return false
	var step := _onboarding_next_step()
	if step.is_empty():
		return false
	if status_ui.has_method("show_onboarding_step"):
		status_ui.show_onboarding_step(String(step.get("title", "")), String(step.get("prompt", "")))
		return true
	return false


func _onboarding_next_step() -> Dictionary:
	var actions: Array = _status_array(&"onboarding_step_actions")
	var titles := _status_packed_strings(&"onboarding_step_titles")
	var prompts := _status_packed_strings(&"onboarding_step_prompts")
	for i in range(actions.size()):
		var action := StringName(actions[i])
		if action == &"collector" and not _launch_blocked_by_pending_return():
			continue
		if _onboarding_seen_actions.has(String(action)):
			continue
		return {
			"action": action,
			"title": titles[i] if i < titles.size() else String(action),
			"prompt": prompts[i] if i < prompts.size() else "",
		}
	return {}


func _mark_onboarding_action_seen(action: StringName) -> void:
	if not _onboarding_guidance_pending():
		return
	if action == &"":
		return
	_onboarding_seen_actions[String(action)] = true


func _onboarding_guidance_pending() -> bool:
	return progression != null and progression.has_method("is_onboarding_hub_guidance_pending") and progression.is_onboarding_hub_guidance_pending()


func _launch_blocked_by_pending_return() -> bool:
	if progression == null or not progression.has_method("get_pending_return_loot_state"):
		return false
	var pending: Dictionary = progression.get_pending_return_loot_state()
	return bool(pending.get("claimable", false))


func _show_launch_blocked_by_pending_return() -> void:
	_debug_camera_focus = _collector_interactable()
	_debug_camera_focus_timer = 1.6 if _debug_camera_focus != null else 0.0
	if status_ui != null and status_ui.has_method("show_launch_blocked_prompt"):
		status_ui.show_launch_blocked_prompt()


func _facility_focus_source_sprite() -> Sprite2D:
	if _terminal_focus == null or not is_instance_valid(_terminal_focus):
		return null
	return _terminal_focus.get_node_or_null("Icon") as Sprite2D


func _player_focus_source_sprite() -> Sprite2D:
	if player == null or not is_instance_valid(player):
		return null
	return player.get_node_or_null("Sprite") as Sprite2D


func _target_scene(interactable: BaseHubInteractable2D, fallback_property: StringName) -> String:
	var target := interactable.target_scene_path()
	return target if target != "" else _scene_path(fallback_property)


func _scene_path(property: StringName) -> String:
	return String(_resource_property(_navigation_config(), property, ""))


func _debug_material_item(id: StringName, amount: int) -> Dictionary:
	var material_data := catalog.find_material(id) if catalog != null and catalog.has_method("find_material") else null
	if material_data == null:
		return {
			"id": id,
			"display_name": String(id),
			"kind": "debug",
			"rarity": "common",
			"sort_order": 0,
			"amount": amount,
		}
	var pack := material_data.get(&"loot_pack") as Resource
	var result := {
		"id": id,
		"display_name": String(material_data.get(&"display_name")),
		"kind": String(material_data.get(&"kind")),
		"rarity": String(material_data.get(&"rarity")),
		"sort_order": int(material_data.get(&"sort_order")),
		"amount": amount,
	}
	if pack != null:
		result["loot_pack"] = {
			"id": pack.get(&"id"),
			"display_name": String(pack.get(&"display_name")),
			"rarity_rank": int(pack.get(&"rarity_rank")),
			"sort_order": int(pack.get(&"sort_order")),
		}
	return result


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value


func _resource_bool(resource: Resource, property: StringName, fallback: bool) -> bool:
	return bool(_resource_property(resource, property, fallback))


func _resource_float(resource: Resource, property: StringName, fallback: float) -> float:
	return float(_resource_property(resource, property, fallback))


func _resource_color(resource: Resource, property: StringName, fallback: Color) -> Color:
	var value = _resource_property(resource, property, fallback)
	return value if value is Color else fallback


func _resource_vector2(resource: Resource, property: StringName, fallback: Vector2) -> Vector2:
	var value = _resource_property(resource, property, fallback)
	return value if value is Vector2 else fallback


func _resource_vector2i(resource: Resource, property: StringName, fallback: Vector2i) -> Vector2i:
	var value = _resource_property(resource, property, fallback)
	return value if value is Vector2i else fallback


func _map_config() -> Resource:
	return _resource_property(config, &"map_config", null) as Resource


func _camera_config() -> Resource:
	return _resource_property(config, &"camera_config", null) as Resource


func _navigation_config() -> Resource:
	return _resource_property(config, &"navigation_config", null) as Resource


func _terminal_layout_config() -> Resource:
	return _resource_property(config, &"terminal_layout_config", null) as Resource


func _status_config() -> Resource:
	return _resource_property(config, &"status_ui_config", null) as Resource


func _status_array(property: StringName) -> Array:
	var value = _resource_property(_status_config(), property, [])
	return value if value is Array else []


func _status_packed_strings(property: StringName) -> PackedStringArray:
	var value = _resource_property(_status_config(), property, PackedStringArray())
	if value is PackedStringArray:
		return value
	var result := PackedStringArray()
	if value is Array:
		for item in value:
			result.append(String(item))
	return result
