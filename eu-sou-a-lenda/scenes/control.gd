extends Control

@onready var barraVida = $ProgressBar

func _ready() -> void:
	add_to_group("interface")

func atualizarVida(vidaAtual: int, vidaMaxima: int) -> void:
	barraVida.max_value = vidaMaxima
	barraVida.value = vidaAtual
