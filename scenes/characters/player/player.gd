class_name DungeonPlayer
extends CharacterBody2D

@export var speed := 300.0
@export var sprint_multiplier := 1.35

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var _facing := &"south"
var _facing_left := false
var _attacking := false


func _ready() -> void:
	sprite.animation_finished.connect(_on_animation_finished)


func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var sprinting := Input.is_action_pressed("player_sprint")
	var move_speed := speed * sprint_multiplier if sprinting else speed
	velocity = direction * move_speed
	move_and_slide()

	if direction != Vector2.ZERO:
		_face_direction(direction)

	if _attacking:
		return

	if Input.is_action_just_pressed("player_sword"):
		_attacking = true
		_play(&"sword")
	elif Input.is_action_just_pressed("player_bow"):
		_attacking = true
		_play(&"bow")
	elif get_real_velocity().length_squared() < 1.0:
		_play(&"idle")
	elif sprinting:
		_play(&"run")
	else:
		_play(&"walk")


func _face_direction(direction: Vector2) -> void:
	if absf(direction.x) >= absf(direction.y):
		_facing = &"side"
		_facing_left = direction.x < 0.0
	else:
		_facing = &"north" if direction.y < 0.0 else &"south"
		_facing_left = false


func _play(action: StringName) -> void:
	sprite.flip_h = _facing_left
	sprite.play(StringName("%s_%s" % [action, _facing]))


func _on_animation_finished() -> void:
	_attacking = false
