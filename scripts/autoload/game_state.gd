extends Node

## Global game state – Holo Power, lives, current wave, etc.

signal gold_changed(new_amount: int)
signal lives_changed(new_amount: int)
signal wave_changed(new_wave: int)

var gold: int = 200:
	set(value):
		gold = max(0, value)
		gold_changed.emit(gold)

var lives: int = 20:
	set(value):
		lives = max(0, value)
		lives_changed.emit(lives)

var current_wave: int = 0:
	set(value):
		current_wave = value
		wave_changed.emit(current_wave)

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
	if lives <= 0:
		# TODO: emit game_over
		pass
