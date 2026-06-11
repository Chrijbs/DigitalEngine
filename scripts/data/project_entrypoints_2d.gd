class_name ProjectEntrypoints2D
extends Resource

@export_multiline var notes := ""

@export_group("Scene Entrypoints")
@export var title_screen_scene: PackedScene
@export var save_slot_scene: PackedScene
@export var preparation_scene: PackedScene
@export var base_hub_scene: PackedScene
@export var gameplay_scene: PackedScene
@export var settings_scene: PackedScene
@export var hud_scene: PackedScene
@export var pause_screen_scene: PackedScene
@export var run_summary_scene: PackedScene
@export var upgrade_choice_scene: PackedScene
@export var tutorial_overlay_scene: PackedScene
@export var cheat_panel_scene: PackedScene
@export var hub_terminal_scenes: Array[PackedScene] = []
@export var visual_effect_scenes: Array[PackedScene] = []

@export_group("Primary Data Entrypoints")
@export var game_config: Resource
@export var content_catalog: Resource
@export var route_map: Resource
@export var route_maps: Array[Resource] = []
@export var mission_config: Resource
@export var meta_hub_config: Resource
@export var base_hub_config: Resource
@export var meta_progression_config: Resource

@export_group("Run Tuning")
@export var run_balance_config: Resource
@export var player_tuning_config: Resource
@export var time_mode_config: Resource
@export var reward_config: Resource
@export var spawn_tuning_config: Resource
@export var spawn_telegraph_config: Resource
@export var pickup_spawn_config: Resource
@export var death_wall_config: Resource
@export var fever_rewind_config: Resource
@export var run_telemetry_config: Resource

@export_group("Visual And Audio")
@export var feedback_visual_config: Resource
@export var world_background_default: Resource
@export var route_backgrounds: Array[Resource] = []
@export var audio_catalog: Resource
@export var active_asset_manifest: Resource
@export var ui_theme: Theme
@export var ui_style_resources: Array[Resource] = []
@export var ui_text_resources: Array[Resource] = []

@export_group("Theme Swap Entrypoints")
@export var player_visual_configs: Array[Resource] = []
@export var player_variant_resources: Array[Resource] = []
@export var enemy_entity_resources: Array[Resource] = []
@export var pickup_entity_resources: Array[Resource] = []
@export var material_resources: Array[Resource] = []
@export var hub_station_visual_resources: Array[Resource] = []
@export var hub_facility_resources: Array[Resource] = []
@export var hub_visual_resources: Array[Resource] = []
@export var feedback_material_resources: Array[Resource] = []
@export var shader_resources: Array[Resource] = []

@export_group("Route Content")
@export var route_segments: Array[Resource] = []
@export var segment_loot_tables: Array[Resource] = []
@export var segment_pickup_tables: Array[Resource] = []
@export var wave_resources: Array[Resource] = []

@export_group("Meta Progression Content")
@export var base_hub_map_config: Resource
@export var base_hub_player_config: Resource
@export var base_hub_camera_config: Resource
@export var base_hub_navigation_config: Resource
@export var base_hub_status_ui_config: Resource
@export var base_hub_terminal_layout_config: Resource
@export var base_hub_visual_pack: Resource
@export var base_hub_feedback_config: Resource
@export var base_hub_map_assets: Array[Resource] = []
@export var base_hub_stations: Array[Resource] = []
@export var meta_facilities: Array[Resource] = []
@export var stage_goals: Array[Resource] = []
@export var challenge_goals: Array[Resource] = []
@export var unlock_conditions: Array[Resource] = []

@export_group("Inactive Or Future Content")
@export var boss_stage_configs: Array[Resource] = []
