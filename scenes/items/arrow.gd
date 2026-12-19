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
var _enemy_query := PhysicsShapeQueryParameters2D.new()


func _ready() -> void:
	_remaining = lifetime
	_sweep.radius = hit_radius
	_enemy_query.shape = _sweep
	_enemy_query.collision_mask = ENEMY_LAYER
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
		target.health.take_damage(damage)
	if target != null or not wall.is_empty():
		queue_free()
		return

	global_position = finish
	_remaining -= delta
	if _remaining <= 0.0:
		queue_free()


func _find_target(space: PhysicsDirectSpaceState2D, start: Vector2, finish: Vector2) -> Combatant:
	_sweep.mid_height = start.distance_to(finish)
	_enemy_query.transform = Transform2D(global_rotation, start.lerp(finish, 0.5))

	var nearest: Combatant
	var nearest_distance := INF
	for hit in space.intersect_shape(_enemy_query):
		var enemy := hit.collider as Combatant
		if enemy == null or not enemy.health.is_alive():
			continue

		var distance := start.distance_squared_to(enemy.global_position)
		if distance >= nearest_distance:
			continue

		# The wider enemy hit area can overlap a nearby wall or corner.
		var sight := PhysicsRayQueryParameters2D.create(start, enemy.global_position, Combatant.WALL_LAYER)
		sight.hit_from_inside = true
		if space.intersect_ray(sight).is_empty():
			nearest = enemy
			nearest_distance = distance

	return nearest
