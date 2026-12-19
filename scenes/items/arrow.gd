class_name DungeonArrow
extends Node2D

const ENEMY_LAYER := 4

@export var speed := 490.0
@export var lifetime := 0.9
@export_range(1.0, 32.0, 1.0) var hit_radius := 12.0

var damage := 1
var direction := Vector2.RIGHT
var _remaining: float
var _sweep := CapsuleShape2D.new()
var _target_query := PhysicsShapeQueryParameters2D.new()


func _ready() -> void:
	_remaining = lifetime
	_sweep.radius = hit_radius
	_target_query.shape = _sweep
	_target_query.collision_mask = ENEMY_LAYER | Combatant.CRATE_LAYER
	# The supplied arrow points down in its texture.
	global_rotation = direction.angle() - PI * 0.5


func _physics_process(delta: float) -> void:
	var start := global_position
	var finish := start + direction * speed * minf(delta, _remaining)
	var space := get_world_2d().direct_space_state
	var wall_query := PhysicsRayQueryParameters2D.create(start, finish, Combatant.WALL_LAYER)
	wall_query.hit_from_inside = true
	var wall := space.intersect_ray(wall_query)
	if not wall.is_empty():
		finish = wall.position

	var target := _find_target(space, start, finish)
	if target != null:
		target.take_damage(damage)
	if target != null or not wall.is_empty():
		queue_free()
		return

	global_position = finish
	_remaining -= delta
	if _remaining <= 0.0:
		queue_free()


func _find_target(space: PhysicsDirectSpaceState2D, start: Vector2, finish: Vector2) -> CombatHealth:
	_sweep.mid_height = start.distance_to(finish)
	_target_query.transform = Transform2D(global_rotation, start.lerp(finish, 0.5))

	var nearest: CombatHealth
	var nearest_distance := INF
	for hit in space.intersect_shape(_target_query):
		var body := hit.collider as CollisionObject2D
		if body == null:
			continue
		var body_health := body.get_node_or_null("Health") as CombatHealth
		if body_health == null or not body_health.is_alive():
			continue

		var distance := start.distance_squared_to(body.global_position)
		if distance >= nearest_distance:
			continue

		# Check cover because the wider hit area can overlap nearby obstacles.
		var sight := PhysicsRayQueryParameters2D.create(
			start, body.global_position, Combatant.WALL_LAYER | Combatant.CRATE_LAYER, [body.get_rid()]
		)
		sight.hit_from_inside = true
		if space.intersect_ray(sight).is_empty():
			nearest = body_health
			nearest_distance = distance

	return nearest
