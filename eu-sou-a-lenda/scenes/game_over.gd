extends Control

func _ready() -> void:
	$CenterContainer/VBoxContainer/TentarNovamente.pressed.connect(tentar_novamente)
	$CenterContainer/VBoxContainer/MenuPrincipal.pressed.connect(menu_principal)

func tentar_novamente() -> void:
	get_tree().change_scene_to_file("res://scenes/mundo.tscn")

func menu_principal() -> void:
	get_tree().change_scene_to_file("res://scenes/menu.tscn")
