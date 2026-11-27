extends Inimigo

# variaveis para delimitar movimentação
onready var posicao:Vector2=global_position;
onready var limite:Array=[posicao.x-120,posicao.x+120];
onready var velocidade_h:int=50;
onready var aceleracao_h:int=72;
onready var velocidade_v:int=70;
onready var aceleracao_v:int=76;
onready var direcao:int=0;
onready var atacando:bool=0;


func _physics_process(delta):
	if ativo:
		if !segue:
			if direcao==0:
				if global_position.x>limite[direcao]:
					movimento=move_and_slide(move(delta,1,-1,aceleracao_h,1,movimento.x,velocidade_h));
				else:
					sprite.flip_h=true;
					direcao=1;
					visao.position.x=100;
			else:
				if global_position.x<limite[direcao]:
					movimento=move_and_slide(move(delta,1,1,aceleracao_h,1,movimento.x,velocidade_h));
				else:
					sprite.flip_h=false;
					direcao=0;
					visao.position.x=0;
					
		else:
			if visao_jogador and global_position.y<jogador.y-10:
				atacando=1;
				if direcao==0:
					movimento=move_and_slide(move(delta,1,-1,aceleracao_h,1.25,movimento.x,velocidade_h,0,0,0,0,1,1,aceleracao_v,0.75,movimento.y,velocidade_v));
				else:
					movimento=move_and_slide(move(delta,1,1,aceleracao_h,1.25,movimento.x,velocidade_h,0,0,0,0,1,1,aceleracao_v,0.75,movimento.y,velocidade_v));
			elif global_position.y<jogador.y-10 and atacando:
				if direcao==0:
					movimento=move_and_slide(move(delta,1,-1,aceleracao_h,1.25,movimento.x,velocidade_h,0,0,0,0,1,1,aceleracao_v,0.75,movimento.y,velocidade_v));
				else:
					movimento=move_and_slide(move(delta,1,1,aceleracao_h,1.25,movimento.x,velocidade_h,0,0,0,0,1,1,aceleracao_v,0.75,movimento.y,velocidade_v));
			else:
				atacando=0;
				if global_position.y>posicao.y:
					if direcao==0:
						movimento=move_and_slide(move(delta,1,-1,aceleracao_h,0.75,movimento.x,velocidade_h,0,0,0,0,1,-1,aceleracao_v,1.25,movimento.y,velocidade_v));
					else:
						movimento=move_and_slide(move(delta,1,1,aceleracao_h,0.75,movimento.x,velocidade_h,0,0,0,0,1,-1,aceleracao_v,1.25,movimento.y,velocidade_v));
						
			if global_position.y<=posicao.y:
				global_position.y=posicao.y;
				jogador=Vector2.ZERO;
				segue=0;
		
		if get_slide_count() and get_slide_collision(0).collider.name!="Player":
			morre();
	else:
		pass;
