extends Sprite

signal _entrou(body);




func _on_Area2D_body_entered(body):
	emit_signal("_entrou",body);
