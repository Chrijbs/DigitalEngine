class_name WorldBackgroundLayerConfig2D
extends Resource

@export var id: StringName = &"background"
@export var texture: Texture2D
@export var visible := true
@export var draw_order := 0
@export var scroll_speed := 80.0
@export var world_scale_multiplier := 1.0
@export var scale := Vector2.ONE
@export var vertical_offset := 0.0
@export var tint := Color.WHITE
@export_range(0.0, 1.0, 0.01) var opacity := 1.0
@export var wrap_x := true
@export var fit_height_to_viewport := true
