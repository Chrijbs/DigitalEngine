class_name BaseHubSide2D
extends Node2D

@export var config: BaseHubConfig2D
@export var catalog: ContentCatalog2D
@export var hangar_screen_scene: PackedScene = preload("res://scenes/ui/hub_hangar_screen_2d.tscn")
@export var skill_terminal_screen_scene: PackedScene = preload("res://scenes/ui/hub_skill_terminal_screen_2d.tscn")
@export var workshop_screen_scene: PackedScene = preload("res://scenes/ui/hub_workshop_screen_2d.tscn")
@export var mission_board_screen_scene: PackedScene = preload("res://scenes/ui/hub_mission_board_screen_2d.tscn")
@export var progression_path: NodePath = ^"ProgressionRepository"
@export var player_path: NodePath = ^"Player"
@export var camera_path: NodePath = ^"Camera"
@export var background_rect_path: NodePath = ^"BackgroundLayer/Background"
@export var map_path: NodePath = ^"Map/Ground"
@export var terminal_host_path: NodePath = ^"UI/Root/TerminalHost"
@export var terminal_overlay_path: NodePath = ^"TerminalOverlay"
@export var world_feedback_path: NodePath = ^"WorldFeedback"
@export var status_ui_path: NodePath = ^"StatusUI"

@onready var progression: ProgressionRepository2D = get_node_or_null(progression_path) as ProgressionRepository2D
@onready var player: Node = get_node_or_null(player_path)
@onready var camera: Camera2D = get_node_or_null(camera_path) as Camera2D
@onready var background_rect: ColorRect = get_node_or_null(background_rect_path) as ColorRect
@onready var ground: TileMapLayer = get_node_or_null(map_path) as TileMapLayer
@onready var terminal_host: Control = get_node_or_null(terminal_host_path) as Control
@onready var terminal_overlay: Node = get_node_or_null(terminal_overlay_path)
@onready var world_feedback: Node = get_node_or_null(world_feedback_path)
@onready var status_ui: Node = get_node_or_null(status_ui_path)

var _focused: BaseHubInteractable2D
var _active_terminal: Control
var _terminal_focus: BaseHubInteractable2D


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
	if terminal_overlay != null:
		terminal_overlay.configure(config)
	if world_feedback != null:
		world_feedback.configure(self, progression, config, catalog)
	if status_ui != null:
		status_ui.configure(self, progression, config)
	_refresh_status()
	_refresh_prompt()


func _physics_process(delta: float) -> void:
	_update_camera(delta)
	if terminal_overlay != null:
		terminal_overlay.update_panel_position(_active_terminal, _terminal_focus)
	if world_feedback != null and world_feedback.update_collector(delta, _active_terminal, _focused, player):
		_refresh_status()
		_refresh_prompt()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var viewport := get_viewport()
		if _active_terminal != null:
			if event.keycode == KEY_ESCAPE or event.keycode == KEY_E or event.keycode == KEY_ENTER:
				if viewport != null:
					viewport.set_input_as_handled()
				_close_terminal()
			return
		match event.keycode:
			KEY_E, KEY_ENTER:
				if viewport != null:
					viewport.set_input_as_handled()
				_activate_focused()
			KEY_ESCAPE:
				if viewport != null:
					viewport.set_input_as_handled()
				get_tree().change_scene_to_file(_scene_path(&"preparation_scene_path"))


func _configure_background() -> void:
	if background_rect != null:
		background_rect.color = _resource_color(config, &"background_color", Color.BLACK)


func _configure_map() -> void:
	if ground == null:
		return
	var tile_set := _visual_property(&"tile_set", _resource_property(config, &"tile_set", null)) as TileSet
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


func _on_focus_entered(interactable: BaseHubInteractable2D) -> void:
	if _focused != null:
		_focused.set_focus_active(false)
	_focused = interactable
	_focused.set_focus_active(true)
	if _focused.action() == "mission_board" and world_feedback != null:
		if world_feedback.try_claim_mission_feedback(_focused, player):
			_refresh_status()
	_refresh_prompt()


func _on_focus_exited(interactable: BaseHubInteractable2D) -> void:
	if _focused == interactable:
		_focused.set_focus_active(false)
		_focused = null
	if world_feedback != null:
		world_feedback.reset_collector()
	_refresh_prompt()


func _on_progression_changed() -> void:
	if world_feedback != null:
		world_feedback.update_hangar_preview()
		world_feedback.refresh()
	_refresh_status()
	_refresh_prompt()


func _activate_focused() -> void:
	if _focused == null:
		return
	match _focused.action():
		"start_run":
			get_tree().change_scene_to_file(_target_scene(_focused, &"main_scene_path"))
		"hangar":
			_open_terminal(hangar_screen_scene)
		"skill_terminal":
			_open_terminal(skill_terminal_screen_scene)
		"workshop":
			_open_terminal(workshop_screen_scene)
		"mission_board":
			_open_terminal(mission_board_screen_scene)
		"collector":
			pass
		"preparation":
			get_tree().change_scene_to_file(_target_scene(_focused, &"preparation_scene_path"))
		"title":
			get_tree().change_scene_to_file(_target_scene(_focused, &"title_scene_path"))
		_:
			push_warning("BaseHubSide2D: unsupported station action '%s'." % _focused.action())


func _configure_camera(snap_to_player := false) -> void:
	if camera == null:
		return
	camera.enabled = true
	camera.make_current()
	camera.zoom = _resource_vector2(config, &"camera_zoom", camera.zoom)
	camera.position_smoothing_enabled = false
	if _resource_bool(config, &"camera_limits_enabled", false):
		var margin := _resource_float(config, &"camera_limit_margin", 0.0)
		var map_size := _resource_vector2i(config, &"map_size", Vector2i.ZERO)
		var tile_size := _resource_vector2i(config, &"tile_size", Vector2i.ZERO)
		var world_size := Vector2(map_size * tile_size)
		camera.limit_left = int(round(-margin))
		camera.limit_top = int(round(-margin))
		camera.limit_right = int(round(world_size.x + margin))
		camera.limit_bottom = int(round(world_size.y + margin))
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
	var target := _camera_target_position()
	var speed := _resource_float(config, &"camera_follow_speed", 0.0)
	if _terminal_focus != null and is_instance_valid(_terminal_focus):
		speed = _resource_float(config, &"terminal_camera_follow_speed", speed)
	if speed <= 0.0 or delta <= 0.0:
		camera.global_position = target
		camera.zoom = _camera_target_zoom()
		return
	var position_weight := 1.0 - exp(-speed * delta)
	camera.global_position = camera.global_position.lerp(target, clampf(position_weight, 0.0, 1.0))
	var zoom_speed := _visual_float(&"focus_transition_speed", speed)
	if _terminal_focus != null and is_instance_valid(_terminal_focus):
		zoom_speed = _resource_float(config, &"terminal_camera_zoom_speed", zoom_speed)
	var zoom_weight := 1.0 - exp(-zoom_speed * delta)
	camera.zoom = camera.zoom.lerp(_camera_target_zoom(), clampf(zoom_weight, 0.0, 1.0))


func _camera_target_position() -> Vector2:
	var offset := _resource_vector2(config, &"camera_follow_offset", Vector2.ZERO)
	return player.global_position + offset if player != null else global_position + offset


func _camera_target_zoom() -> Vector2:
	var default_zoom := _resource_vector2(config, &"camera_zoom", Vector2.ONE)
	if _terminal_focus != null and is_instance_valid(_terminal_focus):
		return _terminal_focus.focus_camera_zoom(default_zoom)
	return default_zoom


func _open_terminal(scene: PackedScene) -> void:
	if scene == null or terminal_host == null or terminal_overlay == null:
		return
	_close_terminal(false)
	_terminal_focus = _focused
	terminal_overlay.set_closing(false)
	var terminal := scene.instantiate() as Control
	if terminal == null:
		push_error("BaseHubSide2D: terminal scene root must be Control.")
		_terminal_focus = null
		return
	terminal_host.mouse_filter = Control.MOUSE_FILTER_PASS
	terminal_host.add_child(terminal)
	_active_terminal = terminal
	terminal_overlay.prepare_terminal(terminal, _terminal_focus)
	if terminal.has_method("bind"):
		terminal.bind(progression, catalog)
	if terminal.has_signal("closed"):
		terminal.connect("closed", _close_terminal)
	if player != null and player.has_method("set_input_enabled"):
		player.set_input_enabled(false)
	if terminal_overlay.use_split_layout():
		terminal_overlay.call_deferred("play_open_animation", terminal)
	_refresh_status()
	_refresh_prompt()


func _close_terminal(animate := true) -> void:
	if _active_terminal == null:
		return
	var terminal := _active_terminal
	var should_animate: bool = terminal_overlay != null and animate and terminal_overlay.use_split_layout() and _resource_float(config, &"local_terminal_slide_seconds", 0.24) > 0.0
	if should_animate:
		if terminal_overlay.is_closing():
			return
		terminal_overlay.set_closing(true)
		_terminal_focus = null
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
			terminal.queue_free()
		return
	_active_terminal = null
	_terminal_focus = null
	if terminal_overlay != null:
		terminal_overlay.set_closing(false)
	if terminal.is_inside_tree():
		terminal.queue_free()
	if terminal_host != null:
		terminal_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if player != null and player.has_method("set_input_enabled"):
		player.set_input_enabled(true)
	if world_feedback != null:
		world_feedback.refresh()
	_refresh_status()
	_refresh_prompt()


func _refresh_status() -> void:
	if status_ui != null:
		status_ui.refresh_status(_active_terminal)


func _refresh_prompt() -> void:
	if status_ui != null:
		status_ui.refresh_prompt(_active_terminal, _focused)


func _target_scene(interactable: BaseHubInteractable2D, fallback_property: StringName) -> String:
	var target := interactable.target_scene_path()
	return target if target != "" else _scene_path(fallback_property)


func _scene_path(property: StringName) -> String:
	return String(_resource_property(config, property, ""))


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


func _visual_pack() -> Resource:
	return _resource_property(config, &"visual_pack", null) as Resource


func _visual_property(property: StringName, fallback: Variant = null) -> Variant:
	var pack := _visual_pack()
	if pack == null:
		return fallback
	var value = pack.get(property)
	return fallback if value == null else value


func _visual_float(property: StringName, fallback: float) -> float:
	return float(_visual_property(property, fallback))
