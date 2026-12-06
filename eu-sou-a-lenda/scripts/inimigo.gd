extends CharacterBody2D

@onready var sprite = $AnimatedSprite2D
@onready var colisaoCorpo = $CollisionShape2D
@onready var colisaoHurtbox = $Hurtbox/CollisionShape2D

var jogador = null
var ultimoIndice = 1
var vida = 2
var morto = false
var tweenDano = null

@export var velocidade = 40.0
@export var distanciaVisao = 200.0
@export var distanciaParada = 25.0

func _ready() -> void:
	jogador = get_tree().get_first_node_in_group("jogador")

func _physics_process(_delta: float) -> void:
	if morto:
		return
	
	if not is_instance_valid(jogador):
		return
	
	var paraJogador = jogador.global_position - global_position
	var distancia = paraJogador.length()
	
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
	
	colisaoCorpo.set_deferred("disabled", true)
	colisaoHurtbox.set_deferred("disabled", true)
	
	sprite.modulate = Color(1, 0.3, 0.3)
	
	var tween = create_tween()
	tween.tween_property(sprite, "modulate:a", 0.0, 0.4)
	tween.tween_callback(queue_free)
	
