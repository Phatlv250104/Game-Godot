extends CharacterBody2D

# =====================
# CONFIG
# =====================
const SPEED := 300.0

@export var max_hp := 10
@export var attack_cooldown := 0.3
@export var respawn_time := 2.0

# =====================
# STATE
# =====================
var hp := 0
var current_ore = null
var can_attack := true
var is_dead := false

var last_direction := "down"
var facing_right := true

# =====================
# NODES
# =====================
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var mine_area: Area2D = $MineArea
@onready var attack_area: Area2D = $AttackArea

@onready var camera: Camera2D = $Camera2D

# INVENTORY
@onready var inventory_ui = $UI/InventoryUI
@onready var chest_ui = get_tree().get_first_node_in_group("chest_ui")

# HP BAR
@onready var hp_bar = $UI/HPBar


# =====================
# READY
# =====================
func _ready():
	add_to_group("player")

	hp = max_hp

	# LOAD
	if Global.next_spawn != Vector2.ZERO:
		global_position = Global.next_spawn
		Global.next_spawn = Vector2.ZERO
	else:
		Global.load_player(self)

	hp_bar.max_value = max_hp
	hp_bar.value = hp

	await get_tree().process_frame
	set_camera_limits()

	mine_area.area_entered.connect(_on_mine_area_entered)
	mine_area.area_exited.connect(_on_mine_area_exited)

	anim.play("idle_down")
	inventory_ui.visible = false


# =====================
# SAVE
# =====================
func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		print("💾 Auto Save khi thoát game")
		save_data()
		Global.save_to_file()

func save_data():
	Global.save_player(self)


# =====================
# CAMERA
# =====================
func set_camera_limits():

	var main = get_tree().current_scene
	var container = main.get_node("MapContainer")

	if container.get_child_count() == 0:
		print("❌ Chưa có map")
		return

	var map = container.get_child(0)
	var map_layer = map.find_child("GroundLayer", true, false)

	if map_layer and map_layer is TileMapLayer and camera:

		var rect = map_layer.get_used_rect()
		var tile_size = map_layer.tile_set.tile_size

		camera.limit_left = int(rect.position.x * tile_size.x)
		camera.limit_top = int(rect.position.y * tile_size.y)
		camera.limit_right = int(rect.end.x * tile_size.x)
		camera.limit_bottom = int(rect.end.y * tile_size.y)

		camera.limit_smoothed = true
	else:
		print("❌ Không tìm thấy GroundLayer")


# =====================
# DI CHUYỂN
# =====================
func _physics_process(delta):

	# 🔥 FIX: khi mở puzzle thì đứng yên
	if get_tree().paused:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if is_dead:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var direction := Vector2.ZERO

	direction.x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	direction.y = Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")

	if direction != Vector2.ZERO:
		direction = direction.normalized()
	else:
		# SỬA TẠI ĐÂY: Giúp lực đẩy lùi giảm dần tự nhiên thay vì khựng lại ngay
		velocity = velocity.move_toward(Vector2.ZERO, 1000 * delta)

	velocity = direction * SPEED
	move_and_slide()

	update_animation(direction)


# =====================
# ANIMATION
# =====================
func update_animation(dir: Vector2):

	if dir != Vector2.ZERO:

		if abs(dir.y) > abs(dir.x):

			if dir.y < 0:
				anim.play("walk_up")
				last_direction = "up"
			else:
				anim.play("walk_down")
				last_direction = "down"

		else:
			anim.play("walk_side")
			last_direction = "side"

			anim.flip_h = dir.x < 0
			facing_right = dir.x > 0

	else:
		match last_direction:
			"up":
				anim.play("walk_up")
				anim.frame = 0
			"down":
				anim.play("idle_down")
			"side":
				anim.play("walk_side")
				anim.frame = 0
				anim.flip_h = not facing_right


# =====================
# INPUT
# =====================
func _input(event):

	# 🔥 FIX: chặn toàn bộ input khi mở puzzle
	if get_tree().paused:
		return

	if is_dead:
		return

	if Input.is_action_just_pressed("inventory"):
		inventory_ui.visible = !inventory_ui.visible

	if event is InputEventMouseButton and event.pressed:

		if event.button_index == MOUSE_BUTTON_RIGHT:

			if current_ore:
				if current_ore.has_method("mine"):
					current_ore.mine()
				elif current_ore.has_method("hit"):
					current_ore.hit()

		if event.button_index == MOUSE_BUTTON_LEFT:
			attack()

	if event.is_action_pressed("ui_accept"):
		var item = preload("res://assets/sprites/QuangSat-removebg-preview.png")
		inventory_ui.add_item(item)


# =====================
# ATTACK
# =====================
func attack():

	if get_tree().paused:
		return

	if not can_attack or is_dead:
		return

	can_attack = false

	for area in attack_area.get_overlapping_areas():
		var target = area.get_parent()
		if target.has_method("take_damage"):
			target.take_damage(1)

	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true


# =====================
# DAMAGE
# =====================
func take_damage(dmg := 1):

	if is_dead:
		return

	hp -= dmg
	hp_bar.value = hp
	
	# HIỆU ỨNG: Chớp đỏ khi bị trúng đòn
	var tween = create_tween()
	tween.tween_property(anim, "modulate", Color.RED, 0.1)
	tween.tween_property(anim, "modulate", Color.WHITE, 0.1)

	if hp <= 0:
		die()


# =====================
# DIE / RESPAWN
# =====================
func die():

	if is_dead:
		return

	is_dead = true
	hp = 0
	velocity = Vector2.ZERO

	for label in get_tree().get_nodes_in_group("die_label"):
		label.visible = true

	await get_tree().create_timer(respawn_time).timeout
	respawn()


func respawn():

	var spawn = get_tree().get_first_node_in_group("spawn_point")

	if spawn:
		global_position = spawn.global_position

	hp = max_hp
	hp_bar.value = hp

	is_dead = false

	for label in get_tree().get_nodes_in_group("die_label"):
		label.visible = false

	anim.play("idle_down")


# =====================
# MINE AREA
# =====================
func _on_mine_area_entered(area):

	var obj = area.get_parent()

	if obj.has_method("mine") or obj.has_method("hit"):
		current_ore = obj


func _on_mine_area_exited(area):

	if area.get_parent() == current_ore:
		current_ore = null
