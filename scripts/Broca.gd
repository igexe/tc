extends Inimigo

var velocidade:int=60;
var aceleracao:int=144;
var direcao_h:int=1;

var gravidade:int=70;
var vel_gravidade:int=38;

func _physics_process(delta):
	vira();
	if !segue:
		verifica(1);
		movimento=move_and_slide(move(delta,1,direcao_h,aceleracao,1,movimento.x,velocidade,1,vel_gravidade,movimento.y,gravidade));
	else:
		verifica(0);
		movimento=move_and_slide(move(delta,1,direcao_h,aceleracao,1.5,movimento.x,velocidade,1,vel_gravidade,movimento.y,gravidade));
		
	if movimento.y==gravidade:
		morre();
		
	if !visao_jogador and segue and tempo.is_stopped():
		print('vem nim mim bebe')
		tempo.start();
		
	if get_slide_count() and get_slide_collision(0).collider.name=="Espinho":
		morre();
		

func _on_Timer_timeout():
	print('tchau')
	segue=0;


func vira()->void:
	if !segue:
		if not chao.is_colliding() or chao.is_colliding() and chao.get_collider().name=="Espinho" or parede.is_colliding() and parede.get_collider().name!="Player":
			direcao_h*=-1;
			parede.cast_to.x*=-1
			chao.position.x*=-1;
			if visao.rotation_degrees==0:
				sprite.flip_h=true;
				visao.rotation_degrees=-180;
			else:
				sprite.flip_h=false;
				visao.rotation_degrees=0;
		else:
			pass;
	else:pass;

func verifica(estado:bool)->void:
	if estado:
		parede.enabled=true;
		chao.enabled=true;
	else:
		parede.enabled=false;
		chao.enabled=false;
