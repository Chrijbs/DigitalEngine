extends SceneTree

const OUTPUT_DIR := "res://outputs/ui_checks"

const SCENES := [
	{
		"name": "preparation",
		"path": "res://scenes/ui/preparation_screen_2d.tscn",
	},
	{
		"name": "hub_workshop",
		"path": "res://scenes/ui/hub_workshop_screen_2d.tscn",
	},
	{
		"name": "run_summary",
		"path": "res://scenes/ui/run_summary_2d.tscn",
		"summary": true,
	},
]


func _initialize() -> void:
	root.size = Vector2i(1366, 768)
	call_deferred("_capture_all")


func _capture_all() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT_DIR))
	for entry in SCENES:
		await _capture_scene(entry)
	quit()


func _capture_scene(entry: Dictionary) -> void:
	var scene: PackedScene = load(String(entry.get("path", "")))
	if scene == null:
		return
	var instance := scene.instantiate()
	root.add_child(instance)
	if bool(entry.get("summary", false)) and instance.has_method("open"):
		instance.open(_sample_summary())
	await process_frame
	await process_frame
	var image := root.get_texture().get_image()
	image.save_png(ProjectSettings.globalize_path("%s/%s.png" % [OUTPUT_DIR, String(entry.get("name", "ui"))]))
	root.remove_child(instance)
	instance.queue_free()
	await process_frame


func _sample_summary() -> Dictionary:
	return {
		"reason": "player_dead",
		"score": 147230,
		"best_score": 147230,
		"new_best_score": true,
		"coins": 84,
		"settlement_coins": 112,
		"wallet": 1540,
		"survival_time": 142.0,
		"distance_meters": 1260.0,
		"time_left": 0.0,
		"upgrade_level": 4,
		"upgrade_count": 7,
		"best_combo": 9,
		"route_segment": {
			"display_name": "1200m+",
		},
		"route_loot": {
			"items": [
				{"display_name": "Scrap", "amount": 8},
				{"display_name": "Data Core", "amount": 1},
			],
		},
		"meta_gains": {
			"pilot_level": 2,
			"pilot_xp": 42,
			"ship_mastery": 18,
			"skill_tree_mastery": 31,
			"meta_goals_completed": [
				{"display_name": "到达 1200m"},
			],
		},
		"pilot": {
			"level": 2,
		},
		"run_stats": {},
		"upgrades": [
			"慢速压力 / 微帧",
			"时间回收 / 连锁回收",
		],
	}
