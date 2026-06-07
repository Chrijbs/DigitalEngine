extends SceneTree

const SCENE_PATHS := [
	"res://scenes/ui/hub_hangar_screen_2d.tscn",
	"res://scenes/ui/hub_skill_terminal_screen_2d.tscn",
	"res://scenes/ui/hub_workshop_screen_2d.tscn",
	"res://scenes/ui/hub_mission_board_screen_2d.tscn",
]


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var catalog := load("res://data/content/content_catalog_2d.tres")
	var progression := ProgressionRepository2D.new()
	root.add_child(progression)
	progression.configure(catalog)
	progression.currency = 99999
	progression.pilot_xp = 9999
	var failed := false
	for path in SCENE_PATHS:
		var valid: bool = await _validate_screen(path, progression, catalog)
		if not valid:
			failed = true
	progression.queue_free()
	if failed:
		quit(1)
		return
	print("Hub terminal tab validation passed.")
	quit(0)


func _validate_screen(path: String, progression: ProgressionRepository2D, catalog: Resource) -> bool:
	var packed := load(path) as PackedScene
	if packed == null:
		push_error("Missing terminal scene: %s" % path)
		return false
	var screen := packed.instantiate() as Control
	if screen == null:
		push_error("Terminal root must be Control: %s" % path)
		return false
	root.add_child(screen)
	var ok := true
	ok = _require_node(screen, "Panel/SplitOverlay/ListPanel/Margin/VBox/TabBar/ListTabButton", path) and ok
	ok = _require_node(screen, "Panel/SplitOverlay/ListPanel/Margin/VBox/TabBar/FacilityTabButton", path) and ok
	ok = _require_node(screen, "Panel/SplitOverlay/ListPanel/Margin/VBox/ListPage/Scroll/List", path) and ok
	ok = _require_node(screen, "Panel/SplitOverlay/ListPanel/Margin/VBox/FacilityUpgradePage/Margin/VBox/FacilityActionButton", path) and ok
	var is_mission_board := path.ends_with("hub_mission_board_screen_2d.tscn")
	if is_mission_board:
		ok = _require_node(screen, "Panel/SplitOverlay/ListPanel/Margin/VBox/TabBar/GoalTabButton", path) and ok
		ok = _require_node(screen, "Panel/SplitOverlay/ListPanel/Margin/VBox/GoalPage/Scroll/GoalList", path) and ok
	if screen.get_node_or_null("Panel/SplitOverlay/RightScroll/RightStack/ActionRow/FacilityButton") != null:
		push_error("Old right-side FacilityButton still exists: %s" % path)
		ok = false
	if ok and screen.has_method("bind"):
		screen.bind(progression, catalog)
	if ok and screen.has_method("set_terminal_active"):
		screen.set_terminal_active(true)
	await process_frame
	var list_page := screen.get_node_or_null("Panel/SplitOverlay/ListPanel/Margin/VBox/ListPage") as Control
	var goal_page := screen.get_node_or_null("Panel/SplitOverlay/ListPanel/Margin/VBox/GoalPage") as Control
	var facility_page := screen.get_node_or_null("Panel/SplitOverlay/ListPanel/Margin/VBox/FacilityUpgradePage") as Control
	if list_page == null or not list_page.visible:
		push_error("List tab is not the default visible page: %s" % path)
		ok = false
	if facility_page == null or facility_page.visible:
		push_error("Facility page should start hidden: %s" % path)
		ok = false
	if is_mission_board and (goal_page == null or goal_page.visible):
		push_error("Mission board goal page should start hidden: %s" % path)
		ok = false
	if is_mission_board and ok and screen.has_method("_set_left_tab"):
		screen.call("_set_left_tab", "goals")
		await process_frame
		if goal_page == null or not goal_page.visible:
			push_error("Mission board goal page did not become visible: %s" % path)
			ok = false
		if list_page == null or list_page.visible:
			push_error("List page did not hide when goal page opened: %s" % path)
			ok = false
	if ok and screen.has_method("_set_left_tab"):
		screen.call("_set_left_tab", "facility")
	await process_frame
	if facility_page == null or not facility_page.visible:
		push_error("Facility page did not become visible: %s" % path)
		ok = false
	if list_page == null or list_page.visible:
		push_error("List page did not hide when facility page opened: %s" % path)
		ok = false
	screen.queue_free()
	return ok


func _require_node(root: Node, path: NodePath, scene_path: String) -> bool:
	if root.get_node_or_null(path) != null:
		return true
	push_error("Missing node %s in %s" % [String(path), scene_path])
	return false
