extends CanvasLayer

@onready var grid = $Panel/GridContainer

var tiles = []
var selected_tile = null

const SIZE = 3
var TILE_SIZE

var image

func _ready():
	hide()

# ======================
# SET ẢNH (gọi từ object)
# ======================
func set_image(path):
	image = load(path)
	
	# reset puzzle
	for c in grid.get_children():
		c.queue_free()
	
	tiles.clear()
	
	TILE_SIZE = image.get_width() / SIZE
	
	create_tiles()
	shuffle_tiles()

# ======================
# TẠO TILE
# ======================
func create_tiles():
	for i in range(SIZE * SIZE):
		var tile = TextureButton.new()
		
		var tex = AtlasTexture.new()
		tex.atlas = image
		
		var x = (i % SIZE) * TILE_SIZE
		var y = int(i / SIZE) * TILE_SIZE
		
		tex.region = Rect2(x, y, TILE_SIZE, TILE_SIZE)
		
		tile.texture_normal = tex
		tile.custom_minimum_size = Vector2(TILE_SIZE, TILE_SIZE)
		
		tile.set_meta("correct_index", i)
		tile.set_meta("current_index", i)
		
		tile.pressed.connect(func(): on_tile_pressed(tile))
		
		grid.add_child(tile)
		tiles.append(tile)

# ======================
# TRỘN
# ======================
func shuffle_tiles():
	tiles.shuffle()
	
	for i in range(tiles.size()):
		grid.move_child(tiles[i], i)
		tiles[i].set_meta("current_index", i)

# ======================
# CLICK
# ======================
func on_tile_pressed(tile):
	if selected_tile == null:
		selected_tile = tile
		tile.modulate = Color(1, 1, 0) # highlight
	else:
		selected_tile.modulate = Color(1,1,1)
		swap(tile, selected_tile)
		selected_tile = null
		check_win()

# ======================
# ĐỔI CHỖ
# ======================
func swap(a, b):
	var parent = a.get_parent()
	var index_a = a.get_index()
	var index_b = b.get_index()
	
	parent.move_child(a, index_b)
	parent.move_child(b, index_a)

	a.set_meta("current_index", index_b)
	b.set_meta("current_index", index_a)

# ======================
# CHECK WIN
# ======================
func check_win():
	for tile in tiles:
		if tile.get_meta("current_index") != tile.get_meta("correct_index"):
			return
	
	print("WIN!")
	close_puzzle()

# ======================
# OPEN / CLOSE
# ======================
func open_puzzle():
	show()
	get_tree().paused = true

func close_puzzle():
	hide()
	get_tree().paused = false
