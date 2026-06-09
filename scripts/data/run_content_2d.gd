class_name RunContent2D
extends RefCounted

var enemies: Array[Resource] = []
var pickups: Array[Resource] = []
var waves: Array[Resource] = []
var tutorial_waves: Array[Resource] = []
var bosses: Array[Resource] = []
var upgrades: Array[Resource] = []


func configure(source: Resource) -> void:
	enemies = _array_property(source, &"enemies")
	pickups = _array_property(source, &"pickups")
	waves = _array_property(source, &"waves")
	tutorial_waves = _array_property(source, &"tutorial_waves")
	bosses = _array_property(source, &"bosses")
	upgrades = _array_property(source, &"upgrades")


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
