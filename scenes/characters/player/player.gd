class_name DungeonPlayer
extends Combatant

const ARROW_SCENE: PackedScene = preload("res://scenes/items/arrow.tscn")
const SWORD_HIT_FRAME := 1
const BOW_RELEASE_FRAME := 2
const BLINK_INTERVAL := 0.08

@export var speed := 300.0
@export var sprint_multiplier := 1.35
@export var sword_damage := 2
@export var sword_range := 46.0
@export var arrow_damage := 1

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var _facing := Vector2.DOWN
var _attack := &""
var _attack_direction := Vector2.DOWN
var _attack_pending := false


func _ready() -> void:
	sprite.frame_changed.connect(_on_frame_changed)
	sprite.animation_finished.connect(_on_animation_finished)
	health.died.connect(_on_died)


func _physics_process(_delta: float) -> void:
	_update_blink()
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var sprinting := Input.is_action_pressed("player_sprint")
	var move_speed := speed * sprint_multiplier if sprinting else speed
	velocity = direction * move_speed
	move_and_slide()

	if direction != Vector2.ZERO:
		_face_direction(direction)

	if _attack_pending:
		_attack_pending = false
		if _attack == &"sword":
			_swing_sword()
		elif _attack == &"bow":
			_shoot_arrow()

	if _attack != &"":
		return

	if Input.is_action_just_pressed("player_sword"):
		_start_attack(&"sword")
	elif Input.is_action_just_pressed("player_bow"):
		_start_attack(&"bow")
	elif get_real_velocity().length_squared() < 1.0:
		_play(&"idle")
	elif sprinting:
		_play(&"run")
	else:
		_play(&"walk")


func _face_direction(direction: Vector2) -> void:
	if absf(direction.x) >= absf(direction.y):
		_facing = Vector2.LEFT if direction.x < 0.0 else Vector2.RIGHT
	else:
		_facing = Vector2.UP if direction.y < 0.0 else Vector2.DOWN


func _play(action: StringName) -> void:
	var view := &"side"
	if _facing == Vector2.UP:
		view = &"north"
	elif _facing == Vector2.DOWN:
		view = &"south"
	sprite.flip_h = _facing == Vector2.LEFT
	sprite.play(StringName("%s_%s" % [action, view]))


func _start_attack(action: StringName) -> void:
	_attack = action
	_attack_direction = _facing
	_play(action)


func _on_frame_changed() -> void:
	if (_attack == &"sword" and sprite.frame == SWORD_HIT_FRAME) or (
		_attack == &"bow" and sprite.frame == BOW_RELEASE_FRAME
	):
		_attack_pending = true


func _on_animation_finished() -> void:
	_attack = &""


func _swing_sword() -> void:
	for node in get_tree().get_nodes_in_group(&"player_damage_targets"):
		var target := node as CollisionObject2D
		if target == null:
			continue

		var to_target := (target.global_position - global_position).normalized()
		if _attack_direction.dot(to_target) >= 0.25 and can_reach(target, sword_range):
			var target_health := target.get_node("Health") as CombatHealth
			target_health.take_damage(sword_damage)


func _shoot_arrow() -> void:
	var arrow := ARROW_SCENE.instantiate() as DungeonArrow
	arrow.position = position
	arrow.direction = _attack_direction
	arrow.damage = arrow_damage
	get_parent().add_child(arrow)


func _update_blink() -> void:
	var elapsed := health.invulnerability_duration - health.invulnerability_remaining
	sprite.visible = health.invulnerability_remaining <= 0.0 or int(elapsed / BLINK_INTERVAL) % 2 == 1


func _on_died() -> void:
	sprite.show()
	_attack = &""
	_attack_pending = false
	velocity = Vector2.ZERO
	set_physics_process(false)
	sprite.pause()
	sprite.modulate = Color(0.5, 0.5, 0.5)
