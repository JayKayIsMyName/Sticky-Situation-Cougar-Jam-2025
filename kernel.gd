extends Area2D

var velocity = Vector2.ZERO

func _ready():
	$Sprite2D.play("spin")

func _physics_process(delta):
	velocity.y += gravity * delta
	
	position += velocity * delta

func _on_body_entered(body):
	
	if body.name == "Rick" and body.has_method("take_damage"):
		print("Kernel hit Rick!")
	
	queue_free()
