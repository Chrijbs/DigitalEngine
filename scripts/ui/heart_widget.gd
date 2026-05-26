class_name HeartWidget
extends Control

## Reusable heart widget for player lives display.
## Supports full / empty / broken states with replaceable textures and colors.

@export_group("Textures")
@export var full_texture: Texture2D:
	set(value):
		full_texture = value
		if full_rect != null:
			full_rect.texture = value
@export var empty_texture: Texture2D:
	set(value):
		empty_texture = value
		if empty_rect != null:
			empty_rect.texture = value
@export var break_texture: Texture2D:
	set(value):
		break_texture = value
		if break_rect != null:
			break_rect.texture = value

@export_group("Colors")
@export var full_color := Color(1.0, 0.24, 0.15, 1.0):
	set(value):
		full_color = value
		if full_rect != null:
			full_rect.modulate = value
@export var empty_color := Color(0.22, 0.06, 0.08, 0.85):
	set(value):
		empty_color = value
		if empty_rect != null:
			empty_rect.modulate = value

@onready var full_rect: TextureRect = $Full
@onready var empty_rect: TextureRect = $Empty
@onready var break_rect: TextureRect = $Break


func _ready() -> void:
	full_rect.texture = full_texture
	full_rect.modulate = full_color
	empty_rect.texture = empty_texture
	empty_rect.modulate = empty_color
	break_rect.texture = break_texture


func set_full() -> void:
	full_rect.visible = true
	empty_rect.visible = false
	break_rect.visible = false


func set_empty() -> void:
	full_rect.visible = false
	empty_rect.visible = true
	break_rect.visible = false


func set_broken() -> void:
	full_rect.visible = false
	empty_rect.visible = false
	break_rect.visible = true
