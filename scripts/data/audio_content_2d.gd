class_name AudioContent2D
extends RefCounted

var audio: Resource


func configure(source: Resource) -> void:
	audio = source.get(&"audio") if source != null else null
