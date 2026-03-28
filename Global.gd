extends Node

var player_hp = 10
var player_pos_by_map = {}
var current_map = ""
var has_save = false

var inventory_data = []
var world_state = {}
var next_spawn = Vector2.ZERO


# =====================
func save_player(player):
	player_hp = player.hp
	
	current_map = get_tree().current_scene.scene_file_path
	player_pos_by_map[current_map] = player.global_position
	
	if player.inventory_ui.has_method("get_items"):
		inventory_data = player.inventory_ui.get_items()
	
	has_save = true


# =====================
func load_player(player):
	if has_save:
		player.hp = max(player_hp, 1)
		
		if current_map in player_pos_by_map:
			player.global_position = player_pos_by_map[current_map]
		
		if inventory_data.size() > 0:
			player.inventory_ui.load_items(inventory_data)


# =====================
# 🔥 FIX QUAN TRỌNG NHẤT
func respawn_drops(node):

	if "unique_id" in node:

		var id = node.unique_id
		var state = world_state.get(id)

		if state == "dropped":

			if node.has_method("spawn_drop"):
				node.spawn_drop()

			node.queue_free()

	for child in node.get_children():
		respawn_drops(child)



# =====================
func transition_to_scene(target_path: String, spawn_pos: Vector2):

	var main = get_tree().current_scene
	var container = main.get_node("MapContainer")

	# ===== FADE IN =====
	var fade_scene = load("res://scenes/fade.tscn")
	var fade = fade_scene.instantiate()
	get_tree().root.add_child(fade)

	await fade.fade_in()

	# ===== XÓA MAP CŨ =====
	for child in container.get_children():
		child.queue_free()

	# ===== LOAD MAP MỚI =====
	var map = load(target_path).instantiate()
	container.add_child(map)

	await get_tree().process_frame

	# ===== RESTORE WORLD =====
	respawn_drops(map)

	# ===== SET PLAYER =====
	var player = main.get_node("Player")
	player.global_position = spawn_pos

	player.set_camera_limits()

	# ===== FADE OUT =====
	await fade.fade_out()
	fade.queue_free()
