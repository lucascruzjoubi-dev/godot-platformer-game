extends CanvasLayer

@export var full_heart_texture: Texture2D
@export var empty_heart_texture: Texture2D

@onready var hearts_container: HBoxContainer = %HeartContainer

func _on_player_changed_health(current_life: int, max_hp: int) -> void:
	   # 1. Ensures that there are sufficient supports (Control) for maximum life
	while hearts_container.get_child_count() < max_hp:
		var support := Control.new()
		support.custom_minimum_size = Vector2(32, 32)    # Adjust to the size you used to wear
		
		var icon := TextureRect.new()
		icon.name = "Icon"
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.size = support.custom_minimum_size
		
		support.add_child(icon)
		hearts_container.add_child(support)
	
	   # 2. Updates the textures and triggers the animation if health is lost.
	var supports = hearts_container.get_children()
	for i in range(supports.size()):
		var support = supports[i]
		support.visible = i < max_hp
		
		if i < max_hp:
			var icon: TextureRect = support.get_node("Icon")
			var it_should_have_been_full = i < current_life
			var it_was_full = (icon.texture == full_heart_texture)
			
			if it_should_have_been_full:
				icon.texture = full_heart_texture
			else:
				   # It only cheers up if the heart was full and has just become empty
				if it_was_full:
					animate_damage(icon)
				else:
					icon.texture = empty_heart_texture

func animate_damage(icon: TextureRect) -> void:
	   # Overexposed white flash
	var teen_flash = create_tween()
	icon.self_modulate = Color(5.0, 5.0, 5.0, 1.0)
	teen_flash.tween_property(icon, "self_modulate", Color(1.0, 1.0, 1.0, 1.0), 0.15)
	
	   # Side shake
	var tween_shake = create_tween()
	var Strenght = 4.0
	var team = 0.04
	tween_shake.tween_property(icon, "position:x", Strenght, team)
	tween_shake.tween_property(icon, "position:x", -Strenght, team)
	tween_shake.tween_property(icon, "position:x", Strenght * 0.5, team)
	tween_shake.tween_property(icon, "position:x", -Strenght * 0.5, team)
	tween_shake.tween_property(icon, "position:x", 0.0, team)
	
	   # Switch to the empty heart texture when the shaking stops
	await tween_shake.finished
	icon.texture = empty_heart_texture

@onready var victory_screen = $VictoryScreen

func _on_goal_level_completed() -> void:
	victory_screen.visible = true
	get_tree().paused = true

func _on_button_pressed() -> void:
	print("Button clicked!")
	get_tree().paused = false
	get_tree().reload_current_scene()
