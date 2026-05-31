extends CanvasLayer

var tempo_restante: float = GameManager.tempo_restante_fase
var ativo: bool = true
var pausado: bool = false
var pause_overlay: ColorRect
var pause_label: Label
var vidas_container: HBoxContainer

@onready var timer_label = $LabelTimer

func _ready():
	timer_label.add_theme_font_size_override("font_size", 24)
	timer_label.add_theme_color_override("font_color", Color(1, 1, 1, 1))
	timer_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer_label.position.y = 8

	var fase_label = Label.new()
	fase_label.add_theme_font_size_override("font_size", 14)
	fase_label.add_theme_color_override("font_color", Color(1, 1, 1, 1))
	fase_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	fase_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	fase_label.position = Vector2(40, 8)
	fase_label.name = "FaseLabel"
	var cena = get_tree().current_scene.scene_file_path
	if "world_01" in cena:
		fase_label.text = "FASE 1 — O Fundo do Poço"
	elif "world_02" in cena:
		fase_label.text = "FASE 2 — A Escalada"
	elif "world_03" in cena:
		fase_label.text = "FASE 3 — A Liberdade"
	add_child(fase_label)

	vidas_container = HBoxContainer.new()
	vidas_container.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	vidas_container.position = Vector2(-110, 8)
	add_child(vidas_container)

	for i in 3:
		var heart = TextureRect.new()
		heart.texture = load("res://assets/Sprite_heart.png")
		heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		heart.custom_minimum_size = Vector2(24, 24)
		heart.name = "Heart" + str(i)
		vidas_container.add_child(heart)

	atualizar_vidas()

	var tela_w = get_viewport().get_visible_rect().size.x

	var stamina_label = Label.new()
	stamina_label.text = "STA"
	stamina_label.add_theme_font_size_override("font_size", 9)
	stamina_label.add_theme_color_override("font_color", Color(0.4, 0.7, 1.0, 1))
	stamina_label.position = Vector2(tela_w - 110, 38)
	add_child(stamina_label)

	var stamina_bg = ColorRect.new()
	stamina_bg.color = Color(0.1, 0.1, 0.1, 0.8)
	stamina_bg.size = Vector2(80, 6)
	stamina_bg.position = Vector2(tela_w - 88, 42)
	add_child(stamina_bg)

	var stamina_fill = ColorRect.new()
	stamina_fill.color = Color(0.4, 0.7, 1.0, 1)
	stamina_fill.size = Vector2(0, 6)
	stamina_fill.position = Vector2(tela_w - 88, 42)
	stamina_fill.name = "StaminaFill"
	add_child(stamina_fill)

	var label_topo = Label.new()
	label_topo.text = "TOP"
	label_topo.add_theme_font_size_override("font_size", 9)
	label_topo.add_theme_color_override("font_color", Color(1.0, 0.85, 0.0, 1))
	label_topo.position = Vector2(10, 270)
	add_child(label_topo)

	var barra = ProgressBar.new()
	barra.min_value = 0
	barra.max_value = 100
	barra.value = 0
	barra.fill_mode = ProgressBar.FILL_BOTTOM_TO_TOP
	barra.show_percentage = false
	barra.size = Vector2(14, 200)
	barra.position = Vector2(13, 283)
	barra.name = "BarraProgresso"

	var bg_style = StyleBoxFlat.new()
	bg_style.bg_color = Color(0.05, 0.05, 0.05, 0.95)
	bg_style.border_width_left = 1
	bg_style.border_width_right = 1
	bg_style.border_width_top = 1
	bg_style.border_width_bottom = 1
	bg_style.border_color = Color(0.3, 0.3, 0.3, 1)
	barra.add_theme_stylebox_override("background", bg_style)

	var fill_style = StyleBoxFlat.new()
	fill_style.bg_color = Color(1.0, 0.85, 0.0, 1)
	barra.add_theme_stylebox_override("fill", fill_style)

	add_child(barra)

	var label_base = Label.new()
	label_base.text = "BASE"
	label_base.add_theme_font_size_override("font_size", 9)
	label_base.add_theme_color_override("font_color", Color(0.4, 0.4, 0.4, 1))
	label_base.position = Vector2(8, 486)
	add_child(label_base)

	# Música de fundo em loop
	var musica = AudioStreamPlayer.new()
	musica.stream = load("res://assets/dark.mp3")
	musica.volume_db +90
	musica.name = "Musica"
	add_child(musica)
	musica.play()
	musica.finished.connect(func():
		musica.play()
	)

	pause_overlay = ColorRect.new()
	pause_overlay.color = Color(0, 0, 0, 0.7)
	pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.visible = false
	add_child(pause_overlay)

	pause_label = Label.new()
	pause_label.text = "PAUSADO"
	pause_label.add_theme_font_size_override("font_size", 64)
	pause_label.add_theme_color_override("font_color", Color(1, 0.84, 0, 1))
	pause_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pause_label.visible = false
	add_child(pause_label)

func atualizar_vidas():
	for i in 3:
		var heart = vidas_container.get_child(i)
		heart.visible = i < GameManager.vidas

func atualizar_stamina(valor: float):
	var fill = get_node_or_null("StaminaFill")
	if fill:
		fill.size.x = valor * 80

func _criar_estilo_btn() -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = Color(0, 0, 0, 1)
	s.border_width_left = 2
	s.border_width_right = 2
	s.border_width_top = 2
	s.border_width_bottom = 2
	s.border_color = Color(1, 0.84, 0, 1)
	s.corner_radius_top_left = 4
	s.corner_radius_top_right = 4
	s.corner_radius_bottom_left = 4
	s.corner_radius_bottom_right = 4
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s

func _criar_estilo_btn_hover() -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = Color(1, 0.84, 0, 0.15)
	s.border_width_left = 2
	s.border_width_right = 2
	s.border_width_top = 2
	s.border_width_bottom = 2
	s.border_color = Color(1, 0.84, 0, 1)
	s.corner_radius_top_left = 4
	s.corner_radius_top_right = 4
	s.corner_radius_bottom_left = 4
	s.corner_radius_bottom_right = 4
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s

func perder_vida():
	var audio = AudioStreamPlayer.new()
	audio.stream = load("res://assets/die.wav")
	add_child(audio)
	audio.play()
	GameManager.vidas -= 1
	GameManager.tempo_restante_fase = tempo_restante
	atualizar_vidas()
	if GameManager.vidas <= 0:
		GameManager.vidas = 3
		GameManager.tempo_restante_fase = 120.0
		_game_over()
	else:
		var canvas_go = CanvasLayer.new()
		canvas_go.layer = 60
		add_child(canvas_go)

		var bg = ColorRect.new()
		bg.color = Color(0, 0, 0, 1)
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		canvas_go.add_child(bg)

		var label = Label.new()
		label.text = "GAME OVER"
		label.add_theme_font_size_override("font_size", 72)
		label.add_theme_color_override("font_color", Color(1, 0.84, 0, 1))
		label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		canvas_go.add_child(label)

		await get_tree().create_timer(1.5, false).timeout
		get_tree().reload_current_scene()

func _game_over():
	ativo = false
	get_tree().paused = true

	var audio = AudioStreamPlayer.new()
	audio.stream = load("res://assets/die.wav")
	audio.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(audio)
	audio.play()

	var audio_go = AudioStreamPlayer.new()
	audio_go.stream = load("res://assets/gameover.wav")
	audio_go.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(audio_go)
	audio_go.play()

	var bg = ColorRect.new()
	bg.color = Color(0, 0, 0, 1)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var label = Label.new()
	label.text = "Você não conseguiu escapar...\nGotham ainda precisa de você!"
	label.add_theme_font_size_override("font_size", 42)
	label.add_theme_color_override("font_color", Color(1, 0.84, 0, 1))
	label.anchor_left = 0
	label.anchor_top = 0
	label.anchor_right = 1
	label.anchor_bottom = 1
	label.offset_left = 0
	label.offset_top = 0
	label.offset_right = 0
	label.offset_bottom = -100
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(label)

	var btn = Button.new()
	btn.text = "Jogar Novamente"
	btn.add_theme_font_size_override("font_size", 28)
	btn.add_theme_color_override("font_color", Color(1, 0.84, 0, 1))
	btn.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	btn.position = Vector2(-100, -80)
	btn.size = Vector2(200, 50)
	btn.add_theme_stylebox_override("normal", _criar_estilo_btn())
	btn.add_theme_stylebox_override("hover", _criar_estilo_btn_hover())
	btn.add_theme_stylebox_override("pressed", _criar_estilo_btn_hover())
	btn.pressed.connect(func():
		GameManager.vidas = 3
		GameManager.tempo_restante_fase = 120.0
		get_tree().paused = false
		get_tree().change_scene_to_file("res://world_01.tscn")
	)
	add_child(btn)

func _input(event):
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		pausado = !pausado
		get_tree().set_deferred("paused", pausado)
		pause_overlay.visible = pausado
		pause_label.visible = pausado

func _process(delta):
	if not ativo or pausado:
		return

	GameManager.tempo_total += delta

	tempo_restante -= delta
	GameManager.tempo_restante_fase = tempo_restante

	if tempo_restante <= 0:
		tempo_restante = 0
		ativo = false
		_game_over()

	var minutos = int(tempo_restante) / 60
	var segundos = int(tempo_restante) % 60
	timer_label.text = "TIME  %02d:%02d" % [minutos, segundos]

	var batman = get_tree().root.find_child("CharacterBody2D", true, false)
	if batman:
		var chao_y = -35.0
		var topo_y = -3561.0
		var progresso = clamp((chao_y - batman.global_position.y) / (chao_y - topo_y), 0.0, 1.0)
		var barra = get_node_or_null("BarraProgresso")
		if barra:
			barra.value = progresso * 100
