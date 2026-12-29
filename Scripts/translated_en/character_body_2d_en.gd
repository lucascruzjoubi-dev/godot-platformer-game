extends CharacterBody2D

signal changed_life(current_life: int, max_hp: int)

@export var double_tap_window: float = 0.25
@export var max_hp: int = 5
@export var speed := 400
@export var jump_velocity := -500.0
@export var jump_cut_multiplier: float = 0.5 
@export var sprint_speed := 700
@export var release_grace_time: float = 0.1
@export var acceleration_of_loan_maturity: float = 1200.0
@export var max_jumps: int = 2

var is_sprinting: bool = false
var tap_timer: float = 0.0
var last_direction: float = 0.0
var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var current_life: int
var invincibility: bool = false
var grace_timer: float = 0.0
var coyote_timer: float = 0.0
var jump_count: int = 0
   # Called when the node enters the scene tree for the first time.

@onready var burst_dust: GPUParticles2D = $BurstDust
@onready var invincibility_timer: Timer = $TimerInvincibility
@onready var dust_particles: GPUParticles2D = $DustParticles
@onready var anime: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	current_life = max_hp
	changed_life.emit(current_life, max_hp)
	
func take_damage(quantity: int) -> void:
	if invincibility:
		return
	
	current_life = clamp(current_life - quantity, 0, max_hp)
	changed_life.emit(current_life, max_hp)
	
	if current_life <= 0:
		to_die_for()
	else:
		enable_invincibility()

func heal(quantity: int) -> void:
	current_life = clamp(current_life + quantity, 0, max_hp)
	changed_life.emit(current_life, max_hp)

func enable_invincibility() -> void:
	invincibility = true
	modulate.a = 0.5    # Makes the player semi-transparent as visual feedback.
	invincibility_timer.start()

func to_die_for() -> void:
	   # Reloads the current level (replace with Game Over screen if preferred)
	get_tree().call_deferred("reload_current_scene")

func _on_timer_invencibilidade_timeout() -> void:
	invincibility = false
	modulate.a = 1.0    # Restores normal opacity.
	
   # func _physics_process(delta: float) -> void:
	   # Gravity
	   # if tap_timer > 0:
		   # tap_timer -= delta
		   #
	   # if not is_on_floor():
		   # velocity.y += gravity * delta
	   # Jump
	   # if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		   # velocity.y += jump_velocity
	   #
	   # if Input.is_action_just_released("ui_accept") and velocity.y < 0:
		   # velocity.y *= jump_cut_multiplier
	   #
	   #
	   # #var current_speed := sprint_speed if is_sprinting else speed
	   #
	   # var direction := Input.get_axis("ui_left", "ui_right")
	   # if Input.is_action_just_pressed("ui_left") or Input.is_action_just_pressed("ui_right"):
		   # if tap_timer > 0 and direction == last_direction and is_on_floor():
			   # is_sprinting = true
			   # grace_timer = release_grace_time
			   # burst_dust.restart()
		   # else:
			   # tap_timer = double_tap_window
			   # last_direction = direction
			   #
	   # if direction != 0 and direction == last_direction:
		   # grace_timer = release_grace_time
	   # else:
		   # if direction != 0 and direction != last_direction:
			   # is_sprinting = false
		   # elif is_sprinting:
			   # grace_timer -= delta
			   # if grace_timer <= 0:
				   # is_sprinting = false
			   #
	   # var target_speed := sprint_speed if is_sprinting else speed
	   #
	   # if direction != 0:
		   # velocity.x = move_toward(velocity.x, direction * target_speed, acceleration * delta)
		   # anim.play("Walking")
	   # else:
		   # velocity.x = move_toward(velocity.x, 0, acceleration * delta)
		   # anim.play("RESET")
   #
	   # move_and_slide()
	   #
	   # dust_particles.emitting = is_sprinting and is_on_floor() and abs(velocity.x) > speed

func _physics_process(delta: float) -> void:
	if tap_timer > 0:
		tap_timer -= delta
		
	   # 1. Gravity and Coyote Time (keeps the jump working even if the animation lifts the collider)
	if is_on_floor():
		coyote_timer = 0.15
		jump_count = 0
	else:
		coyote_timer -= delta
		velocity.y += gravity * delta 


	if Input.is_action_just_pressed("ui_accept") and coyote_timer > 0.0:
		velocity.y = jump_velocity
		coyote_timer = 0.0
		
	if Input.is_action_just_pressed("ui_accept") and jump_count < max_jumps:
		velocity.y = jump_velocity
		jump_count += 1
	
	if Input.is_action_just_released("ui_accept") and velocity.y < 0:
		velocity.y *= jump_cut_multiplier
	
	   # 3. Steering and Sprinting (Double Tap)
	var direction := Input.get_axis("ui_left", "ui_right")
	
	if Input.is_action_just_pressed("ui_left") or Input.is_action_just_pressed("ui_right"):
		var pressed_dir := -1.0 if Input.is_action_just_pressed("ui_left") else 1.0
		
		if tap_timer > 0.0 and pressed_dir == last_direction:
			is_sprinting = true
			tap_timer = 0.0
			grace_timer = release_grace_time
			if is_on_floor():
				burst_dust.restart()
		else:
			tap_timer = double_tap_window
			last_direction = pressed_dir
	   # Double tap
			
	if direction != 0 and direction == last_direction:
		grace_timer = release_grace_time 
	else:
		if direction != 0 and direction != last_direction:
			is_sprinting = false
		elif is_sprinting:
			grace_timer -= delta
			if grace_timer <= 0:
				is_sprinting = false
			
	var target_speed := sprint_speed if is_sprinting else speed
	
	if direction != 0:
		velocity.x = move_toward(velocity.x, direction * target_speed, acceleration_of_loan_maturity * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, acceleration_of_loan_maturity * delta)

	move_and_slide()
		   # 4. Animation Control (only plays Walking if on the ground)
	if not is_on_floor():
		anime.play("Walking")    # Or put your jump animation here, e.g.: anim.play("Jump")
	elif direction != 0:
		anime.play("Walking")
	else:
		anime.play("RESET")
	
	
	dust_particles.emitting = is_sprinting and is_on_floor() and abs(velocity.x) > speed
