extends Node2D
class_name Tower

@export var data: TowerData

var target: Enemy = null
var fire_cooldown: float = 0.0
var show_range: bool = true

@onready var body: Polygon2D = $Body
@onready var range_visual: Polygon2D = $RangeVisual
@onready var label: Label = $Label
@onready var muzzle: Marker2D = $Muzzle

func _ready() -> void:
	if data == null:
		return
	_setup_visuals()
	queue_redraw()

func _setup_visuals() -> void:
	var color = _color_for_id(data.id)
	# Body = diamond / simple shape
	body.polygon = PackedVector2Array([
		Vector2(0, -22), Vector2(18, 0), Vector2(0, 22), Vector2(-18, 0)
	])
	body.color = color
	# Range ring (subtle)
	var pts: PackedVector2Array = []
	var r = data.range_radius
	for i in 32:
		var a = TAU * i / 32.0
		pts.append(Vector2(cos(a), sin(a)) * r)
	range_visual.polygon = pts
	range_visual.color = Color(color.r, color.g, color.b, 0.12)
	label.text = str(data.display_name).split(" ")[-1]
	label.modulate = Color(1, 1, 1, 0.9)

func _color_for_id(id: StringName) -> Color:
	match String(id):
		"gura": return Color(0.35, 0.75, 1.0)       # blue
		"calli": return Color(0.75, 0.25, 0.45)     # red/pink
		"pekora": return Color(0.95, 0.75, 0.85)    # light pink
		"ina": return Color(0.55, 0.4, 0.85)        # purple
		"ame": return Color(0.95, 0.85, 0.35)       # yellow
		"kiara": return Color(1.0, 0.55, 0.25)      # orange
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
		var dist = global_position.distance_to(e.global_position)
		if dist > data.range_radius:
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
	var start_pos = muzzle.global_position if muzzle else global_position
	proj.global_position = start_pos
	if proj.has_method("setup"):
		proj.setup(target, data.damage, data.projectile_speed, data.splash_radius, data.armor_pierce, data.special_type, data.special_value, _color_for_id(data.id))
	var container = get_tree().current_scene.get_node_or_null("Projectiles")
	if container:
		container.add_child(proj)
	else:
		get_tree().current_scene.add_child(proj)
