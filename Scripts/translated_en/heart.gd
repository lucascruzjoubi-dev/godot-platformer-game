extends Control

@onready var icon: TextureRect = $icon
var it_s_full: bool = true

func lose_life() -> void:
	if not it_s_full:
		return
	it_s_full = false
	
	icon.pivot_offset = icon.size / 2.0
	
	 # Overexposed white flash
	var tween_flash = create_tween()
	icon.self_modulate = Color(5.0, 5.0, 5.0, 1.0)
	tween_flash.tween_property(icon, "self_modulate", Color(1.0, 1.0, 1.0, 1.0), 0.15)
	
	 # Lateral shake on child (does not affect HBoxContainer)
	var tween_shake = create_tween()
	var strenght = 4.0
	var time = 0.04
	tween_shake.tween_property(icon, "Position X", strenght, time)
	tween_shake.tween_property(icon, "Position X", -strenght, time)
	tween_shake.tween_property(icon, "Position X", strenght * 0.5, time)
	tween_shake.tween_property(icon, "Position X", -strenght * 0.5, time)
	tween_shake.tween_property(icon, "Position X", 0.0, time)
	
	 # It darkens at the end to indicate a lost heart
	await tween_shake.finished
	icon.self_modulate = Color(0.25, 0.25, 0.25, 0.6)

func restore_life() -> void:
	it_s_full = true
	icon.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
	icon.position = Vector2.ZERO
