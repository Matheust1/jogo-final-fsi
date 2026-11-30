extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -400.0

@export var velocidade = 200

func _physics_process(delta: float) -> void:
	velocity.x = 0;
	velocity.y = 0;
	
	if (Input.is_action_pressed("baixo")):
		velocity.y = velocidade
	if (Input.is_action_pressed("cima")):
		velocity.y = -velocidade
	if (Input.is_action_pressed("direita")):
		velocity.x = velocidade
	if (Input.is_action_pressed("esquerda")):
		velocity.x = -velocidade

	move_and_slide()
