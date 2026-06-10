class_name BaseHubStatusUI2D
extends Node

var config: BaseHubConfig2D
var progression: ProgressionRepository2D
var root: Node

var status_bar: Control
var status_coin_label: Label
var status_material_label: Label
var status_best_label: Label
var status_guidance_label: Label
var command_strip: Control
var command_key_label: Label
var command_action_label: Label
var command_description_label: Label


func configure(p_root: Node, p_progression: ProgressionRepository2D, p_config: BaseHubConfig2D) -> void:
	root = p_root
	progression = p_progression
	config = p_config
	status_bar = root.get_node_or_null("UI/Root/TopStatusBar") as Control
	status_coin_label = root.get_node_or_null("UI/Root/TopStatusBar/Margin/HBox/CoinLabel") as Label
	status_material_label = root.get_node_or_null("UI/Root/TopStatusBar/Margin/HBox/MaterialLabel") as Label
	status_best_label = root.get_node_or_null("UI/Root/TopStatusBar/Margin/HBox/BestLabel") as Label
	status_guidance_label = root.get_node_or_null("UI/Root/TopStatusBar/Margin/HBox/GuidanceLabel") as Label
	command_strip = root.get_node_or_null("UI/Root/CommandStrip") as Control
	command_key_label = root.get_node_or_null("UI/Root/CommandStrip/Margin/HBox/KeyLabel") as Label
	command_action_label = root.get_node_or_null("UI/Root/CommandStrip/Margin/HBox/TextStack/ActionLabel") as Label
	command_description_label = root.get_node_or_null("UI/Root/CommandStrip/Margin/HBox/TextStack/DescriptionLabel") as Label


func refresh_status(_active_terminal: Control) -> void:
	var coins := int(progression.currency) if progression != null else 0
	var score := int(progression.best_score) if progression != null else 0
	var material_text := _material_summary_text()
	if status_bar != null:
		status_bar.visible = true
	if status_coin_label != null:
		var coin_format := String(_resource_property(_status_config(), &"status_coin_format", ""))
		status_coin_label.text = coin_format % coins if coin_format != "" else str(coins)
	if status_material_label != null:
		status_material_label.text = material_text if material_text != "" else String(_resource_property(_status_config(), &"status_empty_material_text", ""))
	if status_best_label != null:
		var best_format := String(_resource_property(_status_config(), &"status_best_format", ""))
		status_best_label.text = best_format % score if best_format != "" else str(score)
	if status_guidance_label != null:
		var show_guidance := _onboarding_guidance_pending()
		status_guidance_label.visible = show_guidance
		status_guidance_label.text = String(_resource_property(_status_config(), &"onboarding_status_suffix", "")) if show_guidance else ""


func refresh_prompt(active_terminal: Control, focused: BaseHubInteractable2D) -> void:
	if active_terminal != null:
		_set_command_strip(
			String(_resource_property(_status_config(), &"terminal_prompt_key", "")),
			String(_resource_property(_status_config(), &"terminal_prompt_title", "")),
			String(_resource_property(_status_config(), &"terminal_prompt", "")),
			true
		)
		return
	if focused == null:
		var onboarding_idle := String(_resource_property(_status_config(), &"onboarding_idle_prompt", ""))
		var description := onboarding_idle if _onboarding_guidance_pending() and onboarding_idle != "" else String(_resource_property(_status_config(), &"idle_prompt", ""))
		_set_command_strip(
			String(_resource_property(_status_config(), &"idle_prompt_key", "")),
			String(_resource_property(_status_config(), &"idle_prompt_title", "")),
			description,
			true
		)
		return
	var prefix := focused.input_label() if focused.input_label() != "" else String(_resource_property(_status_config(), &"prompt_prefix", ""))
	_set_command_strip(prefix, focused.prompt(), focused.description(), true)


func show_launch_blocked_prompt() -> void:
	_set_command_strip(
		String(_resource_property(_status_config(), &"launch_blocked_key", "")),
		String(_resource_property(_status_config(), &"launch_blocked_title", "")),
		String(_resource_property(_status_config(), &"launch_blocked_prompt", "")),
		true
	)


func show_onboarding_step(title: String, description: String) -> void:
	_set_command_strip(
		String(_resource_property(_status_config(), &"onboarding_step_key", "")),
		title,
		description,
		true
	)


func _set_command_strip(key_text: String, action_text: String, description_text: String, is_visible: bool) -> void:
	if command_strip == null:
		return
	command_strip.visible = is_visible
	if command_key_label != null:
		command_key_label.text = key_text
	if command_action_label != null:
		command_action_label.text = action_text
	if command_description_label != null:
		command_description_label.text = description_text


func _onboarding_guidance_pending() -> bool:
	return progression != null and progression.has_method("is_onboarding_hub_guidance_pending") and progression.is_onboarding_hub_guidance_pending()


func _material_summary_text() -> String:
	if progression == null or not progression.has_method("get_resource_inventory"):
		return ""
	var inventory: Dictionary = progression.get_resource_inventory()
	if inventory.is_empty():
		return ""
	var total := 0
	for value in inventory.values():
		total += int(value)
	var format := String(_resource_property(_status_config(), &"status_material_format", ""))
	return format % total if total > 0 and format != "" else ""


func _status_config() -> Resource:
	return _resource_property(config, &"status_ui_config", null) as Resource


func _resource_property(resource: Resource, property: StringName, fallback: Variant = null) -> Variant:
	if resource == null:
		return fallback
	var value = resource.get(property)
	return fallback if value == null else value
