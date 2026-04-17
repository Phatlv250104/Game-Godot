extends CharacterBody2D

@export var health: int = 30 
@export var bullet_path: PackedScene = preload("res://scenes/slime_bullet.tscn")
@export var minion_scene: PackedScene = preload("res://scenes/slime.tscn")
@export var puddle_scene: PackedScene = preload("res://scenes/poison_puddle.tscn")

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var muzzle: Marker2D = $Muzzle
@onready var action_timer: Timer = $ActionTimer

var player: Node2D = null
var states = ["IDLE", "CHASE", "SHOOT", "SUMMON", "SLAM"]
var current_state = "IDLE"
var is_attacking = false

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	if action_timer:
		action_timer.wait_time = 2.0
		action_timer.start()

func _physics_process(_delta: float) -> void:
	if is_attacking: return

	match current_state:
		"IDLE":
			sprite.play("idle")
			velocity = Vector2.ZERO
		"CHASE":
			if player:
				sprite.play("idle")
				var dir = global_position.direction_to(player.global_position)
				velocity = dir * 60.0
				sprite.flip_h = dir.x < 0
				move_and_slide()

func take_damage(dmg: int):
	if health <= 0: return
	health -= dmg
	
	is_attacking = true
	sprite.play("hurt")
	await sprite.animation_finished
	is_attacking = false
	
	if health <= 0:
		die()

func die():
	is_attacking = true
	set_physics_process(false)
	sprite.play("death")
	await sprite.animation_finished
	queue_free()

func _on_action_timer_timeout() -> void:
	if is_attacking: return
	var r = randi() % 5
	current_state = states[r]
	match current_state:
		"SHOOT": attack_shoot()
		"SUMMON": attack_summon()
		"SLAM": attack_slam()

func attack_shoot():
	is_attacking = true
	velocity = Vector2.ZERO
	sprite.play("atk_shoot")
	await get_tree().create_timer(0.3).timeout
	if player:
		var b = bullet_path.instantiate()
		b.global_position = muzzle.global_position
		b.direction = global_position.direction_to(player.global_position)
		get_parent().add_child(b)
	await sprite.animation_finished
	finish_attack()

func attack_summon():
	var minions_count = get_tree().get_nodes_in_group("minions").size()
	if minions_count >= 5:
		finish_attack()
		return
	is_attacking = true
	velocity = Vector2.ZERO
	sprite.play("summon")
	await get_tree().create_timer(0.6).timeout
	for i in range(2):
		if minion_scene:
			var m = minion_scene.instantiate()
			m.add_to_group("minions")
			var offset = Vector2(randf_range(-60, 60), randf_range(-60, 60))
			m.global_position = global_position + offset
			get_parent().add_child(m)
			if m.has_method("set_vision_range"):
				m.set_vision_range(350.0)
	await sprite.animation_finished
	action_timer.start(4.0)
	finish_attack()

func attack_slam():
	if not player:
		finish_attack()
		return
	is_attacking = true
	velocity = Vector2.ZERO
	sprite.play("slam")
	await get_tree().create_timer(0.2).timeout
	
	var target_pos = player.global_position
	var tween = create_tween()
	tween.tween_property(self, "global_position", target_pos, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	
	await tween.finished
	
	# --- GÂY SÁT THƯƠNG VÀ ĐẨY LÙI KHI TIẾP ĐẤT ---
	if player and global_position.distance_to(player.global_position) < 60:
		var knockback_dir = global_position.direction_to(player.global_position)
		player.take_damage(2) # Nhảy trúng mất 2 máu
		if player is CharacterBody2D:
			player.velocity = knockback_dir * 800.0 # Lực đẩy
			player.move_and_slide()

	if puddle_scene:
		var p = puddle_scene.instantiate()
		p.global_position = global_position
		get_parent().add_child(p)
	
	if sprite.is_playing():	
		await sprite.animation_finished
	finish_attack()

func finish_attack():
	is_attacking = false
	current_state = "IDLE"
	if action_timer.is_stopped():
		action_timer.start(2.0)

func _on_hurt_box_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.take_damage(1)
