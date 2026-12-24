class_name EnemyData
extends Resource

@export var id: StringName = &""
@export var display_name: String = ""

@export_group("Stats")
@export var max_hp: float = 50.0
@export var speed: float = 80.0            # pixels per second
@export var armor: float = 0.0             # flat reduction
@export var is_flying: bool = false
@export var regenerates: bool = false
@export var regen_per_second: float = 0.0

@export_group("Economy")
@export var bounty: int = 10

@export_group("Visual")
@export var sprite: Texture2D
@export var scale: float = 1.0
