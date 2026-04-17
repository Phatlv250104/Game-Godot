extends Node2D

func _ready():

	if Global.has_loaded_scene:
		return

	Global.has_loaded_scene = true

	Global.load_from_file()

	# 🔥 DEBUG
	print("SAVE MAP:", Global.current_map)

	if Global.has_save and Global.current_map != "":
		await Global.transition_to_scene(Global.current_map, Vector2.ZERO)
	else:
		var map = load("res://scenes/game.tscn").instantiate()
		$MapContainer.add_child(map)
