class_name Combatant
extends CharacterBody2D

const WALL_LAYER := 1

@onready var health: CombatHealth = $Health


func can_reach(target: Combatant, distance: float) -> bool:
	if not target.health.is_alive() or global_position.distance_squared_to(target.global_position) > distance * distance:
		return false

	var query := PhysicsRayQueryParameters2D.create(global_position, target.global_position, WALL_LAYER)
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()
