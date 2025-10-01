extends Control

@onready var label_bienvenida: Label
@onready var btn_jugar: Button
@onready var btn_salir: Button

func _ready() -> void:
	_crear_ui()
	
	# Mostrar nombre del jugador
	var nombre = "Jugador"
	if has_node("/root/Global") and get_node("/root/Global").has_method("get_nombre"):
		nombre = get_node("/root/Global").get_nombre()
	elif has_node("/root/Global") and get_node("/root/Global").has_set("nombre_jugador"):
		nombre = get_node("/root/Global").get("nombre_jugador")
	
	label_bienvenida.text = "¡Hola, %s!" % nombre
	
	# Conectar botones
	btn_jugar.pressed.connect(_on_jugar_pressed)
	btn_salir.pressed.connect(_on_salir_pressed)

func _crear_ui() -> void:
	# Fondo
	var fondo = ColorRect.new()
	fondo.name = "Fondo"
	fondo.color = Color(0.2, 0.3, 0.4)
	fondo.size = Vector2(1024, 600)
	add_child(fondo)
	
	# Contenedor principal (centrado)
	var vbox = VBoxContainer.new()
	vbox.name = "VBoxContainer"
	vbox.size = Vector2(400, 300)
	vbox.position = Vector2(312, 150)
	add_child(vbox)
	
	# Etiqueta de bienvenida
	var label = Label.new()
	label.name = "LabelBienvenida"
	label.text = "¡Hola!"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 36)
	vbox.add_child(label)
	label_bienvenida = label
	
	# Espacio
	var espacio = Control.new()
	espacio.custom_minimum_size = Vector2(0, 50)
	vbox.add_child(espacio)
	
	# Botón Jugar
	var btn1 = Button.new()
	btn1.name = "BtnJugar"
	btn1.text = "JUGAR"
	btn1.custom_minimum_size = Vector2(200, 60)
	vbox.add_child(btn1)
	btn_jugar = btn1
	
	# Espacio entre botones
	var espacio_btn = Control.new()
	espacio_btn.custom_minimum_size = Vector2(0, 20)
	vbox.add_child(espacio_btn)
	
	# Botón Salir
	var btn2 = Button.new()
	btn2.name = "BtnSalir"
	btn2.text = "SALIR"
	btn2.custom_minimum_size = Vector2(200, 60)
	vbox.add_child(btn2)
	btn_salir = btn2

func _on_jugar_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/SeleccionJuego.tscn")

func _on_salir_pressed() -> void:
	get_tree().quit()
