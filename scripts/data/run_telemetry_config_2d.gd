class_name RunTelemetryConfig2D
extends Resource

@export_group("Capture")
@export var enabled := true
@export var debug_builds_only := true
@export var record_headless_runs := false
@export var record_god_mode_runs := false
@export_range(0.0, 120.0, 0.5) var min_survival_seconds := 3.0

@export_group("Storage")
@export var output_dir := "user://debug_run_history"
@export var file_template := "slot_%d_runs.jsonl"
@export_range(1, 99, 1) var schema_version := 1
@export var print_saved_path := true

@export_group("Payload")
@export var include_run_stats := true
@export var include_spawn_counts := true
@export var include_loadout := true
@export var include_progression_snapshot := true
@export var include_engine_snapshot := true
