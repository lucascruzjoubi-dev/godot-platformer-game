#extends CanvasLayer
#
#@export var textura_coracao_cheio: Texture2D
#@export var textura_coracao_vazio: Texture2D
#
#@onready var container_coracoes: HBoxContainer = %ContainerCoracoes
#
#func _on_player_vida_alterada(vida_atual: int, vida_maxima: int) -> void:
	## 1. Garante que existem TextureRects suficientes para a vida_maxima
	#while container_coracoes.get_child_count() < vida_maxima:
		#var novo_coracao := TextureRect.new()
		#novo_coracao.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		#novo_coracao.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
		#novo_coracao.custom_minimum_size = Vector2(32, 32)
		#container_coracoes.add_child(novo_coracao)
	#
	## 2. Remove corações extras caso a vida_maxima tenha diminuído
	#while container_coracoes.get_child_count() > vida_maxima:
		#var ultimo_coracao = container_coracoes.get_child(container_coracoes.get_child_count() - 1)
		#ultimo_coracao.queue_free()
	#
	## 3. Atualiza a imagem de cada coração (cheio ou vazio)
	#for i in range(vida_maxima):
		#var coracao: TextureRect = container_coracoes.get_child(i)
		#if i < vida_atual:
			#coracao.texture = textura_coracao_cheio
		#else:
			#coracao.texture = textura_coracao_vazio
#
#func atualizar_vida(vida_atual: int) -> void:
	#var coracoes = container_coracoes.get_children()
	#
	#for i in range(coracoes.size()):
		#var coracao = coracoes[i]
		#if i < vida_atual:
			#coracao.restaurar_vida()
		#else:
			#coracao.perder_vida()

extends CanvasLayer

@export var textura_coracao_cheio: Texture2D
@export var textura_coracao_vazio: Texture2D

@onready var container_coracoes: HBoxContainer = %ContainerCoracoes

func _on_player_vida_alterada(vida_atual: int, vida_maxima: int) -> void:
	# 1. Garante que existem suportes (Control) suficientes para a vida máxima
	while container_coracoes.get_child_count() < vida_maxima:
		var suporte := Control.new()
		suporte.custom_minimum_size = Vector2(32, 32) # Ajuste para o tamanho que você usava antes
		
		var icone := TextureRect.new()
		icone.name = "Icone"
		icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icone.size = suporte.custom_minimum_size
		
		suporte.add_child(icone)
		container_coracoes.add_child(suporte)
	
	# 2. Atualiza as texturas e dispara a animação se perdeu vida
	var suportes = container_coracoes.get_children()
	for i in range(suportes.size()):
		var suporte = suportes[i]
		suporte.visible = i < vida_maxima
		
		if i < vida_maxima:
			var icone: TextureRect = suporte.get_node("Icone")
			var devia_estar_cheio = i < vida_atual
			var estava_cheio = (icone.texture == textura_coracao_cheio)
			
			if devia_estar_cheio:
				icone.texture = textura_coracao_cheio
			else:
				# Só anima se o coração estava cheio e acabou de ficar vazio
				if estava_cheio:
					animar_dano(icone)
				else:
					icone.texture = textura_coracao_vazio

func animar_dano(icone: TextureRect) -> void:
	# Flash branco estourado
	var tween_flash = create_tween()
	icone.self_modulate = Color(5.0, 5.0, 5.0, 1.0)
	tween_flash.tween_property(icone, "self_modulate", Color(1.0, 1.0, 1.0, 1.0), 0.15)
	
	# Tremida lateral
	var tween_shake = create_tween()
	var forca = 4.0
	var tempo = 0.04
	tween_shake.tween_property(icone, "position:x", forca, tempo)
	tween_shake.tween_property(icone, "position:x", -forca, tempo)
	tween_shake.tween_property(icone, "position:x", forca * 0.5, tempo)
	tween_shake.tween_property(icone, "position:x", -forca * 0.5, tempo)
	tween_shake.tween_property(icone, "position:x", 0.0, tempo)
	
	# Troca para a textura de coração vazio ao terminar a tremida
	await tween_shake.finished
	icone.texture = textura_coracao_vazio
