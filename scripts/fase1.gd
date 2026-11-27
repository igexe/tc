extends Node2D

export(NodePath) onready var portal=get_node(portal);
var proxima_fase=preload("res://Scenes/Fase2.tscn");

func _ready()->void:
	portal.connect("_entrou",self,"_on_body_entered");

func _on_body_entered(body)->void:
	if body.is_in_group("jogador"):
		get_tree().change_scene_to(proxima_fase);
