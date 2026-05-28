class_name ModuleTree2D
extends Control

@export var catalog: Resource = preload("res://data/content/content_catalog_2d.tres")
@export_file("*.tscn") var title_scene_path := "res://scenes/ui/title_screen_2d.tscn"
@export var profile_list_path: NodePath = ^"SafeArea/Panel/Root/Scroll/ProfileList"
@export var back_button_path: NodePath = ^"SafeArea/Panel/Root/Header/BackButton"

@onready var list: VBoxContainer = get_node(profile_list_path) as VBoxContainer
@onready var back_button: Button = get_node(back_button_path) as Button


func _ready() -> void:
	back_button.pressed.connect(func(): get_tree().change_scene_to_file(title_scene_path))
	_refresh()


func _refresh() -> void:
	if catalog == null:
		return
	var cards := list.get_children()
	for i in range(cards.size()):
		var card := cards[i] as Control
		var profile: Resource = catalog.build_profiles[i] if i < catalog.build_profiles.size() else null
		_apply_profile(card, profile)


func _apply_profile(card: Control, profile: Resource) -> void:
	if card == null:
		return
	card.visible = profile != null
	if profile == null:
		return
	_set_label(card, "VBox/Name", String(profile.display_name))
	_set_label(card, "VBox/Fantasy", String(profile.fantasy))
	_set_label(card, "VBox/Strengths", "强项: %s" % String(profile.strengths))
	_set_label(card, "VBox/Weaknesses", "弱点: %s" % String(profile.weaknesses))
	var tags := PackedStringArray()
	for tag in profile.preferred_wave_tags:
		tags.append(String(tag))
	for tag in profile.reward_tags:
		tags.append(String(tag))
	_set_label(card, "VBox/Tags", "Tags: %s" % ", ".join(tags))


func _set_label(root: Node, path: NodePath, value: String) -> void:
	var label := root.get_node_or_null(path) as Label
	if label != null:
		label.text = value
