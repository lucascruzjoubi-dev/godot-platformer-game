  # extends CanvasLayer
  #
  # @export vartextura_coracao_cheio: Texture2D
  # @export var textura_coracao_vazio: Texture2D
  #
  # @onready var container_coracoes: HBoxContainer = %ContainerCoracoes
  #
  # func _on_player_altered_life(current_life: int, maximum_life: int) -> void:
	  # # 1. Ensure there are enough TextureRects for maximum_life
	  # while container_coracoes.get_child_count() < maximum_life:
		  # var new_heart := TextureRect.new()
		  # novo_coracao.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		  # novo_coracao.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
		  # novo_coracao.custom_minimum_size = Vector2(32, 32)
		  # container_coracoes.add_child(novo_coracao)
	  #
	  # # 2. Remove extra hearts if max_life has decreased
	  # while container_coracoes.get_child_count() > maximum_life:
		  # var ultimo_coracao = container_coracoes.get_child(container_coracoes.get_child_count() - 1)
		  # ultimo_coracao.queue_free()
	  #
	  # # 3. Updates the image of each heart (full or empty)
	  # for i in range(maximum_life):
		  # var coracao: TextureRect = container_coracoes.get_child(i)
		  # if i < current_life:
			  # coracao.texture = texto_coracao_cheio
		  # else:
			  # heart.texture = empty_heart_texture
  #
  # func update_life(current_life: int) -> void:
	  # var coracoes = container_coracoes.get_children()
	  #
	  # for i in range(coracoes.size()):
		  # var heart = hearts[i]
		  # if i < current_life:
			  # coracao.restaurar_vida()
		  # else:
			  # coracao.perder_vida()

extends CanvasLayer

@export var full_heart_texture: Texture2D
@export var empty_heart_texture: Texture2D

@onready var container_hearts: HBoxContainer = %ContainerCoracoes

func _on_player_vida_alterada(current_life: int, maximum_life: int) -> void:
	  # 1. Ensures that there are enough supports (Control) for maximum life
	while container_hearts.get_child_count() < maximum_life:
		var support := Control.new()
		support.custom_minimum_size = Vector2(32, 32)   # Adjust to the size you wore before
		
		var icon := TextureRect.new()
		icon.name = "Icone"
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.size = support.custom_minimum_size
		
		support.add_child(icon)
		container_hearts.add_child(support)
	
	  # 2. Updates the textures and triggers the animation if it lost life
	var supports = container_hearts.get_children()
	for i in range(supports.size()):
		var support = supports[i]
		support.visible = i < maximum_life
		
		if i < maximum_life:
			var icon: TextureRect = support.get_node("Icone")
			var must_have_been_full = i < current_life
			var it_was_full = (icon.texture == full_heart_texture)
			
			if must_have_been_full:
				icon.texture = full_heart_texture
			else:
				  # It only cheers up if the heart was full and has just become empty
				if it_was_full:
					animate_damage(icon)
				else:
					icon.texture = empty_heart_texture

func animate_damage(icon: TextureRect) -> void:
	  # White flash burst
	var teen_flash = create_tween()
	icon.self_modulate = Color(5.0, 5.0, 5.0, 1.0)
	teen_flash.tween_property(icon, "self_modulate", Color(1.0, 1.0, 1.0, 1.0), 0.15)
	
	  # Side tremor
	var tween_shake = create_tween()
	var Strenght = 4.0
	var team = 0.04
	tween_shake.tween_property(icon, "position:x", Strenght, team)
	tween_shake.tween_property(icon, "position:x", -Strenght, team)
	tween_shake.tween_property(icon, "position:x", Strenght * 0.5, team)
	tween_shake.tween_property(icon, "position:x", -Strenght * 0.5, team)
	tween_shake.tween_property(icon, "position:x", 0.0, team)
	
	  # Switch to empty heart texture when shaking ends
	await tween_shake.finished
	icon.texture = empty_heart_texture
