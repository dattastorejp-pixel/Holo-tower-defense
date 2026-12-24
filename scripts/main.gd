extends Node2D

@onready var path: Path2D = $PathContainer/MainPath
@onready var wave_manager: WaveManager = $WaveManager
@onready var towers_node: Node2D = $Towers
@onready var ui: CanvasLayer = $UI

var placing_tower: Tower = null

func _ready() -> void:
	print("=== Holo Live: Stage Defense ===")
	wave_manager.path = path
	wave_manager.enemy_container = $Enemies
	# Connect UI buttons later
	_setup_starter_waves()

func _setup_starter_waves() -> void:
	# Will be filled with actual WaveData resources
	pass

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if GameState.selected_tower_data and placing_tower == null:
			_try_place_tower(get_global_mouse_position())
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		GameState.selected_tower_data = null
		if placing_tower:
			placing_tower.queue_free()
			placing_tower = null

func _try_place_tower(pos: Vector2) -> void:
	var data = GameState.selected_tower_data
	if not data:
		return
	if not GameState.spend_gold(data.cost):
		print("Not enough Holo Power!")
		return
	var tower_scene = preload("res://scenes/tower/tower.tscn")
	var tower = tower_scene.instantiate() as Tower
	tower.data = data
	tower.global_position = pos
	towers_node.add_child(tower)
	GameState.selected_tower_data = null
	print("Placed ", data.display_name, " for ", data.cost, " HP")

func start_wave() -> void:
	wave_manager.start_next_wave()
