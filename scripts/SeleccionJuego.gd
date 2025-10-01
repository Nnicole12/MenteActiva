extends Control

const PATH_TOPO     := "res://scenes/levels/level3/Level3.tscn"
const PATH_PALABRA  := "res://scenes/levels/Level4/Level4.tscn"  # <- ruta actual

@onready var btn_topo: Button
@onready var btn_palabra: Button
@onready var btn_volver: Button
@onready var sprite_topo: TextureRect
@onready var sprite_palabra: TextureRect

func _ready() -> void:
	_crear_ui()
	_cargar_imagenes()
	_cargar_assets_ui()
	
	btn_topo.pressed.connect(_on_topo_pressed)
	btn_palabra.pressed.connect(_on_palabra_pressed)
	btn_volver.pressed.connect(_on_volver_pressed)

func _crear_ui() -> void:
	# Fondo
	var fondo = ColorRect.new()
	fondo.color = Color(0.3, 0.4, 0.5)
	fondo.size = Vector2(1024, 600)
	add_child(fondo)

	# VBox principal
	var vbox = VBoxContainer.new()
	vbox.anchor_right = 1
	vbox.anchor_bottom = 1
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	fondo.add_child(vbox)

	# Título
	var titulo = Label.new()
	titulo.text = "SELECCIONA JUEGO"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 36)
	vbox.add_child(titulo)

	# Contenedor horizontal para juegos
	var hbox = HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.custom_minimum_size = Vector2(0, 350)
	hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_child(hbox)

	# ================= Atrapa al Topo =================
	var vbox_topo = VBoxContainer.new()
	vbox_topo.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox_topo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(vbox_topo)

	var img_topo = TextureRect.new()
	img_topo.name = "SpriteTopo"
	img_topo.custom_minimum_size = Vector2(300, 300)
	img_topo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	img_topo.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	vbox_topo.add_child(img_topo)
	sprite_topo = img_topo

	var btn1 = Button.new()
	btn1.text = "ATRAPA AL TOPO"
	btn1.custom_minimum_size = Vector2(250, 60)
	btn1.alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox_topo.add_child(btn1)
	btn_topo = btn1

	# ================= Completa la Palabra =================
	var vbox_palabra = VBoxContainer.new()
	vbox_palabra.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox_palabra.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(vbox_palabra)

	var img_palabra = TextureRect.new()
	img_palabra.name = "SpritePalabra"
	img_palabra.custom_minimum_size = Vector2(300, 300)
	img_palabra.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	img_palabra.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	vbox_palabra.add_child(img_palabra)
	sprite_palabra = img_palabra

	var btn2 = Button.new()
	btn2.text = "COMPLETA LA PALABRA"
	btn2.custom_minimum_size = Vector2(250, 60)
	btn2.alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox_palabra.add_child(btn2)
	btn_palabra = btn2

	# ================= Botón volver =================
	var btn3 = Button.new()
	btn3.text = "VOLVER"
	btn3.custom_minimum_size = Vector2(150, 50)
	vbox.add_child(btn3)
	btn_volver = btn3

func _cargar_imagenes() -> void:
	var tex_topo = load("res://assets/ui/AtrapaTopo.png")
	if tex_topo:
		sprite_topo.texture = tex_topo
	else:
		print("❌ Falta AtrapaTopo.png")

	var tex_palabra = load("res://assets/ui/Completa.png")
	if tex_palabra:
		sprite_palabra.texture = tex_palabra
	else:
		print("❌ Falta Completa.png")

# ✅ Función auxiliar para estilos
func _crear_estilo(tex: Texture2D) -> StyleBoxTexture:
	var sb = StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = 12
	sb.texture_margin_right = 12
	sb.texture_margin_top = 12
	sb.texture_margin_bottom = 12
	return sb

func _cargar_assets_ui() -> void:
	# Botones azules (para juegos)
	var tex_normal = load("res://assets/ui_pack/PNG/Blue/Default/button_rectangle_gloss.png")
	var tex_hover = load("res://assets/ui_pack/PNG/Blue/Default/button_rectangle_gradient.png")
	var tex_pressed = load("res://assets/ui_pack/PNG/Blue/Default/button_rectangle_depth_gloss.png")

	# Botón rojo (para volver)
	var tex_red_normal = load("res://assets/ui_pack/PNG/Red/Default/button_rectangle_gloss.png")
	var tex_red_hover = load("res://assets/ui_pack/PNG/Red/Default/button_rectangle_gradient.png")
	var tex_red_pressed = load("res://assets/ui_pack/PNG/Red/Default/button_rectangle_depth_gloss.png")

	# Aplicar a los botones de juegos
	if tex_normal and tex_hover and tex_pressed:
		btn_topo.add_theme_stylebox_override("normal", _crear_estilo(tex_normal))
		btn_topo.add_theme_stylebox_override("hover", _crear_estilo(tex_hover))
		btn_topo.add_theme_stylebox_override("pressed", _crear_estilo(tex_pressed))

		btn_palabra.add_theme_stylebox_override("normal", _crear_estilo(tex_normal))
		btn_palabra.add_theme_stylebox_override("hover", _crear_estilo(tex_hover))
		btn_palabra.add_theme_stylebox_override("pressed", _crear_estilo(tex_pressed))

	# Aplicar al botón volver (rojo)
	if tex_red_normal and tex_red_hover and tex_red_pressed:
		btn_volver.add_theme_stylebox_override("normal", _crear_estilo(tex_red_normal))
		btn_volver.add_theme_stylebox_override("hover", _crear_estilo(tex_red_hover))
		btn_volver.add_theme_stylebox_override("pressed", _crear_estilo(tex_red_pressed))

# ======= Señales =======
func _on_topo_pressed() -> void:
	print("🎮 Iniciando Atrapa al Topo")
	if ResourceLoader.exists(PATH_TOPO):
		get_tree().change_scene_to_file(PATH_TOPO)
	else:
		push_error("❌ No se encontró la escena: %s" % PATH_TOPO)

func _on_palabra_pressed() -> void:
	print("🎮 Iniciando Completa la Palabra")
	if ResourceLoader.exists(PATH_PALABRA):
		get_tree().change_scene_to_file(PATH_PALABRA)
	else:
		push_error("❌ No se encontró la escena: %s" % PATH_PALABRA)

func _on_volver_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/MenuPrincipal.tscn")
