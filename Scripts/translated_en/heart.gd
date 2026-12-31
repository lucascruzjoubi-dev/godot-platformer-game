extends Control

@onready var icon: TextureRect = $icon
var it_s_full: bool = true

func lose_life() -> void:
	if not it_s_full:
		return
	it_s_full = false
	
	icon.pivot_offset = icon.size / 2.0
	
	   # Overexposed white flash
	var teen_flash = create_tween()
	icon.self_modulate = Color(5.0, 5.0, 5.0, 1.0)
	teen_flash.tween_property(icon, "self_modulate", Color(1.0, 1.0, 1.0, 1.0), 0.15)
	
	   # Side shake on child (does not affect HBoxContainer)
	var tween_shake = create_tween()
	var strength = 4.0
	var team = 0.04
	tween_shake.tween_property(icon, "Position", strength, team)
	tween_shake.tween_property(icon, "Position", -strength, team)
	tween_shake.tween_property(icon, "Position", strength * 0.5, team)
	tween_shake.tween_property(icon, "Position", -strength * 0.5, team)
	tween_shake.tween_property(icon, "Position", 0.0, team)
	
	   # It darkens at the end to indicate a lost heart
	await tween_shake.finished
	icon.self_modulate = Color(0.25, 0.25, 0.25, 0.6)

func restore_life() -> void:
	it_s_full = true
	icon.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
	icon.position = Vector2.ZERO
