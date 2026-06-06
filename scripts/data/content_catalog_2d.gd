class_name ContentCatalog2D
extends Resource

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


func find_entity(id: StringName) -> Resource:
	for entity in enemies:
		if _resource_id(entity) == id:
			return entity
	for entity in pickups:
		if _resource_id(entity) == id:
			return entity
	for boss in bosses:
		var boss_entity: Resource = boss.get(&"boss_entity") if boss != null else null
		if _resource_id(boss_entity) == id:
			return boss_entity
	return null


func find_boss_for_score(score: float) -> Resource:
	var result: Resource = null
	for boss in bosses:
		var threshold := float(boss.get(&"score_threshold")) if boss != null and boss.get(&"score_threshold") != null else INF
		if boss != null and score >= threshold:
			var result_threshold := float(result.get(&"score_threshold")) if result != null and result.get(&"score_threshold") != null else -INF
			if result == null or threshold > result_threshold:
				result = boss
	return result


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


func _resource_id(resource: Resource) -> StringName:
	if resource == null:
		return &""
	var value = resource.get(&"id")
	if value is StringName:
		return value
	if value is String:
		return StringName(value)
	return &""
