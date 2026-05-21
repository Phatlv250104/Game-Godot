extends CharacterBody2D

# =====================
# CONFIG & SCENES
# =====================
@export var health: int = 50 
@export var bullet_path: PackedScene = preload("res://scenes/slime_bullet.tscn")
@export var minion_scene: PackedScene = preload("res://scenes/slime.tscn")
@export var puddle_scene: PackedScene = preload("res://scenes/poison_puddle.tscn")
@export var unique_id = "boss_slime_1"

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var muzzle: Marker2D = $Muzzle
@onready var action_timer: Timer = $ActionTimer
# 🔥 SỬA CHỖ NÀY: Để code tự tìm BossHealthBar dù bạn có để trong CanvasLayer hay không
@onready var health_bar = find_child("BossHealthBar", true, false)

var player: Node2D = null
var current_state = "IDLE"
var is_attacking = false
var is_hurt = false
var phase_step = 0 

func _ready() -> void:
	# 🔥 KIỂM TRA: Nếu Boss đã chết vĩnh viễn trong world_state thì xóa ngay
	if Global.world_state.get(unique_id) == "dead":
		queue_free()
		return

	player = get_tree().get_first_node_in_group("player")
	add_to_group("boss")
	
	# 🔥 THIẾT LẬP THANH MÁU
	if health_bar:
		health_bar.max_value = health
		health_bar.value = health
		# 🔥 SỬA: Ép hiện lên ngay lập tức
		health_bar.show() 
		if health_bar.get_parent() is CanvasLayer:
			# Nếu dùng CanvasLayer, đưa nó lên lớp cao để không bị map đè
			health_bar.get_parent().layer = 10

	if action_timer:
		action_timer.one_shot = true
		action_timer.start(2.0)

func _physics_process(_delta: float) -> void:
	if health <= 0 or is_attacking: 
		velocity = Vector2.ZERO
		return
	match current_state:
		"IDLE":
			if !is_hurt: sprite.play("idle")
			velocity = Vector2.ZERO
		"CHASE":
			if player:
				if !is_hurt: sprite.play("idle")
				var dir = global_position.direction_to(player.global_position)
				velocity = dir * 70.0
				sprite.flip_h = dir.x < 0
				move_and_slide()

func _on_action_timer_timeout() -> void:
	if health <= 0 or is_attacking: return
	match phase_step:
		0:
			current_state = "CHASE"
			phase_step = 1
			action_timer.start(2.0)
		1:
			current_state = "IDLE"
			velocity = Vector2.ZERO
			phase_step = 2
			action_timer.start(2.0)
		2:
			var attack_choice = randi() % 3
			match attack_choice:
				0: attack_shoot()
				1: attack_summon()
				2: attack_slam()

func attack_shoot():
	is_attacking = true
	sprite.play("atk_shoot")
	await get_tree().create_timer(0.4).timeout
	if player and health > 0:
		var b = bullet_path.instantiate()
		b.global_position = muzzle.global_position
		b.direction = global_position.direction_to(player.global_position)
		get_parent().add_child(b)
	await sprite.animation_finished
	finish_attack()

func attack_summon():
	var minions_count = get_tree().get_nodes_in_group("minions").size()
	if minions_count >= 5:
		attack_shoot()
		return
	is_attacking = true
	sprite.play("summon")
	await get_tree().create_timer(0.6).timeout
	if health > 0:
		for i in range(2):
			var m = minion_scene.instantiate()
			m.add_to_group("minions")
			var offset = Vector2(randf_range(-70, 70), randf_range(-70, 70))
			m.global_position = global_position + offset
			get_parent().add_child(m)
	await sprite.animation_finished
	finish_attack()

func attack_slam():
	if !player: 
		finish_attack()
		return
	is_attacking = true
	sprite.play("slam")
	await get_tree().create_timer(0.3).timeout
	var target_pos = player.global_position
	var tween = create_tween()
	tween.tween_property(self, "global_position", target_pos, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tween.finished
	if health <= 0: return
	if player and global_position.distance_to(player.global_position) < 80:
		player.take_damage(2)
	if puddle_scene:
		var p = puddle_scene.instantiate()
		p.global_position = global_position
		get_parent().add_child(p)
	await get_tree().create_timer(0.5).timeout
	finish_attack()

func finish_attack():
	is_attacking = false
	current_state = "IDLE"
	phase_step = 0
	action_timer.start(1.0)

func take_damage(dmg: int):
	if health <= 0: return
	health -= dmg
	
	# 🔥 CẬP NHẬT THANH MÁU
	if health_bar:
		health_bar.show()
		health_bar.value = health

	if !is_attacking:
		is_hurt = true
		sprite.play("hurt")
		await get_tree().create_timer(0.2).timeout
		is_hurt = false
	else:
		var tween = create_tween()
		tween.tween_property(sprite, "modulate", Color.RED, 0.1)
		tween.tween_property(sprite, "modulate", Color.WHITE, 0.1)
	if health <= 0:
		die()

func die():
	is_attacking = true
	set_physics_process(false)
	
	# 🔥 ĐÁNH DẤU CHẾT VĨNH VIỄN
	Global.world_state[unique_id] = "dead"
	if health_bar: health_bar.hide()
	
	sprite.play("death")
	
	# 🔥 THÊM: Rơi mảnh vỡ cổng số 1 khi Boss chết
	var fragment_scene = preload("res://scenes/portal_fragment.tscn")
	var fragment = fragment_scene.instantiate()
	fragment.fragment_id = "manh1"
	fragment.texture = preload("res://assets/sprites/Manh1.png")
	fragment.global_position = global_position
	get_parent().call_deferred("add_child", fragment)
	
	await sprite.animation_finished
	queue_free()

func _on_hurt_box_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.take_damage(1)
