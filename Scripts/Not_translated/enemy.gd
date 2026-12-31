  # extends CharacterBody2D
  #
  # enum State { IDLE, CHASE }
  #
  # @export var damage: int = 1
  # @export var chase_speed := 175.0
  # @export var jump_velocity := -360.0
  # @export var stop_distance := 18.0
  #
  # var state: State = State.IDLE
  # var direction := -1.0
  # var target: CharacterBody2D = null
  # var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
  #
  # @onready var floor_ray: RayCast2D = $FloorRay
  # @onready var wall_ray: RayCast2D = $WallRay
  # @onready var jump_cooldown: Timer = $JumpCooldown
  # @onready var detection_area: Area2D = $DetectionArea
  # @onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
  #
  #
  # #@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
  #
  # func _ready() -> void:
	  # detection_area.body_entered.connect(_on_detection_area_body_entered)
	  # detection_area.body_exited.connect(_on_detection_area_body_exited)
  #
  # func _physics_process(delta: float) -> void:
	  # if not is_on_floor():
		  # velocity.y += gravity * delta
  #
	  # match state:
		  # State.IDLE:
			  # velocity.x = move_toward(velocity.x, 0.0, chase_speed * 6.0 * delta)
		  # State.CHASE:
			  #
			  # _chase_logic(delta)
			  #
	  # if direction != 0:
		  # velocity.x = direction * chase_speed
		  # $AnimatedSprite2D.play("Walking")
		  # $AnimatedSprite2D.flip_h = direction < 0 # Flip to > 0 if the original sprite looks to the left
	  # else:
		  # velocity.x = move_toward(velocity.x, 0, chase_speed)
		  # $AnimatedSprite2D.play("Idle")
  #
	  # move_and_slide()
  #
  # func _chase_logic(_delta: float) -> void:
	  # if not is_instance_valid(target):
		  # state = State.IDLE
		  # return
  #
	  # var offset := target.global_position - global_position
  #
	  # # Prevents shaking when the enemy has already touched the player
	  # if abs(offset.x) > stop_distance:
		  # direction = sign(offset.x)
		  # #_update_facing()
		  # velocity.x = direction * chase_speed
	  # else:
		  # velocity.x = 0.0
  #
  # #
  # #func _update_facing() -> void:
	  # #floor_ray.position.x = abs(floor_ray.position.x) * direction
	  # #wall_ray.target_position.x = abs(wall_ray.target_position.x) * direction
	  # #sprite.flip_h = direction > 0.0
  #
  # func _on_detection_area_body_entered(body: Node2D) -> void:
	  # if body.is_in_group("player"):
		  # target = body as CharacterBody2D
		  # state = State.CHASE
  #
  # func _on_detection_area_body_exited(body: Node2D) -> void:
	  # if body == target:
		  # target = null
		  # state = State.IDLE
		  # #
  # #func update_animacao() -> void:
	  # #if velocity.x > 0:
		  # #sprite.flip_h = false
	  # #elif velocity.x < 0:
		  # #sprite.flip_h = true
  # #
	  # #if not is_on_floor():
		  # #sprite.play("Walking")
	  # #elif abs(velocity.x) > 1.0:
		  # #sprite.play("Walking")
	  # #else:
		  # #sprite.play("Walking")


extends CharacterBody2D

enum State { IDLE, CHASE }

@export var damage: int = 1
@export var chase_speed := 175.0
@export var jump_velocity := -360.0
@export var stop_distance := 18.0

var state: State = State.IDLE
var direction := 0.0   # It starts at 0 so it stops at IDLE
var target: CharacterBody2D = null
var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")

@onready var floor_ray: RayCast2D = $FloorRay
@onready var wall_ray: RayCast2D = $WallRay
@onready var jump_cooldown: Timer = $JumpCooldown
@onready var detection_area: Area2D = $DetectionArea
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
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

	if abs(offset.x) > stop_distance:
		direction = sign(offset.x)
		velocity.x = direction * chase_speed
	else:
		direction = 0.0
		velocity.x = 0.0

func _update_animation_and_facing() -> void:
	if direction != 0.0:
		sprite.flip_h = direction < 0.0   # Change to > 0.0 if the original sprite looks to the left
		floor_ray.position.x = abs(floor_ray.position.x) * direction
		wall_ray.target_position.x = abs(wall_ray.target_position.x) * direction
		sprite.play("Walking")
	else:
		sprite.play("Idle")

func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		target = body as CharacterBody2D
		state = State.CHASE

func _on_detection_area_body_exited(body: Node2D) -> void:
	if body == target:
		target = null
		state = State.IDLE
