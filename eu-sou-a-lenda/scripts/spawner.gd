extends Node2D

@export var maxInimigos = 8
@export var distMinima = 600.0
@export var distMaxima = 720.0
@export var limiteCima = -2304.0
@export var limiteBaixo = 2304.0
@export var limiteEsquerda = -4608.0
@export var limiteDireita = 4608.0
@export var centroZona = Vector2.ZERO
@export var raioZona = 400.0
@export var margem = 32.0

const INIMIGO = preload("res://scenes/inimigo.tscn")



func _on_timer_timeout() -> void:
	if get_tree().get_nodes_in_group("inimigos").size() >= maxInimigos:
		return
	
	var player = get_tree().get_first_node_in_group("jogador")
	
	if not is_instance_valid(player):
		return
		
	for _i in range(10):
		var angulo = randf() * TAU
		var vetAngulo = Vector2.from_angle(angulo)
		var distancia = randf_range(distMinima, distMaxima)
		var posicao = player.global_position + vetAngulo * distancia
		
		posicao.x = clampf(posicao.x, limiteEsquerda + margem, limiteDireita - margem)
		posicao.y = clampf(posicao.y, limiteCima + margem, limiteBaixo - margem)
		
		if posicao.distance_to(player.global_position) < distMinima:
			continue
			
		if posicao.distance_to(centroZona) < raioZona:
			continue
			
		var inimigo = INIMIGO.instantiate()
		add_child(inimigo)
		inimigo.global_position = posicao
		break
