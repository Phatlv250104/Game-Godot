extends Node

# =====================
# 🎵 BGM
# =====================
var bgm_player

func _ready():
	bgm_player = AudioStreamPlayer.new()
	add_child(bgm_player)

	bgm_player.stream = preload("res://assets/music/thefatrat-epic-128-ytshorts.savetube.me.mp3")
	bgm_player.volume_db = -15
	bgm_player.autoplay = true
	bgm_player.stream.loop = true

	bgm_player.play()

# =====================
# DỮ LIỆU GAME BẢN
# =====================
var player_hp = 10
var player_hunger = 100
var player_oxygen = 10.0 # QUẢN LÝ LƯU TRỮ CHỈ SỐ OXI TRÊN GLOBAL
var player_pos_by_map = {}
var current_map = ""
var has_save = false
var is_transitioning = false # BIẾN ĐÓNG BĂNG THỜI GIAN KHI CHUYỂN CẢNH

var inventory_data = []
var world_state = {}
var next_spawn = Vector2.ZERO
var has_loaded_scene = false

# --- Dữ liệu Chế Tạo & Nhiệm Vụ ---
var has_learned_mask_recipe : bool = true 
var has_oxygen_mask : bool = false          # 🔥 Biến check xem Player đã có Mặt nạ Oxi chưa
var is_oxygen_machine_fixed : bool = false # KHỞI TẠO SẴN TRÁNH LỖI NIL TRÊN TOÀN HỆ THỐNG

# 🔥 CÁC BIẾN MÊ CUNG (Maze) ĐỂ HIỆN BƯỚM VÀ CHUYỂN MAP
var maze_completed : bool = false     # Đã giải xong mê cung hay chưa
var is_inside_maze : bool = false     # Trạng thái đang ở trong mê cung
var current_maze_step : int = 1       # Bước hiện tại
# 🦋 ĐÂY LÀ ĐƯỜNG ĐI ĐÚNG: Bạn có thể sửa thứ tự này theo ý muốn
var maze_sequence : Array = ["Up", "Right", "Left", "Down"] 
var maze_entry_source = ""
var target_spawn_id = ""
var maze_fail_scene = ""
var maze_fail_pos = Vector2.ZERO

# --- Biến quản lý cổng End Game ---
var portal_fragments_installed : int = 0
var is_portal_fixed : bool = false

# 🔥 THÊM HÀM XÓA SAVE: Để xóa file và reset biến khi phá đảo
func delete_save_file():
	var path = "user://save.json"
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
		print("DEBUG: Đã xóa file save thành công!")
	reset_all()

# =====================
# HÀM HỖ TRỢ CHẾ TẠO
# =====================
func get_item_count(item_name: String) -> int:
	var count = 0
	for item in inventory_data:
		if item != null and item.get("name") == item_name:
			count += item.get("count", 1)
	return count

func remove_material(item_name: String, amount: int):
	var needed = amount
	for i in range(inventory_data.size() - 1, -1, -1):
		var item = inventory_data[i]
		if item != null and item.get("name") == item_name:
			var qty = item.get("count", 1)
			if qty > needed:
				inventory_data[i]["count"] -= needed
				needed = 0
			else:
				needed -= qty
				inventory_data.remove_at(i)
		if needed <= 0: break

# =====================
# SAVE / LOAD PLAYER
# =====================
func save_player(player):
	player_hp = player.hp
	if "hunger" in player:
		player_hunger = player.hunger
	if "oxygen" in player:
		player_oxygen = player.oxygen

	if current_map != "":
		player_pos_by_map[current_map] = player.global_position

	if player.inventory_ui.has_method("get_items"):
		inventory_data = player.inventory_ui.get_items()

	has_save = true

func load_player(player):
	if has_save:
		player.hp = max(player_hp, 1)
		if "hunger" in player:
			player.hunger = player_hunger
			
		if "oxygen" in player:
			# 🔥 SỬA: Bỏ hoàn toàn việc check tên Map "oxi" hay "game"
			# Chỉ khi đã dùng mặt nạ mới được 300s, còn lại mặc định 10s
			if has_oxygen_mask:
				player.max_oxygen = 300.0
			else:
				player.max_oxygen = 10.0
				
			player.oxygen = player_oxygen

		if current_map in player_pos_by_map:
			player.global_position = player_pos_by_map[current_map]

		if inventory_data.size() > 0:
			player.inventory_ui.load_items(inventory_data)

# =====================
# 🔥 FIX DROPS
# =====================
func respawn_drops(container):

	for id in world_state.keys():
		var data = world_state[id]
		if typeof(data) != TYPE_DICTIONARY: continue
		if data.get("state") != "dropped": continue
		if data.get("scene") != current_map: continue

		var existed = false
		for child in container.get_children():
			if "unique_id" in child:
				if child.unique_id == id:
					existed = true
					break
		if existed: continue

		var item_scene = preload("res://scenes/item_drop.tscn")
		var item = item_scene.instantiate()
		if ResourceLoader.exists(data["item_path"]):
			item.item_texture = load(data["item_path"])
		item.unique_id = id
		item.global_position = Vector2(data["pos"]["x"], data["pos"]["y"])
		container.add_child(item)

	_process_existing_nodes(container)

func _process_existing_nodes(node):
	if "unique_id" in node:
		var id = node.unique_id
		var state = world_state.get(id)
		if typeof(state) == TYPE_DICTIONARY:
			if state.get("state") == "dead":
				node.queue_free()
				return
			if state.get("state") == "picked":
				node.queue_free()
				return
	for child in node.get_children():
		_process_existing_nodes(child)

# =====================
# 🔥 CHUYỂN MAP
# =====================
func transition_to_scene(target_path: String, spawn_pos: Vector2):
	# 🔥 Bước 1: Khóa chuyển cảnh
	is_transitioning = true 
	current_map = target_path
	var main = get_tree().current_scene
	
	if main and main.has_method("_check_oxygen_visibility"):
		main._check_oxygen_visibility()
		
	var container = main.get_node("MapContainer")
	var fade_scene = load("res://scenes/fade.tscn")
	var fade = fade_scene.instantiate()
	get_tree().root.add_child(fade)

	await fade.fade_in()
	for child in container.get_children():
		child.queue_free()
	await get_tree().process_frame

	var map = load(target_path).instantiate()
	container.add_child(map)
	await get_tree().process_frame
	respawn_drops(map)

	var player = main.get_node("Player")
	if spawn_pos != Vector2.ZERO:
		player.global_position = spawn_pos
	else:
		load_player(player)

	if player.has_method("set_camera_limits"):
		player.set_camera_limits()

	if main and main.has_method("_check_oxygen_visibility"):
		main._check_oxygen_visibility()
	if main and main.has_method("_setup_player_hud_connections"):
		main._setup_player_hud_connections()

	await fade.fade_out()
	fade.queue_free()
	
	# 🔥 Bước cuối: Mở khóa chuyển cảnh sau khi mọi thứ đã xong
	is_transitioning = false 


# =====================
# SAVE / LOAD FILE
# =====================
func save_to_file():
	var pos_fixed = {}
	for map in player_pos_by_map:
		var p = player_pos_by_map[map]
		pos_fixed[map] = {"x": p.x, "y": p.y}

	var data = {
		"hp": player_hp,
		"hunger": player_hunger,
		"oxygen": player_oxygen,
		"pos": pos_fixed,
		"map": current_map,
		"inventory": inventory_data,
		"world": world_state,
		"learned_mask_recipe": has_learned_mask_recipe, 
		"has_oxygen_mask": has_oxygen_mask,
		"maze_completed": maze_completed,             # 🔥 Lưu trạng thái mê cung
		"portal_fragments": portal_fragments_installed, # 🔥 Lưu trạng thái mảnh cổng
		"is_portal_fixed": is_portal_fixed             # 🔥 Lưu trạng thái cổng lành
	}

	var file = FileAccess.open("user://save.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()

func load_from_file():
	if not FileAccess.file_exists("user://save.json"): return
	var file = FileAccess.open("user://save.json", FileAccess.READ)
	var data = JSON.parse_string(file.get_as_text())
	file.close()

	if data:
		player_hp = data["hp"]
		player_hunger = data.get("hunger", 100)
		player_oxygen = data.get("oxygen", 10.0)
		player_pos_by_map.clear()
		for map in data["pos"]:
			var p = data["pos"][map]
			player_pos_by_map[map] = Vector2(p["x"], p["y"])
		current_map = data["map"]
		inventory_data = data["inventory"]
		world_state = data["world"]
		has_learned_mask_recipe = data.get("learned_recipe", true) 
		has_oxygen_mask = data.get("has_oxygen_mask", false) 
		maze_completed = data.get("maze_completed", false)             # 🔥 Load mê cung
		portal_fragments_installed = data.get("portal_fragments", 0)     # 🔥 Load mảnh cổng
		is_portal_fixed = data.get("is_portal_fixed", false)             # 🔥 Load cổng lành
		has_save = true

func reset_all():
	player_hp = 10
	player_hunger = 100
	player_oxygen = 10.0
	player_pos_by_map.clear()
	current_map = ""
	has_save = false
	inventory_data.clear()
	world_state.clear()
	has_learned_mask_recipe = true 
	has_oxygen_mask = false
	maze_completed = false # 🔥 Reset mê cung
	current_maze_step = 1
	portal_fragments_installed = 0
	is_portal_fixed = false
	has_loaded_scene = false
