extends Node

@export var head_texture : Texture2D
@export var body_texture : Texture2D
@export var tail_texture : Texture2D
@export var snake_scene : PackedScene

var score : int
var game_started : bool = false 

var cells : int = 20
var cell_size : int = 40

var food_pos : Vector2
var food2_pos : Vector2
var food3_pos : Vector2

var regen_food : bool = true

var old_data : Array
var snake_data : Array
var snake : Array

var start_pos = Vector2(9, 9)
var up = Vector2(0, -1)
var down = Vector2(0, 1)
var left = Vector2(-1, 0)
var right = Vector2(1, 0)

var move_direction : Vector2
var can_move: bool 

func _ready():
	new_game()

func new_game():
	get_tree().paused = false
	get_tree().call_group("segments", "queue_free")
	$GameOverMenu.hide()
	score = 0
	$Hud.get_node("ScoreLabel").text = "Score: " + str(score)
	move_direction = up
	can_move = true
	generate_snake()
	move_food()
	move_food2()
	move_food3()

func generate_snake():
	old_data.clear()
	snake_data.clear()
	snake.clear()
	for i in range(3):
		add_segment(start_pos + Vector2(0, i))

func add_segment(pos):
	snake_data.append(pos)
	var segment = snake_scene.instantiate()
	segment.position = pos * cell_size
	add_child(segment)
	snake.append(segment)

func _process(_delta):
	move_snake()

func move_snake():
	if can_move:
		if Input.is_action_just_pressed("move_down") and move_direction != up:
			move_direction = down
			can_move = false
			if not game_started:
				start_game()

		if Input.is_action_just_pressed("move_up") and move_direction != down:
			move_direction = up
			can_move = false
			if not game_started:
				start_game()

		if Input.is_action_just_pressed("move_left") and move_direction != right:
			move_direction = left
			can_move = false
			if not game_started:
				start_game()

		if Input.is_action_just_pressed("move_right") and move_direction != left:
			move_direction = right
			can_move = false
			if not game_started:
				start_game()

func start_game():
	game_started = true
	$MoveTimer.start()

func _on_move_timer_timeout():
	can_move = true
	old_data = [] + snake_data
	snake_data[0] += move_direction

	for i in range(len(snake_data)):
		if i > 0:
			snake_data[i] = old_data[i - 1]
		snake[i].position = snake_data[i] * cell_size

	update_snake_visual()

	check_out_of_bounds()
	check_self_eaten()
	check_food_eaten()

func check_out_of_bounds():
	if snake_data[0].x < 0 or snake_data[0].x > cells - 1 or snake_data[0].y < 0 or snake_data[0].y > cells - 1:
		end_game()

func check_self_eaten():
	for i in range(1, len(snake_data)):
		if snake_data[0] == snake_data[i]:
			end_game()

func check_food_eaten():
	if snake_data[0] == food_pos:
		score += 1
		$Hud.get_node("ScoreLabel").text = "Score: " + str(score)
		add_segment(old_data[-1])
		move_food()

	if snake_data[0] == food2_pos:
		score += 2
		$Hud.get_node("ScoreLabel").text = "Score: " + str(score)
		add_segment(old_data[-1])
		add_segment(old_data[-1])
		move_food2()

	if snake_data[0] == food3_pos:
		if snake.size() > 1:
			var last = snake.pop_back()
			last.queue_free()
			snake_data.pop_back()

		score = max(score - 1, 0)
		$Hud.get_node("ScoreLabel").text = "Score: " + str(score)

		move_food3()

func move_food():
	while regen_food:
		regen_food = false
		food_pos = Vector2(randi_range(0, cells - 1), randi_range(0, cells - 1))

		for i in snake_data:
			if food_pos == i:
				regen_food = true

		if food_pos == food2_pos or food_pos == food3_pos:
			regen_food = true

	$Food.position = food_pos * cell_size
	regen_food = true

func move_food2():
	var valid = false
	while not valid:
		valid = true
		food2_pos = Vector2(randi_range(0, cells - 1), randi_range(0, cells - 1))

		for i in snake_data:
			if food2_pos == i:
				valid = false

		if food2_pos == food_pos or food2_pos == food3_pos:
			valid = false

	$Food2.position = food2_pos * cell_size

func move_food3():
	var valid = false
	while not valid:
		valid = true
		food3_pos = Vector2(randi_range(0, cells - 1), randi_range(0, cells - 1))

		for i in snake_data:
			if food3_pos == i:
				valid = false

		if food3_pos == food_pos or food3_pos == food2_pos:
			valid = false

	$Food3.position = food3_pos * cell_size

func end_game():
	$GameOverMenu.show()
	$MoveTimer.stop()
	game_started = false
	get_tree().paused = true

func _on_game_over_menu_restart() -> void:
	new_game()

func update_snake_visual():
	for i in range(snake.size()):
		if i == 0:
			snake[i].set_texture(head_texture)
		elif i == snake.size() - 1:
			snake[i].set_texture(tail_texture)
		else:
			snake[i].set_texture(body_texture)
