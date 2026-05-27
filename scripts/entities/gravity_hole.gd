@tool
extends Hazard
class_name GravityHole

@export_group("Gravity")
@export var gravity_radius := 450.0
@export var pull_strength := 1300.0
@export var slow_pull_multiplier := 2.8
@export var fast_pull_multiplier := 1.0
@export var slingshot_y_force := 1800.0
@export var slingshot_x_force := 320.0
@export var minimum_pull_ratio := 0.28

func _ready() -> void:
	subtype = "gravity_hole"
	super()

func apply_gravity_to_player(player_node: Player, active_speed_mode: TimeController.SpeedMode, throttle: float, delta: float, resistance: float, slingshot_multiplier: float) -> void:
	if Engine.is_editor_hint() or player_node == null:
		return

	var offset := position - player_node.position
	var distance := offset.length()
	if distance <= 0.001 or distance > gravity_radius:
		return

	var falloff := maxf(minimum_pull_ratio, 1.0 - clampf(distance / gravity_radius, 0.0, 1.0))
	var direction := offset / distance
	var pull := pull_strength * falloff * maxf(0.0, 1.0 - resistance)

	if active_speed_mode == TimeController.SpeedMode.SLOW:
		pull *= slow_pull_multiplier
	elif active_speed_mode == TimeController.SpeedMode.FAST:
		pull *= fast_pull_multiplier
		var sign_y := signf(player_node.position.y - position.y)
		if is_zero_approx(sign_y):
			sign_y = 1.0
		player_node.velocity.y += sign_y * slingshot_y_force * slingshot_multiplier * falloff * maxf(throttle, 0.15) * delta
		player_node.velocity.x += slingshot_x_force * slingshot_multiplier * falloff * delta

	player_node.velocity += direction * pull * delta

func _draw() -> void:
	pass
