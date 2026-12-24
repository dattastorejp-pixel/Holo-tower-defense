class_name TowerData
extends Resource

@export var id: StringName = &""
@export var display_name: String = ""
@export var description: String = ""

@export_group("Economy")
@export var cost: int = 100
@export var sell_refund_percent: float = 0.70
@export var upgrade_cost: int = 0

@export_group("Combat")
@export var damage: float = 10.0
@export var range_radius: float = 150.0
@export var fire_rate: float = 1.0          # shots per second
@export var projectile_speed: float = 400.0
@export var splash_radius: float = 0.0     # 0 = single target
@export var can_hit_flying: bool = true
@export var armor_pierce: float = 0.0      # 0-1

@export_group("Special")
@export var special_type: StringName = &"none"  # none, slow, aura_as, chaos, etc.
@export var special_value: float = 0.0

@export_group("Visual")
@export var icon: Texture2D
@export var sprite: Texture2D
@export var projectile_scene: PackedScene
