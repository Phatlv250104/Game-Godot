extends Node

var player_hp = 10
var player_pos_by_map = {}
var current_map = ""
var has_save = false

var inventory_data = []
var world_state = {}
var next_spawn = Vector2.ZERO
var has_loaded_scene = false


# =====================
# SAVE PLAYER
# =====================
func save_player(player):

	player_hp = player.hp

	# 🔥 LƯU POSITION THEO MAP HIỆN TẠI
	if current_map != "":
		player_pos_by_map[current_map] = player.global_position

	# INVENTORY
	if player.inventory_ui.has_method("get_items"):
		inventory_data = player.inventory_ui.get_items()

	has_save = true


# =====================
# LOAD PLAYER
# =====================
func load_player(player):

	if has_save:

		player.hp = max(player_hp, 1)

		# 🔥 SET POSITION ĐÚNG MAP
		if current_map in player_pos_by_map:
			player.global_position = player_pos_by_map[current_map]

		# INVENTORY
		if inventory_data.size() > 0:
			player.inventory_ui.load_items(inventory_data)


# =====================
# 🔥 FIX DROPS
# =====================
func respawn_drops(node):

	if "unique_id" in node:

		var id = node.unique_id
		var state = world_state.get(id)

		if typeof(state) == TYPE_DICTIONARY:

			if state.get("state") == "dropped" or state.get("state") == "cut":

				var pos = state["pos"]

				if typeof(pos) == TYPE_STRING:
					var parts = pos.split(",")
					pos = Vector2(parts[0].to_float(), parts[1].to_float())

				elif typeof(pos) == TYPE_DICTIONARY:
					pos = Vector2(pos["x"], pos["y"])

				elif typeof(pos) == TYPE_VECTOR2:
					pos = pos

				if node.has_method("spawn_drop"):
					node.spawn_drop(pos)

				node.queue_free()

	for child in node.get_children():
		respawn_drops(child)


# =====================
# 🔥 CHUYỂN MAP (FIX CHÍNH Ở ĐÂY)
# =====================
func transition_to_scene(target_path: String, spawn_pos: Vector2):

	# 🔥 LƯU MAP ĐÚNG
	current_map = target_path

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

	await get_tree().process_frame

	# ===== LOAD MAP MỚI =====
	var map = load(target_path).instantiate()
	container.add_child(map)

	await get_tree().process_frame

	# ===== RESTORE WORLD =====
	respawn_drops(map)

	# ===== SET PLAYER =====
	var player = main.get_node("Player")

	if spawn_pos != Vector2.ZERO:
		player.global_position = spawn_pos
	else:
		load_player(player)

	player.set_camera_limits()

	# ===== FADE OUT =====
	await fade.fade_out()
	fade.queue_free()


# =====================
# SAVE FILE
# =====================
func save_to_file():

	var pos_fixed = {}

	for map in player_pos_by_map:
		var p = player_pos_by_map[map]
		pos_fixed[map] = { "x": p.x, "y": p.y }

	var data = {
		"hp": player_hp,
		"pos": pos_fixed,
		"map": current_map,
		"inventory": inventory_data,
		"world": world_state
	}

	var file = FileAccess.open("user://save.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()


# =====================
# LOAD FILE
# =====================
func load_from_file():

	if not FileAccess.file_exists("user://save.json"):
		return

	var file = FileAccess.open("user://save.json", FileAccess.READ)
	var data = JSON.parse_string(file.get_as_text())
	file.close()

	if data:

		player_hp = data["hp"]
		player_pos_by_map.clear()

		for map in data["pos"]:
			var p = data["pos"][map]
			player_pos_by_map[map] = Vector2(p["x"], p["y"])

		current_map = data["map"]
		inventory_data = data["inventory"]
		world_state = data["world"]

		has_save = true


# =====================
# RESET
# =====================
func reset_all():

	player_hp = 10
	player_pos_by_map.clear()
	current_map = ""
	has_save = false
	inventory_data.clear()
	world_state.clear()

	has_loaded_scene = false
