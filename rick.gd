extends CharacterBody2D

const HONEY_GLOB_SCENE = preload("res://honey_glob.tscn")

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
const CLIMB_SPEED = 150.0
const WALL_JUMP_PUSHBACK = 350.0
const KNOCKBACK_HOP = -200.0
const KNOCKBACK_FORCE = 300.0

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

var health = 3
var lives = 3
var is_invincible = false

enum {IDLE, RUN, JUMP, FALL, CLIMB, ATTACK, HURT, DEAD}
var state = IDLE

@onready var sprite = $Sprite2D 
@onready var sticky_hand = $StickyHand 
@onready var camera = $Camera2D

func _ready():
	add_to_group("player")
	sprite.play("idle")
	sticky_hand.monitoring = false


func _physics_process(delta):
	
	if not is_on_floor():
		velocity.y += gravity * delta
		
	if state in [ATTACK, HURT, DEAD]:
		move_and_slide()
		return
		
	var on_wall = is_on_wall()
	var climb_input = Input.get_axis("ui_up", "ui_down")
	
	if on_wall and not is_on_floor() and (Input.is_action_pressed("ui_left") or Input.is_action_pressed("ui_right")):
		state = CLIMB
	elif state == CLIMB and not on_wall:
		state = FALL
	
	if state == CLIMB:
		velocity.y = climb_input * CLIMB_SPEED
		sprite.play("climb")
		if Input.is_action_just_pressed("ui_accept"):
			state = JUMP
			var wall_normal = get_wall_normal()
			velocity.y = JUMP_VELOCITY
			velocity.x = wall_normal.x * WALL_JUMP_PUSHBACK
	else:
		var direction = Input.get_axis("ui_left", "ui_right")
		
		if Input.is_action_just_pressed("ui_accept") and is_on_floor():
			state = JUMP
			velocity.y = JUMP_VELOCITY
			sprite.play("jump_start")
		
		if Input.is_action_just_pressed("melee"):
			attack()
		if Input.is_action_just_pressed("shoot"):
			shoot()
		
		if direction:
			velocity.x = direction * SPEED
			sprite.flip_h = (direction < 0)
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)

	update_animation()
	
	if is_invincible:
		sprite.modulate.a = 0.5 + (0.5 * sin(Time.get_ticks_msec() * 0.02))
	else:
		sprite.modulate.a = 1.0

	move_and_slide()


func update_animation():
	if state in [ATTACK, HURT, DEAD, CLIMB]:
		return

	if not is_on_floor():
		# --- THIS IS THE FIX ---
		if velocity.y < 0: # RISING
			state = JUMP
			if sprite.animation != "jump_start":
				sprite.play("jump_fall")
		else: # FALLING
			state = FALL
			sprite.play("jump_rise") 
		# --- END FIX ---
	else:
		if state == FALL:
			state = IDLE
			sprite.play("land")
		elif state != JUMP:
			if velocity.x != 0:
				state = RUN
				sprite.play("run")
			else:
				state = IDLE
				sprite.play("idle")

func _on_animation_finished():
	var anim = sprite.animation
	
	if anim == "punch" or anim == "throw":
		state = IDLE
		update_animation()
		
	if anim in ["land", "jump_start"]:
		update_animation()
	if anim == "hurt":
		state = IDLE
		update_animation()
	if anim == "death":
		print("Player is dead.")


func _on_frame_changed():
	var anim = sprite.animation
	
	if anim == "punch":
		if sprite.frame == 1:
			sticky_hand.monitoring = true
		else:
			sticky_hand.monitoring = false
			
	if anim == "throw":
		if sprite.frame == 1:
			spawn_honey_glob()


func attack():
	if not is_on_floor() or state in [ATTACK, HURT, JUMP]:
		return
	state = ATTACK
	sprite.play("punch")
	velocity.x = 0

func shoot():
	if not is_on_floor() or state in [ATTACK, HURT, JUMP]:
		return
	if get_tree().get_nodes_in_group("honey_glob").size() >= 3:
		return
	state = ATTACK
	sprite.play("throw")
	velocity.x = 0

func spawn_honey_glob():
	var glob = HONEY_GLOB_SCENE.instantiate()
	if glob == null: return
	var shoot_direction = -1 if sprite.flip_h else 1
	glob.direction = shoot_direction
	var spawn_offset = Vector2(40.0 * shoot_direction, 0.0) 
	glob.global_position = global_position + spawn_offset
	glob.z_index = 100
	get_parent().add_child(glob)

func take_damage(attacker_position):
	if is_invincible or state == DEAD:
		return
	health -= 1
	state = HURT
	sprite.play("hurt")
	is_invincible = true
	var knockback_dir = (global_position - attacker_position).normalized()
	velocity.y = KNOCKBACK_HOP
	velocity.x = knockback_dir.x * KNOCKBACK_FORCE
	get_tree().create_timer(2.0).timeout.connect(_on_invincibility_ended)
	print("Rick was hit! Health: ", health)
	if health <= 0:
		die()

func _on_invincibility_ended():
	is_invincible = false

func die():
	state = DEAD
	sprite.play("death")
	velocity.x = 0
