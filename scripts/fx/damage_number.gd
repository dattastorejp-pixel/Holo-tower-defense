extends Node2D

var amount: int = 0
var velocity: Vector2 = Vector2(0, -40)
var lifetime: float = 0.7
var age: float = 0.0

@onready var label: Label = $Label

func _ready() -> void:
	if label:
		label.text = str(amount)
		label.modulate = Color(1, 0.95, 0.4)

func _process(delta: float) -> void:
	age += delta
	position += velocity * delta
	velocity.y += 30 * delta
	var t = age / lifetime
	modulate.a = 1.0 - t
	if age >= lifetime:
		queue_free()
