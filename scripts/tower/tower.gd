extends Node2D
class_name Tower

@export var data: TowerData

var target: Enemy = null
var fire_cooldown: float = 0.0
var total_spent: int = 0

@onready var body: Polygon2D = $Body
@onready var range_visual: Polygon2D = $RangeVisual
@onready var label: Label = $Label
@onready var muzzle: Marker2D = $Muzzle

func _ready() -> void:
	if data == null:
		return
	total_spent = data.cost
	_setup_visuals()

func _setup_visuals() -> void:
	var color = _color_for_id(data.id)
	body.polygon = PackedVector2Array([
		Vector2(0, -24), Vector2(20, 0), Vector2(0, 24), Vector2(-20, 0)
	])
	body.color = color
	var pts: PackedVector2Array = []
	var r = data.range_radius
	for i in 36:
		var a = TAU * i / 36.0
		pts.append(Vector2(cos(a), sin(a)) * r)
	range_visual.polygon = pts
	range_visual.color = Color(color.r, color.g, color.b, 0.10)
	label.text = str(data.display_name).split(" ")[-1]

func _color_for_id(id: StringName) -> Color:
	match String(id):
		"gura": return Color(0.3, 0.72, 1.0)
		"calli": return Color(0.78, 0.22, 0.42)
		"pekora": return Color(0.98, 0.72, 0.82)
		"ina": return Color(0.52, 0.38, 0.88)
		"ame": return Color(0.98, 0.88, 0.28)
		"kiara": return Color(1.0, 0.52, 0.22)
		_: return Color(0.7, 0.7, 0.8)

func _process(delta: float) -> void:
	if data == null:
		return
	fire_cooldown = max(0.0, fire_cooldown - delta)
	_acquire_target()
	if target and is_instance_valid(target) and not target.is_dead:
		if fire_cooldown <= 0.0:
			_fire()
			fire_cooldown = 1.0 / max(0.1, data.fire_rate)
	else:
		target = null

func _acquire_target() -> void:
	var enemies = get_tree().get_nodes_in_group("enemies")
	var best: Enemy = null
	var best_progress: float = -1.0
	for e in enemies:
		if not (e is Enemy) or e.is_dead:
			continue
		if data and not data.can_hit_flying and e.data and e.data.is_flying:
			continue
		if global_position.distance_to(e.global_position) > data.range_radius:
			continue
		if e.progress > best_progress:
			best_progress = e.progress
			best = e
	target = best

func _fire() -> void:
	if not target or not is_instance_valid(target):
		return
	var projectile_scene = load("res://scenes/projectile/projectile.tscn")
	if projectile_scene == null:
		return
	var proj = projectile_scene.instantiate()
	proj.global_position = muzzle.global_position if muzzle else global_position
	if proj.has_method("setup"):
		proj.setup(target, data.damage, data.projectile_speed, data.splash_radius, data.armor_pierce, data.special_type, data.special_value, _color_for_id(data.id))
	var container = get_tree().current_scene.get_node_or_null("Projectiles")
	if container:
		container.add_child(proj)
	else:
		get_tree().current_scene.add_child(proj)

func get_sell_value() -> int:
	return int(total_spent * 0.70)

func sell() -> void:
	GameState.add_gold(get_sell_value())
	queue_free()
