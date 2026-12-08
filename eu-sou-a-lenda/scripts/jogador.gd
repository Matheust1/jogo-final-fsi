
extends CharacterBody2D

const PROJETIL = preload("res://scenes/projetil.tscn")

@onready var sprite = $AnimatedSprite2D
@onready var tiro = $tiro
@onready var andarGrama = $andarGrama
@onready var timerPasso = $TimerPasso

var ultimoIndice = 2
var atirando = false

var vida = 0
var imortal = 0.0
var morto = false
var tweenDano = null

var recebendoDano = false

@export var distanciaTiro = 20.0
@export var alturaTiro = -55.5

@export var vidaMax = 100
@export var tempoImortal = 3.0

@export var velocidadeAndar = 35.0
@export var velocidadeCorrida = 85.0
@export var aceleracao = 1500.0
@export var atrito = 1300.0
@export var intervaloAndar = 0.63
@export var intervaloCorrida = 0.45

func _ready() -> void:
	vida = vidaMax
	atualizarVida()

func _physics_process(delta: float) -> void:
	if morto:
		return

	if imortal > 0:
		imortal = maxf(0, imortal - delta)
		
	if recebendoDano:
		return

	if atirando:
		velocity = Vector2.ZERO
		timerPasso.stop()
		return

	var direcao = Input.get_vector("esquerda", "direita", "cima", "baixo")

	if direcao != Vector2.ZERO:
		if Input.is_action_pressed("correr"):
			velocity = velocity.move_toward(direcao * velocidadeCorrida, aceleracao * delta)
			timerPasso.wait_time = intervaloCorrida
			var angulo = direcao.angle()
			var fatia = roundi(angulo / (TAU / 8))
			ultimoIndice = wrapi(fatia, 0, 8)
			sprite.play("correndo_" + str(ultimoIndice))
		else:
			velocity = velocity.move_toward(direcao * velocidadeAndar, aceleracao * delta)
			timerPasso.wait_time = intervaloAndar
			var angulo = direcao.angle()
			var fatia = roundi(angulo / (TAU / 8))
			ultimoIndice = wrapi(fatia, 0, 8)
			sprite.play("andando_" + str(ultimoIndice))

		if timerPasso.is_stopped():
			timerPasso.start()
			andarGrama.play()
	else:
		timerPasso.stop()
		velocity = velocity.move_toward(Vector2.ZERO, atrito * delta)
		sprite.play("parado_" + str(ultimoIndice))

		if Input.is_action_just_pressed("atirar"):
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

	elif sprite.animation.begins_with("dano_"):
		recebendoDano = false
		sprite.play("parado_" + str(ultimoIndice))

func _on_timer_passo_timeout() -> void:
	andarGrama.play()

func receberDano(dano: int) -> void:
	if morto or imortal > 0 or recebendoDano:
		return

	vida -= dano
	imortal = tempoImortal
	atualizarVida()

	velocity = Vector2.ZERO
	timerPasso.stop()

	if vida <= 0:
		vida = 0
		morto = true
		sprite.play("morte_" + str(ultimoIndice))

		await get_tree().create_timer(1.0).timeout
		get_tree().change_scene_to_file("res://scenes/game_over.tscn")
		return

	recebendoDano = true
	sprite.play("dano_" + str(ultimoIndice))

func atualizarVida() -> void:
	get_tree().call_group("interface", "atualizarVida", vida, vidaMax)
