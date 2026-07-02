extends Node2D

const FallingObject = preload("res://scenes/object.tscn")

var score = 0
var lives = 3
var level = 1
var balls_caught = 0
var current_object_speed = 200.0
const BALLS_PER_LEVEL = 20
const SPEED_INCREASE = 0.20
const SPAWN_RATE_DECREASE = 0.15

func _ready():
	process_mode = PROCESS_MODE_ALWAYS
	$SpawnTimer.timeout.connect(_on_spawn_timer_timeout)
	$SpawnTimer.start()
	$HUD/LevelLabel.text = "Level: %d" % level

func _on_spawn_timer_timeout():
	var obj = FallingObject.instantiate()
	obj.position.x = randf_range(50, get_viewport_rect().size.x - 50)
	obj.position.y = -30
	obj.speed = current_object_speed
	add_child(obj)
	obj.area_entered.connect(_on_object_caught.bind(obj))
	obj.missed.connect(_on_object_missed)

func _on_object_caught(area, obj):
	if get_tree().paused or lives <= 0:
		return
	if area == $Player:
		if obj.missed.is_connected(_on_object_missed):
			obj.missed.disconnect(_on_object_missed)
		obj.queue_free()
		score += 1
		balls_caught += 1
		$HUD/ScoreLabel.text = "Score: %d" % score
		if lives <= 0:
			_game_over()
			return
		_check_level_up()

func _check_level_up():
	if balls_caught >= BALLS_PER_LEVEL:
		level += 1
		balls_caught = 0
		$HUD/LevelLabel.text = "Level: %d" % level
		current_object_speed = current_object_speed * (1.0 + SPEED_INCREASE)
		print("¡NIVEL UP!: ", level)
		var new_wait_time = $SpawnTimer.wait_time * (1.0 - SPAWN_RATE_DECREASE)
		$SpawnTimer.wait_time = max(0.2, new_wait_time)

func _on_object_missed():
	if get_tree().paused or lives <= 0:
		return
	lives -= 1
	$HUD/LivesLabel.text = "Lives: %d" % lives
	if lives <= 0:
		_game_over()

func _game_over():
	$SpawnTimer.stop() 
	get_tree().paused = true
	
	if has_node("Player"):
		$Player.process_mode = PROCESS_MODE_DISABLED
	
	for nodo in get_children():
		if nodo.is_in_group("objects") or nodo.has_signal("missed"):
			nodo.process_mode = PROCESS_MODE_DISABLED

	if lives < 0:
		lives = 0
		$HUD/LivesLabel.text = "Lives: %d" % lives

	$HUD/MessageLabel.text = "GAME OVER\nScore: %d\nPress Enter to restart" % score
	$HUD/MessageLabel.show()

func _input(event):
	if event.is_action_pressed("ui_accept") and get_tree().paused:
		$Player.set_process_input(true)
		get_tree().paused = false
		get_tree().reload_current_scene()
