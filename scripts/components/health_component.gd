extends Node
class_name HealthComponent

signal lives_changed(current_lives: int, max_lives: int)
signal damaged(amount: int, current_lives: int)
signal healed(amount: int, current_lives: int)
signal died()
signal invulnerability_changed(is_invulnerable: bool)

@export var max_lives := 3
@export var lives := 3
@export var default_invulnerability_duration := 0.9

var invulnerable_time := 0.0:
	set(val):
		var prev_inv = invulnerable_time > 0.0
		invulnerable_time = maxf(0.0, val)
		var next_inv = invulnerable_time > 0.0
		if prev_inv != next_inv:
			invulnerability_changed.emit(next_inv)

func _process(delta: float) -> void:
	if invulnerable_time > 0.0:
		invulnerable_time -= delta

func damage(amount: int) -> bool:
	if invulnerable_time > 0.0 or lives <= 0:
		return false
	
	lives = maxi(0, lives - amount)
	lives_changed.emit(lives, max_lives)
	damaged.emit(amount, lives)
	
	if lives <= 0:
		died.emit()
	else:
		set_invulnerable(default_invulnerability_duration)
	return true

func heal(amount: int) -> void:
	if lives <= 0:
		return
	lives = mini(max_lives, lives + amount)
	lives_changed.emit(lives, max_lives)
	healed.emit(amount, lives)

func set_invulnerable(duration: float) -> void:
	invulnerable_time = duration

func is_invulnerable() -> bool:
	return invulnerable_time > 0.0

func reset() -> void:
	lives = max_lives
	invulnerable_time = 0.0
	lives_changed.emit(lives, max_lives)
