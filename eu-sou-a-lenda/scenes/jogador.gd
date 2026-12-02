extends CharacterBody2D

@onready var sprite = $AnimatedSprite2D
var ultimoIndice = 2

@export var velocidade = 100.0
@export var aceleracao = 1500.0
@export var atrito = 1300.0

func _physics_process(delta: float) -> void:
	var direcao = Input.get_vector("esquerda", "direita", "cima", "baixo")
	
	if direcao != Vector2.ZERO:
		velocity = velocity.move_toward(direcao*velocidade, aceleracao*delta)
		var angulo = direcao.angle()
		var fatia = roundi(angulo/(TAU/8))
		ultimoIndice = wrapi(fatia, 0, 8)
		
		sprite.play("andando_" + str(ultimoIndice))
	else:
		velocity = velocity.move_toward(Vector2.ZERO, atrito * delta)
		sprite.play("parado_" + str(ultimoIndice))

	move_and_slide()
