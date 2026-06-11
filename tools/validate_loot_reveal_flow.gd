extends SceneTree

var _validation_failed := false

class MockRouteSegment:
	extends Node
	var segment: Resource

	func get_current_segment() -> Resource:
		return segment


func _init() -> void:
	var catalog := load("res://data/content/content_catalog_2d.tres") as ContentCatalog2D
	_validate_pickup_driven_run_loot(catalog)
	_validate_coin_sprite_shared_with_hub(catalog)
	var progression := ProgressionRepository2D.new()
	progression.configure(catalog)
	progression.reset_to_new_save()

	var summary := {
		"route_loot": {
			"items": [
				_material_item(catalog, &"scrap", 3),
				_material_item(catalog, &"blueprint_fragment", 1),
			],
		},
	}
	progression.record_run(12000, 100, summary)
	_assert(progression.get_resource_amount(&"scrap") == 0, "scrap should wait for collector claim")
	_assert(progression.get_resource_amount(&"blueprint_fragment") == 0, "rare material should wait for collector claim")
	var pending := progression.get_pending_return_loot_state()
	_assert(bool(pending.get("claimable", false)), "pending return should be claimable")
	_assert((pending.get("loot_packs", []) as Array).size() == 2, "pending return should expose two loot pack rows")

	var reveal := progression.claim_return_loot()
	_assert((reveal.get("route_loot", []) as Array).size() == 2, "claim should return reveal items")
	_assert(progression.get_resource_amount(&"scrap") == 3, "scrap should be applied after claim")
	_assert(progression.get_resource_amount(&"blueprint_fragment") == 1, "rare material should be applied after claim")

	var second_reveal := progression.claim_return_loot()
	_assert((second_reveal.get("route_loot", []) as Array).is_empty(), "second claim should not reveal or double apply")
	_assert(progression.get_resource_amount(&"scrap") == 3, "scrap should not double apply")
	_assert(progression.get_resource_amount(&"blueprint_fragment") == 1, "rare material should not double apply")
	_validate_reveal_ui(catalog, reveal.get("route_loot", []))
	_validate_run_summary_without_material_summary(reveal.get("route_loot", []))
	_validate_mission_reward_ground_tokens(catalog)
	_validate_collector_gravity_tokens(catalog)
	_validate_hub_cheat_panel()
	if _validation_failed:
		return
	print("Loot reveal flow validation passed.")
	quit()


func _validate_pickup_driven_run_loot(catalog: ContentCatalog2D) -> void:
	var route := MockRouteSegment.new()
	route.segment = load("res://data/routes/outer_line/segments/segment_outer_0_800m.tres")
	root.add_child(route)
	var run_loot := RunLootSystem2D.new()
	root.add_child(run_loot)
	run_loot.configure(null, {"route_segment": route})
	run_loot.reset()
	run_loot.update_loot(10000.0)
	_assert((run_loot.get_run_loot_summary().get("items", []) as Array).is_empty(), "route loot should not be granted by distance")
	var common_cargo := catalog.find_entity(&"common_cargo")
	_assert(common_cargo != null, "common cargo pickup should be registered in content catalog")
	_assert(bool(common_cargo.get(&"collect_requires_slow")), "common cargo should require slow collection")
	_assert(bool(common_cargo.get(&"use_direct_magnet")), "common cargo should use direct slow magnet")
	var rare_cargo := catalog.find_entity(&"rare_cargo")
	_assert(rare_cargo != null, "rare cargo pickup should be registered in content catalog")
	_assert(bool(rare_cargo.get(&"collect_requires_slow")), "rare cargo should require slow collection")
	_assert(bool(rare_cargo.get(&"use_direct_magnet")), "rare cargo should use direct slow magnet")
	run_loot.collect_pickup(common_cargo)
	var summary: Dictionary = run_loot.get_run_loot_summary()
	_assert(not (summary.get("items", []) as Array).is_empty(), "collecting cargo should create route loot")
	var packs: Array = summary.get("loot_packs", []) if summary.get("loot_packs", []) is Array else []
	_assert(packs.size() == 1 and String((packs[0] as Dictionary).get("id", "")) == "common_cargo", "collected cargo should keep its loot pack identity")
	run_loot.queue_free()
	route.queue_free()


func _validate_coin_sprite_shared_with_hub(catalog: ContentCatalog2D) -> void:
	var coin := catalog.find_entity(&"coin")
	_assert(coin != null, "coin pickup should be registered in content catalog")
	var hub_config := load("res://data/meta/base_hub/config/base_hub_default.tres") as BaseHubConfig2D
	var hub_visual := hub_config.get(&"visual_pack") as Resource
	_assert(hub_visual != null, "hub visual pack should exist")
	var hub_coin_texture := hub_visual.get(&"coin_token_texture") as Texture2D
	_assert(hub_coin_texture != null, "hub coin token texture should exist")
	_assert(coin.get(&"texture") == hub_coin_texture, "gameplay coin should use the same sprite as hub reward coins")
	_assert(String(coin.get(&"visual_shape")) == "sprite", "gameplay coin should render as a sprite")


func _material_item(catalog: ContentCatalog2D, id: StringName, amount: int) -> Dictionary:
	var material := catalog.find_material(id)
	var pack := material.get(&"loot_pack") as Resource
	return {
		"id": id,
		"display_name": String(material.get(&"display_name")),
		"kind": String(material.get(&"kind")),
		"rarity": String(material.get(&"rarity")),
		"sort_order": int(material.get(&"sort_order")),
		"loot_pack": {
			"id": pack.get(&"id"),
			"display_name": String(pack.get(&"display_name")),
			"rarity_rank": int(pack.get(&"rarity_rank")),
			"sort_order": int(pack.get(&"sort_order")),
		},
		"amount": amount,
	}


func _assert(condition: bool, message: String) -> void:
	if condition or _validation_failed:
		return
	_validation_failed = true
	push_error(message)
	quit(1)


func _validate_reveal_ui(catalog: ContentCatalog2D, items: Array) -> void:
	var scene := load("res://scenes/ui/loot_reveal_screen_2d.tscn") as PackedScene
	_assert(scene != null, "loot reveal scene should load")
	var reveal: Control = scene.instantiate() as Control
	_assert(reveal != null and reveal.has_method("open_rewards") and reveal.has_method("advance"), "loot reveal scene root should expose reveal methods")
	root.add_child(reveal)
	reveal.open_return_loot({
		"route_loot": items,
		"settlement_coins": 100,
	}, catalog)
	var list := reveal.get_node_or_null("Dim/Panel/Margin/VBox/List") as VBoxContainer
	_assert(list != null, "loot reveal list node should exist")
	var coin_value := reveal.get_node_or_null("Dim/Panel/Margin/VBox/CoinPanel/Margin/HBox/CoinValue") as Label
	_assert(coin_value != null and coin_value.text == "+00000", "loot reveal coin summary should start at zero")
	_assert(float(reveal.get("coin_count_seconds")) >= 3.0, "loot reveal coin count should run for at least three seconds")
	var advance_button := reveal.get_node_or_null("Dim/Panel/Margin/VBox/AdvanceButton") as Button
	_assert(advance_button != null, "loot reveal advance button should exist")
	advance_button.emit_signal("pressed")
	_assert(list.get_child_count() == 1, "first reveal step should add one row")
	var first_row: Node = list.get_child(0)
	var first_name := first_row.get_node_or_null("Margin/HBox/TextStack/NameLabel") as Label
	_assert(first_name != null and first_name.text == "Scrap", "common material should reveal before rare material")
	advance_button.emit_signal("pressed")
	_assert(list.get_child_count() == 2, "second reveal step should add second row")
	var second_row: Node = list.get_child(1)
	var second_name := second_row.get_node_or_null("Margin/HBox/TextStack/NameLabel") as Label
	_assert(second_name != null and second_name.text == "Blueprint Fragment", "rare material should reveal last")
	advance_button.emit_signal("pressed")
	_assert(not reveal.visible, "final reveal step should close the screen")
	reveal.queue_free()


func _validate_run_summary_without_material_summary(items: Array) -> void:
	var scene := load("res://scenes/ui/run_summary_2d.tscn") as PackedScene
	_assert(scene != null, "run summary scene should load")
	var summary_screen := scene.instantiate()
	_assert(summary_screen != null and summary_screen.has_method("_format_resource_section"), "run summary should expose resource formatter")
	var text: String = summary_screen.call("_format_resource_section", {
		"score": 12000,
		"coins": 100,
		"settlement_coins": 100,
		"wallet": 100,
		"survival_time": 30.0,
		"time_left": 80.0,
		"route_loot": {"items": items},
	})
	_assert(text.find("材料") == -1 and text.find("Scrap") == -1 and text.find("Blueprint") == -1, "run summary should not show material summary")
	_assert(text.strip_edges() == "", "run summary should not show coin or material summary")
	summary_screen.queue_free()


func _validate_mission_reward_ground_tokens(catalog: ContentCatalog2D) -> void:
	var progression := ProgressionRepository2D.new()
	progression.configure(catalog)
	progression.reset_to_new_save()
	progression.record_run(10000, 100, {
		"missions_completed": 1,
		"run_stats": {
			"mission_reward_coins": 75.0,
		},
	})
	var hub_root := Node2D.new()
	root.add_child(hub_root)
	var fx_layer := Node2D.new()
	fx_layer.name = "FXLayer"
	hub_root.add_child(fx_layer)
	var interactables := Node2D.new()
	interactables.name = "Interactables"
	hub_root.add_child(interactables)
	var mission_board := Node2D.new()
	mission_board.name = "MissionBoard"
	interactables.add_child(mission_board)
	var player := Node2D.new()
	player.name = "Player"
	player.global_position = Vector2(80, 20)
	hub_root.add_child(player)
	var feedback := BaseHubWorldFeedback2D.new()
	hub_root.add_child(feedback)
	var config := load("res://data/meta/base_hub/config/base_hub_default.tres") as BaseHubConfig2D
	feedback.configure(hub_root, progression, config, catalog)
	var spawned := feedback.start_pending_mission_reward_feedback(player)
	_assert(spawned, "pending mission reward should spawn hub ground tokens")
	_assert(fx_layer.get_child_count() > 0, "mission reward feedback should use real sprite tokens")
	var token := fx_layer.get_child(0) as Sprite2D
	_assert(token != null, "mission reward token should be a Sprite2D")
	var start_position := token.global_position
	feedback.update_ground_tokens(0.05, player)
	feedback.update_ground_tokens(0.05, player)
	_assert(token.global_position != start_position, "mission reward token should move through gravity simulation")
	hub_root.queue_free()


func _validate_collector_gravity_tokens(catalog: ContentCatalog2D) -> void:
	var progression := ProgressionRepository2D.new()
	progression.configure(catalog)
	progression.reset_to_new_save()
	var hub_root := Node2D.new()
	root.add_child(hub_root)
	var fx_layer := Node2D.new()
	fx_layer.name = "FXLayer"
	hub_root.add_child(fx_layer)
	var interactables := Node2D.new()
	interactables.name = "Interactables"
	hub_root.add_child(interactables)
	var collector := Node2D.new()
	collector.name = "Collector"
	collector.global_position = Vector2(120, 30)
	interactables.add_child(collector)
	var player := Node2D.new()
	player.name = "Player"
	player.global_position = Vector2(20, 20)
	hub_root.add_child(player)
	var feedback := BaseHubWorldFeedback2D.new()
	hub_root.add_child(feedback)
	var config := load("res://data/meta/base_hub/config/base_hub_default.tres") as BaseHubConfig2D
	feedback.configure(hub_root, progression, config, catalog)
	feedback.debug_spawn_collector_tokens(player, &"coin", 1)
	_assert(fx_layer.get_child_count() > 0, "collector debug feedback should spawn sprite tokens")
	var token := fx_layer.get_child(0) as Sprite2D
	_assert(token != null, "collector token should be a Sprite2D")
	var start_position := token.global_position
	feedback.update_ground_tokens(0.05, player)
	feedback.update_ground_tokens(0.05, player)
	_assert(token.global_position != start_position, "collector token should move through gravity before absorption")
	hub_root.queue_free()


func _validate_hub_cheat_panel() -> void:
	var scene := load("res://scenes/ui/hub_cheat_panel_2d.tscn") as PackedScene
	_assert(scene != null, "hub cheat panel scene should load")
	var panel := scene.instantiate()
	_assert(panel != null and panel.has_method("toggle") and panel.has_signal("mission_coins_requested"), "hub cheat panel should expose debug controls")
	root.add_child(panel)
	var mission_button := panel.get_node_or_null("Root/Panel/Margin/VBox/MissionCoinsButton") as Button
	var reveal_button := panel.get_node_or_null("Root/Panel/Margin/VBox/LootRevealButton") as Button
	_assert(mission_button != null and reveal_button != null, "hub cheat panel should keep real button nodes")
	panel.queue_free()
