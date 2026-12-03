extends CharacterBody2D

@onready var sprite = $AnimatedSprite2D

var ultimoIndice = 2
var atirando = false

@export var velocidadeAndar = 100.0
@export var velocidadeCorrida = 150.0
@export var aceleracao = 1500.0
@export var atrito = 1300.0

func _physics_process(delta: float) -> void:
	if atirando:
		velocity = Vector2.ZERO
		return
	
	var direcao = Input.get_vector("esquerda", "direita", "cima", "baixo")
	
	if direcao != Vector2.ZERO:
		if (Input.is_action_pressed("correr")):
			velocity = velocity.move_toward(direcao*velocidadeCorrida, aceleracao*delta)
			var angulo = direcao.angle()
			var fatia = roundi(angulo/(TAU/8))
			ultimoIndice = wrapi(fatia, 0, 8)
		
			sprite.play("correndo_" + str(ultimoIndice))
		
		else:
			velocity = velocity.move_toward(direcao*velocidadeAndar, aceleracao*delta)
			var angulo = direcao.angle()
			var fatia = roundi(angulo/(TAU/8))
			ultimoIndice = wrapi(fatia, 0, 8)
		
			sprite.play("andando_" + str(ultimoIndice))
	else:
		velocity = velocity.move_toward(Vector2.ZERO, atrito * delta)
		sprite.play("parado_" + str(ultimoIndice))
		
		if (Input.is_action_just_pressed("atirar")):
			atirando = true
			sprite.play("atirandoParado_" + str(ultimoIndice))

	move_and_slide()

func _on_animated_sprite_2d_animation_finished() -> void:
	print("fim do tiro")
	if sprite.animation.begins_with("atirandoParado_"):
		atirando = false
