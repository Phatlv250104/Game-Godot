extends Node2D

@export var patrol_speed := 60.0
@export var chase_speed := 95.0 
@export var max_hp := 3
@export var attack_cooldown := 1.0
@export var unique_id = ""

@export var wait_time := 0.5
@export var move_duration := 2.0

@export var knockback_speed := 400.0
@export var knockback_duration := 0.3
var knockback_timer := 0.0
var knockback_dir := Vector2.ZERO

var move_timer := 0.0
var wait_timer := 0.0
var is_moving := false
var move_dir := Vector2.ZERO

var hp := 0
var player: CharacterBody2D = null
var can_attack := true
var spawn_position: Vector2
var returning := false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var detect_area: Area2D = $DetectionArea
@onready var detection_shape: CollisionShape2D = $DetectionArea/CollisionShape2D
@onready var attack_area: Area2D = $AttackArea
@onready var ray: RayCast2D = $RayCastRight

func _ready():
	if unique_id == "":
		unique_id = "slime_" + str(global_position)

	var state = Global.world_state.get(unique_id)
	if typeof(state) == TYPE_DICTIONARY:
		if state.get("state") == "dead":
			queue_free()
			return

	hp = max_hp
	spawn_position = global_position
	wait_timer = wait_time

	detect_area.body_entered.connect(_on_player_detected)
	detect_area.body_exited.connect(_on_player_lost)

func _physics_process(delta):
	if knockback_timer > 0:
		knockback_timer -= delta
		ray.target_position = knockback_dir * 20
		ray.force_raycast_update()
		if not ray.is_colliding():
			position += knockback_dir * knockback_speed * delta
		return

	if player:
		returning = false
		chase_player(delta)
		try_attack()
	elif returning:
		return_to_spawn(delta)
	else:
		patrol(delta)

func patrol(delta):
	if is_moving:
		move_timer -= delta
		ray.target_position = move_dir * 20
		ray.force_raycast_update()
		if ray.is_colliding():
			stop_and_return()
			return
		position += move_dir * patrol_speed * delta
		if move_dir.x != 0:
			sprite.flip_h = move_dir.x < 0
		if move_timer <= 0:
			stop_and_return()
	else:
		wait_timer -= delta
		if wait_timer <= 0:
			start_random_move()

func start_random_move():
	is_moving = true
	move_timer = move_duration
	var directions = [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]
	move_dir = directions.pick_random()

func stop_and_return():
	is_moving = false
	wait_timer = wait_time
	returning = true

func chase_player(delta):
	if not is_instance_valid(player):
		player = null
		returning = true
		return
	var dir := (player.global_position - global_position).normalized()
	ray.target_position = dir * 20
	ray.force_raycast_update()
	if not ray.is_colliding():
		position += dir * chase_speed * delta
		sprite.flip_h = dir.x < 0

func return_to_spawn(delta):
	var dir_vec := spawn_position - global_position
	if dir_vec.length() < 2:
		global_position = spawn_position
		returning = false
		return
	var dir = dir_vec.normalized()
	ray.target_position = dir * 20
	ray.force_raycast_update()
	if ray.is_colliding():
		returning = false
		return
	position += dir * patrol_speed * delta
	sprite.flip_h = dir.x < 0

func try_attack():
	if not can_attack: return
	for body in attack_area.get_overlapping_bodies():
		if body.is_in_group("player"):
			body.take_damage(1)
			start_attack_cd()
			break

func start_attack_cd():
	can_attack = false
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true

func _on_player_detected(body):
	if body.is_in_group("player"): player = body

func _on_player_lost(body):
	if body == player:
		player = null
		returning = true

func take_damage(dmg := 1):
	hp -= dmg
	if hp <= 0:
		die()
		return
	var p = get_tree().get_first_node_in_group("player")
	if p:
		knockback_dir = (global_position - p.global_position).normalized()
		knockback_timer = knockback_duration
		if sprite:
			sprite.modulate = Color(1, 0, 0)
			var tween = create_tween()
			tween.tween_property(sprite, "modulate", Color(1, 1, 1), 0.2)

func die():
	var pos = global_position
	Global.world_state[unique_id] = {"state": "dead"}
	
	# ID của item drop để lưu trạng thái
	var drop_id = unique_id + "_drop"
	Global.world_state[drop_id] = {
		"state": "dropped",
		"scene": Global.current_map,
		"item_path": "res://assets/sprites/DichNhay-removebg-preview.png",
		"pos": {"x": pos.x, "y": pos.y}
	}
	spawn_drop(pos, drop_id)
	queue_free()

func spawn_drop(pos, drop_id):
	var item_scene = preload("res://scenes/item_drop.tscn")
	var item = item_scene.instantiate()
	item.item_texture = preload("res://assets/sprites/DichNhay-removebg-preview.png")
	item.unique_id = drop_id
	
	# 🔥 QUAN TRỌNG: Gán meta để khi nhặt vào hòm đồ nó có tên đúng để chế tạo
	item.set_meta("item_id", "dichnhay") 
	
	item.global_position = pos
	get_parent().add_child(item)
