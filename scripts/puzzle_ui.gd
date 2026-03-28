extends CanvasLayer

@onready var grid = $Panel/GridContainer

var tiles = []
var selected_tile = null

const SIZE = 3
const TILE_SIZE = 128   # tùy ảnh

var image

func _ready():
	hide()
	load_image()
	create_tiles()
	shuffle_tiles()

# load ảnh
func load_image():
	image = load("res://assets/sprites/QuangSat-removebg-preview.png")

# tạo tile
func create_tiles():
	for i in range(SIZE * SIZE):
		var tile = TextureButton.new()
		
		var tex = AtlasTexture.new()
		tex.atlas = image
		
		var x = (i % SIZE) * TILE_SIZE
		var y = (i / SIZE) * TILE_SIZE
		
		tex.region = Rect2(x, y, TILE_SIZE, TILE_SIZE)
		
		tile.texture_normal = tex
		tile.custom_minimum_size = Vector2(TILE_SIZE, TILE_SIZE)
		
		tile.set_meta("correct_index", i)
		tile.set_meta("current_index", i)
		
		tile.pressed.connect(func(): on_tile_pressed(tile))
		
		grid.add_child(tile)
		tiles.append(tile)

# trộn
func shuffle_tiles():
	tiles.shuffle()
	
	for i in range(tiles.size()):
		grid.move_child(tiles[i], i)
		tiles[i].set_meta("current_index", i)

# click
func on_tile_pressed(tile):
	if selected_tile == null:
		selected_tile = tile
	else:
		swap(tile, selected_tile)
		selected_tile = null
		check_win()

# đổi chỗ
func swap(a, b):
	var parent = a.get_parent()
	var index_a = a.get_index()
	var index_b = b.get_index()
	
	parent.move_child(a, index_b)
	parent.move_child(b, index_a)

	a.set_meta("current_index", index_b)
	b.set_meta("current_index", index_a)

# kiểm tra thắng
func check_win():
	for tile in tiles:
		if tile.get_meta("current_index") != tile.get_meta("correct_index"):
			return
	
	print("WIN!")
	close_puzzle()

# mở puzzle
func open_puzzle():
	show()
	get_tree().paused = true

# đóng
func close_puzzle():
	hide()
	get_tree().paused = false
