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


func find_entity(id: StringName) -> Resource:
	for entity in enemies:
		if entity != null and entity.id == id:
			return entity
	for entity in pickups:
		if entity != null and entity.id == id:
			return entity
	for boss in bosses:
		if boss != null and boss.boss_entity != null and boss.boss_entity.id == id:
			return boss.boss_entity
	return null


func find_boss_for_score(score: float) -> Resource:
	var result: Resource = null
	for boss in bosses:
		if boss != null and score >= boss.score_threshold:
			if result == null or boss.score_threshold > result.score_threshold:
				result = boss
	return result
