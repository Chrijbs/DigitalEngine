extends Node
class_name ProgressionState

signal changed

const SAVE_PATH := "user://progression.cfg"
const RunModifiersScript := preload("res://scripts/meta/run_modifiers.gd")

var currency := 0
var best_score := 0
var selected_player_variant_id := "standard"
var equipped_module_ids: PackedStringArray = []
var owned_player_variant_ids: PackedStringArray = ["standard"]
var unlocked_module_ids: PackedStringArray = []
var unlocked_skill_node_ids: PackedStringArray = []

var player_variants: Array[Resource] = []
var modules: Array[Resource] = []
var skill_nodes: Array[Resource] = []
var run_buffs: Array[Resource] = []

func _ready() -> void:
	reload_catalogs()
	load_state()
	_apply_default_unlocks()
	save_state()

func reload_catalogs() -> void:
	player_variants = _load_player_variants()
	modules = _load_modules()
	skill_nodes = _load_skill_nodes()
	run_buffs = _load_run_buffs()

func load_state() -> void:
	var config := ConfigFile.new()
	var err := config.load(SAVE_PATH)
	if err != OK:
		return

	currency = int(config.get_value("progression", "currency", currency))
	best_score = int(config.get_value("progression", "best_score", best_score))
	selected_player_variant_id = String(config.get_value("progression", "selected_player_variant_id", selected_player_variant_id))
	equipped_module_ids = _to_packed_string_array(config.get_value("progression", "equipped_module_ids", equipped_module_ids))
	owned_player_variant_ids = _to_packed_string_array(config.get_value("progression", "owned_player_variant_ids", owned_player_variant_ids))
	unlocked_module_ids = _to_packed_string_array(config.get_value("progression", "unlocked_module_ids", unlocked_module_ids))
	unlocked_skill_node_ids = _to_packed_string_array(config.get_value("progression", "unlocked_skill_node_ids", unlocked_skill_node_ids))

func save_state() -> void:
	var config := ConfigFile.new()
	config.set_value("progression", "currency", currency)
	config.set_value("progression", "best_score", best_score)
	config.set_value("progression", "selected_player_variant_id", selected_player_variant_id)
	config.set_value("progression", "equipped_module_ids", equipped_module_ids)
	config.set_value("progression", "owned_player_variant_ids", owned_player_variant_ids)
	config.set_value("progression", "unlocked_module_ids", unlocked_module_ids)
	config.set_value("progression", "unlocked_skill_node_ids", unlocked_skill_node_ids)
	config.save(SAVE_PATH)
	changed.emit()

func reset_state() -> void:
	currency = 0
	best_score = 0
	selected_player_variant_id = "standard"
	equipped_module_ids = PackedStringArray()
	owned_player_variant_ids = PackedStringArray(["standard"])
	unlocked_module_ids = PackedStringArray()
	unlocked_skill_node_ids = PackedStringArray()
	_apply_default_unlocks()
	save_state()

func record_run(score: int, collected_currency: int = 0) -> int:
	var earned := maxi(0, collected_currency)
	currency += earned
	if score > best_score:
		best_score = score
	save_state()
	return earned

func add_currency(amount: int) -> void:
	currency += maxi(0, amount)
	save_state()

func get_selected_player_variant() -> Resource:
	var selected: Resource = get_player_variant(selected_player_variant_id)
	if selected != null:
		return selected
	return get_player_variant("standard")

func get_player_variant(id: String) -> Resource:
	for variant in player_variants:
		if String(variant.get("id")) == id:
			return variant
	return null

func get_module(id: String) -> Resource:
	for module in modules:
		if String(module.get("id")) == id:
			return module
	return null

func get_skill_node(id: String) -> Resource:
	for skill_node in skill_nodes:
		if String(skill_node.get("id")) == id:
			return skill_node
	return null

func get_run_buff_by_id(id: String) -> Resource:
	for buff in run_buffs:
		if String(buff.get("id")) == id:
			return buff
	return null

func get_run_buffs_pool() -> Array[Resource]:
	return run_buffs.duplicate()

func get_equipped_modules() -> Array[Resource]:
	var result: Array[Resource] = []
	for module_id in equipped_module_ids:
		var module := get_module(module_id)
		if module != null:
			result.append(module)
	return result

func get_unlocked_modules() -> Array[Resource]:
	var result: Array[Resource] = []
	for module_id in unlocked_module_ids:
		var module := get_module(module_id)
		if module != null:
			result.append(module)
	return result

func get_unlocked_skill_nodes() -> Array[Resource]:
	var result: Array[Resource] = []
	for skill_id in unlocked_skill_node_ids:
		var skill_node := get_skill_node(skill_id)
		if skill_node != null:
			result.append(skill_node)
	return result

func get_run_modifiers() -> RefCounted:
	var modifiers: RefCounted = RunModifiersScript.new()
	modifiers.apply_player_variant(get_selected_player_variant())
	for module in get_unlocked_modules():
		modifiers.apply_module(module)
	for skill_node in get_unlocked_skill_nodes():
		modifiers.apply_skill(skill_node)
	return modifiers

func owns_player_variant(id: String) -> bool:
	return owned_player_variant_ids.has(id)

func has_module(id: String) -> bool:
	return unlocked_module_ids.has(id)

func has_skill_node(id: String) -> bool:
	return unlocked_skill_node_ids.has(id)

func buy_player_variant(id: String) -> bool:
	var variant: Resource = get_player_variant(id)
	if variant == null or owns_player_variant(id):
		return false
	var cost := int(variant.get("cost"))
	if currency < cost:
		return false
	currency -= cost
	owned_player_variant_ids.append(id)
	save_state()
	return true

func select_player_variant(id: String) -> bool:
	if not owns_player_variant(id):
		return false
	if get_player_variant(id) == null:
		return false
	selected_player_variant_id = id
	save_state()
	return true

func buy_module(id: String) -> bool:
	var module: Resource = get_module(id)
	if module == null or has_module(id):
		return false

	var prereq := String(module.get("prerequisite_id"))
	if not prereq.is_empty() and not has_module(prereq):
		return false

	var cost := int(module.get("cost"))
	if currency < cost:
		return false
	currency -= cost
	unlocked_module_ids.append(id)
	save_state()
	return true

func equip_module(id: String) -> bool:
	return has_module(id) and get_module(id) != null

func clear_module() -> void:
	pass

func buy_skill_node(id: String) -> bool:
	var skill_node: Resource = get_skill_node(id)
	if skill_node == null or has_skill_node(id):
		return false
	if not bool(skill_node.call("can_unlock", unlocked_skill_node_ids)):
		return false
	var cost := int(skill_node.get("cost"))
	if currency < cost:
		return false
	currency -= cost
	unlocked_skill_node_ids.append(id)
	save_state()
	return true

func _apply_default_unlocks() -> void:
	for variant in player_variants:
		var variant_id := String(variant.get("id"))
		if bool(variant.get("unlocked_by_default")) and not owned_player_variant_ids.has(variant_id):
			owned_player_variant_ids.append(variant_id)
	for module in modules:
		var module_id := String(module.get("id"))
		if bool(module.get("unlocked_by_default")) and not unlocked_module_ids.has(module_id):
			unlocked_module_ids.append(module_id)
	if get_player_variant(selected_player_variant_id) == null:
		selected_player_variant_id = "standard"

func _load_player_variants() -> Array[Resource]:
	const PATHS := [
		"res://data/player_variants/standard.tres",
		"res://data/player_variants/light.tres",
		"res://data/player_variants/heavy.tres",
	]
	var result: Array[Resource] = []
	for path in PATHS:
		var resource := load(path)
		if resource != null and resource.get("id") != null:
			result.append(resource)
	result.sort_custom(func(a: Resource, b: Resource) -> bool: return int(a.get("cost")) < int(b.get("cost")))
	return result

func _load_modules() -> Array[Resource]:
	const PATHS := [
		"res://data/modules/time_reserve_1.tres",
		"res://data/modules/time_reserve_2.tres",
		"res://data/modules/time_reserve_3.tres",
		"res://data/modules/coin_boost_1.tres",
		"res://data/modules/coin_boost_2.tres",
		"res://data/modules/coin_boost_3.tres",
		"res://data/modules/fever_up_1.tres",
		"res://data/modules/fever_up_2.tres",
		"res://data/modules/shard_recycle_1.tres",
		"res://data/modules/magnet_field_1.tres",
		"res://data/modules/magnet_field_2.tres",
		"res://data/modules/magnet_field_3.tres",
		"res://data/modules/graze_master_1.tres",
		"res://data/modules/graze_master_2.tres",
		"res://data/modules/fast_mastery_1.tres",
	]
	var result: Array[Resource] = []
	for path in PATHS:
		var resource := load(path)
		if resource != null and resource.get("id") != null:
			result.append(resource)
	result.sort_custom(func(a: Resource, b: Resource) -> bool: return int(a.get("cost")) < int(b.get("cost")))
	return result

func _load_run_buffs() -> Array[Resource]:
	const PATHS := [
		"res://data/run_buffs/heart_restore.tres",
		"res://data/run_buffs/max_hp_up.tres",
		"res://data/run_buffs/magnet.tres",
		"res://data/run_buffs/shard_boost.tres",
		"res://data/run_buffs/speed_up.tres",
		"res://data/run_buffs/graze_boost.tres",
		"res://data/run_buffs/coin_value.tres",
		"res://data/run_buffs/shield.tres",
		"res://data/run_buffs/slow_resist.tres",
		"res://data/run_buffs/fever_extend.tres",
	]
	var result: Array[Resource] = []
	for path in PATHS:
		var resource := load(path)
		if resource != null and resource.get("id") != null:
			result.append(resource)
	return result

func _load_skill_nodes() -> Array[Resource]:
	const PATHS := [
		"res://data/skill_nodes/echo_01.tres",
		"res://data/skill_nodes/echo_02.tres",
		"res://data/skill_nodes/kinetic_01.tres",
		"res://data/skill_nodes/kinetic_02.tres",
		"res://data/skill_nodes/phase_01.tres",
		"res://data/skill_nodes/phase_02.tres",
	]
	var result: Array[Resource] = []
	for path in PATHS:
		var resource := load(path)
		if resource != null and resource.get("id") != null:
			result.append(resource)
	result.sort_custom(func(a: Resource, b: Resource) -> bool: return Vector2(a.get("map_position")).x < Vector2(b.get("map_position")).x)
	return result

func _to_packed_string_array(value: Variant) -> PackedStringArray:
	var result := PackedStringArray()
	if value is PackedStringArray:
		return value as PackedStringArray
	if value is Array:
		for entry in value:
			result.append(String(entry))
	return result
