extends Control

@onready var gold_label: Label = $TopBar/GoldLabel
@onready var lives_label: Label = $TopBar/LivesLabel
@onready var wave_label: Label = $TopBar/WaveLabel
@onready var start_button: Button = $StartWaveButton
@onready var ff_button: Button = $FastForwardButton
@onready var build_bar: HBoxContainer = $BuildBar
@onready var status_label: Label = $"../StatusLabel" if has_node("../StatusLabel") else null

func _ready() -> void:
	if GameState:
		GameState.gold_changed.connect(_on_gold_changed)
		GameState.lives_changed.connect(_on_lives_changed)
		GameState.wave_changed.connect(_on_wave_changed)
		_on_gold_changed(GameState.gold)
		_on_lives_changed(GameState.lives)
		_on_wave_changed(GameState.current_wave)
	if start_button:
		start_button.pressed.connect(_on_start_wave)
	if ff_button:
		ff_button.pressed.connect(_on_fast_forward)
	_build_tower_buttons()

func _build_tower_buttons() -> void:
	if build_bar == null:
		return
	var tower_paths = [
		"res://data/towers/gura.tres",
		"res://data/towers/calli.tres",
		"res://data/towers/pekora.tres",
		"res://data/towers/ina.tres",
		"res://data/towers/ame.tres",
		"res://data/towers/kiara.tres",
	]
	for path in tower_paths:
		var data = load(path)
		if data == null:
			continue
		var btn = Button.new()
		var short_name = str(data.display_name).split(" ")[-1]
		btn.text = "%s\n%d" % [short_name, data.cost]
		btn.custom_minimum_size = Vector2(100, 58)
		btn.pressed.connect(_on_tower_selected.bind(data))
		build_bar.add_child(btn)

func _on_tower_selected(data) -> void:
	GameState.selected_tower_data = data

func _on_start_wave() -> void:
	var main = get_tree().current_scene
	if main and main.has_method("start_wave"):
		main.start_wave()

func _on_fast_forward() -> void:
	GameState.toggle_fast_forward()
	if ff_button:
		ff_button.text = "Speed: 2x" if GameState.is_fast_forward else "Speed: 1x"

func _on_gold_changed(value: int) -> void:
	if gold_label:
		gold_label.text = "Holo Power: %d" % value

func _on_lives_changed(value: int) -> void:
	if lives_label:
		lives_label.text = "Audience: %d" % value

func _on_wave_changed(value: int) -> void:
	if wave_label:
		wave_label.text = "Wave: %d" % value
