extends Node2D

@onready var particles: CPUParticles2D = $Particles

func _ready() -> void:
	if particles:
		particles.emitting = true
		particles.finished.connect(queue_free)
	# safety free
	get_tree().create_timer(1.2).timeout.connect(queue_free)
