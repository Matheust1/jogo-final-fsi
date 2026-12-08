extends Control

func _ready() -> void:
	$CenterContainer/VBoxContainer/Jogar.pressed.connect(jogar)
	$CenterContainer/VBoxContainer/Sair.pressed.connect(sair)

func jogar() -> void:
	get_tree().change_scene_to_file("res://scenes/mundo.tscn")

func sair() -> void:
	get_tree().quit()
