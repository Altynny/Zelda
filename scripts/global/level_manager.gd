extends Node

var current_scene: Node = null
var spawnpoint: Vector2 = Vector2.ZERO

func _ready():
	var root = get_tree().root
	# Using a negative index counts from the end, so this gets the last child node of `root`.
	current_scene = root.get_child(-1)


func goto_coords(path: String, coords: Vector2):
	
	spawnpoint = coords
	_deferred_goto_scene.call_deferred(path)


func _deferred_goto_scene(path: String):
	# It is now safe to remove the current scene.
	current_scene.free()

	# Load the new scene.
	var s = ResourceLoader.load(path)

	# Instance the new scene.
	current_scene = s.instantiate()

	# Add it to the active scene, as child of root.
	get_tree().root.add_child(current_scene)

	# Optionally, to make it compatible with the SceneTree.change_scene_to_file() API.
	get_tree().current_scene = current_scene
