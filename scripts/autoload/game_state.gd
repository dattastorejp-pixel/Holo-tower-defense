extends Node

signal gold_changed(new_amount: int)
signal lives_changed(new_amount: int)
signal wave_changed(new_wave: int)
signal game_over
signal victory

var gold: int = 250:
	set(value):
		gold = max(0, value)
		gold_changed.emit(gold)

var lives: int = 25:
	set(value):
		lives = max(0, value)
		lives_changed.emit(lives)
		if lives <= 0:
			game_over.emit()

var current_wave: int = 0:
	set(value):
		current_wave = value
		wave_changed.emit(current_wave)

var selected_tower_data: TowerData = null
var is_fast_forward: bool = false

func add_gold(amount: int) -> void:
	gold += amount

func spend_gold(amount: int) -> bool:
	if gold >= amount:
		gold -= amount
		return true
	return false

func take_damage(amount: int = 1) -> void:
	lives -= amount

func toggle_fast_forward() -> void:
	is_fast_forward = not is_fast_forward
	Engine.time_scale = 2.2 if is_fast_forward else 1.0
