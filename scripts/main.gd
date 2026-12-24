extends Node2D

@onready var path: Path2D = $PathContainer/MainPath
@onready var path_line: Line2D = $PathContainer/PathLine
@onready var wave_manager: Node = $WaveManager
@onready var towers_node: Node2D = $Towers
@onready var status_label: Label = $UI/HUD/StatusLabel
@onready var ghost: Node2D = $Ghost

func _ready() -> void:
	print("=== Holo Live: Stage Defense ===")
	_draw_path()
	if wave_manager and path:
		wave_manager.set("path", path)
	_setup_waves()
	if status_label:
		status_label.text = "Click a talent → click map to place  |  Right-click cancel"
	if ghost:
		ghost.visible = false

func _draw_path() -> void:
	if path == null or path.curve == null or path_line == null:
		return
	var pts: PackedVector2Array = []
	var curve: Curve2D = path.curve
	var length = curve.get_baked_length()
	var d = 0.0
	while d <= length:
		pts.append(curve.sample_baked(d))
		d += 6.0
	path_line.points = pts

func _setup_waves() -> void:
	var chat = load("res://data/enemies/chat_spammer.tres")
	var anti = load("res://data/enemies/anti.tres")
	var whale = load("res://data/enemies/superchat_whale.tres")
	var raid = load("res://data/enemies/raid_party.tres")
	var flying = load("res://data/enemies/flying_hate.tres")
	if chat == null:
		return
	var waves: Array = []
	var w1 = WaveData.new(); w1.wave_number = 1; w1.clear_bonus = 40
	w1.groups = [{"enemy": chat, "count": 8, "spacing": 0.7}]; waves.append(w1)
	var w2 = WaveData.new(); w2.wave_number = 2; w2.clear_bonus = 50
	w2.groups = [{"enemy": chat, "count": 6, "spacing": 0.55}, {"enemy": raid, "count": 6, "spacing": 0.4}]; waves.append(w2)
	var w3 = WaveData.new(); w3.wave_number = 3; w3.clear_bonus = 60
	w3.groups = [{"enemy": chat, "count": 5, "spacing": 0.5}, {"enemy": anti, "count": 3, "spacing": 0.9}, {"enemy": flying, "count": 3, "spacing": 0.7}]; waves.append(w3)
	var w4 = WaveData.new(); w4.wave_number = 4; w4.clear_bonus = 85
	w4.groups = [{"enemy": raid, "count": 10, "spacing": 0.35}, {"enemy": anti, "count": 4, "spacing": 0.75}, {"enemy": whale, "count": 1, "spacing": 1.5}]; waves.append(w4)
	var w5 = WaveData.new(); w5.wave_number = 5; w5.clear_bonus = 130
	w5.groups = [{"enemy": chat, "count": 8, "spacing": 0.45}, {"enemy": flying, "count": 6, "spacing": 0.55}, {"enemy": anti, "count": 5, "spacing": 0.7}, {"enemy": whale, "count": 2, "spacing": 1.1}]; waves.append(w5)
	if wave_manager:
		wave_manager.set("waves", waves)

func _process(_d: float) -> void:
	if GameState and GameState.selected_tower_data and ghost:
		ghost.visible = true
		ghost.global_position = get_global_mouse_position()
	elif ghost:
		ghost.visible = false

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
			status_label.text = "Wave incoming — defend the stage!"
