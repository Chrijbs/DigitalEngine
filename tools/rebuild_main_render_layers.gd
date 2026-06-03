extends SceneTree

const MAIN_SCENE_PATH := "res://scenes/main/main_2d.tscn"
const WORLD_PIXEL_LAYER_SCRIPT := preload("res://scripts/systems/world_pixel_layer_2d.gd")
const WORLD_PIXELIZE_SCENE := preload("res://scenes/ui/world_pixelize_effect_2d.tscn")

const WORLD_NODE_NAMES := [
	"VisualCanvas",
	"World",
	"FeedbackSystem",
	"SpawnTelegraphSystem",
]


func _initialize() -> void:
	var packed_root := load(MAIN_SCENE_PATH) as PackedScene
	if packed_root == null:
		push_error("Missing main scene: %s" % MAIN_SCENE_PATH)
		quit(1)
		return
	var root := packed_root.instantiate()
	_rebuild_layers(root)
	var packed_scene := PackedScene.new()
	var pack_error := packed_scene.pack(root)
	if pack_error != OK:
		push_error("Could not pack main scene: %s" % pack_error)
		quit(1)
		return
	var save_error := ResourceSaver.save(packed_scene, MAIN_SCENE_PATH)
	if save_error != OK:
		push_error("Could not save main scene: %s" % save_error)
		quit(1)
		return
	root.free()
	print("Main render layers rebuilt.")
	quit()


func _rebuild_layers(root: Node) -> void:
	var existing := root.get_node_or_null("WorldPixelLayer")
	if existing != null:
		var existing_subviewport := existing.get_node_or_null("SubViewport")
		if existing_subviewport != null:
			for node_name in WORLD_NODE_NAMES:
				var existing_node := existing_subviewport.get_node_or_null(node_name)
				if existing_node == null:
					continue
				_assign_owner_recursive(existing_node, null)
				existing_subviewport.remove_child(existing_node)
				root.add_child(existing_node)
				_assign_owner_recursive(existing_node, root)
		root.remove_child(existing)
		existing.free()
	var world_background := root.get_node_or_null("WorldBackground")
	var insert_index := world_background.get_index() + 1 if world_background != null else 0
	var world_pixel_layer := SubViewportContainer.new()
	world_pixel_layer.name = "WorldPixelLayer"
	world_pixel_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	world_pixel_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world_pixel_layer.stretch = true
	world_pixel_layer.script = WORLD_PIXEL_LAYER_SCRIPT
	root.add_child(world_pixel_layer)
	root.move_child(world_pixel_layer, insert_index)
	world_pixel_layer.owner = root

	var subviewport := SubViewport.new()
	subviewport.name = "SubViewport"
	subviewport.transparent_bg = true
	subviewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	world_pixel_layer.add_child(subviewport)
	subviewport.owner = root

	for node_name in WORLD_NODE_NAMES:
		var node := root.get_node_or_null(node_name)
		if node == null:
			node = subviewport.get_node_or_null(node_name)
		if node == null:
			continue
		if node.get_parent() != subviewport:
			_assign_owner_recursive(node, null)
			node.get_parent().remove_child(node)
			subviewport.add_child(node)
		_assign_owner_recursive(node, root)

	var pixelize_effect := WORLD_PIXELIZE_SCENE.instantiate()
	pixelize_effect.name = "WorldPixelizeEffect"
	subviewport.add_child(pixelize_effect)
	pixelize_effect.owner = root

	var screen_effects := root.get_node_or_null("ScreenEffects")
	if screen_effects != null and "allow_pixelize" in screen_effects:
		screen_effects.allow_pixelize = false


func _assign_owner_recursive(node: Node, owner: Node) -> void:
	node.owner = owner
	if node.scene_file_path != "":
		return
	for child in node.get_children():
		_assign_owner_recursive(child, owner)
