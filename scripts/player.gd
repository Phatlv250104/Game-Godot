extends CharacterBody2D

signal hp_changed(new_hp)
signal hunger_changed(new_hunger)
signal oxygen_changed(new_oxygen)

const SPEED := 300.0
@export var max_hp := 10
@export var attack_cooldown := 0.6 
@export var interact_delay := 0.8 
@export var respawn_time := 2.0

var hp := 0
var current_ore = null
var can_attack := true
var is_dead := false
var is_acting := false 
var last_direction := "down"
var facing_right := true

@export var max_hunger := 100
var hunger := 100
var hunger_tick := 5.0
var hunger_timer := 0.0

var max_oxygen: float = 10.0
var oxygen: float = 10.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var mine_area: Area2D = $MineArea
@onready var attack_area: Area2D = $AttackArea
@onready var camera: Camera2D = $Camera2D

@onready var canvas = get_tree().current_scene.get_node_or_null("CanvasLayer")
@onready var ui = canvas.get_node_or_null("UI") if canvas else null
@onready var inventory_ui = ui.get_node_or_null("InventoryUI") if ui else null
@onready var hud = canvas.get_node_or_null("HUD") if canvas else null

@onready var hp_bar = hud.get_node_or_null("HPContainer/HPBar") if hud else null
@onready var hunger_bar = hud.get_node_or_null("HungerContainer/HungerBar") if hud else null

@onready var attack_sound: AudioStreamPlayer2D = $AttackSound
@onready var death_sound: AudioStreamPlayer2D = $DeathSound
@onready var hit_sound: AudioStreamPlayer2D = $HitSound

func play_sound(stream: AudioStream):
	var s = AudioStreamPlayer2D.new()
	s.stream = stream
	s.volume_db = -10
	add_child(s)
	s.play()
	s.finished.connect(func(): s.queue_free())

func _ready():
	add_to_group("player")
	hp = max_hp
	hunger = max_hunger
	oxygen = max_oxygen
	
	if Global.next_spawn != Vector2.ZERO:
		global_position = Global.next_spawn
		Global.next_spawn = Vector2.ZERO
	else:
		Global.load_player(self)
	
	if hp_bar: hp_bar.value = hp
	if hunger_bar: hunger_bar.value = hunger
	
	hp_changed.emit(hp)
	hunger_changed.emit(hunger)
	oxygen_changed.emit(oxygen)

	await get_tree().process_frame
	set_camera_limits()
	mine_area.area_entered.connect(_on_mine_area_entered)
	mine_area.area_exited.connect(_on_mine_area_exited)
	anim.play("idle_down")
	if inventory_ui: inventory_ui.visible = false

# 🔥 HÀM SỬ DỤNG MẶT NẠ (THÊM MỚI)
# 🔥 SỬA: Hàm sử dụng mặt nạ Oxi
func use_oxygen_mask():
	Global.has_oxygen_mask = true
	max_oxygen = 300.0
	oxygen = 300.0
	oxygen_changed.emit(oxygen)
	print("Đã đeo mặt nạ Oxi!")

func _process(delta):
	if is_dead: return
	if "is_transitioning" in Global and Global.is_transitioning: return
	
	hunger_timer += delta
	if hunger_timer >= hunger_tick:
		hunger_timer = 0.0
		hunger = clamp(hunger - 1, 0, max_hunger)
		if hunger_bar: hunger_bar.value = hunger
		hunger_changed.emit(hunger)
	if hunger <= 0:
		hp = clamp(hp - 1, 0, max_hp)
		
	var current_map_name = Global.current_map.get_file()
	var is_toxic_map = "game" in current_map_name or "map_2" in current_map_name or "map_3" in current_map_name or "map_4" in current_map_name
	var is_disaster_active = Global.world_state.get("oxygen_disaster_active") == true and not Global.is_oxygen_machine_fixed
	
	if is_toxic_map or is_disaster_active:
		max_oxygen = 300.0 if Global.has_oxygen_mask else (300.0 if is_disaster_active else 10.0)
		if oxygen > 0:
			oxygen -= delta
			if oxygen < 0: oxygen = 0
			oxygen_changed.emit(oxygen)
		if oxygen <= 0:
			hp = clamp(hp - (2.0 * delta), 0, max_hp)
	else:
		max_oxygen = 300.0 if Global.has_oxygen_mask else 10.0
		if oxygen < max_oxygen:
			oxygen = max_oxygen
			oxygen_changed.emit(oxygen)
			
	if hp_bar: hp_bar.value = hp
	hp_changed.emit(hp)
	if hp <= 0: die()

func save_data():
	Global.save_player(self)

func set_camera_limits():
	var main = get_tree().current_scene
	var container = main.get_node("MapContainer")
	if container.get_child_count() == 0: return
	var map = container.get_child(0)
	var map_layer = map.find_child("GroundLayer", true, false)
	if map_layer and map_layer is TileMapLayer and camera:
		var rect = map_layer.get_used_rect()
		var tile_size = map_layer.tile_set.tile_size
		camera.limit_left = int(rect.position.x * tile_size.x)
		camera.limit_top = int(rect.position.y * tile_size.y)
		camera.limit_right = int(rect.end.x * tile_size.x)
		camera.limit_bottom = int(rect.end.y * tile_size.y)

func _physics_process(delta):
	if get_tree().paused or is_dead or is_acting:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	if inventory_ui and inventory_ui.visible:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = direction * SPEED
	move_and_slide()
	update_animation(direction)

func update_animation(dir: Vector2):
	if dir != Vector2.ZERO:
		if abs(dir.y) > abs(dir.x):
			anim.play("walk_up" if dir.y < 0 else "walk_down")
			last_direction = "up" if dir.y < 0 else "down"
		else:
			anim.play("walk_side")
			anim.flip_h = dir.x < 0
			facing_right = dir.x > 0
			last_direction = "side"
	else:
		match last_direction:
			"up": anim.play("walk_up"); anim.frame = 0
			"down": anim.play("idle_down")
			"side": anim.play("walk_side"); anim.frame = 0; anim.flip_h = not facing_right

func _input(event):
	if get_tree().paused or is_dead: return
	if Input.is_action_just_pressed("inventory") and inventory_ui:
		inventory_ui.visible = !inventory_ui.visible

func use_tool(type, mode):
	if inventory_ui and inventory_ui.visible: return
	if is_acting or not can_attack or is_dead: return
	if mode == "attack":
		is_acting = true 
		can_attack = false
		if attack_sound: play_sound(attack_sound.stream)
		anim.play("walk_side")
		await get_tree().create_timer(0.2).timeout
		var damage = 2 if type == "axe" else 1
		for body in attack_area.get_overlapping_bodies():
			if body.is_in_group("vending_machines") and body.has_method("take_damage"):
				body.take_damage(damage)
		for area in attack_area.get_overlapping_areas():
			var target = area.get_parent()
			if target == self: continue
			if target.has_method("take_damage"): 
				target.take_damage(damage)
		await get_tree().create_timer(attack_cooldown).timeout
		can_attack = true
		is_acting = false 
	elif mode == "interact":
		if current_ore:
			is_acting = true 
			can_attack = false
			if (type in ["axe", "rìu", "xabeng"]) and current_ore.has_method("hit"):
				anim.play("walk_side")
				await get_tree().create_timer(0.3).timeout
				current_ore.hit()
			elif (type in ["crowbar", "xà beng"]) and current_ore.has_method("pry"):
				anim.play("walk_side")
				await get_tree().create_timer(0.4).timeout
				current_ore.pry()
			await get_tree().create_timer(interact_delay).timeout
			can_attack = true
			is_acting = false 

func take_damage(dmg := 1):
	if is_dead: return
	hp -= dmg
	if hit_sound: play_sound(hit_sound.stream)
	if hp_bar: hp_bar.value = hp
	if anim:
		anim.modulate = Color(1, 0, 0) 
		var tween = create_tween()
		tween.tween_property(anim, "modulate", Color(1, 1, 1), 0.2)
	if hp <= 0: die()

func die():
	if is_dead: return
	is_dead = true
	hp = 0
	if death_sound: play_sound(death_sound.stream)
	for label in get_tree().get_nodes_in_group("die_label"): label.visible = true
	await get_tree().create_timer(respawn_time).timeout
	respawn()

func respawn():
	var spawn = get_tree().get_first_node_in_group("spawn_point")
	if spawn: global_position = spawn.global_position
	hp = max_hp
	hunger = max_hunger
	oxygen = max_oxygen 
	if hp_bar: hp_bar.value = hp
	if hunger_bar: hunger_bar.value = hunger
	is_dead = false
	if anim: anim.modulate = Color(1, 1, 1) 
	for label in get_tree().get_nodes_in_group("die_label"): label.visible = false
	anim.play("idle_down")

func _on_mine_area_entered(area):
	var obj = area.get_parent()
	if obj.has_method("mine") or obj.has_method("hit") or obj.has_method("pry"):
		current_ore = obj

func _on_mine_area_exited(area):
	if area.get_parent() == current_ore:
		current_ore = null
