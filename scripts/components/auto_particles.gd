extends CPUParticles2D

func _ready() -> void:
	emitting = true
	# In case the finished signal doesn't fire, set a backup timer
	get_tree().create_timer(lifetime + 0.1).timeout.connect(queue_free)
