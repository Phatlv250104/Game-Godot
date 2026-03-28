extends Control

@onready var grid = $Panel/GridContainer
var player = null

func _ready():

	for slot in grid.get_children():
		slot.gui_input.connect(_on_slot_clicked.bind(slot))

	visible = false


func open_chest(item_texture):

	visible = true

	for slot in grid.get_children():

		var icon = slot.get_node("TextureRect")

		if icon.texture == null:
			icon.texture = item_texture
			break


func _on_slot_clicked(event, slot):

	if event is InputEventMouseButton and event.pressed:

		var icon = slot.get_node("TextureRect")

		if icon.texture != null:

			var inventory = get_tree().get_first_node_in_group("inventory")

			inventory.add_item(icon.texture)

			icon.texture = null
