extends Area2D

@export var damage: int = 1

func _on_body_entered(body: Node2D) -> void:
	print("Hit the player!")
	if body.has_method("take_damage"):
		body.take_damage(damage, global_position)
