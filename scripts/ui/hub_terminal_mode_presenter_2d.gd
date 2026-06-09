class_name HubTerminalModePresenter2D
extends RefCounted

var host: Node


func _init(p_host: Node = null) -> void:
	host = p_host


func refresh() -> void:
	pass


func add_structured_progress() -> void:
	pass


func add_structured_costs() -> void:
	pass


func has_goal_tab() -> bool:
	return false


func shows_resource_inventory() -> bool:
	return false


func shows_next_goal() -> bool:
	return false


func uses_core_summary() -> bool:
	return false


func uses_mission_board_selection() -> bool:
	return false


func mode_title() -> String:
	return ""


func focus_template(fallback: String) -> String:
	return fallback


func focus_text() -> String:
	return ""


func list_title_text(current: String) -> String:
	return host._ui(&"list_title", current)


func list_tab_text(current: String) -> String:
	return host._ui(&"list_tab_text", current)


func item_row_data(_item: Resource) -> Dictionary:
	return {}


func item_text(item: Resource) -> String:
	return host._display_name(item)


func item_disabled(_item: Resource) -> bool:
	return true


func activate_item(_index: int) -> void:
	pass


func selected_item_detail_data(_item: Resource) -> Dictionary:
	return {}


func core_summary_rows() -> Array[Dictionary]:
	return []


func selected_core_detail_data(_state: Dictionary) -> Dictionary:
	return {}


func shop_item_cost(_item: Resource) -> int:
	return 0


func _meta_content():
	if host.catalog != null and host.catalog.has_method("meta_content"):
		return host.catalog.meta_content()
	return null
