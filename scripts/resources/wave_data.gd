class_name WaveData
extends Resource

@export var wave_number: int = 1
@export var clear_bonus: int = 25
@export var preview_text: String = ""

# Each group: { "enemy": EnemyData, "count": int, "spacing": float }
@export var groups: Array[Dictionary] = []
