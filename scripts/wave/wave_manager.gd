extends Node
class_name WaveManager

var waves: Array = []
var path: Path2D
var current_wave_index: int = -1
var spawning: bool = false
var enemies_alive: int = 0

signal wave_started(wave_number: int)
signal wave_cleared(wave_number: int)
signal all_waves_cleared

func start_next_wave() -> void:
	if spawning:
		return
	if waves.is_empty():
		push_warning("No waves configured")
		return
	current_wave_index += 1
	if current_wave_index >= waves.size():
		all_waves_cleared.emit()
		if GameState:
			GameState.victory.emit()
		return
	var wave = waves[current_wave_index]
	if GameState:
		GameState.current_wave = wave.wave_number
	wave_started.emit(wave.wave_number)
	spawning = true
	_spawn_wave(wave)

func _spawn_wave(wave) -> void:
	for group in wave.groups:
		var enemy_data = group.get("enemy")
		var count: int = int(group.get("count", 1))
		var spacing: float = float(group.get("spacing", 0.7))
		for i in count:
			await get_tree().create_timer(spacing).timeout
			_spawn_enemy(enemy_data)
	spawning = false
	# Wait until cleared
	while enemies_alive > 0:
		await get_tree().process_frame
	_on_wave_cleared(wave)

func _spawn_enemy(data) -> void:
	if path == null or data == null:
		return
	var enemy_scene = load("res://scenes/enemy/enemy.tscn")
	if enemy_scene == null:
		return
	var enemy = enemy_scene.instantiate()
	enemy.set("data", data)
	path.add_child(enemy)
	enemy.add_to_group("enemies")
	enemies_alive += 1
	if enemy.has_signal("died"):
		enemy.died.connect(_on_enemy_gone)
	if enemy.has_signal("reached_end"):
		enemy.reached_end.connect(_on_enemy_gone)

func _on_enemy_gone(_e = null) -> void:
	enemies_alive = max(0, enemies_alive - 1)

func _on_wave_cleared(wave) -> void:
	if GameState:
		GameState.add_gold(wave.clear_bonus)
	wave_cleared.emit(wave.wave_number)
	print("Wave ", wave.wave_number, " cleared! +", wave.clear_bonus, " HP")
