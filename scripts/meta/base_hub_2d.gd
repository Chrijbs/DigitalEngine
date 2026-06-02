class_name BaseHub2D
extends Node2D

const PreparationEntryRouter := preload("res://scripts/meta/preparation_entry_router_2d.gd")

@export var config: BaseHubConfig2D
@export var catalog: ContentCatalog2D
@export var progression_path: NodePath = ^"ProgressionRepository"
@export var player_path: NodePath = ^"Player"
@export var map_path: NodePath = ^"Map/Ground"
@export var prompt_label_path: NodePath = ^"UI/Root/PromptPanel/Margin/VBox/PromptLabel"
@export var status_label_path: NodePath = ^"UI/Root/StatusPanel/Margin/StatusLabel"

@onready var progression: ProgressionRepository2D = get_node_or_null(progression_path) as ProgressionRepository2D
@onready var player: BaseHubPlayer2D = get_node_or_null(player_path) as BaseHubPlayer2D
@onready var ground: TileMapLayer = get_node_or_null(map_path) as TileMapLayer
@onready var prompt_label: Label = get_node_or_null(prompt_label_path) as Label
@onready var status_label: Label = get_node_or_null(status_label_path) as Label

var _focused: BaseHubInteractable2D


func _ready() -> void:
	if progression != null:
		progression.configure(catalog)
	if ground != null:
		var tile_set := _resource_property(config, &"tile_set", null) as TileSet
		if tile_set != null:
			ground.tile_set = tile_set
	if player != null:
		var variant := progression.get_selected_player_variant() if progression != null else null
		player.configure(config, variant)
	for node in get_tree().get_nodes_in_group("base_hub_interactable"):
		var interactable := node as BaseHubInteractable2D
		if interactable == null:
			continue
		interactable.focus_entered.connect(_on_focus_entered)
		interactable.focus_exited.connect(_on_focus_exited)
	_refresh_status()
	_refresh_prompt()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var viewport := get_viewport()
		match event.keycode:
			KEY_E, KEY_ENTER:
				if viewport != null:
					viewport.set_input_as_handled()
				_activate_focused()
			KEY_ESCAPE:
				if viewport != null:
					viewport.set_input_as_handled()
				get_tree().change_scene_to_file(_scene_path(&"title_scene_path"))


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
		"shop_ships":
			PreparationEntryRouter.set_next_entry(PreparationEntryRouter.ENTRY_SHOP_SHIPS)
			get_tree().change_scene_to_file(_target_scene(_focused, &"preparation_scene_path"))
		"shop_trees":
			PreparationEntryRouter.set_next_entry(PreparationEntryRouter.ENTRY_SHOP_TREES)
			get_tree().change_scene_to_file(_target_scene(_focused, &"preparation_scene_path"))
		"shop_permanent":
			PreparationEntryRouter.set_next_entry(PreparationEntryRouter.ENTRY_SHOP_PERMANENT)
			get_tree().change_scene_to_file(_target_scene(_focused, &"preparation_scene_path"))
		"hub":
			PreparationEntryRouter.set_next_entry(PreparationEntryRouter.ENTRY_HUB)
			get_tree().change_scene_to_file(_target_scene(_focused, &"preparation_scene_path"))
		"settings":
			get_tree().change_scene_to_file(_target_scene(_focused, &"settings_scene_path"))
		"title":
			get_tree().change_scene_to_file(_target_scene(_focused, &"title_scene_path"))
		_:
			get_tree().change_scene_to_file(_target_scene(_focused, &"preparation_scene_path"))


func _refresh_status() -> void:
	if status_label == null:
		return
	var format := String(_resource_property(config, &"status_format", "金币 %05d   最高分 %06d"))
	var coins := int(progression.currency) if progression != null else 0
	var score := int(progression.best_score) if progression != null else 0
	status_label.text = format % [coins, score]


func _refresh_prompt() -> void:
	if prompt_label == null:
		return
	if _focused == null:
		prompt_label.text = String(_resource_property(config, &"idle_prompt", "WASD / 方向键移动\n靠近终端后按 E / Enter 交互"))
		return
	var prefix := String(_resource_property(config, &"prompt_prefix", "E / Enter"))
	var format := String(_resource_property(config, &"facility_prompt_format", "%s  %s\n%s"))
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
