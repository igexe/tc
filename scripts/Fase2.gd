extends Node2D

export(NodePath) onready var portal=get_node(portal);
export(NodePath) onready var fim=get_node(fim);

func _ready()->void:
	portal.connect("_entrou",self,"_on_body_entered");

func _on_body_entered(body)->void:
	if body.is_in_group("jogador"):
		fim.visivel(true);
