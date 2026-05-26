class_name LootPickup
extends Node2D

## Evolution loot dropped by boss on defeat.
## Player must collect this to trigger the evolution choice UI.
## Attracted to player via magnet when in range.

@warning_ignore("unused_signal")
signal collected()

@export_group("Visuals")
@export var texture: Texture2D

@export_group("Behavior")
@export var magnet_range: float = 9999.0
@export var magnet_speed: float = 850.0
@export var fall_speed: float = 120.0
@export var bob_amplitude: float = 8.0
@export var bob_frequency: float = 3.0

var landed: bool = false
var spawn_time: float = 0.0
var _last_player_pos: Vector2 = Vector2.ZERO


func _ready() -> void:
	spawn_time = Time.get_ticks_msec() / 1000.0


func _process(_delta: float) -> void:
	queue_redraw()


func update_pickup(delta: float, player_pos: Vector2) -> void:
	_last_player_pos = player_pos

	var offset := player_pos - position
	var dist := offset.length()

	if dist < magnet_range:
		var pull := offset.normalized() * magnet_speed * delta
		var step := minf(dist, pull.length())
		position += offset.normalized() * step


func _land_y() -> float:
	# Default landing Y — set by spawner
	return 400.0


func check_collected(player_pos: Vector2) -> bool:
	var offset := player_pos - position
	return offset.length() < 32.0


func _draw() -> void:
	if Engine.is_editor_hint():
		draw_circle(Vector2.ZERO, 28.0, Color(1.0, 0.85, 0.2, 0.8))
		return

	var sprite := get_node_or_null("VisualRoot/Sprite2D") as Sprite2D
	if sprite != null and sprite.texture != null:
		return

	var elapsed := Time.get_ticks_msec() / 1000.0 - spawn_time
	var bob := sin(elapsed * bob_frequency) * bob_amplitude
	var draw_pos := Vector2(0.0, bob)

	if texture != null:
		draw_texture_rect(texture, Rect2(draw_pos - Vector2(28, 28), Vector2(56, 56)), false)
		return

	var core_color := Color(1.0, 0.9, 0.3, 0.95)
	var ring_color := Color(1.0, 0.7, 0.1, 0.6)
	var pulse := 0.5 + 0.5 * sin(elapsed * 4.0)

	draw_arc(draw_pos, 28.0, 0.0, TAU, 32, ring_color, 2.5)
	draw_circle(draw_pos, 18.0, Color(core_color.r, core_color.g, core_color.b, core_color.a * pulse))
	draw_circle(draw_pos, 12.0, core_color)
	draw_rect(Rect2(draw_pos.x - 6.0, draw_pos.y - 6.0, 12.0, 12.0), Color.WHITE)

	if landed and magnet_range < 1000.0:
		# Glow indicator for pickup range
		draw_arc(_last_player_pos - position, magnet_range, 0.0, TAU, 32, Color(1.0, 0.85, 0.2, 0.08), 1.0)
