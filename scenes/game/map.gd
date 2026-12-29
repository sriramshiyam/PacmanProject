extends Sprite2D

class_name Map

static var data: Dictionary

func _ready() -> void:
	draw_image()


func draw_image() -> void:
	# Draw the map in Image which is the maze path where the movement happens
	data = get_data()
	var img: Image = Image.create(data.mapWidth * data.tileSize,
						data.mapHeight * data.tileSize, false, Image.FORMAT_RGBA8)
	img.fill(Color.TRANSPARENT)

	var blocks: Array = data.layers[1].tiles

	for block in blocks:
		img.fill_rect(Rect2i(block.x * data.tileSize, block.y * data.tileSize,
		 data.tileSize, data.tileSize), Color.WHITE)

	texture = ImageTexture.create_from_image(img)

func get_data() -> Dictionary:
	var file = FileAccess.open("res://map.json", FileAccess.READ)
	if file == null:
		print("Failed to open file")
		return {}
	var content = file.get_as_text()

	var json = JSON.new()
	var error = json.parse(content)

	if error != OK:
		print("JSON Parse Error: ", json.get_error_message())
		return {}
	return json.data
