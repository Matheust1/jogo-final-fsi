extends CharacterBody2D

const PROJETIL = preload("res://scenes/projetil.tscn")

@onready var sprite = $AnimatedSprite2D
@onready var tiro = $tiro
@onready var andarGrama = $andarGrama
@onready var timerPasso = $TimerPasso

var ultimoIndice = 2
var atirando = false

@export var distanciaTiro = 20.0
@export var alturaTiro = -55.5

@export var velocidadeAndar = 80.0
@export var velocidadeCorrida = 130.0
@export var aceleracao = 1500.0
@export var atrito = 1300.0
@export var intervaloAndar = 0.63
@export var intervaloCorrida = 0.45

func _physics_process(delta: float) -> void:
	if atirando:
		velocity = Vector2.ZERO
		timerPasso.stop()
		return
	
	var direcao = Input.get_vector("esquerda", "direita", "cima", "baixo")
	
	if direcao != Vector2.ZERO:
		if (Input.is_action_pressed("correr")):
			velocity = velocity.move_toward(direcao*velocidadeCorrida, aceleracao*delta)
			timerPasso.wait_time = intervaloCorrida
			var angulo = direcao.angle()
			var fatia = roundi(angulo/(TAU/8))
			ultimoIndice = wrapi(fatia, 0, 8)
		
			sprite.play("correndo_" + str(ultimoIndice))
		
		else:
			velocity = velocity.move_toward(direcao*velocidadeAndar, aceleracao*delta)
			timerPasso.wait_time = intervaloAndar
			var angulo = direcao.angle()
			var fatia = roundi(angulo/(TAU/8))
			ultimoIndice = wrapi(fatia, 0, 8)
		
			sprite.play("andando_" + str(ultimoIndice))
		
		if timerPasso.is_stopped():
			timerPasso.start()
			andarGrama.play()
	else:
		timerPasso.stop()
		velocity = velocity.move_toward(Vector2.ZERO, atrito * delta)
		sprite.play("parado_" + str(ultimoIndice))
		
		if (Input.is_action_just_pressed("atirar")):
			atirando = true
			sprite.play("atirandoParado_" + str(ultimoIndice))
			tiro.play()
			atirar()

	move_and_slide()
	
func atirar() -> void:
	var projetil = PROJETIL.instantiate()
	
	var angulo = ultimoIndice * TAU / 8
	var direcao = Vector2.from_angle(angulo)
	
	projetil.direcao = direcao
	projetil.rotation = angulo
	
	get_parent().add_child(projetil)
	projetil.global_position = global_position + direcao * distanciaTiro + Vector2(0, alturaTiro)

func _on_animated_sprite_2d_animation_finished() -> void:
	if sprite.animation.begins_with("atirandoParado_"):
		atirando = false


func _on_timer_passo_timeout() -> void:
	andarGrama.play()
