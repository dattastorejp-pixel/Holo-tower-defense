extends Node2D

@onready var path: Path2D = $PathContainer/MainPath
@onready var wave_manager: WaveManager = $WaveManager
@onready var towers_node: Node2D = $Towers
@onready var hud: Control = $UI/HUD

func _ready() -> void:
	print("=== Holo Live: Stage Defense ===")
	print("Click a tower button, then click on the map to place.")
	print("Press Start Wave when ready.")
	wave_manager.path = path
	_setup_waves()
	# Attach HUD script if not already
	if hud.get_script() == null:
		hud.set_script(load("res://scripts/ui/hud_controller.gd"))
		hud._ready()

func _setup_waves() -> void:
	var chat = load("res://data/enemies/chat_spammer.tres")
	var anti = load("res://data/enemies/anti.tres")
	var whale = load("res://data/enemies/superchat_whale.tres")
	var raid = load("res://data/enemies/raid_party.tres")
	var flying = load("res://data/enemies/flying_hate.tres")

	var w1 = WaveData.new()
	w1.wave_number = 1
	w1.clear_bonus = 30
	w1.preview_text = "First chatters appear..."
	w1.groups = [{"enemy": chat, "count": 8, "spacing": 0.7}]

	var w2 = WaveData.new()
	w2.wave_number = 2
	w2.clear_bonus = 40
	w2.groups = [
		{"enemy": chat, "count": 6, "spacing": 0.6},
		{"enemy": raid, "count": 4, "spacing": 0.45}
	]

	var w3 = WaveData.new()
	w3.wave_number = 3
	w3.clear_bonus = 50
	w3.groups = [
		{"enemy": chat, "count": 5, "spacing": 0.55},
		{"enemy": anti, "count": 3, "spacing": 0.9},
		{"enemy": flying, "count": 2, "spacing": 0.8}
	]

	var w4 = WaveData.new()
	w4.wave_number = 4
	w4.clear_bonus = 70
	w4.groups = [
		{"enemy": raid, "count": 8, "spacing": 0.4},
		{"enemy": anti, "count": 4, "spacing": 0.7},
		{"enemy": whale, "count": 1, "spacing": 1.5}
	]

	var w5 = WaveData.new()
	w5.wave_number = 5
	w5.clear_bonus = 100
	w5.groups = [
		{"enemy": chat, "count": 10, "spacing": 0.5},
		{"enemy": flying, "count": 5, "spacing": 0.6},
		{"enemy": anti, "count": 4, "spacing": 0.8},
		{"enemy": whale, "count": 2, "spacing": 1.2}
	]

	wave_manager.waves = [w1, w2, w3, w4, w5]

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if GameState.selected_tower_data:
			_try_place_tower(get_global_mouse_position())
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		GameState.selected_tower_data = null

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
	print("Placed ", data.display_name)
	# Keep selection so you can place multiple

func start_wave() -> void:
	wave_manager.start_next_wave()
