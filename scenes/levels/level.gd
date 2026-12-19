class_name DungeonRoom
extends Node2D

@export var doorways: Array[DungeonDoorway]

@onready var camera_anchor: Marker2D = $CameraAnchor
@onready var _floor: TileMapLayer = $Floor
@onready var _floor_bounds := Rect2(
	Vector2(_floor.get_used_rect().position * _floor.tile_set.tile_size),
	Vector2(_floor.get_used_rect().size * _floor.tile_set.tile_size)
)


func contains_world_point(point: Vector2) -> bool:
	return _floor_bounds.has_point(_floor.to_local(point))
