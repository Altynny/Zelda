extends Combatant

enum State { READY, ATTACKING, HURT, DEAD }

@export var speed := 88.0
@export var aggro_radius := 112.0
@export var attack_range := 37.0
@export var attack_cooldown := 0.45
@export var attack_damage := 1
@export var hit_frames := PackedInt32Array([6])

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var _target: Combatant
var _state := State.READY
var _attack_direction := Vector2.RIGHT
var _cooldown := 0.0
var _hit_pending := false


func _ready() -> void:
	health.damaged.connect(_on_damaged)
	health.died.connect(_on_died)
	sprite.frame_changed.connect(_on_frame_changed)
	sprite.animation_finished.connect(_on_animation_finished)


func _physics_process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	if _hit_pending:
		_hit_pending = false
		_strike()

	if _state != State.READY:
		return

	if not is_instance_valid(_target):
		_target = get_tree().get_first_node_in_group(&"player") as Combatant

	if _target == null or not _target.health.is_alive():
		_idle()
		return

	var to_player := _target.global_position - global_position
	if to_player.length_squared() > aggro_radius * aggro_radius:
		_idle()
		return

	if not is_zero_approx(to_player.x):
		sprite.flip_h = to_player.x < 0.0

	if can_reach(_target, attack_range):
		if _cooldown <= 0.0:
			_state = State.ATTACKING
			_attack_direction = to_player.normalized()
			velocity = Vector2.ZERO
			sprite.play(&"attack")
		else:
			_idle()
		return

	velocity = to_player.normalized() * speed
	move_and_slide()
	sprite.play(&"move" if get_real_velocity().length_squared() > 1.0 else &"idle")


func _idle() -> void:
	velocity = Vector2.ZERO
	sprite.play(&"idle")


func _strike() -> void:
	if not is_instance_valid(_target) or not can_reach(_target, attack_range):
		return

	var to_player := (_target.global_position - global_position).normalized()
	if _attack_direction.dot(to_player) >= 0.0:
		_target.health.take_damage(attack_damage)


func _on_frame_changed() -> void:
	if _state == State.ATTACKING and sprite.animation == &"attack" and sprite.frame in hit_frames:
		_hit_pending = true


func _on_animation_finished() -> void:
	if _state == State.ATTACKING:
		_cooldown = attack_cooldown
	if _state == State.ATTACKING or _state == State.HURT:
		_state = State.READY


func _on_damaged() -> void:
	_state = State.HURT
	_hit_pending = false
	velocity = Vector2.ZERO
	sprite.stop()
	sprite.play(&"hurt")


func _on_died() -> void:
	_state = State.DEAD
	_hit_pending = false
	velocity = Vector2.ZERO
	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)
	set_physics_process(false)
	var animation := &"death"
	if sprite.sprite_frames.has_animation(&"death_alt") and randf() < 0.5:
		animation = &"death_alt"
	sprite.play(animation)
