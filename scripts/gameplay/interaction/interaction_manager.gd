class_name InteractionManager
extends Node

@export var player: Player
@export var entity_container: Node2D
@export var spawn_director: SpawnDirector
@export var reward_manager: RewardManager
@export var time_controller: TimeController
@export var fx_controller: FXController

var modifiers: Array = []
var modifier_ids: PackedStringArray = []


func reset_run() -> void:
	modifiers.clear()
	modifier_ids.clear()


func add_modifier_data(modifier_data: Resource) -> bool:
	if modifier_data == null:
		return false

	var id := String(modifier_data.get("id"))
	if not id.is_empty():
		var current_stacks := 0
		for existing_id in modifier_ids:
			if existing_id == id:
				current_stacks += 1
		var max_stacks := int(modifier_data.get("max_stacks"))
		if max_stacks > 0 and current_stacks >= max_stacks:
			return false

	if not modifier_data.has_method("create_modifier"):
		return false
	var modifier = modifier_data.create_modifier()
	if modifier == null:
		return false
	modifiers.append(modifier)
	modifier_ids.append(id)
	return true


func interact(target: Node2D, context = null):
	if context == null:
		context = InteractionContext.new()
	context.target = target
	context.player = player
	context.entity_container = entity_container
	context.spawn_director = spawn_director
	context.reward_manager = reward_manager
	context.time_controller = time_controller
	context.fx_controller = fx_controller
	context.interaction_manager = self
	if context.position == Vector2.ZERO and target != null:
		context.position = target.position
	if time_controller != null:
		context.speed_mode = time_controller.get_speed_mode()
		context.time_throttle = time_controller.time_throttle
	if reward_manager != null:
		context.is_fever = reward_manager.fever_active

	for modifier in modifiers:
		if modifier.has_method("before_interact"):
			modifier.before_interact(context)

	for modifier in modifiers:
		if modifier.has_method("process_effect"):
			modifier.process_effect(context)

	return context