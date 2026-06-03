class_name ActiveAssetManifest2D
extends Resource

@export_group("Canonical Runtime Assets")
@export var background_assets: PackedStringArray = []
@export var entity_assets: PackedStringArray = []
@export var effect_assets: PackedStringArray = []
@export var audio_assets: PackedStringArray = []
@export var ui_assets: PackedStringArray = []

@export_group("Source And Vendor Roots")
@export var vendor_roots: PackedStringArray = []
@export var source_roots: PackedStringArray = []

