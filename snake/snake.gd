extends Node2D

@onready var food = get_parent().get_node("Food")
@onready var head = $Head

var grid_pos = Vector2(10, 10)
var dir = Vector2.RIGHT

var cell = 16
var grid = Vector2(70, 39)

var timer = 0
var speed = 0.15

var tail = []
var tail_nodes = []
var length = 3

func _ready():
	update_visual()

func _process(delta):
	timer += delta
	if timer >= speed:
		timer = 0
		move()

func _input(event):
	if event.is_action_pressed("ui_up") and dir != Vector2.DOWN:
		dir = Vector2.UP
	elif event.is_action_pressed("ui_down") and dir != Vector2.UP:
		dir = Vector2.DOWN
	elif event.is_action_pressed("ui_left") and dir != Vector2.RIGHT:
		dir = Vector2.LEFT
	elif event.is_action_pressed("ui_right") and dir != Vector2.LEFT:
		dir = Vector2.RIGHT

func move():
	tail.insert(0, grid_pos)

	grid_pos += dir

	# ściany
	if grid_pos.x < 0 or grid_pos.x >= grid.x or grid_pos.y < 0 or grid_pos.y >= grid.y:
		restart()

	# jedzenie
	if grid_pos == food.grid_pos:
		eat()

	# ogon skracanie
	if tail.size() > length:
		tail.pop_back()

	# kolizja z sobą
	for s in tail:
		if grid_pos == s:
			restart()

	update_visual()

func update_visual():
	# HEAD
	position = grid_pos * cell

	# OGON
	update_tail()

func update_tail():
	# dodaj brakujące segmenty
	while tail_nodes.size() < tail.size():
		var segment = Sprite2D.new()
		segment.texture = head.texture # używa tego samego skina
		segment.centered = false
		add_child(segment)
		tail_nodes.append(segment)

	# aktualizuj pozycje
	for i in range(tail.size()):
		tail_nodes[i].position = tail[i] * cell

func eat():
	length += 1
	food.spawn()

func restart():
	get_tree().reload_current_scene()
