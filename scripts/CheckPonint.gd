extends Node2D

onready var posicao:Vector2=global_position;

export(NodePath) onready var sprite_path:NodePath;
onready var sprite:Sprite=get_node(sprite_path);


func _on_Area2D_body_entered(body):
	if body.is_in_group("jogador"):
		# signal para passar checkpoint ao jogador, e recuperar vida
		body.check_point(1,posicao);
		sprite.frame=1;


func _on_Area2D_body_exited(body):
	if body.is_in_group("jogador"):
		body.check_point(0);
