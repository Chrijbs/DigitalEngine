class_name ContentCatalog2D
extends Resource

const RunContent := preload("res://scripts/data/run_content_2d.gd")
const MetaContent := preload("res://scripts/data/meta_content_2d.gd")
const VisualContent := preload("res://scripts/data/visual_content_2d.gd")
const AudioContent := preload("res://scripts/data/audio_content_2d.gd")

@export var audio: Resource
@export var asset_manifest: Resource
@export var enemies: Array[Resource] = []
@export var pickups: Array[Resource] = []
@export var waves: Array[Resource] = []
@export var tutorial_waves: Array[Resource] = []
@export var bosses: Array[Resource] = []
@export var player_variants: Array[Resource] = []
@export var skill_trees: Array[Resource] = []
@export var permanent_upgrades: Array[Resource] = []
@export var upgrades: Array[Resource] = []
@export var materials: Array[Resource] = []
@export var route_maps: Array[Resource] = []

var _run_content := RunContent.new()
var _meta_content := MetaContent.new()
var _visual_content := VisualContent.new()
var _audio_content := AudioContent.new()


func run_content():
	_run_content.configure(self)
	return _run_content


func meta_content():
	_meta_content.configure(self)
	return _meta_content


func visual_content():
	_visual_content.configure(self)
	return _visual_content


func audio_content():
	_audio_content.configure(self)
	return _audio_content


func find_entity(id: StringName) -> Resource:
	return run_content().find_entity(id)


func find_boss_for_score(score: float) -> Resource:
	return run_content().find_boss_for_score(score)


func find_player_variant(id: StringName) -> Resource:
	return meta_content().find_player_variant(id)


func find_skill_tree(id: StringName) -> Resource:
	return meta_content().find_skill_tree(id)


func find_permanent_upgrade(id: StringName) -> Resource:
	return meta_content().find_permanent_upgrade(id)


func find_material(id: StringName) -> Resource:
	return meta_content().find_material(id)


func find_route_map(id: StringName) -> Resource:
	for route_map in route_maps:
		if _resource_id(route_map) == id:
			return route_map
	return null


func default_route_map_id() -> StringName:
	for route_map in route_maps:
		if route_map != null:
			return _resource_id(route_map)
	return &""


func default_player_variant_id() -> StringName:
	return meta_content().default_player_variant_id()


func default_skill_tree_ids() -> PackedStringArray:
	return meta_content().default_skill_tree_ids()


func _resource_id(resource: Resource) -> StringName:
	if resource == null:
		return &""
	var value = resource.get(&"id")
	if value is StringName:
		return value
	if value is String:
		return StringName(value)
	return &""
