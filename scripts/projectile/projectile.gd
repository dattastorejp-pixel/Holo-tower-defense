extends Area2D
class_name Projectile

var target: Enemy = null
var speed: float = 400.0
var damage: float = 10.0
var splash_radius: float = 0.0
var armor_pierce: float = 0.0
var special_type: StringName = &"none"
var special_value: float = 0.0
var direction: Vector2 = Vector2.RIGHT

func setup(p_target: Enemy, p_damage: float, p_speed: float, p_splash: float, p_pierce: float, p_special: StringName, p_special_val: float) -> void:
	target = p_target
	damage = p_damage
	speed = p_speed
	splash_radius = p_splash
	armor_pierce = p_pierce
	special_type = p_special
	special_value = p_special_val
	if target and is_instance_valid(target):
		direction = (target.global_position - global_position).normalized()

func _physics_process(delta: float) -> void:
	if target and is_instance_valid(target) and not target.is_dead:
		direction = (target.global_position - global_position).normalized()
		global_position += direction * speed * delta
		if global_position.distance_to(target.global_position) < 12.0:
			_hit()
	else:
		# Continue in last direction a bit then die
		global_position += direction * speed * delta
		if not get_viewport_rect().has_point(global_position):
			queue_free()

func _hit() -> void:
	if splash_radius > 0.0:
		_do_splash()
	else:
		if target and is_instance_valid(target):
			_apply_to(target)
	queue_free()

func _do_splash() -> void:
	var enemies = get_tree().get_nodes_in_group("enemies")
	for e in enemies:
		if e is Enemy and not e.is_dead:
			if global_position.distance_to(e.global_position) <= splash_radius:
				_apply_to(e)

func _apply_to(enemy: Enemy) -> void:
	enemy.take_damage(damage, armor_pierce)
	match special_type:
		&"slow":
			enemy.apply_slow(special_value, 2.0)
		&"none":
			pass
		_:
			pass
