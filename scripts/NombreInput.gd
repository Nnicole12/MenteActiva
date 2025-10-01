extends Control

@onready var line_edit: LineEdit
@onready var btn_continuar: Button

func _ready() -> void:
	_crear_ui()
	btn_continuar.pressed.connect(_on_continuar_pressed)
	line_edit.text_submitted.connect(_on_texto_ingresado)

func _crear_ui() -> void:
	# Fondo
	var fondo = ColorRect.new()
	fondo.name = "Fondo"
	fondo.color = Color(0.1, 0.2, 0.3)
	fondo.size = Vector2(1024, 600)
	add_child(fondo)
	
	# Contenedor principal (centrado)
	var vbox = VBoxContainer.new()
	vbox.name = "VBoxContainer"
	vbox.size = Vector2(400, 300)
	vbox.position = Vector2(312, 150)  # Centrado: (1024-400)/2 = 312, (600-300)/2 = 150
	add_child(vbox)
	
	# Título
	var titulo = Label.new()
	titulo.name = "Titulo"
	titulo.text = "¡BIENVENIDO!"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 48)
	vbox.add_child(titulo)
	
	# Espacio
	var espacio1 = Control.new()
	espacio1.custom_minimum_size = Vector2(0, 40)
	vbox.add_child(espacio1)
	
	# Input de nombre
	var input = LineEdit.new()
	input.name = "LineEdit"
	input.placeholder_text = "Ingresa tu nombre"
	input.custom_minimum_size = Vector2(300, 40)
	vbox.add_child(input)
	line_edit = input
	
	# Espacio
	var espacio2 = Control.new()
	espacio2.custom_minimum_size = Vector2(0, 20)
	vbox.add_child(espacio2)
	
	# Botón continuar
	var boton = Button.new()
	boton.name = "BtnContinuar"
	boton.text = "Continuar"
	boton.custom_minimum_size = Vector2(200, 50)
	vbox.add_child(boton)
	btn_continuar = boton

func _on_continuar_pressed() -> void:
	guardar_nombre()

func _on_texto_ingresado(texto: String) -> void:
	guardar_nombre()

func guardar_nombre() -> void:
	var nombre = line_edit.text.strip_edges()
	if nombre.length() > 0:
		# Guardar en variable global - FORMA MEJORADA
		if not has_node("/root/Global"):
			# Crear nodo Global con script
			var global_script = load("res://scripts/Global.gd")
			if global_script:
				var global = Node.new()
				global.set_script(global_script)
				global.name = "Global"
				get_tree().root.add_child(global)
				get_tree().root.move_child(global, 0)
			else:
				# Fallback si no existe el script
				var global = Node.new()
				global.name = "Global"
				get_tree().root.add_child(global)
				get_tree().root.move_child(global, 0)
				global.set("nombre_jugador", nombre)
		
		# Guardar el nombre
		if has_node("/root/Global"):
			get_node("/root/Global").set("nombre_jugador", nombre)
		
		# Ir a siguiente escena
		get_tree().change_scene_to_file("res://scenes/MenuPrincipal.tscn")
	else:
		line_edit.placeholder_text = "¡Debes ingresar un nombre!"
		line_edit.text = ""
