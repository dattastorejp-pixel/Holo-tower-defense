extends Control

@onready var gold_label: Label = $TopBar/GoldLabel
@onready var lives_label: Label = $TopBar/LivesLabel
@onready var wave_label: Label = $TopBar/WaveLabel
@onready var start_button: Button = $"../StartWaveButton"
@onready var build_bar: HBoxContainer = $BuildBar

var tower_buttons: Dictionary = {}

func _ready() -> void:
	GameState.gold_changed.connect(_on_gold_changed)
	GameState.lives_changed.connect(_on_lives_changed)
	GameState.wave_changed.connect(_on_wave_changed)
	start_button.pressed.connect(_on_start_wave)
	_on_gold_changed(GameState.gold)
	_on_lives_changed(GameState.lives)
	_on_wave_changed(GameState.current_wave)
	_build_tower_buttons()

func _build_tower_buttons() -> void:
	var towers = [
		load("res://data/towers/gura.tres"),
		load("res://data/towers/calli.tres"),
		load("res://data/towers/pekora.tres"),
		load("res://data/towers/ina.tres"),
		load("res://data/towers/ame.tres"),
		load("res://data/towers/kiara.tres"),
	]
	for data in towers:
		if data == null:
			continue
		var btn = Button.new()
		btn.text = "%s\n%d" % [data.display_name.split(" ")[-1], data.cost]
		btn.custom_minimum_size = Vector2(90, 50)
		btn.pressed.connect(_on_tower_selected.bind(data))
		build_bar.add_child(btn)
		tower_buttons[data.id] = btn

func _on_tower_selected(data: TowerData) -> void:
	GameState.selected_tower_data = data
	print("Selected: ", data.display_name)

func _on_start_wave() -> void:
	var main = get_tree().current_scene
	if main.has_method("start_wave"):
		main.start_wave()

func _on_gold_changed(value: int) -> void:
	gold_label.text = "Holo Power: %d" % value

func _on_lives_changed(value: int) -> void:
	lives_label.text = "  Audience: %d" % value

func _on_wave_changed(value: int) -> void:
	wave_label.text = "  Wave: %d" % value
