extends CharacterBody2D

const KERNEL_SCENE = preload("res://kernel.tscn")
const WALK_SPEED = 60.0
const KNOCKBACK_HOP = -200
const KNOCKBACK_FORCE = 200

const KERNEL_FIRE_RATE = 0.665 # Was 1.33

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var direction = 1
var hp = 4

enum {WALKING, AIMING, THROWING, MELEE, HITSTUN}
var state = WALKING

@onready var sprite = $Sprite2D
@onready var ledge_detector = $LedgeDetector
@onready var throw_timer = $ThrowTimer
@onready var kernel_timer = $KernelTimer
@onready var ledge_detector_offset_x = abs(ledge_detector.target_position.x)

var player = null
var kernels_to_throw = 0

func _ready():
	sprite.play("walk")
	update_facing_direction()
	throw_timer.start(randf_range(3.0, 5.0))
	print("Corn Cob is Ready.")

func _physics_process(delta):
	
	if not state in [HITSTUN]:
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
		
		AIMING, THROWING, MELEE:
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


func _on_throw_timer_timeout():
	if state != WALKING: return
	
	player = get_tree().get_first_node_in_group("player")
	if player == null: 
		throw_timer.start(randf_range(3.0, 5.0))
		return
		
	var player_dir = sign(player.global_position.x - global_position.x)
	if (player_dir > 0 and not sprite.flip_h) or (player_dir < 0 and sprite.flip_h):
		turn_around()

	state = THROWING
	sprite.play("throw")
	kernels_to_throw = 6
	kernel_timer.start(KERNEL_FIRE_RATE)

func _on_kernel_timer_timeout():
	if state != THROWING: return
	
	if kernels_to_throw > 0:
		var k = KERNEL_SCENE.instantiate()
		get_parent().add_child(k) 
		
		var throw_direction = 1 if sprite.flip_h else -1
		
		k.velocity = Vector2(randf_range(200.0, 300.0) * throw_direction, -400.0)
		k.global_position = global_position + Vector2(30 * throw_direction, -40)
		k.z_index = 100
		
		kernels_to_throw -= 1
		kernel_timer.start(KERNEL_FIRE_RATE) 
	else:
		state = WALKING
		sprite.play("walk")
		throw_timer.start(randf_range(3.0, 5.0))

func _on_animation_finished():
	if sprite.animation == "headbutt":
		state = WALKING
		sprite.play("walk")

func _on_attack_area_body_entered(body):
	if state != WALKING: return
	if body.name == "Rick":
		state = MELEE
		sprite.play("headbutt")
		if body.has_method("take_damage"):
			print("Corn Cob hit Rick!")
			# body.take_damage(global_position)

func take_damage(attacker_position):
	hp -= 1
	if hp <= 0:
		queue_free()
	else:
		state = HITSTUN
		throw_timer.stop()
		kernel_timer.stop()
		kernels_to_throw = 0
		
		var knockback_dir = (global_position - attacker_position).normalized()
		velocity.y = KNOCKBACK_HOP
		velocity.x = knockback_dir.x * KNOCKBACK_FORCE
		
		await get_tree().create_timer(0.5).timeout
		if state != HITSTUN:
			throw_timer.start(randf_range(3.0, 5.0))
