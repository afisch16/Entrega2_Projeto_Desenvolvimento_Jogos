extends AnimatableBody2D

var velocidade := 40.0
var distancia := 30.0
var direcao := 1
var pos_inicial: Vector2

func _ready():
	pos_inicial = position
	sync_to_physics = true

func _physics_process(delta):
	var movimento = Vector2(velocidade * direcao * delta, 0)
	var col = move_and_collide(movimento)
	
	if col:
		if not (col.get_collider() is CharacterBody2D):
			direcao *= -1
	
	if position.x > pos_inicial.x + distancia:
		direcao = -1
	elif position.x < pos_inicial.x - distancia:
		direcao = 1
