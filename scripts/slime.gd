extends Node2D

@export var patrol_speed := 60.0
@export var chase_speed := 120.0
@export var max_hp := 3
@export var attack_cooldown := 1.0
@export var unique_id = ""

var hp := 0
var direction := 1
var player: CharacterBody2D = null
var can_attack := true

var spawn_position: Vector2
var returning := false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var ray_right: RayCast2D = $RayCastRight
@onready var ray_left: RayCast2D = $RayCastLeft
@onready var detect_area: Area2D = $DetectionArea
@onready var attack_area: Area2D = $AttackArea

func _ready():

	if unique_id == "":
		unique_id = str(global_position)

	var state = Global.world_state.get(unique_id)

	if state == "dead":
		queue_free()
		return



	hp = max_hp
	spawn_position = global_position

	detect_area.body_entered.connect(_on_player_detected)
	detect_area.body_exited.connect(_on_player_lost)

func _physics_process(delta):
	if player:
		returning = false
		chase_player(delta)
		try_attack()
	elif returning:
		return_to_spawn(delta)
	else:
		patrol(delta)

func patrol(delta):
	if ray_right.is_colliding():
		direction = -1
		sprite.flip_h = true

	if ray_left.is_colliding():
		direction = 1
		sprite.flip_h = false

	position.x += direction * patrol_speed * delta

func chase_player(delta):
	if not is_instance_valid(player):
		player = null
		returning = true
		return

	var dir := (player.global_position - global_position).normalized()
	position += dir * chase_speed * delta
	sprite.flip_h = dir.x < 0

func return_to_spawn(delta):
	var dir := spawn_position - global_position

	if dir.length() < 2:
		global_position = spawn_position
		returning = false
		return

	dir = dir.normalized()
	position += dir * patrol_speed * delta
	sprite.flip_h = dir.x < 0

func try_attack():
	if not can_attack:
		return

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
	if body.is_in_group("player"):
		player = body

func _on_player_lost(body):
	if body == player:
		player = null
		returning = true

func take_damage(dmg := 1):
	hp -= dmg

	if hp <= 0:
		die()

func die():
	# 🔥 chỉ set dropped
	Global.world_state[unique_id] = "dropped"

	spawn_drop()
	queue_free()

func spawn_drop():
	var item_scene = preload("res://scenes/item_drop.tscn")
	var item = item_scene.instantiate()

	item.unique_id = unique_id + "_drop"
	item.global_position = global_position

	get_parent().add_child(item)
