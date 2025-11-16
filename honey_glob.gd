extends Area2D

const SPEED = 600.0
var direction = 1

func _physics_process(delta):
	position.x += direction * SPEED * delta

func _on_area_entered(area):
	if area.has_method("take_damage"):
		area.take_damage(global_position)
	queue_free()

func _on_body_entered(_body):
	queue_free()
