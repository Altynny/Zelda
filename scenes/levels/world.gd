extends Node2D

const HealthHearts = preload("res://scenes/ui/health_hearts.gd")

@export var starting_room: DungeonRoom
@export_range(0.1, 2.0, 0.01) var transition_duration := 0.25

@onready var camera: Camera2D = $Camera2D
@onready var player: DungeonPlayer = $Player
@onready var health_hearts: HealthHearts = $HUD/HealthHearts
@onready var defeat_menu: Control = $HUD/DefeatMenu
@onready var restart_button: Button = defeat_menu.get_node("%RestartButton")

var active_room: DungeonRoom
var _camera_tween: Tween


func _ready() -> void:
	active_room = starting_room
	camera.global_position = active_room.camera_anchor.global_position
	camera.reset_smoothing()
	player.health.changed.connect(health_hearts.update_health)
	player.health.died.connect(_on_player_died)
	restart_button.pressed.connect(_restart)
	health_hearts.update_health(player.health.current, player.health.max_health)

	for child in get_children():
		if child is DungeonRoom:
			for doorway in child.doorways:
				if doorway == null:
					push_error("Room %s has an unassigned doorway." % child.name)
					continue
				doorway.player_crossed.connect(_on_doorway_crossed)


func _on_doorway_crossed(doorway: DungeonDoorway) -> void:
	if doorway.get_parent() != active_room or doorway.paired_door == null:
		return

	var next_room := doorway.paired_door.get_parent() as DungeonRoom
	if next_room != null and next_room != active_room:
		_focus_room(next_room)


func _focus_room(room: DungeonRoom) -> void:
	active_room = room
	if _camera_tween:
		_camera_tween.kill()

	_camera_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_camera_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_camera_tween.tween_property(
		camera, "global_position", room.camera_anchor.global_position, transition_duration
	)



func _on_player_died() -> void:
	get_tree().paused = true
	defeat_menu.show()
	restart_button.grab_focus()


func _restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
