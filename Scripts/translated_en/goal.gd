extends Area2D

signal level_completed

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):  # Make sure your Player is in the "player" group
		level_completed.emit()
