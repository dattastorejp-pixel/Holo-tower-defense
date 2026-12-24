extends Node
class_name WaveManager

@export var waves: Array[WaveData] = []
@export var path: Path2D
@export var enemy_container: Node2D

var current_wave_index: int = -1
var spawning: bool = false
var enemies_alive: int = 0

signal wave_started(wave_number: int)
signal wave_cleared(wave_number: int)
signal all_waves_cleared

func _ready() -> void:
	pass

func start_next_wave() -> void:
	if spawning:
		return
	current_wave_index += 1
	if current_wave_index >= waves.size():
		all_waves_cleared.emit()
		GameState.victory.emit()
		return
	var wave = waves[current_wave_index]
	GameState.current_wave = wave.wave_number
	wave_started.emit(wave.wave_number)
	spawning = true
	_spawn_wave(wave)

func _spawn_wave(wave: WaveData) -> void:
	for group in wave.groups:
		var enemy_data: EnemyData = group.get("enemy")
		var count: int = group.get("count", 1)
		var spacing: float = group.get("spacing", 0.8)
		for i in count:
			await get_tree().create_timer(spacing).timeout
			_spawn_enemy(enemy_data)
	spawning = false
	# Wait until all dead
	while enemies_alive > 0:
		await get_tree().process_frame
	_on_wave_cleared(wave)

func _spawn_enemy(data: EnemyData) -> void:
	if not path or not data:
		return
	var enemy_scene = preload("res://scenes/enemy/enemy.tscn")
	var enemy = enemy_scene.instantiate() as Enemy
	enemy.data = data
	path.add_child(enemy)
	enemy.add_to_group("enemies")
	enemies_alive += 1
	enemy.died.connect(_on_enemy_died)
	enemy.reached_end.connect(_on_enemy_died)

func _on_enemy_died(_enemy: Enemy) -> void:
	enemies_alive = max(0, enemies_alive - 1)

func _on_wave_cleared(wave: WaveData) -> void:
	GameState.add_gold(wave.clear_bonus)
	wave_cleared.emit(wave.wave_number)
