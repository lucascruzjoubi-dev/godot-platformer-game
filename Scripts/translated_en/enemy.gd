extends CharacterBody2D

enum State { IDLE, CHASE }

@export var damage: int = 1
@export var chase_speed := 175.0
@export var jump_velocity := -360.0
@export var stopping_distance := 18.0
@export var max_hp: int = 3

var state: State = State.IDLE
var direction := 0.0  # It starts at 0 so that it remains in IDLE
var target: CharacterBody2D = null
var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var current_hp: int

@onready var floor_ray: RayCast2D = $FloorRay
@onready var wall_ray: RayCast2D = $WallRay
@onready var jump_cooldown: Timer = $JumpCooldown
@onready var detection_area: Area2D = $DetectionArea
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var robot_explosion: Node2D = $RobotExplosion
@onready var sparks: GPUParticles2D = $RobotExplosion/Sparks
@onready var smoke_and_fire: GPUParticles2D = $RobotExplosion/SmokeAndFire

func _ready() -> void:
	current_hp = max_hp
	 # Ensures that there is no duplicate connection if you have already connected through the editor
	if not detection_area.body_entered.is_connected(_on_detection_area_body_entered):
		detection_area.body_entered.connect(_on_detection_area_body_entered)
	if not detection_area.body_exited.is_connected(_on_detection_area_body_exited):
		detection_area.body_exited.connect(_on_detection_area_body_exited)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

	match state:
		State.IDLE:
			direction = 0.0
			velocity.x = move_toward(velocity.x, 0.0, chase_speed * 6.0 * delta)
		State.CHASE:
			_chase_logic()

	_update_animation_and_facing()
	move_and_slide()

func _chase_logic() -> void:
	if not is_instance_valid(target):
		state = State.IDLE
		direction = 0.0
		return

	var offset := target.global_position - global_position

	if abs(offset.x) > stopping_distance:
		direction = sign(offset.x)
		velocity.x = direction * chase_speed
	else:
		direction = 0.0
		velocity.x = 0.0

func _update_animation_and_facing() -> void:
	if direction != 0.0:
		sprite.flip_h = direction < 0.0  # Change to > 0.0 if the original sprite is facing left
		floor_ray.position.x = abs(floor_ray.position.x) * direction
		wall_ray.target_position.x = abs(wall_ray.target_position.x) * direction
		sprite.play("Walking")
	else:
		sprite.play("Idle")

func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		target = body as CharacterBody2D
		state = State.CHASE

func _on_detection_area_body_exited(body: Node2D) -> void:
	if body == target:
		target = null
		state = State.IDLE
		
func take_damage(quantity: int) -> void:
	current_hp -= quantity
	aplicar_wiggle()
	
	modulate = Color.RED
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color.WHITE, 0.35)
	
	if current_hp <= 0:
		morrer()
		
func morrer() -> void:
	# 1. Desvincula o grupo da explosão para continuar rodando após o robô sumir
	robot_explosion.reparent(get_parent())
	robot_explosion.global_position = global_position
	
	# 2. Dispara as faíscas e a fumaça juntas
	sparks.emitting = true
	smoke_and_fire.emitting = true
	
	# 3. Limpa o nó da explosão da memória quando a fumaça (mais longa) acabar
	smoke_and_fire.finished.connect(robot_explosion.queue_free)

	queue_free() # Remove o inimigo da cena
	
func aplicar_wiggle() -> void:
	sprite.modulate = Color(2.5, 0.5, 0.5) # Brilho vermelho/alaranjado de curto-circuito
	var tween := create_tween()
	
	tween.tween_property(sprite, "position:x", 6.0, 0.04)
	tween.tween_property(sprite, "position:x", -6.0, 0.04)
	tween.tween_property(sprite, "position:x", 4.0, 0.04)
	tween.tween_property(sprite, "position:x", -4.0, 0.04)
	tween.tween_property(sprite, "position:x", 0.0, 0.04)
	tween.parallel().tween_property(sprite, "modulate", Color.WHITE, 0.2)
