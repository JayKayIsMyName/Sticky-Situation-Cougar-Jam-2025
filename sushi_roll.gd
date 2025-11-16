extends CharacterBody2D

# --- Consts ---
const WALK_SPEED = 60.0
const ROLL_SPEED = 200.0
const KNOCKBACK_HOP = -200
const KNOCKBACK_FORCE = 200

# --- Animation Durations ---
const RETRACT_TIME = 0.5 # How long the "retract" anim is
const ROLL_TIME = 2.0     # How long to roll
const RETURN_TIME = 0.5   # How long the "return" anim is

# --- Vars ---
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var direction = 1
var hp = 3

# --- State Machine ---
enum {WALKING, PREPARE_ROLL, ROLLING, PREPARE_WALK, HITSTUN}
var state = WALKING

# --- Node References ---
@onready var sprite = $Sprite2D
@onready var ledge_detector = $LedgeDetector
@onready var roll_timer = $RollTimer

# --- Position & Animation Vars ---
@onready var ledge_detector_offset_x = abs(ledge_detector.target_position.x)
@onready var initial_sprite_y = sprite.position.y
@onready var retract_sprite_y = initial_sprite_y + 50.0
@onready var roll_sprite_y = initial_sprite_y + 75.0


func _ready():
	sprite.play("walk")
	update_facing_direction()
	# Start the first variable timer
	roll_timer.start(randf_range(4.0, 6.0))

func _physics_process(delta):
	
	# --- Gravity Logic ---
	if not state in [ROLLING, PREPARE_ROLL, PREPARE_WALK, HITSTUN]:
		if not is_on_floor():
			velocity.y += gravity * delta
		else:
			velocity.y = 5.0
	elif not state == HITSTUN:
		velocity.y = 0 # No gravity for rolling
	else:
		# In hitstun, we need gravity
		if not is_on_floor():
			velocity.y += gravity * delta
			
	# --- Movement Logic ---
	match state:
		WALKING:
			velocity.x = direction * WALK_SPEED
			if is_on_wall(): 
				turn_around()
			elif is_on_floor() and not ledge_detector.is_colliding(): 
				turn_around()
		ROLLING:
			velocity.x = direction * ROLL_SPEED
			if is_on_wall(): 
				turn_around()
		PREPARE_ROLL, PREPARE_WALK:
			velocity.x = 0
		HITSTUN:
			# Knockback is applied in take_damage
			# We just wait to land
			if is_on_floor():
				state = WALKING
				sprite.play("walk")
				velocity.x = 0
	move_and_slide()


func turn_around():
	direction = -direction
	update_facing_direction()
	velocity.x = 5.0 * direction


func update_facing_direction():
	sprite.flip_h = (direction == 1)
	ledge_detector.target_position.x = ledge_detector_offset_x * direction

# --- State Change Functions ---

func _on_roll_timer_timeout():
	
	# This function now controls the ENTIRE state loop
	
	match state:
		WALKING:
			# Time to start rolling
			state = PREPARE_ROLL
			sprite.play("retract")
			sprite.position.y = retract_sprite_y
			roll_timer.start(RETRACT_TIME) # Wait for anim to finish
			
		PREPARE_ROLL:
			# "retract" anim finished
			state = ROLLING
			sprite.play("roll")
			sprite.position.y = roll_sprite_y
			roll_timer.start(ROLL_TIME) # Wait for roll duration
			
		ROLLING:
			# Time to stop rolling
			state = PREPARE_WALK
			sprite.play("return")
			roll_timer.start(RETURN_TIME) # Wait for anim to finish
			
		PREPARE_WALK:
			# "return" anim finished
			state = WALKING
			sprite.play("walk")
			sprite.position.y = initial_sprite_y
			roll_timer.start(randf_range(4.0, 6.0)) # Wait for next walk cycle
			
# --- Combat ---

func take_damage(attacker_position):
	hp -= 1
	if hp <= 0:
		queue_free()
	else:
		state = HITSTUN
		# Stop the attack timer
		roll_timer.stop()
		
		var knockback_dir = (global_position - attacker_position).normalized()
		velocity.y = KNOCKBACK_HOP
		velocity.x = knockback_dir.x * KNOCKBACK_FORCE
		
		# After we land, restart the timer
		await get_tree().create_timer(0.5).timeout
		if state != HITSTUN: # Don't restart if we got hit again
			roll_timer.start(randf_range(4.0, 6.0))

func _on_attack_area_body_entered(body):
	if body.name == "Rick" and body.has_method("take_damage"):
		print("Sushi hit Rick!")
		# body.take_damage(global_position)
