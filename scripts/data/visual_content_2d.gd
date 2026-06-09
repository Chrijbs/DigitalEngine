class_name VisualContent2D
extends RefCounted

var asset_manifest: Resource


func configure(source: Resource) -> void:
	asset_manifest = source.get(&"asset_manifest") if source != null else null
