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
	var size = 14.0
	if data:
		match String(data.id):
			"chat_spammer":
				color = Color(0.85, 0.85, 0.9)
				size = 12.0
			"anti":
				color = Color(0.6, 0.2, 0.25)
				size = 16.0
			"superchat_whale":
				color = Color(0.95, 0.75, 0.2)
				size = 22.0
			"raid_party":
				color = Color(0.3, 0.85, 0.55)
				size = 11.0
			"flying_hate":
				color = Color(0.7, 0.4, 1.0)
				size = 13.0
		if data.scale > 0:
			size *= data.scale
	# Circle-ish polygon
	var pts: PackedVector2Array = []
	for i in 10:
		var a = TAU * i / 10.0
		pts.append(Vector2(cos(a), sin(a)) * size)
	body.polygon = pts
	body.color = color
	if name_label and data:
		name_label.text = data.display_name
		name_label.visible = data.max_hp >= 80  # only bigger ones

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
	var effective_armor = 0.0
	if data:
		effective_armor = data.armor * (1.0 - armor_pierce)
	var dmg = max(1.0, amount - effective_armor)
	current_hp -= dmg
	hp_bar.value = current_hp
	# flash
	body.modulate = Color(2, 2, 2)
	get_tree().create_timer(0.08).timeout.connect(func():
		if is_instance_valid(self):
			body.modulate = Color.WHITE
	)
	if current_hp <= 0:
		_die()

func apply_slow(factor: float, duration: float) -> void:
	speed_multiplier = min(speed_multiplier, factor)
	body.modulate = Color(0.6, 0.8, 1.2)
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
	died.emit(self)
	queue_free()

func _reach_end() -> void:
	if is_dead:
		return
	is_dead = true
	GameState.take_damage(1)
	reached_end.emit(self)
	queue_free()
