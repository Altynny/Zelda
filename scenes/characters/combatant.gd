class_name Combatant
extends CharacterBody2D

const WALL_LAYER := 1
const CRATE_LAYER := 8

@onready var health: CombatHealth = $Health


func can_reach(target: CollisionObject2D, distance: float) -> bool:
	var target_health := target.get_node_or_null("Health") as CombatHealth
	if target_health == null or not target_health.is_alive():
		return false
	if global_position.distance_squared_to(target.global_position) > distance * distance:
		return false

	var query := PhysicsRayQueryParameters2D.create(
		global_position, target.global_position, WALL_LAYER | CRATE_LAYER, [target.get_rid()]
	)
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()
