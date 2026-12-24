extends Camera2D

var trauma: float = 0.0
var max_offset: float = 12.0
var decay: float = 2.8

func add_trauma(amount: float) -> void:
	trauma = min(1.0, trauma + amount)

func _process(delta: float) -> void:
	if trauma > 0:
		trauma = max(0.0, trauma - decay * delta)
		var shake = trauma * trauma
		offset = Vector2(
			randf_range(-1, 1) * max_offset * shake,
			randf_range(-1, 1) * max_offset * shake
		)
	else:
		offset = Vector2.ZERO
