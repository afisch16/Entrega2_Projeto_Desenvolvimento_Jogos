extends Area2D

var transitioning = false

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if transitioning:
		return
	if body is CharacterBody2D:
		transitioning = true
		body.set_physics_process(false)
		var hud = get_tree().root.find_child("HUD", true, false)
		if hud:
			hud.ativo = false
		_iniciar_transicao()

func _iniciar_transicao():
	var cena_atual = get_tree().current_scene.scene_file_path
	var proxima_cena = ""
	var mensagem = ""

	if "world_01" in cena_atual:
		proxima_cena = "res://world_02.tscn"
		mensagem = "Você está mais perto da liberdade!\nGotham precisa do seu herói!"
	elif "world_02" in cena_atual:
		proxima_cena = "res://world_03.tscn"
		mensagem = "Você está quase lá!\nGotham conta com você!"
	else:
		proxima_cena = "res://tela_vitoria.tscn"
		mensagem = "Você escapou do poço!\nGotham está salva!"

	GameManager.vidas = 3
	GameManager.tempo_restante_fase = 120.0
	Transicao.ir_para(mensagem, proxima_cena)
