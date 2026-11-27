extends KinematicBody2D

class_name Jogador


# caminho para mensagem de morte
export(NodePath) onready var morte_path;
onready var morte=get_node(morte_path);

# caminho para o sprite
export(NodePath) onready var sprite_path;
onready var sprite=get_node(sprite_path);

# caminho para o raycast que verifica colisão com a parede
export(NodePath) onready var checa_parede_path;
onready var checa_parede = get_node(checa_parede_path);

# caminho para o a HUD
export(NodePath) onready var hud_path;
onready var hud = get_node(hud_path);

# variavel que permite entrada do usuario
onready var vivo:bool=1;

# variaveis para fazer wallslide e walljump
var escorrega:bool=0;
var pulo_parede:int=0;
var walljump:int=0;

# variaveis que ditam movimentação em x
var velocidade:int=48;
var aceleracao:int=144;
var movimento:Vector2=Vector2.ZERO;
var direcao_h:float=0;

# variaveis responsaveis pela controle da gravidade
var gravidade_player:int=56;
var gravidade_vel:int=25;

# variaveis reponsaveis pelo pulo
var velocidade_pulo:int=-112;
var pode_pular:int=0;
var no_chao:bool=0;
var pulando:bool=0;
var pulando_ar:bool=0;

# variavel de estado critico
onready var sufocando:bool=0;

var recuo:bool=0;

# variavel que salva posição do ultimo checkpoint
var salvo:Vector2=Vector2.ZERO;


func _ready()->void:
	add_to_group("jogador");

# esta função é responsavel por rodar a cada frame do jogo
func _physics_process(delta:float)->void:
	if vivo:
		# movimento geral
		movimentacao(delta);
		
		recarga();
		
		# move_and_slide como o nome diz faz com que o objeto deslize por outros e colida;
		movimento=move_and_slide(movimento,Vector2.UP);
	else:
		movimento=Vector2(0,0);
		escorrega=0;
		pulo_parede=0;
		walljump=0;
		pode_pular=0;
		no_chao=0;
		pulando=0;
		pulando_ar=0;
		sufocando=0;
		recuo=0;
		# codigo ta todo errado kkkk
		morte.visivel(1);
		if Input.is_action_just_pressed("recarga"):
			global_position=salvo;
			vivo=1;
			morte.visivel(0);
		
	if get_slide_count() and get_slide_collision(0).collider.name=="Espinho":
		dano();


# função que faz movimentação em x
func movimento_h(delta:float,direcao_h:float,varia:float=1)->void:
	
	# caso pule a partir da parede
	if walljump:
		if pulo_parede==1:
			if movimento.x>velocidade:
				movimento.x-=aceleracao*varia*delta;
			else:
				walljump=0;
		elif pulo_parede==-1:
			pass
		else:
			pass;
			
	# caso não esteja pulando da parede, tendo assim movimento livre
	elif !walljump:
		# desaceleração uma vez e meia mais rapido que a aceleração do jogador
		if !direcao_h:
			if movimento.x<0 and movimento.x<-15*varia:
				movimento.x+=aceleracao*1.5*varia*delta;
			elif movimento.x>0 and movimento.x>15*varia:
				movimento.x-=aceleracao*1.5*varia*delta;
			else:
				movimento.x=0
				
		elif direcao_h:
			# mantem a velocidade linear ao atingir limite
			if movimento.x<=velocidade*varia*-1:
				movimento.x=velocidade*varia*-1;
			elif movimento.x>=velocidade*varia:
				movimento.x=velocidade*varia;
			
			# aumenta aos poucos velocidade do player
			else:
				movimento.x+=direcao_h*aceleracao*varia*delta;
	else:
		pass;
	
	flip_ray(direcao_h);
	


#função que faz o player cair
func gravidade(delta:float,variacao_terminal:float=1,variacao_velocidade:float=1)->void:
	# calculo geral da gravidade
	movimento.y+=(gravidade_vel*variacao_velocidade)*delta;
		
	# velocidade terminal do player
	if movimento.y>=gravidade_player*variacao_terminal:
		movimento.y=gravidade_player*variacao_terminal;
		


# função de pulo
func pulo(delta:float,varicao:float=1)->void:
	
	if direcao_h==1:
		sprite.flip_h=false;
	if direcao_h==-1:
		sprite.flip_h=true;
		
			
	
	else:
		# pulo em solo
		if no_chao and Input.is_action_just_pressed("pulo"):
			pulando=1;
			no_chao=0;
			
		# pulo na parede
		if escorrega and Input.is_action_just_pressed("pulo"):
			pulando=1;
			walljump=1;
			movimento.x=70*pulo_parede;
			movimento.y=-10;
				

		# pulo com altura fixa
		if pulando and movimento.y>=-30*varicao:
			movimento.y+=velocidade_pulo*delta;
		else:
			# checagem para pulo variavel
			if Input.get_action_strength("pulo") and pulando and movimento.y>=-40*varicao:
				movimento.y+=velocidade_pulo*delta;
				
			else:
				pulando=0;
				
			# logica para pulo no ar
			if !pulando and Input.is_action_just_pressed("pulo"):
				# substituir pela função em hud
				if hud.conta_capsula>=0:
					pulando_ar=1;
					hud.tira_capsula();
				else:pass;
				
		# pula no ar, sempre fazendo um pulo com mesma altura antes de poder pular novamente
		if pulando_ar:
			if movimento.y>=-30:
				movimento.y+=velocidade_pulo*delta;
			else:
				pulando_ar=0;


# função para movimentação vertical
func movimento_v(delta:float)->void:
	
	if !is_on_floor():
		if !escorrega:
			gravidade(delta);
		
		# mudança de gravidade para wall slide
		else:
			gravidade(delta,0.5,0.3);
		
		# coyote time
		if movimento.y>=15:
			no_chao=0;
			# abilita wall slide
			checa_parede.enabled=1;
			# checa se esta colidindo com a parede para abilitar o wall slide e wall jump
			if checa_parede.is_colliding() and checa_parede.get_collider().name=="chao":
				escorrega=1;
			else:
				escorrega=0;

	else:
		pulando=0;
		no_chao=1;
		checa_parede.enabled=0;
		escorrega=0;
	
		
	if escorrega:
		pulo(delta,0.60);
	else:
		pulo(delta);
	
	
func movimentacao(delta:float)->void:
	# direção a qual o player se move
	direcao_h=Input.get_action_strength("direita")-Input.get_action_strength("esquerda");
	
	if direcao_h==1 and movimento.x<0 or direcao_h==-1 and movimento.x>0:
		movimento_h(delta,direcao_h,1.2);
	else:
		movimento_h(delta,direcao_h);
	movimento_v(delta);


# função para virar o raycast
func flip_ray(direcao:float)->void:
	if direcao==1:
		checa_parede.cast_to.x=9;
		pulo_parede=-1;
	if direcao==-1:
		checa_parede.cast_to.x=-9;
		pulo_parede=1;


func recarga()->void:
	if sufocando and Input.is_action_just_pressed("recarga"):
		hud.recarga_vida();
		sufocando=0;
	else:
		pass;


func dano()->void:
	if !recuo:
		hud.dano();
		movimento.y=0;
	recuo=1;
	
		# nocback
	if recuo:
		if no_chao:
			no_chao=0;
			if movimento.y>-15:
				movimento.y+=velocidade_pulo;
			else:
				recuo=0;
		else:
			if movimento.y<15:
				movimento.y+=gravidade_vel;
			else:
				recuo=0;
				


func check_point(dentro:bool,posicao:Vector2=Vector2.ZERO):
	sufocando=0;
	if dentro:
		salvo=posicao
	hud.check_point(dentro);

func _on_HUD_estado_critico():
	sufocando=1; 


func _on_HUD_morre():
	vivo=0;
	
	
func _on_Ativacao_body_entered(body):
	if body.is_in_group("inimigo"):
		body._ativacao(1);


func _on_Ativacao_body_exited(body):
	if body.is_in_group("inimigo"):
		body._ativacao(0);
