extends Node2D
class_name Tower

@export var data: TowerData

var target: Enemy = null
var fire_cooldown: float = 0.0
var is_placed: bool = true

@onready var range_area: Area2D = $RangeArea
@onready var range_shape: CollisionShape2D = $RangeArea/CollisionShape2D
@onready var sprite: Sprite2D = $Sprite2D
@onready var muzzle: Marker2D = $Muzzle

func _ready() -> void:
	if data:
		if data.sprite:
			sprite.texture = data.sprite
		var circle = CircleShape2D.new()
		circle.radius = data.range_radius
		range_shape.shape = circle
		# Visual range indicator (optional)
		queue_redraw()

func _process(delta: float) -> void:
	if not is_placed or not data:
		return
	fire_cooldown = max(0.0, fire_cooldown - delta)
	_acquire_target()
	if target and is_instance_valid(target) and not target.is_dead:
		if fire_cooldown <= 0.0:
			_fire()
			fire_cooldown = 1.0 / data.fire_rate
	else:
		target = null

func _acquire_target() -> void:
	var enemies = get_tree().get_nodes_in_group("enemies")
	var best: Enemy = null
	var best_progress: float = -1.0
	for e in enemies:
		if not e is Enemy or e.is_dead:
			continue
		if not data.can_hit_flying and e.data and e.data.is_flying:
			continue
		var dist = global_position.distance_to(e.global_position)
		if dist > data.range_radius:
			continue
		# Default targeting: First (furthest along path)
		if e.progress > best_progress:
			best_progress = e.progress
			best = e
	target = best

func _fire() -> void:
	if not target or not is_instance_valid(target):
		return
	var projectile_scene = preload("res://scenes/projectile/projectile.tscn")
	var proj = projectile_scene.instantiate()
	proj.global_position = muzzle.global_position if muzzle else global_position
	proj.setup(target, data.damage, data.projectile_speed, data.splash_radius, data.armor_pierce, data.special_type, data.special_value)
	get_tree().current_scene.get_node("Projectiles").add_child(proj)

func _draw() -> void:
	if data and Engine.is_editor_hint() == false:
		draw_arc(Vector2.ZERO, data.range_radius, 0, TAU, 64, Color(0.3, 0.8, 1.0, 0.15), 2.0)
