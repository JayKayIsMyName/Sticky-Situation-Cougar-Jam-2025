extends CharacterBody2D

const WALK_SPEED = 60.0
const KNOCKBACK_HOP = -200
const KNOCKBACK_FORCE = 200

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var direction = 1
var hp = 2

enum {WALKING, ATTACKING, HITSTUN}
var state = WALKING

@onready var sprite = $Sprite2D 
@onready var ledge_detector = $LedgeDetector
@onready var ledge_detector_offset_x = abs(ledge_detector.target_position.x)


func _ready():
	sprite.play("walk")
	update_facing_direction()

func _physics_process(delta):
	
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		if state == WALKING:
			velocity.y = 5.0 
	
	match state:
		WALKING:
			velocity.x = direction * WALK_SPEED
			if is_on_wall(): 
				turn_around()
			elif is_on_floor() and not ledge_detector.is_colliding(): 
				turn_around()
		
		ATTACKING:
			velocity.x = 0 
		
		HITSTUN:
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

func _on_attack_area_body_entered(body):
	if state != WALKING: return 
	
	if body.name == "Rick":
		state = ATTACKING
		sprite.play("headbutt")
		
		if body.has_method("take_damage"):
			print("Marshmallow hit Rick!")

func _on_animation_finished():
	if sprite.animation == "headbutt":
		state = WALKING
		sprite.play("walk")

func take_damage(attacker_position):
	hp -= 1
	if hp <= 0:
		queue_free()
	else:
		state = HITSTUN
		var knockback_dir = (global_position - attacker_position).normalized()
		velocity.y = KNOCKBACK_HOP
		velocity.x = knockback_dir.x * KNOCKBACK_FORCE
