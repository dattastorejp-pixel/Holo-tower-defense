extends Node2D

@onready var path: Path2D = $PathContainer/MainPath
@onready var wave_manager: Node = $WaveManager
@onready var towers_node: Node2D = $Towers
@onready var status_label: Label = $UI/HUD/StatusLabel

func _ready() -> void:
	print("=== Holo Live: Stage Defense ===")
	print("Project loaded successfully")
	if status_label:
		status_label.text = "Click a talent below, then click the map to place"
	if wave_manager and path:
		if wave_manager.get("path") != null or wave_manager.has_method("set"):
			wave_manager.set("path", path)
		# also try direct property
		if "path" in wave_manager:
			wave_manager.path = path
	_setup_waves()

func _setup_waves() -> void:
	var chat = load("res://data/enemies/chat_spammer.tres")
	var anti = load("res://data/enemies/anti.tres")
	var whale = load("res://data/enemies/superchat_whale.tres")
	var raid = load("res://data/enemies/raid_party.tres")
	var flying = load("res://data/enemies/flying_hate.tres")

	if chat == null:
		push_error("Failed to load enemy data")
		if status_label:
			status_label.text = "ERROR: missing enemy data"
		return

	var waves: Array = []

	var w1 = WaveData.new()
	w1.wave_number = 1
	w1.clear_bonus = 35
	w1.groups = [{"enemy": chat, "count": 8, "spacing": 0.65}]
	waves.append(w1)

	var w2 = WaveData.new()
	w2.wave_number = 2
	w2.clear_bonus = 45
	w2.groups = [
		{"enemy": chat, "count": 6, "spacing": 0.55},
		{"enemy": raid, "count": 5, "spacing": 0.4}
	]
	waves.append(w2)

	var w3 = WaveData.new()
	w3.wave_number = 3
	w3.clear_bonus = 55
	w3.groups = [
		{"enemy": chat, "count": 5, "spacing": 0.5},
		{"enemy": anti, "count": 3, "spacing": 0.85},
		{"enemy": flying, "count": 3, "spacing": 0.7}
	]
	waves.append(w3)

	var w4 = WaveData.new()
	w4.wave_number = 4
	w4.clear_bonus = 80
	w4.groups = [
		{"enemy": raid, "count": 10, "spacing": 0.35},
		{"enemy": anti, "count": 4, "spacing": 0.7},
		{"enemy": whale, "count": 1, "spacing": 1.4}
	]
	waves.append(w4)

	var w5 = WaveData.new()
	w5.wave_number = 5
	w5.clear_bonus = 120
	w5.groups = [
		{"enemy": chat, "count": 8, "spacing": 0.45},
		{"enemy": flying, "count": 6, "spacing": 0.55},
		{"enemy": anti, "count": 5, "spacing": 0.75},
		{"enemy": whale, "count": 2, "spacing": 1.1}
	]
	waves.append(w5)

	if wave_manager:
		wave_manager.set("waves", waves)
		print("Waves ready: ", waves.size())

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if GameState and GameState.selected_tower_data:
			_try_place_tower(get_global_mouse_position())
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		if GameState:
			GameState.selected_tower_data = null

func _try_place_tower(pos: Vector2) -> void:
	var data = GameState.selected_tower_data
	if data == null:
		return
	if not GameState.spend_gold(data.cost):
		if status_label:
			status_label.text = "Not enough Holo Power!"
		return
	var tower_scene = load("res://scenes/tower/tower.tscn")
	if tower_scene == null:
		push_error("tower.tscn missing")
		return
	var tower = tower_scene.instantiate()
	tower.set("data", data)
	tower.global_position = pos
	towers_node.add_child(tower)
	if status_label:
		status_label.text = "Placed %s" % data.display_name

func start_wave() -> void:
	if wave_manager and wave_manager.has_method("start_next_wave"):
		wave_manager.start_next_wave()
		if status_label:
			status_label.text = "Wave started!"
