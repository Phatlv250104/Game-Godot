extends Area2D

@export var item_texture: Texture2D

var player_near = false
var opened = false

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _process(delta):

	if player_near and Input.is_action_just_pressed("interact"):
		open_chest()

func _on_body_entered(body):
	if body.is_in_group("player"):
		player_near = true

func _on_body_exited(body):
	if body.is_in_group("player"):
		player_near = false


func open_chest():

	var chest_ui = get_tree().get_first_node_in_group("chest_ui")

	if chest_ui.visible:
		chest_ui.visible = false
		return

	chest_ui.open_chest(item_texture)
