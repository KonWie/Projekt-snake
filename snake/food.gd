extends Node2D

var grid_pos = Vector2.ZERO
var grid_size = Vector2(70, 39)
var cell = 16

func _ready():
	randomize()
	spawn()

func spawn():
	grid_pos = Vector2(
		randi() % int(grid_size.x),
		randi() % int(grid_size.y)
	)

	position = grid_pos * cell
