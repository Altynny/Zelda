class_name DungeonDoorway
extends Area2D

signal player_crossed(doorway: DungeonDoorway)

@export var paired_door: DungeonDoorway

@onready var threshold: CollisionShape2D = $Threshold

var _player: DungeonPlayer
var _previous_position: Vector2


func _ready() -> void:
	set_physics_process(false)


func _on_body_entered(body: Node2D) -> void:
	if body is DungeonPlayer:
		_player = body
		_previous_position = body.global_position
		set_physics_process(true)


func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null
		set_physics_process(false)


func _physics_process(_delta: float) -> void:
	if not is_instance_valid(_player):
		set_physics_process(false)
		return

	var position_after_move := _player.global_position
	var crossed := _crossed_outward(_previous_position, position_after_move)
	_previous_position = position_after_move
	if crossed:
		player_crossed.emit(self)


func _crossed_outward(from_position: Vector2, to_position: Vector2) -> bool:
	var start := threshold.to_local(from_position)
	var end := threshold.to_local(to_position)
	if start.x > 0.0 or end.x <= 0.0:
		return false

	var crossing := -start.x / (end.x - start.x)
	var crossing_y := lerpf(start.y, end.y, crossing)
	var rectangle := threshold.shape as RectangleShape2D
	return absf(crossing_y) <= rectangle.size.y * 0.5
