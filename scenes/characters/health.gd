class_name CombatHealth
extends Node

signal changed(current: int, maximum: int)
signal damaged
signal died

@export_range(1, 100, 1, "or_greater") var max_health := 6
@export_range(0.0, 3.0, 0.05, "or_greater") var invulnerability_duration := 0.0

var current: int
var invulnerability_remaining := 0.0


func _ready() -> void:
	current = max_health
	set_physics_process(false)


func _physics_process(delta: float) -> void:
	invulnerability_remaining = maxf(0.0, invulnerability_remaining - delta)
	if invulnerability_remaining == 0.0:
		set_physics_process(false)


func is_alive() -> bool:
	return current > 0


func take_damage(amount: int) -> void:
	if amount <= 0 or not is_alive() or invulnerability_remaining > 0.0:
		return

	current = maxi(0, current - amount)
	if is_alive() and invulnerability_duration > 0.0:
		invulnerability_remaining = invulnerability_duration
		set_physics_process(true)
	changed.emit(current, max_health)
	if is_alive():
		damaged.emit()
	else:
		died.emit()

func heal(amount: int) -> bool:
	if amount <= 0 or not is_alive() or current >= max_health:
		return false

	current = mini(max_health, current + amount)
	changed.emit(current, max_health)
	return true
