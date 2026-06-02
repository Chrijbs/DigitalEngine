class_name PreparationEntryRouter2D
extends RefCounted

const ENTRY_DEFAULT := ""
const ENTRY_SHOP_SHIPS := "shop_ships"
const ENTRY_SHOP_TREES := "shop_trees"
const ENTRY_SHOP_PERMANENT := "shop_permanent"
const ENTRY_HUB := "hub"

static var _next_entry := ENTRY_DEFAULT


static func set_next_entry(entry: String) -> void:
	_next_entry = entry


static func consume_next_entry() -> String:
	var result := _next_entry
	_next_entry = ENTRY_DEFAULT
	return result
