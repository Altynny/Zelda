extends Area2D

@export_range(1, 12, 1, "or_greater") var heal_amount := 2

var _player: DungeonPlayer
var _collected := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body is DungeonPlayer:
		_player = body
		_player.health.changed.connect(_on_health_changed)
		_try_collect()


func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player.health.changed.disconnect(_on_health_changed)
		_player = null


func _on_health_changed(_current: int, _maximum: int) -> void:
	_try_collect.call_deferred()


func _try_collect() -> void:
	if _collected or not is_instance_valid(_player):
		return

	_collected = true
	if _player.health.heal(heal_amount):
		queue_free()
	else:
		_collected = false
