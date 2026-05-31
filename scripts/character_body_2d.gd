extends CharacterBody2D

const SPEED = 250.0
const JUMP_VELOCITY = -450.0
const GRAVITY = 980.0

@onready var anim = $AnimatedSprite2D

var is_dead: bool = false
var tempo_caindo: float = 0.0
var estava_no_ar: bool = false
var tempo_no_ar: float = 0.0
var primeiro_pouso: bool = true
var pulos_restantes: int = 2
var stamina: float = 0.0
var stamina_max: float = 100.0
var stamina_recarga: float = 6.67

func _ready():
	floor_snap_length = 0.0
	floor_stop_on_slope = false
	
	var audio = AudioStreamPlayer.new()
	audio.stream = load("res://assets/jumpsound.wav")
	audio.name = "JumpSound"
	audio.volume_db = -10.0
	add_child(audio)
	
	var audio_fall = AudioStreamPlayer.new()
	audio_fall.stream = load("res://assets/falling.wav")
	audio_fall.name = "FallSound"
	add_child(audio_fall)

	var audio_die = AudioStreamPlayer.new()
	audio_die.stream = load("res://assets/die.wav")
	audio_die.name = "DieSound"
	add_child(audio_die)

	var audio_walk = AudioStreamPlayer.new()
	audio_walk.stream = load("res://assets/footstep.wav")
	audio_walk.name = "WalkSound"
	add_child(audio_walk)

func _physics_process(delta):
	if Input.is_action_just_pressed("ui_cancel"):
		if get_tree().paused:
			get_tree().paused = false
		else:
			get_tree().paused = true

	if is_dead:
		return

	stamina = min(stamina + stamina_recarga * delta, stamina_max)

	if not is_on_floor():
		velocity.y += GRAVITY * delta
		if velocity.y > 0:
			tempo_caindo += delta
			estava_no_ar = true
			tempo_no_ar += delta
			pulos_restantes = 0
			if tempo_caindo >= 1.0:
				die()
				return
	else:
		pulos_restantes = 2
		if estava_no_ar and tempo_no_ar > 0.2 and not primeiro_pouso:
			$FallSound.play()
		if estava_no_ar:
			primeiro_pouso = false
		estava_no_ar = false
		tempo_no_ar = 0.0
		tempo_caindo = 0.0

	var direction = 0.0
	if Input.is_action_pressed("ui_left") or Input.is_action_pressed("move_left"):
		direction = -1.0
	elif Input.is_action_pressed("ui_right") or Input.is_action_pressed("move_right"):
		direction = 1.0

	velocity.x = direction * SPEED

	if (Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("move_jump")) and pulos_restantes > 0:
		if pulos_restantes == 1:
			if stamina >= stamina_max:
				velocity.y = JUMP_VELOCITY * 0.7
				stamina = 0.0
				pulos_restantes -= 1
				$JumpSound.play()
				$WalkSound.stop()
		else:
			velocity.y = JUMP_VELOCITY
			pulos_restantes -= 1
			$JumpSound.play()
			$WalkSound.stop()

	var hud = get_tree().root.find_child("HUD", true, false)
	if hud and hud.has_method("atualizar_stamina"):
		hud.atualizar_stamina(stamina / stamina_max)

	move_and_slide()

	for i in get_slide_collision_count():
		var col = get_slide_collision(i)
		var colisor = col.get_collider()
		if colisor is CharacterBody2D and colisor != self and not is_dead:
			die()
			return

	for i in get_slide_collision_count():
		var col = get_slide_collision(i)
		var normal = col.get_normal()
		if normal.y < -0.5:
			var colisor = col.get_collider()
			if colisor is StaticBody2D and not (colisor is AnimatableBody2D):
				if colisor.has_method("_iniciar_quebra") and not colisor.pisado:
					colisor.pisado = true
					colisor._iniciar_quebra()

	if not is_on_floor() and velocity.y > 0:
		anim.play("caindo")
		$WalkSound.stop()
	elif direction < 0:
		anim.play("esquerda")
		if is_on_floor() and not $WalkSound.playing:
			$WalkSound.play()
		elif not is_on_floor():
			$WalkSound.stop()
	elif direction > 0:
		anim.play("direita")
		if is_on_floor() and not $WalkSound.playing:
			$WalkSound.play()
		elif not is_on_floor():
			$WalkSound.stop()
	else:
		anim.play("parado")
		$WalkSound.stop()

func die():
	is_dead = true
	$WalkSound.stop()
	await get_tree().create_timer(0.1).timeout
	var hud = get_tree().root.find_child("HUD", true, false)
	if hud:
		hud.perder_vida()
	else:
		get_tree().reload_current_scene()
