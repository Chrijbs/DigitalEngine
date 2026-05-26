extends Resource
class_name EnemyCatalog

## 统一敌人清单 — 所有敌人类型的单一入口资源。
## SpawnDirector 和 Hazard 通过此清单查找 EnemyData，消除硬编码的 subtype→scene 映射。

@export var entries: Array[EnemyData] = []


func find(subtype: String) -> EnemyData:
	for entry in entries:
		if entry.subtype == subtype:
			return entry
	return null