extends PathFollow2D
class_name Enemy

@export var data: EnemyData

var current_hp: float = 50.0
var speed_multiplier: float = 1.0
var is_dead: bool = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var hp_bar: ProgressBar = $HPBar

signal died(enemy: Enemy)
signal reached_end(enemy: Enemy)

func _ready() -> void:
	if data:
		current_hp = data.max_hp
		if data.sprite:
			sprite.texture = data.sprite
		sprite.scale = Vector2.ONE * data.scale
		hp_bar.max_value = data.max_hp
		hp_bar.value = current_hp
	loop = false

func _process(delta: float) -> void:
	if is_dead:
		return
	var spd = (data.speed if data else 80.0) * speed_multiplier
	progress += spd * delta
	if progress_ratio >= 1.0:
		_reach_end()

func take_damage(amount: float, armor_pierce: float = 0.0) -> void:
	if is_dead:
		return
	var effective_armor = data.armor * (1.0 - armor_pierce) if data else 0.0
	var dmg = max(1.0, amount - effective_armor)
	current_hp -= dmg
	hp_bar.value = current_hp
	if current_hp <= 0:
		_die()

func apply_slow(factor: float, duration: float) -> void:
	speed_multiplier = min(speed_multiplier, factor)
	get_tree().create_timer(duration).timeout.connect(func():
		speed_multiplier = 1.0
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
