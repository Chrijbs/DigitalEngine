class_name MetaContent2D
extends RefCounted

var player_variants: Array[Resource] = []
var skill_trees: Array[Resource] = []
var permanent_upgrades: Array[Resource] = []
var materials: Array[Resource] = []


func configure(source: Resource) -> void:
	player_variants = _array_property(source, &"player_variants")
	skill_trees = _array_property(source, &"skill_trees")
	permanent_upgrades = _array_property(source, &"permanent_upgrades")
	materials = _array_property(source, &"materials")


func find_player_variant(id: StringName) -> Resource:
	for variant in player_variants:
		if _resource_id(variant) == id:
			return variant
	return null


func find_skill_tree(id: StringName) -> Resource:
	for tree in skill_trees:
		if _resource_id(tree) == id:
			return tree
	return null


func find_permanent_upgrade(id: StringName) -> Resource:
	for upgrade in permanent_upgrades:
		if _resource_id(upgrade) == id:
			return upgrade
	return null


func find_material(id: StringName) -> Resource:
	for material_resource in materials:
		if _resource_id(material_resource) == id:
			return material_resource
	return null


func default_player_variant_id() -> StringName:
	for variant in player_variants:
		if variant != null and bool(variant.get(&"default_unlocked")):
			return _resource_id(variant)
	return &"standard"


func default_skill_tree_ids() -> PackedStringArray:
	var result := PackedStringArray()
	for tree in skill_trees:
		if tree != null and bool(tree.get(&"default_unlocked")):
			result.append(String(_resource_id(tree)))
	return result


func _array_property(source: Resource, property: StringName) -> Array[Resource]:
	if source == null:
		return []
	var value = source.get(property)
	var result: Array[Resource] = []
	if value is Array:
		for entry in value:
			if entry is Resource:
				result.append(entry)
	return result


func _resource_id(resource: Resource) -> StringName:
	if resource == null:
		return &""
	var value = resource.get(&"id")
	if value is StringName:
		return value
	if value is String:
		return StringName(value)
	return &""
