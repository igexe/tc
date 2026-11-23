extends Control

class_name HUD

# signal responsavel por permitir recarga do oxigenio
signal estado_critico;

# signal que bloqueia entrada do jogador
signal morre;

# arrays que carregam os elementos criados para hud
onready var oxigenio:Array=[];
onready var capsulas:Array=[];
onready var sufocando:bool=0;

#caminho para o cilindro de oxigeneio
export(NodePath) onready var cilindro=get_node("Cilindro");

# caminho para o timer
export(NodePath) onready var tempo=get_node(tempo);

# variaveis responsaveis pelo index em lista
onready var conta_capsula:int=9;
onready var conta_oxg:int=9;

func _ready():
	for i in range(10):
		cria_objs("res://Sprites/hud/oxigenio.png",Vector2(20+(15*i),13),90,oxigenio);
		cria_objs("res://Sprites/hud/capsula.png",Vector2(20+(15*i),30),0,capsulas);
		


func tira_capsula()->void:
	capsulas[conta_capsula].visible=false;
	conta_capsula-=1;
	
	

func recarrega_capsulas()->void:
	conta_capsula=9;
	for i in capsulas:
		i.visible=true;


# função que cria objetos e armazena em lista
func cria_objs(textura:String,posicao:Vector2,rotacao:int,lista:Array)->void:
	var obj=Sprite.new();
	obj.texture=load(textura);
	obj.position=posicao;
	obj.rotation_degrees=rotacao;
	obj.z_index=-1;
	add_child(obj)
	lista.append(obj);



func tira_oxg()->void:
	oxigenio[conta_oxg].visible=false;
	conta_oxg-=1;
	
	if conta_oxg==-2 and !sufocando:
		perigo();
		
	elif conta_oxg==-2 and sufocando:
		emit_signal("morre");


func muda_tempo(estado:bool)->void:
	if estado:
		tempo.stop();
		tempo.wait_time=1;
		tempo.start();
	else:
		tempo.stop();
		tempo.wait_time=10;
		tempo.start();

	
func perigo()->void:
	if !sufocando:
		sufocando=1;
		muda_tempo(sufocando);
		conta_oxg=9;
		for i in oxigenio:
			i.visible=true;
			i.modulate="#e92121"
		
		cilindro.modulate="#e92121"
		emit_signal("estado_critico");
	else:
		if conta_capsula>=0:
			tira_capsula();
		else:
			emit_signal("morre");



func recarrega_oxg()->void:
	conta_oxg=9;
	for i in oxigenio:
		i.visible=true;
		i.modulate="#ffffff"
	
	cilindro.modulate="#ffffff"


func recarga_vida()->void:
	if conta_capsula>=0:
		sufocando=0;
		recarrega_oxg();
		tira_capsula();
		muda_tempo(sufocando);
	else:
		pass;
		
		
func check_point(dentro:bool)->void:
	if dentro:
		sufocando=0;
		muda_tempo(sufocando);
		tempo.stop();
		recarrega_capsulas();
		recarrega_oxg();
	else:
		tempo.start();
	
func dano()->void:
	perigo();
	

func _on_Timer_timeout():
	tira_oxg();
