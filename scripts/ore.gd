extends Node2D

@export var max_hp := 20
@export var drop_scene: PackedScene

var hp := 0

@onready var block_body: StaticBody2D = $StaticBody2D
@onready var sprite: Sprite2D = $Sprite2D

func _ready():
	hp = max_hp

func mine():
	hp -= 1
	print("Ore HP:", hp)

	if hp <= 0:
		break_ore()

func break_ore():
	# Rơi item
	if drop_scene:
		var item = drop_scene.instantiate()
		item.global_position = global_position
		get_parent().add_child(item)

	# Xóa vật cản → player đi xuyên
	block_body.queue_free()

	queue_free()
