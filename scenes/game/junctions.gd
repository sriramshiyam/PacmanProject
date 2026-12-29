extends Node2D

const JUNCTION: PackedScene = preload("res://scenes/junction/junction.tscn")

func _ready() -> void:
	create_junctions()

func create_junctions() -> void:
	# Create Junctions which are the area where player and ghosts change the direction
	var data: Dictionary = Map.data
	
	var junctions: Array = data.layers[0].tiles
	
	for j in junctions:
		var junction: Junction = JUNCTION.instantiate()
		junction.global_position = Vector2(j.x * data.tileSize + data.tileSize / 2,
									j.y * data.tileSize + data.tileSize / 2)
		junction.directions = j.attributes
		add_child(junction)
