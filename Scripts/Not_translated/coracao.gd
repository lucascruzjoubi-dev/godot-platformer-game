extends Control

@onready var icone: TextureRect = $Icone
var esta_cheio: bool = true

func perder_vida() -> void:
	if not esta_cheio:
		return
	esta_cheio = false
	
	icone.pivot_offset = icone.size / 2.0
	
	# Flash branco estourado
	var tween_flash = create_tween()
	icone.self_modulate = Color(5.0, 5.0, 5.0, 1.0)
	tween_flash.tween_property(icone, "self_modulate", Color(1.0, 1.0, 1.0, 1.0), 0.15)
	
	# Tremida lateral no filho (não afeta o HBoxContainer)
	var tween_shake = create_tween()
	var forca = 4.0
	var tempo = 0.04
	tween_shake.tween_property(icone, "position:x", forca, tempo)
	tween_shake.tween_property(icone, "position:x", -forca, tempo)
	tween_shake.tween_property(icone, "position:x", forca * 0.5, tempo)
	tween_shake.tween_property(icone, "position:x", -forca * 0.5, tempo)
	tween_shake.tween_property(icone, "position:x", 0.0, tempo)
	
	# Escurece no final para indicar coração perdido
	await tween_shake.finished
	icone.self_modulate = Color(0.25, 0.25, 0.25, 0.6)

func restaurar_vida() -> void:
	esta_cheio = true
	icone.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
	icone.position = Vector2.ZERO
