extends StaticBody2D

var hp = 3
var is_cut = false

@onready var anim = $AnimatedSprite2D
@onready var fade_area = $Area2D_Fade

@export var unique_id = ""

func _ready():

	if unique_id == "":
		unique_id = "tree_" + str(global_position)

	var state = Global.world_state.get(unique_id)

	# =====================
	# CÂY ĐÃ BỊ CHẶT
	# =====================
	if typeof(state) == TYPE_DICTIONARY:

		if state.get("state") == "cut":
			queue_free()
			return

	elif state == "cut":
		queue_free()
		return

	anim.animation_finished.connect(_on_animation_finished)

	fade_area.body_entered.connect(_on_body_entered)
	fade_area.body_exited.connect(_on_body_exited)

# =====================
# FADE
# =====================
func _on_body_entered(body):

	if body.name == "Player":
		anim.modulate.a = 0.7

func _on_body_exited(body):

	if body.name == "Player":
		anim.modulate.a = 1.0

# =====================
# HIT
# =====================
func hit():

	if is_cut:
		return

	hp -= 1

	anim.play("shake_Tree")

	if hp <= 0:
		fall()

func fall():

	is_cut = true

	var drop_pos = global_position + Vector2(
		randf() * 20 - 10,
		10
	)

	# =====================
	# SAVE TREE STATE
	# =====================
	Global.world_state[unique_id] = {
		"state": "cut",
		"pos": {
			"x": drop_pos.x,
			"y": drop_pos.y
		}
	}

	# =====================
	# SAVE DROP STATE
	# =====================
	var drop_id = unique_id + "_drop"

	Global.world_state[drop_id] = {
		"state": "dropped",

		# 🔥 FIX QUAN TRỌNG
		"scene": Global.current_map,

		"item_path": "res://assets/sprites/Wook.png",

		"pos": {
			"x": drop_pos.x,
			"y": drop_pos.y
		}
	}

	anim.play("fall_Tree")

func _on_animation_finished():

	if anim.animation == "shake_Tree":
		anim.stop()

	if anim.animation == "fall_Tree":

		var state = Global.world_state.get(unique_id)

		if typeof(state) == TYPE_DICTIONARY:

			var pos_data = state["pos"]

			var pos = Vector2(
				pos_data["x"],
				pos_data["y"]
			)

			spawn_drop(pos)

		else:
			spawn_drop(global_position)

		queue_free()

# =====================
# DROP
# =====================
func spawn_drop(pos):

	var drop_scene = preload(
		"res://scenes/item_drop_tree.tscn"
	)

	var drop = drop_scene.instantiate()

	drop.item_texture = preload(
		"res://assets/sprites/Wook.png"
	)

	drop.unique_id = unique_id + "_drop"

	drop.global_position = pos

	get_parent().add_child(drop)
