extends CharacterBody2D

@export var velocidade = 250.0
@export var aceleracao = 1500.0
@export var atrito = 1300.0

func _physics_process(delta: float) -> void:
	var direcao = Input.get_vector("esquerda", "direita", "cima", "baixo")
	
	if direcao != Vector2.ZERO:
		velocity = velocity.move_toward(direcao*velocidade, aceleracao*delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, atrito * delta)

	move_and_slide()
