extends PathFollow2D
class_name Enemy

@export var data: EnemyData

var current_hp: float = 50.0
var speed_multiplier: float = 1.0
var is_dead: bool = false

@onready var body: Polygon2D = $Body
@onready var hp_bar: ProgressBar = $HPBar
@onready var name_label: Label = $NameLabel

signal died(enemy)
signal reached_end(enemy)

func _ready() -> void:
	if data:
		current_hp = data.max_hp
		_setup_visuals()
		hp_bar.max_value = data.max_hp
		hp_bar.value = current_hp
	loop = false
	rotates = false

func _setup_visuals() -> void:
	var color = Color(0.9, 0.35, 0.35)
	var size = 16.0
	if data:
		match String(data.id):
			"chat_spammer":
				color = Color(0.9, 0.9, 0.95); size = 14.0
			"anti":
				color = Color(0.55, 0.15, 0.22); size = 18.0
			"superchat_whale":
				color = Color(1.0, 0.78, 0.15); size = 26.0
			"raid_party":
				color = Color(0.25, 0.9, 0.55); size = 12.0
			"flying_hate":
				color = Color(0.75, 0.45, 1.0); size = 15.0
		if data.scale > 0:
			size *= data.scale
	var pts: PackedVector2Array = []
	for i in 12:
		var a = TAU * i / 12.0
		pts.append(Vector2(cos(a), sin(a)) * size)
	body.polygon = pts
	body.color = color
	if name_label and data and data.max_hp >= 80:
		name_label.text = data.display_name
		name_label.visible = true

func _process(delta: float) -> void:
	if is_dead:
		return
	var spd = (data.speed if data else 80.0) * speed_multiplier
	progress += spd * delta
	if progress_ratio >= 0.995:
		_reach_end()

func take_damage(amount: float, armor_pierce: float = 0.0) -> void:
	if is_dead:
		return
	var effective_armor = data.armor * (1.0 - armor_pierce) if data else 0.0
	var dmg = max(1.0, amount - effective_armor)
	current_hp -= dmg
	hp_bar.value = current_hp
	_spawn_damage_number(int(dmg))
	_spawn_hit_burst()
	body.modulate = Color(2.5, 2.5, 2.5)
	get_tree().create_timer(0.07).timeout.connect(func():
		if is_instance_valid(self):
			body.modulate = Color.WHITE
	)
	if current_hp <= 0:
		_die()

func _spawn_damage_number(amt: int) -> void:
	var scn = load("res://scenes/fx/damage_number.tscn")
	if scn == null:
		return
	var n = scn.instantiate()
	n.amount = amt
	n.global_position = global_position + Vector2(randf_range(-8, 8), -20)
	get_tree().current_scene.add_child(n)

func _spawn_hit_burst() -> void:
	var scn = load("res://scenes/fx/hit_burst.tscn")
	if scn == null:
		return
	var fx = scn.instantiate()
	fx.global_position = global_position
	get_tree().current_scene.add_child(fx)

func apply_slow(factor: float, duration: float) -> void:
	speed_multiplier = min(speed_multiplier, factor)
	body.modulate = Color(0.55, 0.75, 1.3)
	get_tree().create_timer(duration).timeout.connect(func():
		if is_instance_valid(self):
			speed_multiplier = 1.0
			body.modulate = Color.WHITE
	)

func _die() -> void:
	if is_dead:
		return
	is_dead = true
	if data:
		GameState.add_gold(data.bounty)
	_spawn_hit_burst()
	var cam = get_tree().current_scene.get_node_or_null("Camera2D")
	if cam and cam.has_method("add_trauma"):
		cam.add_trauma(0.15)
	died.emit(self)
	queue_free()

func _reach_end() -> void:
	if is_dead:
		return
	is_dead = true
	GameState.take_damage(1)
	var cam = get_tree().current_scene.get_node_or_null("Camera2D")
	if cam and cam.has_method("add_trauma"):
		cam.add_trauma(0.4)
	reached_end.emit(self)
	queue_free()
