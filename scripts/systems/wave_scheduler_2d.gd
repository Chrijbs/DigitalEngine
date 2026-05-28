class_name WaveScheduler2D
extends RefCounted

var rng := RandomNumberGenerator.new()
var current_family: StringName = &""
var current_wave: StringName = &""


func _init() -> void:
	rng.randomize()


func select_wave(waves: Array, survival_time: float, tutorial_stage: int = -1, fever_active := false):
	var eligible: Array = []
	for wave in waves:
		if wave == null:
			continue
		var wave_tutorial_stage := int(wave.get("tutorial_stage")) if wave.get("tutorial_stage") != null else -1
		if tutorial_stage >= 0 and wave_tutorial_stage != tutorial_stage:
			continue
		var min_time := float(wave.get("min_time")) if wave.get("min_time") != null else 0.0
		if survival_time >= min_time:
			eligible.append(wave)
	if eligible.is_empty() and not waves.is_empty():
		eligible.append(waves[0])
	var filtered: Array = []
	for wave in eligible:
		var wave_id := _wave_id(wave)
		var family := _wave_family(wave)
		if wave_id != current_wave and family != current_family:
			filtered.append(wave)
	if filtered.is_empty():
		filtered = eligible
	if fever_active:
		var hazard_only: Array = []
		for wave in filtered:
			var tags: Array = wave.get("intent_tags") if wave.get("intent_tags") != null else []
			if not tags.has(&"safe_release"):
				hazard_only.append(wave)
		if not hazard_only.is_empty():
			filtered = hazard_only
	var picked: Resource = _pick_weighted(filtered)
	if picked != null:
		current_wave = _wave_id(picked)
		current_family = _wave_family(picked)
	return picked


func _pick_weighted(waves: Array):
	if waves.is_empty():
		return null
	var total := 0.0
	for wave in waves:
		var weight := float(wave.get("weight")) if wave.get("weight") != null else 1.0
		total += maxf(0.0, weight)
	var roll := rng.randf_range(0.0, total)
	var cursor := 0.0
	for wave in waves:
		var weight := float(wave.get("weight")) if wave.get("weight") != null else 1.0
		cursor += maxf(0.0, weight)
		if roll <= cursor:
			return wave
	return waves.back()


func _wave_id(wave: Resource) -> StringName:
	if wave == null:
		return &""
	var id_value = wave.get("id")
	if id_value != null:
		return StringName(id_value)
	var name_value = wave.get("wave_name")
	return StringName(name_value if name_value != null else "")


func _wave_family(wave: Resource) -> StringName:
	if wave == null:
		return &""
	var family_value = wave.get("pattern_family")
	return StringName(family_value if family_value != null else "")
