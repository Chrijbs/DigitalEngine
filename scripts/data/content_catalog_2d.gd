class_name ContentCatalog2D
extends Resource

@export var audio: Resource
@export var enemies: Array[Resource] = []
@export var pickups: Array[Resource] = []
@export var waves: Array[Resource] = []
@export var tutorial_waves: Array[Resource] = []
@export var bosses: Array[Resource] = []
@export var build_profiles: Array[Resource] = []
@export var run_buffs: Array[Resource] = []
@export var modules: Array[Resource] = []
@export var player_variants: Array[Resource] = []
@export var upgrades: Array[Resource] = []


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


func _resource_id(resource: Resource) -> StringName:
	if resource == null:
		return &""
	var value = resource.get(&"id")
	if value is StringName:
		return value
	if value is String:
		return StringName(value)
	return &""
