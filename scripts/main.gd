extends Node2D

func _ready():
	var map = load("res://scenes/game.tscn").instantiate()
	$MapContainer.add_child(map)
