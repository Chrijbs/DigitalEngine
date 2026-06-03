extends SceneTree

const HUD_SCENE_PATH := "res://scenes/ui/hud_2d.tscn"
const HUD_SUBSCENES := [
	{
		"node_path": ^"GameplayRoot",
		"scene_path": "res://scenes/ui/hud_gameplay_overlay_2d.tscn",
	},
	{
		"node_path": ^"PauseScreen",
		"scene_path": "res://scenes/ui/hud_pause_screen_2d.tscn",
	},
	{
		"node_path": ^"GameOverScreen",
		"scene_path": "res://scenes/ui/hud_game_over_screen_2d.tscn",
	},
]


func _initialize() -> void:
	var packed_root := load(HUD_SCENE_PATH) as PackedScene
	if packed_root == null:
		push_error("Missing HUD scene: %s" % HUD_SCENE_PATH)
		quit(1)
		return
	var root := packed_root.instantiate()
	if root == null:
		push_error("Could not instantiate HUD scene.")
		quit(1)
		return
	for spec in HUD_SUBSCENES:
		_extract_subscene(root, spec)
	var packed_scene := PackedScene.new()
	var pack_error := packed_scene.pack(root)
	if pack_error != OK:
		push_error("Could not pack HUD scene: %s" % pack_error)
		quit(1)
		return
	var save_error := ResourceSaver.save(packed_scene, HUD_SCENE_PATH)
	if save_error != OK:
		push_error("Could not save HUD scene: %s" % save_error)
		quit(1)
		return
	root.free()
	print("HUD subscenes split complete.")
	quit()


func _extract_subscene(root: Node, spec: Dictionary) -> void:
	var node_path: NodePath = spec["node_path"]
	var scene_path: String = spec["scene_path"]
	var node := root.get_node_or_null(node_path)
	if node == null:
		push_error("Missing HUD child: %s" % String(node_path))
		quit(1)
		return
	var duplicate := node.duplicate()
	duplicate.name = node.name
	_assign_owner_recursive(duplicate, duplicate)
	var child_scene := PackedScene.new()
	var pack_error := child_scene.pack(duplicate)
	if pack_error != OK:
		push_error("Could not pack HUD child %s: %s" % [String(node_path), pack_error])
		quit(1)
		return
	var save_error := ResourceSaver.save(child_scene, scene_path)
	if save_error != OK:
		push_error("Could not save HUD child %s: %s" % [scene_path, save_error])
		quit(1)
		return
	duplicate.free()
	var parent := node.get_parent()
	var child_index := node.get_index()
	parent.remove_child(node)
	node.free()
	var child_packed := load(scene_path) as PackedScene
	var instance := child_packed.instantiate()
	instance.name = String(node_path)
	parent.add_child(instance)
	parent.move_child(instance, child_index)
	instance.owner = root


func _assign_owner_recursive(node: Node, owner: Node) -> void:
	if node != owner:
		node.owner = owner
	for child in node.get_children():
		_assign_owner_recursive(child, owner)
