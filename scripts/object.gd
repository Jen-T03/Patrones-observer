extends Area2D

signal missed

@export var speed : float = 200.0

func _process(delta):
	position.y += speed * delta
	
	if position.y > get_viewport_rect().size.y + 20:
		missed.emit()
		queue_free()
