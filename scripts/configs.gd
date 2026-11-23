extends Node

const fps=60;

func _ready()->void:
	Engine.set_target_fps(fps);
