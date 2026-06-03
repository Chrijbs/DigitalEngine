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
@export var prompt_label_path: NodePath = ^"UI/Root/PromptPanel/Margin/VBox/PromptLabel"
@export var status_label_path: NodePath = ^"UI/Root/StatusPanel/Margin/StatusLabel"
@export var terminal_host_path: NodePath = ^"UI/Root/TerminalHost"

@onready var progression: ProgressionRepository2D = get_node_or_null(progression_path) as ProgressionRepository2D
@onready var player: Node = get_node_or_null(player_path)
@onready var camera: Camera2D = get_node_or_null(camera_path) as Camera2D
@onready var background_rect: ColorRect = get_node_or_null(background_rect_path) as ColorRect
@onready var ground: TileMapLayer = get_node_or_null(map_path) as TileMapLayer
@onready var prompt_label: Label = get_node_or_null(prompt_label_path) as Label
@onready var status_label: Label = get_node_or_null(status_label_path) as Label
@onready var terminal_host: Control = get_node_or_null(terminal_host_path) as Control

var _focused: BaseHubInteractable2D
var _active_terminal: Control


func _ready() -> void:
	if progression != null:
		progression.configure(catalog)
	_configure_background()
	if ground != null:
		var tile_set := _resource_property(config, &"tile_set", null) as TileSet
		if tile_set != null:
			ground.tile_set = tile_set
	if player != null:
		var variant := progression.get_selected_player_variant() if progression != null else null
		if player.has_method("configure"):
			player.configure(config, variant)
	_configure_camera(true)
	for node in get_tree().get_nodes_in_group("base_hub_interactable"):
		var interactable := node as BaseHubInteractable2D
		if interactable == null:
			continue
		interactable.focus_entered.connect(_on_focus_entered)
		interactable.focus_exited.connect(_on_focus_exited)
	_refresh_status()
	_refresh_prompt()


func _physics_process(delta: float) -> void:
	_update_camera(delta)


func _configure_background() -> void:
	if background_rect == null:
		return
	background_rect.color = _resource_color(config, &"background_color", Color.BLACK)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var viewport := get_viewport()
		if _active_terminal != null:
			if event.keycode == KEY_ESCAPE:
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


func _on_focus_entered(interactable: BaseHubInteractable2D) -> void:
	_focused = interactable
	_refresh_prompt()


func _on_focus_exited(interactable: BaseHubInteractable2D) -> void:
	if _focused == interactable:
		_focused = null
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
	if speed <= 0.0 or delta <= 0.0:
		camera.global_position = target
		return
	var weight := 1.0 - exp(-speed * delta)
	camera.global_position = camera.global_position.lerp(target, clampf(weight, 0.0, 1.0))


func _camera_target_position() -> Vector2:
	var offset := _resource_vector2(config, &"camera_follow_offset", Vector2.ZERO)
	return player.global_position + offset if player != null else global_position + offset


func _open_terminal(scene: PackedScene) -> void:
	if scene == null or terminal_host == null:
		return
	_close_terminal()
	var terminal := scene.instantiate() as Control
	if terminal == null:
		push_error("BaseHubSide2D: terminal scene root must be Control.")
		return
	terminal_host.add_child(terminal)
	_active_terminal = terminal
	if terminal.has_method("bind"):
		terminal.bind(progression, catalog)
	if terminal.has_signal("closed"):
		terminal.connect("closed", _close_terminal)
	if player != null and player.has_method("set_input_enabled"):
		player.set_input_enabled(false)
	_refresh_prompt()


func _close_terminal() -> void:
	if _active_terminal == null:
		return
	var terminal := _active_terminal
	_active_terminal = null
	if terminal.is_inside_tree():
		terminal.queue_free()
	if player != null and player.has_method("set_input_enabled"):
		player.set_input_enabled(true)
	_refresh_status()
	_refresh_prompt()


func _refresh_status() -> void:
	if status_label == null:
		return
	var format := String(_resource_property(config, &"status_format", ""))
	if format == "":
		status_label.text = ""
		return
	var coins := int(progression.currency) if progression != null else 0
	var score := int(progression.best_score) if progression != null else 0
	status_label.text = format % [coins, score]


func _refresh_prompt() -> void:
	if prompt_label == null:
		return
	if _active_terminal != null:
		prompt_label.text = ""
		return
	if _focused == null:
		prompt_label.text = String(_resource_property(config, &"idle_prompt", ""))
		return
	var prefix := String(_resource_property(config, &"prompt_prefix", ""))
	var format := String(_resource_property(config, &"facility_prompt_format", ""))
	if format == "":
		prompt_label.text = ""
		return
	prompt_label.text = format % [prefix, _focused.prompt(), _focused.description()]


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
