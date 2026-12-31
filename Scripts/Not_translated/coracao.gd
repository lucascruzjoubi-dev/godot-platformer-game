extends Control

@onready var icon: TextureRect = $Icone
var it_s_full: bool = true

func lose_life() -> void:
	if not it_s_full:
		return
	it_s_full = false
	
	icon.pivot_offset = icon.size / 2.0
	
	  # White flash burst
	var teen_flash = create_tween()
	icon.self_modulate = Color(5.0, 5.0, 5.0, 1.0)
	teen_flash.tween_property(icon, "self_modulate", Color(1.0, 1.0, 1.0, 1.0), 0.15)
	
	  # Side jitter in child (does not affect HBoxContainer)
	var tween_shake = create_tween()
	var Strenght = 4.0
	var team = 0.04
	tween_shake.tween_property(icon, "position:x", Strenght, team)
	tween_shake.tween_property(icon, "position:x", -Strenght, team)
	tween_shake.tween_property(icon, "position:x", Strenght * 0.5, team)
	tween_shake.tween_property(icon, "position:x", -Strenght * 0.5, team)
	tween_shake.tween_property(icon, "position:x", 0.0, team)
	
	  # Darkens at the end to indicate lost heart
	await tween_shake.finished
	icon.self_modulate = Color(0.25, 0.25, 0.25, 0.6)

func restore_life() -> void:
	it_s_full = true
	icon.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
	icon.position = Vector2.ZERO
