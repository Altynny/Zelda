extends StaticBody2D

const POTION: PackedScene = preload("res://scenes/items/health_potion.tscn")

@onready var health: CombatHealth = $Health
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	health.died.connect(_break)
	sprite.animation_finished.connect(_drop_potion)


func _break() -> void:
	set_deferred("collision_layer", 0)
	sprite.play(&"break")


func _drop_potion() -> void:
	var potion := POTION.instantiate() as Node2D
	potion.position = position
	get_parent().add_child(potion)
	queue_free()
