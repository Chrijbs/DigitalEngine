extends SceneTree

const WaveData := preload("res://scripts/data/wave_data_2d.gd")
const WaveElement := preload("res://scripts/data/wave_spawn_element_2d.gd")

const CATALOG_PATH := "res://data/content/content_catalog_2d.tres"
const RUN_BALANCE_PATH := "res://data/config/run_balance_default.tres"
const REWARD_PATH := "res://data/config/reward_default.tres"
const PICKUP_SPAWN_PATH := "res://data/config/pickup_spawn_default.tres"
const TIME_SHARD_PATH := "res://data/pickups/time_shard.tres"
const BOOST_GATE_PATH := "res://data/pickups/boost_gate.tres"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_tune_balance_resources()
	var wave_paths := _build_waves()
	_update_catalog(wave_paths)
	print("Rebuilt vertical slice waves: %d" % wave_paths.size())
	quit()


func _tune_balance_resources() -> void:
	var run_balance := _load_resource(RUN_BALANCE_PATH)
	run_balance.start_time_seconds = 150.0
	run_balance.max_time_seconds = 300.0
	run_balance.difficulty_stage_seconds = 110.0
	run_balance.timer_rate_difficulty_max_multiplier = 1.9
	_save_resource(run_balance, RUN_BALANCE_PATH)

	var reward := _load_resource(REWARD_PATH)
	reward.time_shard_bonus_seconds = 4.0
	reward.time_shard_bonus_reduction_per_difficulty = 0.18
	reward.time_shard_min_bonus_seconds = 2.0
	reward.boost_gate_bonus_seconds = 1.2
	_save_resource(reward, REWARD_PATH)

	var pickup_spawn := _load_resource(PICKUP_SPAWN_PATH)
	pickup_spawn.time_shard_initial_timer = 3.0
	pickup_spawn.time_shard_interval = Vector2(7.2, 9.6)
	pickup_spawn.time_shard_pattern_amount = 3
	pickup_spawn.time_shard_pattern_spacing = Vector2(54.0, 40.0)
	pickup_spawn.time_shard_early_duration_seconds = 120.0
	pickup_spawn.time_shard_early_initial_timer = 8.0
	pickup_spawn.time_shard_early_interval = Vector2(9.0, 12.0)
	pickup_spawn.time_shard_early_pattern_amount = 3
	pickup_spawn.coin_interval = Vector2(4.4, 6.6)
	pickup_spawn.coin_pattern_amount = 10
	_save_resource(pickup_spawn, PICKUP_SPAWN_PATH)

	var time_shard := _load_resource(TIME_SHARD_PATH)
	time_shard.time_bonus = 4.0
	_save_resource(time_shard, TIME_SHARD_PATH)

	var boost_gate := _load_resource(BOOST_GATE_PATH)
	boost_gate.time_bonus = 1.2
	_save_resource(boost_gate, BOOST_GATE_PATH)


func _build_waves() -> Array[String]:
	var definitions := [
		{
			"path": "res://data/waves/wave_00_safe_boost.tres",
			"id": &"safe_coin_line",
			"name": "安全金币线",
			"min": 0.0,
			"weight": 2.6,
			"family": &"intro_coin",
			"tags": [&"coin_reward", &"safe_release"],
			"notes": "开局安全金币阵型，边缘少量敌人用于建立横向阅读。",
			"elements": [_s(&"grunt", 0, 0.0, 70.0), _s(&"grunt", 5, 0.24, 170.0)],
			"coins": [_s(&"coin", 2, 0.05, 80.0), _s(&"coin", 2, 0.16, 132.0), _s(&"coin", 3, 0.27, 184.0), _s(&"coin", 3, 0.38, 236.0)],
		},
		{
			"path": "res://data/waves/wave_01_slow_shard.tres",
			"id": &"boost_gate_straight",
			"name": "加速门直线",
			"min": 18.0,
			"weight": 2.35,
			"family": &"boost_sequence",
			"tags": [&"accelerate_reward", &"safe_release"],
			"notes": "加速门后接金币线，让穿门收益明确。",
			"elements": [_s(&"grunt", 1, 0.0, 80.0), _s(&"grunt", 4, 0.22, 185.0)],
			"coins": [_s(&"coin", 3, 0.28, 170.0), _s(&"coin", 3, 0.38, 225.0), _s(&"coin", 3, 0.48, 280.0)],
			"gates": [_s(&"boost_gate", 3, 0.08, 105.0)],
		},
		{
			"path": "res://data/waves/wave_02_graze_ladder.tres",
			"id": &"slow_shard_gate",
			"name": "减速碎片门",
			"min": 125.0,
			"weight": 2.05,
			"family": &"slow_shard",
			"tags": [&"slow_precision", &"time_supply"],
			"notes": "2 分钟后开始出现的碎片窄门，要求减速吸收。",
			"elements": [_s(&"blocker", 0, 0.0, 85.0), _s(&"grunt", 2, 0.18, 155.0), _s(&"blocker", 5, 0.34, 235.0)],
			"shards": [_s(&"time_shard", 3, 0.12, 120.0), _s(&"time_shard", 3, 0.28, 195.0), _s(&"time_shard", 2, 0.44, 270.0)],
		},
		{
			"path": "res://data/waves/wave_03_burst_wall.tres",
			"id": &"graze_ladder",
			"name": "擦边阶梯",
			"min": 75.0,
			"weight": 1.9,
			"family": &"graze",
			"tags": [&"graze_gate", &"energy"],
			"notes": "错位敌人形成贴边台阶，提供稳定擦边练习。",
			"elements": [_s(&"sine", 1, 0.0, 80.0), _s(&"sine", 3, 0.22, 155.0), _s(&"sine", 5, 0.44, 230.0), _s(&"grunt", 2, 0.66, 320.0)],
			"coins": [_s(&"coin", 4, 0.34, 205.0), _s(&"coin", 4, 0.46, 255.0)],
		},
		{
			"path": "res://data/waves/wave_04_coin_greed.tres",
			"id": &"coin_bait",
			"name": "金币诱饵",
			"min": 120.0,
			"weight": 1.75,
			"family": &"coin_risk",
			"tags": [&"coin_reward", &"danger_reward"],
			"notes": "金币在危险侧，安全中线收益较低。",
			"elements": [_s(&"rusher", 1, 0.12, 130.0), _s(&"rusher", 4, 0.32, 245.0), _s(&"grunt", 3, 0.52, 340.0)],
			"coins": [_s(&"coin", 0, 0.0, 80.0), _s(&"coin", 0, 0.12, 132.0), _s(&"coin", 1, 0.24, 184.0), _s(&"coin", 5, 0.36, 236.0), _s(&"coin", 5, 0.48, 288.0)],
		},
		{
			"path": "res://data/waves/wave_05_special_mix.tres",
			"id": &"resource_mix",
			"name": "资源取舍",
			"min": 160.0,
			"weight": 1.6,
			"family": &"resource_mix",
			"tags": [&"coin_reward", &"time_supply", &"danger_reward"],
			"notes": "金币和时间碎片同时出现，迫使玩家按当前资源状态取舍。",
			"elements": [_s(&"mirror_grunt", 2, 0.0, 105.0), _s(&"blocker", 3, 0.24, 205.0), _s(&"rusher", 1, 0.48, 325.0)],
			"coins": [_s(&"coin", 0, 0.08, 120.0), _s(&"coin", 0, 0.2, 172.0), _s(&"coin", 1, 0.32, 224.0)],
			"shards": [_s(&"time_shard", 4, 0.16, 145.0), _s(&"time_shard", 5, 0.32, 215.0)],
		},
		{
			"path": "res://data/waves/wave_06_burst_wall.tres",
			"id": &"burst_wall",
			"name": "Burst 清墙",
			"min": 210.0,
			"weight": 1.45,
			"family": &"burst",
			"tags": [&"burst_setup", &"pressure_spike"],
			"notes": "多目标墙体给 Burst 明确价值；保留可穿通道，避免硬杀。",
			"elements": [_s(&"grunt", 0, 0.0, 90.0), _s(&"grunt", 1, 0.04, 118.0), _s(&"blocker", 3, 0.08, 146.0), _s(&"grunt", 4, 0.12, 174.0), _s(&"grunt", 5, 0.16, 202.0)],
			"shards": [_s(&"time_shard", 2, 0.42, 285.0), _s(&"time_shard", 2, 0.56, 340.0)],
		},
		{
			"path": "res://data/waves/wave_07_snap_compression.tres",
			"id": &"snap_compression",
			"name": "Snap 压缩",
			"min": 270.0,
			"weight": 1.35,
			"family": &"snap",
			"tags": [&"snap_setup", &"pressure_spike"],
			"notes": "短时间压缩两个敌人节奏，给 Snap 救场场景。",
			"elements": [_s(&"sine", 1, 0.0, 90.0), _s(&"rusher", 4, 0.12, 145.0), _s(&"sine", 2, 0.24, 205.0), _s(&"unstable", 5, 0.38, 275.0)],
			"coins": [_s(&"coin", 3, 0.48, 320.0), _s(&"coin", 3, 0.58, 368.0)],
		},
		{
			"path": "res://data/waves/wave_08_deathwall_resupply.tres",
			"id": &"deathwall_resupply",
			"name": "死亡墙补给",
			"min": 330.0,
			"weight": 1.35,
			"family": &"resupply",
			"tags": [&"time_supply", &"slow_precision"],
			"notes": "中后期稳定给时间碎片补给，避免只靠倒计时压死玩家。",
			"elements": [_s(&"blocker", 1, 0.0, 100.0), _s(&"mirror_grunt", 4, 0.24, 230.0), _s(&"rusher", 2, 0.52, 350.0)],
			"shards": [_s(&"time_shard", 3, 0.08, 125.0), _s(&"time_shard", 4, 0.28, 220.0), _s(&"time_shard", 4, 0.48, 315.0)],
		},
		{
			"path": "res://data/waves/wave_09_boost_chain.tres",
			"id": &"boost_gate_chain",
			"name": "加速门连段",
			"min": 420.0,
			"weight": 1.25,
			"family": &"boost_chain",
			"tags": [&"accelerate_reward", &"danger_reward"],
			"notes": "多段加速门形成高速连段，展示高光穿越。",
			"elements": [_s(&"rusher", 0, 0.08, 125.0), _s(&"blocker", 5, 0.28, 230.0), _s(&"unstable", 2, 0.58, 390.0)],
			"coins": [_s(&"coin", 2, 0.44, 305.0), _s(&"coin", 3, 0.56, 360.0)],
			"gates": [_s(&"boost_gate", 2, 0.0, 90.0), _s(&"boost_gate", 3, 0.24, 210.0), _s(&"boost_gate", 2, 0.48, 330.0)],
		},
		{
			"path": "res://data/waves/wave_10_coin_rain_greed.tres",
			"id": &"coin_rain_greed",
			"name": "贪婪金币雨",
			"min": 500.0,
			"weight": 1.15,
			"family": &"coin_risk",
			"tags": [&"coin_reward", &"pressure_spike"],
			"notes": "大量金币和突进敌人交错，奖励胆大的资源追逐。",
			"elements": [_s(&"rusher", 1, 0.1, 120.0), _s(&"rusher", 4, 0.28, 215.0), _s(&"back_tracker", 3, 0.5, 330.0)],
			"coins": [_s(&"coin", 0, 0.0, 80.0), _s(&"coin", 1, 0.08, 124.0), _s(&"coin", 2, 0.16, 168.0), _s(&"coin", 3, 0.24, 212.0), _s(&"coin", 4, 0.32, 256.0), _s(&"coin", 5, 0.4, 300.0), _s(&"coin", 4, 0.48, 344.0)],
		},
		{
			"path": "res://data/waves/wave_11_final_mix.tres",
			"id": &"final_mix",
			"name": "高压混合",
			"min": 560.0,
			"weight": 1.05,
			"family": &"finale",
			"tags": [&"accelerate_reward", &"time_supply", &"pressure_spike"],
			"notes": "10 分钟附近的展示波：加速门、碎片、金币和特殊敌人同时出现。",
			"elements": [_s(&"gravity_hole", 3, 0.0, 150.0), _s(&"meteor", 1, 0.24, 260.0), _s(&"back_tracker", 4, 0.46, 360.0), _s(&"unstable", 2, 0.68, 460.0)],
			"coins": [_s(&"coin", 1, 0.18, 210.0), _s(&"coin", 5, 0.38, 330.0)],
			"shards": [_s(&"time_shard", 2, 0.28, 260.0), _s(&"time_shard", 3, 0.52, 390.0)],
			"gates": [_s(&"boost_gate", 2, 0.12, 180.0)],
		},
	]

	var wave_paths: Array[String] = []
	for definition in definitions:
		var wave := WaveData.new()
		wave.id = definition["id"]
		wave.display_name = definition["name"]
		wave.min_time = float(definition["min"])
		wave.weight = float(definition["weight"])
		wave.pattern_family = definition["family"]
		wave.intent_tags = _string_name_array(definition.get("tags", []))
		wave.review_notes = definition["notes"]
		wave.elements = _elements(definition.get("elements", []))
		wave.coin_formation_elements = _elements(definition.get("coins", []))
		wave.time_shard_formation_elements = _elements(definition.get("shards", []))
		wave.boost_gate_formation_elements = _elements(definition.get("gates", []))
		var path := String(definition["path"])
		_save_resource(wave, path)
		wave_paths.append(path)
	return wave_paths


func _update_catalog(wave_paths: Array[String]) -> void:
	var catalog := _load_resource(CATALOG_PATH)
	var waves: Array[Resource] = []
	for path in wave_paths:
		var wave := load(path) as Resource
		if wave == null:
			push_error("Cannot load wave after save: %s" % path)
			quit(1)
			return
		waves.append(wave)
	catalog.waves = waves
	_save_resource(catalog, CATALOG_PATH)


func _s(entity_id: StringName, lane: int, delay := 0.0, x_offset := 32.0, y_offset := 0.0, tags: Array[StringName] = []) -> Dictionary:
	return {
		"entity_id": entity_id,
		"lane": lane,
		"delay": delay,
		"x_offset": x_offset,
		"y_offset": y_offset,
		"tags": tags,
	}


func _elements(specs: Array) -> Array[Resource]:
	var result: Array[Resource] = []
	for spec in specs:
		var element := WaveElement.new()
		element.entity_id = StringName(spec.get("entity_id", &"grunt"))
		element.lane = int(spec.get("lane", 0))
		element.delay = float(spec.get("delay", 0.0))
		element.x_offset = float(spec.get("x_offset", 32.0))
		element.y_offset = float(spec.get("y_offset", 0.0))
		element.tags = _string_name_array(spec.get("tags", []))
		result.append(element)
	return result


func _string_name_array(values: Array) -> Array[StringName]:
	var result: Array[StringName] = []
	for value in values:
		result.append(StringName(value))
	return result


func _load_resource(path: String) -> Resource:
	var resource := load(path) as Resource
	if resource == null:
		push_error("Cannot load resource: %s" % path)
		quit(1)
	return resource


func _save_resource(resource: Resource, path: String) -> void:
	var error := ResourceSaver.save(resource, path)
	if error != OK:
		push_error("Cannot save %s: %s" % [path, error])
		quit(1)
