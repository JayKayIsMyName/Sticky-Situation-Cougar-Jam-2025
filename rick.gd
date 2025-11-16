extends CharacterBody2D

const SPEED = 350.0
const JUMP_VELOCITY = -500.0
const CLIMB_SPEED = 150.0
const WALL_JUMP_PUSHBACK = 350.0 # How hard Rick pushes off the wall

# Gravity value
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

var is_climbing = false

@onready var initial_sprite_scale_x = $Sprite2D.scale.x
@onready var initial_hand_scale_x = $StickyHand.scale.x

func _physics_process(delta):
	
	var on_wall = is_on_wall()
	var on_floor = is_on_floor()

	# Determine Rick's state
	# If we are on a wall AND not on the floor, we are climbing.
	if on_wall and not on_floor:
		is_climbing = true
	else:
		# Otherwise, we are in the normal state.
		is_climbing = false

	# Apply gravity
	if not is_climbing and not on_floor:
		# Only apply gravity if NOT climbing AND NOT on the floor
		velocity.y += gravity * delta
	
	# Combat
	
	# Check for melee
	if Input.is_action_just_pressed("melee"):
		attack()
		
	# Ranged attack tbd

	# Handle Input (based on state)
	if is_climbing:
		# Rick is actively climing a wall
		
		# Stick to the wall (no gravity)
		velocity.y = 0 

		var climb_direction = Input.get_axis("ui_up", "ui_down")
		
		if climb_direction:
			# We are actively climbing up or down
			velocity.y = climb_direction * CLIMB_SPEED
		# (If there's no input, he just sticks.)

		# Wall jump
		if Input.is_action_just_pressed("ui_accept"):
			
			# This gets a vector pointing AWAY from the wall 
			var wall_normal = get_wall_normal() 
			
			# Set the vertical velocity for the jump
			velocity.y = JUMP_VELOCITY
			# Set the horizontal velocity to push away from the wall
			velocity.x = wall_normal.x * WALL_JUMP_PUSHBACK

	else:
		# Rick is on foot/in the air
		
		# Normal jump
		if (Input.is_action_just_pressed("ui_up") or Input.is_action_just_pressed("ui_accept")) and on_floor:
			velocity.y = JUMP_VELOCITY

		# Left/Right
		var direction = Input.get_axis("ui_left", "ui_right")
		if direction:
			velocity.x = direction * SPEED
			
		#	Mirrors character
		if direction < 0:
			# Set scale to -1 * (whatever the original X scale was)
			$Sprite2D.scale.x = -initial_sprite_scale_x
			$StickyHand.scale.x = -initial_hand_scale_x
		elif direction > 0:
			# Set scale to (whatever the original X scale was)
			$Sprite2D.scale.x = initial_sprite_scale_x
			$StickyHand.scale.x = initial_hand_scale_x
				
		else:
			# Slow down to a stop (friction)
			velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()

func attack():
	# Show the hand
	$StickyHand.visible = true
	$StickyHand.monitoring = true # Turn on the hitbox
	
	# Wait for a split second (the duration of the slap)
	await get_tree().create_timer(0.2).timeout
	
	# Hide the hand
	$StickyHand.visible = false
	$StickyHand.monitoring = false # Turn off the hitbox


func _on_sticky_hand_area_entered(area):
	
	# Check if the thing we hit has "take_damage" function.
	if area.has_method("take_damage"):
		area.take_damage()
