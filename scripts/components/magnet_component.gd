extends Node
class_name MagnetComponent

@export var speed_factor := 0.92
@export var coin_config: CoinConfig

func update_magnet(delta: float, scroll_speed: float, player_pos: Vector2, can_absorb: bool, magnet_range: float, ultimate_shard: bool, hit: bool) -> void:
	var parent := get_parent() as Node2D
	if parent == null or Engine.is_editor_hint():
		return

	# Base movement left
	parent.position.x -= scroll_speed * speed_factor * delta

	# Magnet attraction logic
	if not hit:
		var is_ultimate := ultimate_shard
		var effective_range := magnet_range if can_absorb else 0.0
		if effective_range > 0.0 or is_ultimate:
			var to_player := player_pos - parent.position
			var dist := to_player.length()
			if is_ultimate or dist < effective_range:
				var speed := maxf(coin_config.magnet_ultimate_max_speed if coin_config != null else 800.0, ((coin_config.magnet_ultimate_range_offset if coin_config != null else 400.0) - dist) * (coin_config.magnet_ultimate_mult if coin_config != null else 12.0)) if is_ultimate else maxf(coin_config.magnet_regular_max_speed if coin_config != null else 450.0, (effective_range - dist) * (coin_config.magnet_regular_mult if coin_config != null else 7.0))
				parent.position += to_player.normalized() * speed * delta
