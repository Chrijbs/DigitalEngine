extends RefCounted
class_name InteractionContext

var target: Node2D
var player = null
var entity_container: Node2D
var spawn_director = null
var reward_manager = null
var time_controller = null
var fx_controller = null
var interaction_manager = null

var position := Vector2.ZERO
var speed_mode := 1
var time_throttle := 0.0
var is_graze := false
var is_collision := false
var is_fever := false

var radius_multiplier := 1.0
var coin_multiplier := 1.0
var chain_depth := 0
var max_chain_depth := 2

var interaction_happened := false
var target_destroyed := false
var cancel_default_damage := false
var notes: Array[String] = []
