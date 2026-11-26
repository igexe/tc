extends KinematicBody2D

# script base para inimigos
class_name Inimigo


# variavel para manter o inimigo no cenario
onready var vivo:bool=1;

# variavel que para ativação do inimigo
onready var ativo:bool=0;

# variaveis para auxiliar movimentação
export(NodePath) onready var parede_path;
export(NodePath) onready var chao_path;
export(NodePath) onready var tempo_path;
export(NodePath) onready var visao_path;
export(NodePath) onready var ataque_path;
export(NodePath) onready var sprite_path;

onready var sprite = get_node(sprite_path)
onready var visao = get_node(visao_path)
onready var ataque = get_node(ataque_path)
onready var parede=null;
onready var chao=null;
onready var tempo=null;
onready var movimento:Vector2=Vector2.ZERO;

# variavel para iniciar perseguição e ataque ao jogoador
onready var segue:bool=0;
onready var visao_jogador:bool=0;

# posição do jogador
onready var jogador:Vector2=Vector2.ZERO;


func _ready()->void:
		# adicionando ao grupo de inimigos
	add_to_group("inimigo");
	
	
	if parede_path.is_empty():
		pass;
	else:
		parede=get_node(parede_path);
		
	if chao_path.is_empty():
		pass;
	else:
		chao=get_node(chao_path);
		
	if tempo_path.is_empty():
		pass;
	else:
		tempo=get_node(tempo_path);
		
	# conectando signals responsaveis pela perseguição do player ao inimigo
	visao.connect("body_entered", self, "_segue_body_entered");
	visao.connect("body_exited", self, "_segue_body_exited");
	
	# conectando signal responsavel por dar nado no jogador ao inimigo
	ataque.connect("body_entered", self, "_on_area_body_entered");
	


func move(delta:float,ativoH:bool=0,direcaoH:int=0,velH:int=0,variacaoH:float=0,movimentoH:float=0,terminalH:int=0,ativoG:bool=0,velocidadeG:int=0,movimentoG:float=0,terminalG:int=0,ativov:bool=0,direcaov:int=0,velv:int=0,variacaov:float=0,movimentov:float=0,terminalv:int=0)->Vector2:
	if vivo and ativo:
		movimento=Vector2(movimento_h(ativoH,delta,direcaoH,velH,variacaoH,movimentoH,terminalH),gravidade(ativoG,delta,velocidadeG,movimentoG,terminalG)+movimento_v(ativov,delta,direcaov,velv,variacaov,movimentov,terminalv));
			
	elif !vivo:
		# deleta o inimigo de cena
		queue_free();
	
	else:
		movimento=Vector2.ZERO;
	return movimento;	


# função de gravidade
func gravidade(ativo:bool=0,delta:float=0,velocidade:int=0,movimento:float=0,terminal:int=0)->float:
	if ativo:
		# se ativo verifica se velocidade e aceleração
		if movimento<terminal:
			movimento+=velocidade*delta;
		else:
			movimento=terminal;
		return movimento;
	else:
		return 0.0;
		

	
func movimento_h(ativo:bool=0,delta:float=0,direcao:int=0,vel:int=0,variacao:float=0,movimento:float=0,terminal:int=0)->float:
	if ativo:
		if direcao==-1:
			if movimento>terminal*direcao*variacao:
				movimento+=vel*direcao*variacao*delta;
			else:
				movimento=terminal*direcao*variacao;
		elif direcao==1:
			if movimento<terminal*direcao*variacao:
				movimento+=vel*direcao*variacao*delta;
			else:
				movimento=terminal*direcao*variacao;
		return movimento;
	else:
		return 0.0;
		
	
func movimento_v(ativo:bool=0,delta:float=0,direcao:int=0,vel:int=0,variacao:float=0,movimento:float=0,terminal:int=0)->float:
	if ativo:
		if direcao==-1:
			if movimento>terminal*direcao*variacao:
				movimento+=vel*direcao*variacao*delta;
			else:
				movimento=terminal*direcao*variacao;
		elif direcao==1:
			if movimento<terminal*direcao*variacao:
				movimento+=vel*direcao*variacao*delta;
			else:
				movimento=terminal*direcao*variacao;
		return movimento;
	else:
		return 0.0;
		

func _ativacao(liga:bool):
	ativo=liga



# emissão dos signals para perseguição
func _segue_body_entered(body):
	if body.is_in_group("jogador"):
		segue=1;
		visao_jogador=1;
		jogador=body.global_position;
	
func _segue_body_exited(body):
	if body.is_in_group("jogador"):
		visao_jogador=0;
	
	
# signal que da dano ao jogador
func  _on_area_body_entered(body):
	if body.is_in_group("jogador"):
		body.dano();


func morre()->void:
	vivo=0;
