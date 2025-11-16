extends CharacterBody2D

const SPEED = 50.0
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var hp = 2

# 1 means moving right, -1 means moving left
var direction = 1

func _physics_process(delta):
	# Apply gravity
	if not is_on_floor():
		velocity.y += gravity * delta
	
	# Check if we're on a wall
	if is_on_wall():
		# If we hit a wall, flip direction
		direction = -direction
		# And flip the sprite
		$Sprite2D.scale.x = -1

	# Apply movement
	velocity.x = direction * SPEED
	
	move_and_slide()
	
func take_damage():
	hp -= 1 
	
	if hp <= 0:
		# Enemy is dead
		# (Later, we'll add character death animation here)
		queue_free()
