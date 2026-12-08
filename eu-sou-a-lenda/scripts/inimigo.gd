
extends CharacterBody2D

@onready var sprite = $AnimatedSprite2D
@onready var colisaoCorpo = $CollisionShape2D
@onready var colisaoHurtbox = $Hurtbox/CollisionShape2D
@onready var timerDano = $TimerDano

var jogador = null
var ultimoIndice = 1
var vida = 4
var morto = false
var tweenDano = null
var atacando = false


@export var distanciaAtaque = 70.0
@export var velocidade = 40.0
@export var distanciaVisao = 300.0
@export var distanciaParada = 25.0
@export var danoContato = 25
@export var intervaloDano = 1.0

func _ready() -> void:
	jogador = get_tree().get_first_node_in_group("jogador")
	timerDano.wait_time = intervaloDano

func _physics_process(_delta: float) -> void:
	if morto or atacando:
		return

	if not is_instance_valid(jogador):
		return

	var paraJogador = jogador.global_position - global_position
	var distancia = paraJogador.length()

	if distancia <= distanciaAtaque:
		if timerDano.is_stopped():
			timerDano.start()
	else:
		timerDano.stop()

	if distancia <= distanciaVisao:
		var angulo = paraJogador.angle()
		var fatia = roundi(angulo / (TAU / 4))
		ultimoIndice = wrapi(fatia, 0, 4)

		if distancia > distanciaParada:
			velocity = paraJogador.normalized() * velocidade
			sprite.play("andando_" + str(ultimoIndice))
		else:
			velocity = Vector2.ZERO
			sprite.play("parado_" + str(ultimoIndice))
	else:
		velocity = Vector2.ZERO
		sprite.play("parado_" + str(ultimoIndice))

	move_and_slide()

func _on_timer_dano_timeout() -> void:
	if morto or atacando or not is_instance_valid(jogador):
		return

	var paraJogador = jogador.global_position - global_position
	var distancia = paraJogador.length()

	if distancia <= distanciaAtaque:
		var angulo = paraJogador.angle()
		var fatia = roundi(angulo / (TAU / 4))
		ultimoIndice = wrapi(fatia, 0, 4)

		atacando = true
		velocity = Vector2.ZERO
		sprite.play("stomp_" + str(ultimoIndice))
		jogador.receberDano(danoContato)

func tomarDano() -> void:
	if morto:
		return
	
	vida -= 1

	if vida <= 0:
		morrer()
	else:
		piscar()

func piscar() -> void:
	if tweenDano and tweenDano.is_valid():
		tweenDano.kill()

	sprite.modulate = Color(1, 0.3, 0.3)
	tweenDano = create_tween()
	tweenDano.tween_property(sprite, "modulate", Color.WHITE, 0.15)

func morrer() -> void:
	morto = true

	if tweenDano and tweenDano.is_valid():
		tweenDano.kill()

	velocity = Vector2.ZERO
	sprite.stop()

	timerDano.stop()
	colisaoCorpo.set_deferred("disabled", true)
	colisaoHurtbox.set_deferred("disabled", true)

	sprite.modulate = Color(1, 0.3, 0.3)

	var tween = create_tween()
	tween.tween_property(sprite, "modulate:a", 0.0, 0.4)
	tween.tween_callback(queue_free)


func _on_animated_sprite_2d_animation_finished() -> void:
	if sprite.animation.begins_with("stomp_"):
		atacando = false

	elif sprite.animation.begins_with("morte_"):
		queue_free()
