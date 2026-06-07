class_name InteractionPolicy2D
extends RefCounted


func is_hazard(data: Resource) -> bool:
	return data != null and (data.kind == "hazard" or data.kind == "boss_bullet")


func is_collectible(data: Resource) -> bool:
	return data != null and (data.kind == "coin" or data.kind == "time_shard" or data.kind == "heart" or data.kind == "boost_gate" or data.kind == "cargo")


func is_coin(data: Resource) -> bool:
	return data != null and data.kind == "coin"


func is_boost_gate(data: Resource) -> bool:
	return data != null and data.kind == "boost_gate"


func is_gravity_field(data: Resource) -> bool:
	return data != null and _resource_id(data) == &"gravity_hole"


func is_magnetic_pickup(data: Resource) -> bool:
	return data != null and (data.kind == "coin" or data.collect_requires_slow)


func is_time_shard(data: Resource) -> bool:
	return data != null and data.kind == "time_shard"


func is_health_pickup(data: Resource) -> bool:
	return data != null and data.kind == "heart"


func is_cargo_pickup(data: Resource) -> bool:
	return data != null and data.kind == "cargo"


func is_slow_collect_pickup(data: Resource) -> bool:
	return data != null and data.collect_requires_slow


func _resource_id(data: Resource) -> StringName:
	if data == null:
		return &""
	var value = data.get(&"id")
	if value is StringName:
		return value
	if value is String:
		return StringName(value)
	return &""
