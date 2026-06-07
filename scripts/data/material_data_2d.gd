class_name MaterialData2D
extends Resource

@export var id: StringName = &""
@export var display_name := ""
@export_multiline var description := ""
@export_enum("material", "blueprint", "area_resource", "intel") var kind := "material"
@export_enum("common", "uncommon", "rare", "epic") var rarity := "common"
@export var icon: Texture2D
@export var tint := Color.WHITE
@export var sort_order := 0
@export var tags: Array[StringName] = []
@export var loot_pack: Resource
