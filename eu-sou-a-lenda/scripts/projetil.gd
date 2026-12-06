extends Area2D

@export var velocidade = 450.0
@export var tempo = 1.5

var direcao = Vector2.RIGHT

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position += direcao * velocidade * delta
	
	tempo -= delta
	if tempo <= 0:
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	var alvo = area.get_parent()
	if alvo.has_method("tomarDano"):
		alvo.tomarDano()
	queue_free()


func _on_body_entered(_body: Node2D) -> void:
	queue_free()
