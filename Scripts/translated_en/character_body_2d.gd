extends CharacterBody2D

signal changed_life(current_life: int, max_hp: int)

@export_group("Movement")
@export var double_tap_window: float = 0.25
@export var max_hp: int = 5
@export var speed := 400
@export var jump_velocity := -500.0
@export var jump_cut_multiplier: float = 0.5 
@export var sprint_speed := 700
@export var release_grace_time: float = 0.1
@export var loan_maturity_acceleration: float = 1200.0
@export var max_jumps: int = 2

@export_group("Dash")
@export var max_charge_time: float = 1.2      # Maximum time holding the mouse
@export var min_dash_force: float = 500.0     # Minimum force when making just one click
@export var max_dash_force: float = 1150.0    # Maximum loaded force
@export var dash_duration: float = 0.22       # Time in which gravity is turned off in dash
@export var air_slowdown: float = 0.15        # Slow motion in the air while aiming (0.15 = 15% speed)
@export var aim_line_length: float = 130.0    # Fixed line length
@export var line_width: float = 4.0
@export var dash_segment_length: float = 10.0
@export var min_dash_damage: int = 1
@export var max_dash_damage: int = 3

@export var knockback_force := Vector2(300.0, -250.0)  # Push back and up a little
@export var invulnerability_duration := 1.0


  # Charging mechanic for attacking enemies
var is_charging: bool = false
var current_charge: float = 0.0
var dash_timer: float = 0.0
var can_dash: bool = true
var is_dash_invincible: bool = false

var is_sprinting: bool = false
var tap_timer: float = 0.0
var last_direction: float = 0.0
var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var current_life: int
var invincibility: bool = false
var grace_timer: float = 0.0
var coyote_timer: float = 0.0
var jump_count: int = 0
var current_dash_damage: int = 1
var hit_enemies: Array[Node2D] = []   # Avoid hitting the same enemy multiple times in the same dash
var is_invulnerable := false
var knockback_timer := 0.0

@onready var burst_dust: GPUParticles2D = $BurstDust
@onready var invincibility_timer: Timer = $TimerInvincibility
@onready var dust_particles: GPUParticles2D = $DustParticles
@onready var anime: AnimationPlayer = $AnimationPlayer
@onready var sprite: Node2D = $VisualPivot/Sprite2D
@onready var dash_particles: GPUParticles2D = $GPUParticles2D
@onready var dash_hitbox: Area2D = $DashHitbox

func _ready() -> void:
	current_life = max_hp
	changed_life.emit(current_life, max_hp)
	dash_hitbox.monitoring = false
	
	
func take_damage(quantity: int, attacker_position: Vector2) -> void:
	if invincibility or is_dash_invincible:
		return
	
	current_life = clamp(current_life - quantity, 0, max_hp)
	changed_life.emit(current_life, max_hp)
	
	var knockback_dir = sign(global_position.x - attacker_position.x)
	if knockback_dir == 0:
		knockback_dir = -1  # Default value if they are in exactly the same X
	
	velocity.x = knockback_dir * knockback_force.x
	velocity.y = knockback_force.y
	knockback_timer = 0.2
	
	if current_life <= 0:
		to_die_for()
	else:
		enable_invincibility()
		
	start_invulnerability()

func heal(quantity: int) -> void:
	current_life = clamp(current_life + quantity, 0, max_hp)
	changed_life.emit(current_life, max_hp)

func enable_invincibility() -> void:
	invincibility = true
	modulate.a = 0.5
	invincibility_timer.start()

func to_die_for() -> void:
	get_tree().call_deferred("reload_current_scene")

func _on_timer_invencibilidade_timeout() -> void:
	invincibility = false
	modulate.a = 1.0

func _physics_process(delta: float) -> void:
	if tap_timer > 0:
		tap_timer -= delta

	if is_on_floor() and dash_timer <= 0.0:
		can_dash = true
		
	
	if knockback_timer > 0:
		knockback_timer -= delta
		velocity.x = move_toward(velocity.x, 0, 800 * delta)
	else:
		 # Enter your normal walking, running and jumping code here
		normal_motion_process(delta)


	  # 1. Starts loading on click
	if Input.is_action_just_pressed("click") and can_dash and dash_timer <= 0.0:
		is_charging = true
		current_charge = 0.0
		queue_redraw()

	  # 2. While holding click
	if is_charging:
		  # Cancel with right click without freezing physics
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			is_charging = false
			current_charge = 0.0
			sprite.scale = Vector2.ONE
			queue_redraw()
		else:
			current_charge = min(current_charge + delta, max_charge_time)
			queue_redraw()
			
			var charge_ratio: float = current_charge / max_charge_time
			sprite.scale = Vector2(lerp(1.0, 1.3, charge_ratio), lerp(1.0, 0.7, charge_ratio))
			
			  # Slow down the character to make aiming easier
			if not is_on_floor():
				velocity.y = move_toward(velocity.y, gravity * air_slowdown, 2000.0 * delta)
				velocity.x = move_toward(velocity.x, 0.0, 1500.0 * delta)
			else:
				velocity.x = move_toward(velocity.x, 0.0, 2000.0 * delta)
			
			  # 3. Release the button and trigger the dash
			if Input.is_action_just_released("click"):
				run_dash()
				is_charging = false
				queue_redraw()

	  # 4. Normal physics (when NOT dash or charging)
	if dash_timer > 0.0:
		dash_timer -= delta
		if dash_timer <= 0.0:
			dash_hitbox.monitoring = false   # Turns off the attack when the dash ends
			get_tree().create_timer(0.08).timeout.connect(func(): is_dash_invincible = false)
	elif not is_charging:
		normal_motion_process(delta)


	move_and_slide()
	dust_particles.emitting = is_sprinting and is_on_floor() and abs(velocity.x) > speed

func run_dash() -> void:
	var charge_ratio: float = current_charge / max_charge_time
	var dash_speed: float = lerp(min_dash_force, max_dash_force, charge_ratio)
	var direction: Vector2 = global_position.direction_to(get_global_mouse_position())
	
	  # Calculates damage proportional to load (rounded to integer)
	current_dash_damage = roundi(lerp(float(min_dash_damage), float(max_dash_damage), charge_ratio))
	hit_enemies.clear()
	dash_hitbox.monitoring = true   # Connects the attack area
	
	velocity = direction * dash_speed
	dash_timer = dash_duration
	can_dash = false
	
	dash_particles.rotation = (-direction).angle()
	dash_particles.restart()
	dash_particles.emitting = true
	
	sprite.scale = Vector2(0.7, 1.35)
	var tween = create_tween()
	tween.tween_property(sprite, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_ELASTIC)
	
	is_dash_invincible = true   # Activates invincibility during attack
	dash_hitbox.monitoring = true
	
	velocity = direction * dash_speed
	dash_timer = dash_duration
	can_dash = false
	
func normal_motion_process(delta: float) -> void:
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
		velocity.x = move_toward(velocity.x, direction * target_speed, loan_maturity_acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, loan_maturity_acceleration * delta)
		
	if not is_on_floor():
		anime.play("Walking")
	elif direction != 0:
		anime.play("Walking")
	else:
		anime.play("RESET")

func _draw() -> void:
	if is_charging:
		var charge_ratio: float = current_charge / max_charge_time
		var say: Vector2 = to_local(get_global_mouse_position()).normalized()
		var line_color: Color = Color.WHITE.lerp(Color.RED, charge_ratio)
		var end_pos: Vector2 = say * aim_line_length
		
		draw_dashed_line(say * 16.0, end_pos, line_color, line_width, dash_segment_length, true)
		draw_circle(end_pos, 15.0, line_color)


func _on_dash_hitbox_body_entered(body: Node2D) -> void:
	if body == self or body in hit_enemies:
		return
	
	if body.has_method("take_damage"):
		body.take_damage(current_dash_damage, global_position)
		hit_enemies.append(body)
		can_dash = true   # Bonus: resets mid-air dash if you hit an enemy!


func start_invulnerability() -> void:
	is_invulnerable = true
	
	 # Make the sprite blink using Tween
	var tween = create_tween().set_loops(int(invulnerability_duration / 0.2))
	tween.tween_property(sprite, "modulate:a", 0.3, 0.1)  # It becomes semi-transparent
	tween.tween_property(sprite, "modulate:a", 1.0, 0.1)  # Back to normal
	
	await get_tree().create_timer(invulnerability_duration).timeout
	is_invulnerable = false
	sprite.modulate.a = 1.0  # Make sure it ends up visible