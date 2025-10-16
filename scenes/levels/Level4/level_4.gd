extends Control

# =========================
# Referencias a los nodos
# =========================
@onready var panel_setup = $PanelSetup
@onready var fondo = $Fondo
@onready var panel_score = $PanelScore
@onready var panel_errores = $PanelErrores
@onready var panel_tiempo = $PanelTiempo
@onready var panel_volver = $PanelVolver
@onready var panel_borrar = $PanelBorrar
@onready var panel_vaciar = $PanelVaciar
@onready var panel_comprobar = $PanelComprobar
@onready var panel_siguiente = $PanelSiguiente
@onready var panel_letras_disp = $PanelLetrasDisponibles
@onready var panel_slots = $PanelPalabraObjetivo # ⚠️ HBoxContainer
@onready var panel_resultados = $PanelResultados
@onready var panel_imagen = $PanelImagen  # ¡Nuevo!
@onready var texture_imagen = $PanelImagen/TextureImagen  # ¡Nuevo!

# Botones de dificultad en PanelSetup
@onready var btn_facil: Button = $PanelSetup/Facil/btnFacil
@onready var btn_media: Button = $PanelSetup/Media/btnMedia
@onready var btn_dificil: Button = $PanelSetup/Dificil/btnDificil
@onready var btn_volver_setup: Button = $PanelSetup/Volver/btnVolver

# Labels
@onready var lbl_score = $PanelScore/lblScore
@onready var lbl_error = $PanelErrores/lblError
@onready var lbl_tiempo = $PanelTiempo/lblTiempo
@onready var timer = $PanelTiempo/Timer
@onready var lbl_final_score = $PanelResultados/Score
@onready var lbl_final_error = $PanelResultados/Errores
@onready var lbl_final_tiempo = $PanelResultados/TiempoRestante

# Botones
@onready var btn_borrar = $PanelBorrar/btnBorrar
@onready var btn_vaciar = $PanelVaciar/btnVaciar
@onready var btn_comprobar = $PanelComprobar/btnComprobar
@onready var btn_siguiente = $PanelSiguiente/btnSiguiente
@onready var btn_volver_menu = $PanelResultados/BtnVolverMenu
@onready var btn_reintentar = $PanelResultados/BtnReintentar

# =========================
# Variables de juego
# =========================
var palabras_facil   = ["SOL", "LUNA", "FLOR", "AGUA", "CASA", "GATO", "PERRO", "MESA", "SILLA", "LUZ", "PAN", "ARBOL", "RIO", "MAR", "CIELO"]
var palabras_medio   = ["NUBE", "CASA", "GATO", "VENTANA", "PUERTA", "JARDIN", "ESCUELA", "LIBRO", "LAPIZ", "GORRA", "MUSICA", "BAILE", "AMIGO", "FAMILIA", "COMIDA"]
var palabras_dificil = ["JUEGO", "PALABRA", "MENTE", "SISTEMA", "EXITO", "CONCIENCIA", "HUMILDE", "BANDERA", "BOTELLA", "APRENDIZAJE", "CAMINAR", "EDUCADA", "ESPONJA", "HERMANO", "HELADO"]

# Diccionario de imágenes para cada palabra (usando tus archivos)
var imagenes_palabras = {
	# Fácil - usando tus imágenes
	"SOL": "res://scenes/levels/Level4/Imagenes/sol.jpg",
	"LUNA": "res://scenes/levels/Level4/Imagenes/luna.jpeg",
	"FLOR": "res://scenes/levels/Level4/Imagenes/flor.jpeg",
	"AGUA": "res://scenes/levels/Level4/Imagenes/agua.jpeg",
	"CASA": "res://scenes/levels/Level4/Imagenes/casa.jpeg",
	"GATO": "res://scenes/levels/Level4/Imagenes/gato.jpeg",
	"PERRO": "res://scenes/levels/Level4/Imagenes/perro.jpeg",
	"MESA": "res://scenes/levels/Level4/Imagenes/mesa.jpeg",
	"SILLA": "res://scenes/levels/Level4/Imagenes/silla.jpeg",
	"LUZ": "res://scenes/levels/Level4/Imagenes/luz.jpeg",
	"PAN": "res://scenes/levels/Level4/Imagenes/pan.jpeg",
	"ARBOL": "res://scenes/levels/Level4/Imagenes/arbol.jpeg",
	"RIO": "res://scenes/levels/Level4/Imagenes/rio.jpeg",
	"MAR": "res://scenes/levels/Level4/Imagenes/mar.jpeg",
	"CIELO": "res://scenes/levels/Level4/Imagenes/nube.jpeg",
	
	# Medio
	"NUBE": "res://scenes/levels/Level4/Imagenes/cielo.jpeg",
	"VENTANA": "res://scenes/levels/Level4/Imagenes/ventana.jpeg",
	"PUERTA": "res://scenes/levels/Level4/Imagenes/puerta.jpeg",
	"JARDIN": "res://scenes/levels/Level4/Imagenes/jardin.jpeg",
	"ESCUELA": "res://scenes/levels/Level4/Imagenes/escuela.jpg",
	"LIBRO": "res://scenes/levels/Level4/Imagenes/libro.jpeg",
	"LAPIZ": "res://scenes/levels/Level4/Imagenes/lapiz.jpeg",
	"GORRA": "res://scenes/levels/Level4/Imagenes/gorra.jpeg",
	"MUSICA": "res://scenes/levels/Level4/Imagenes/musica.jpeg",
	"BAILE": "res://scenes/levels/Level4/Imagenes/baile.jpeg",
	"AMIGO": "res://scenes/levels/Level4/Imagenes/amigo.jpeg",
	"FAMILIA": "res://scenes/levels/Level4/Imagenes/familia.jpeg",
	"COMIDA": "res://scenes/levels/Level4/Imagenes/comida.jpeg",
	
	# Difícil
	"JUEGO": "res://scenes/levels/Level4/Imagenes/juego.jpeg",
	"PALABRA": "res://scenes/levels/Level4/Imagenes/palabra.jpeg",
	"MENTE": "res://scenes/levels/Level4/Imagenes/mente.jpeg",
	"SISTEMA": "res://scenes/levels/Level4/Imagenes/sistema.png",
	"EXITO": "res://scenes/levels/Level4/Imagenes/exito.jpg",
	"CONCIENCIA": "res://scenes/levels/Level4/Imagenes/conciencia.jpeg",
	"HUMILDE": "res://scenes/levels/Level4/Imagenes/humilde.png",
	"BANDERA": "res://scenes/levels/Level4/Imagenes/bandera.jpeg",
	"BOTELLA": "res://scenes/levels/Level4/Imagenes/botella.jpeg",
	"APRENDIZAJE": "res://scenes/levels/Level4/Imagenes/aprendizaje.jpeg",
	"CAMINAR": "res://scenes/levels/Level4/Imagenes/caminar.jpeg",
	"EDUCADA": "res://scenes/levels/Level4/Imagenes/educada.jpeg",
	"ESPONJA": "res://scenes/levels/Level4/Imagenes/esponja.jpeg",
	"HERMANO": "res://scenes/levels/Level4/Imagenes/hermano.jpeg",
	"HELADO": "res://scenes/levels/Level4/Imagenes/helado.jpeg"
}

# Imagen por defecto si no se encuentra la específica
const IMAGEN_DEFAULT = "res://scenes/levels/Level4/Images/default.jpeg"

var dificultad = "Facil"
var palabra_objetivo = ""
var slots = []
var indice_palabra = 0
var score = 0
var errores = 0

# Para rastrear botones usados
var letra_a_boton = {}

# Tamaños (ambos iguales para consistencia)
const SLOT_SIZE = Vector2(80, 80)
const LETTER_SIZE = Vector2(80, 80)

# Rutas de imágenes
const SLOT_TEX = "res://assets/ui/packv3/PNG/Wood/letter.png" # slot vacío
const LETTER_TEX = "res://assets/ui/packv3/PNG/Marble/letter_%s.png" # fichas letras
const SLOT_VERDE = "res://assets/ui/packv3/PNG/Wood/letter_green.png"
const SLOT_ROJO = "res://assets/ui/packv3/PNG/Wood/letter_red.png"

# =========================
# Ciclo de vida
# =========================
func _ready():
	mostrar_setup()
	panel_resultados.visible = false
	
	# Conexiones de los botones de dificultad
	btn_facil.pressed.connect(_on_difficulty_selected.bind("Facil"))
	btn_media.pressed.connect(_on_difficulty_selected.bind("Medio"))
	btn_dificil.pressed.connect(_on_difficulty_selected.bind("Dificil"))
	btn_volver_setup.pressed.connect(_on_btn_volver_menu_pressed)
	btn_borrar.pressed.connect(_on_btn_borrar_pressed)
	btn_vaciar.pressed.connect(_on_btn_vaciar_pressed)
	btn_comprobar.pressed.connect(_on_btn_comprobar_pressed)
	btn_siguiente.pressed.connect(_on_btn_siguiente_pressed)
	timer.timeout.connect(_on_timer_timeout)
	btn_volver_menu.pressed.connect(_on_btn_volver_menu_pressed)
	btn_reintentar.pressed.connect(_on_btn_reintentar_pressed)

# =========================
# Selección de Dificultad
# =========================
func _on_difficulty_selected(diff: String):
	dificultad = diff
	iniciar_juego()
	mostrar_hud()

# =========================
# Mostrar / ocultar paneles
# =========================
func mostrar_setup():
	panel_setup.visible = true
	fondo.visible = false
	panel_score.visible = false
	panel_errores.visible = false
	panel_tiempo.visible = false
	panel_volver.visible = false
	panel_borrar.visible = false
	panel_vaciar.visible = false
	panel_comprobar.visible = false
	panel_siguiente.visible = false
	panel_letras_disp.visible = false
	panel_slots.visible = false
	panel_imagen.visible = false  # ¡Nuevo!

func mostrar_hud():
	panel_setup.visible = false
	fondo.visible = true
	panel_score.visible = true
	panel_errores.visible = true
	panel_tiempo.visible = true
	panel_volver.visible = true
	panel_borrar.visible = true
	panel_vaciar.visible = true
	panel_comprobar.visible = true
	panel_siguiente.visible = true
	panel_letras_disp.visible = true
	panel_slots.visible = true
	panel_imagen.visible = true  # ¡Nuevo!
	btn_siguiente.disabled = true

# =========================
# Lógica de juego
# =========================
func iniciar_juego():
	score = 0
	errores = 0
	indice_palabra = 0
	actualizar_ui()
	cargar_palabra()
	lbl_tiempo.text = "60"
	actualizar_color_tiempo(60)
	timer.start(1.0)

func cargar_palabra():
	var lista = get_lista_palabras()
	if indice_palabra < lista.size():
		palabra_objetivo = lista[indice_palabra]
		slots = []
		btn_siguiente.disabled = true
		btn_vaciar.visible = true
		btn_borrar.visible = true
		btn_comprobar.visible = true
		
		generar_slots(palabra_objetivo)
		generar_letras(palabra_objetivo)
		cargar_imagen_palabra(palabra_objetivo)  # ¡Nuevo!
		
		print("Nueva palabra objetivo:", palabra_objetivo)
	else:
		fin_del_juego()

func get_lista_palabras():
	match dificultad:
		"Facil":
			return palabras_facil
		"Medio":
			return palabras_medio
		"Dificil":
			return palabras_dificil
		_:
			return palabras_facil

# =========================
# Sistema de imágenes
# =========================
func cargar_imagen_palabra(palabra: String):
	var ruta_imagen = imagenes_palabras.get(palabra, IMAGEN_DEFAULT)
	
	print("Intentando cargar imagen para: ", palabra)
	print("Ruta de imagen: ", ruta_imagen)
	
	if ResourceLoader.exists(ruta_imagen):
		var texture = load(ruta_imagen)
		if texture:
			texture_imagen.texture = texture
			print("Imagen cargada exitosamente")
		else:
			print("Error: No se pudo cargar la textura de: ", ruta_imagen)
			texture_imagen.texture = null
	else:
		print("Error: La ruta no existe: ", ruta_imagen)
		# Intentar cargar imagen por defecto
		if ResourceLoader.exists(IMAGEN_DEFAULT):
			texture_imagen.texture = load(IMAGEN_DEFAULT)
		else:
			texture_imagen.texture = null
			print("Error: Imagen por defecto tampoco existe")
	
	# Configurar la textura para que se escale correctamente
	texture_imagen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture_imagen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	texture_imagen.size = Vector2(200, 200)  # Ajusta el tamaño según necesites

# =========================
# Generar slots con textura vacía
# =========================
func generar_slots(palabra:String):
	for c in panel_slots.get_children():
		c.queue_free()
	slots.clear()
	
	for i in range(palabra.length()):
		slots.append("")
		var tex = TextureRect.new()
		tex.texture = load(SLOT_TEX)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex.custom_minimum_size = SLOT_SIZE
		tex.name = "Slot"
		panel_slots.add_child(tex)

func actualizar_slots():
	for i in range(slots.size()):
		var tex: TextureRect = panel_slots.get_child(i)
		if slots[i] == "":
			tex.texture = load(SLOT_TEX)
		else:
			var ruta = LETTER_TEX % slots[i].capitalize()
			if ResourceLoader.exists(ruta):
				tex.texture = load(ruta)

# =========================
# Letras disponibles
# =========================
func generar_letras(palabra:String):
	for c in panel_letras_disp.get_children():
		c.queue_free()
	letra_a_boton.clear()
	
	var letras: Array = palabra.split("")
	letras.shuffle()
	
	for letra in letras:
		if letra == "":
			continue
			
		var tex_btn = TextureButton.new()
		tex_btn.custom_minimum_size = SLOT_SIZE
		tex_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		tex_btn.ignore_texture_size = true
		
		var ruta = LETTER_TEX % letra.capitalize()
		if ResourceLoader.exists(ruta):
			tex_btn.texture_normal = load(ruta)
		else:
			tex_btn.texture_normal = load("res://assets/ui/packv3/PNG/Marble/letter_A.png")
			
		tex_btn.pressed.connect(func(): _on_letra_pressed(letra, tex_btn))
		panel_letras_disp.add_child(tex_btn)

func _on_letra_pressed(letra:String, btn:TextureButton):
	for i in range(slots.size()):
		if slots[i] == "":
			slots[i] = letra
			letra_a_boton[i] = btn
			btn.visible = false
			actualizar_slots()
			return

# =========================
# Botones de control
# =========================
func _on_btn_borrar_pressed():
	for i in range(slots.size() - 1, -1, -1):
		if slots[i] != "":
			var letra = slots[i]
			slots[i] = ""
			actualizar_slots()
			if letra_a_boton.has(i):
				var btn = letra_a_boton[i]
				if btn:
					btn.visible = true
				letra_a_boton.erase(i)
			return

func _on_btn_vaciar_pressed():
	for i in range(slots.size()):
		if slots[i] != "":
			if letra_a_boton.has(i):
				var btn = letra_a_boton[i]
				if btn:
					btn.visible = true
			slots[i] = ""
	letra_a_boton.clear()
	actualizar_slots()

func _on_btn_comprobar_pressed():
	var palabra_formada = "".join(slots)
	# Evitar comprobación múltiple
	if not btn_siguiente.disabled:
		return
		
	if palabra_formada == palabra_objetivo:
		score += 1
		iluminar_slots_verde()
	else:
		errores += 1
		iluminar_slots_rojo()
		shake_pantalla()
		shake_slots()
		
	lbl_score.text = str(score)
	lbl_error.text = str(errores)
	btn_siguiente.disabled = false
	# Ocultar botones de edición y comprobar tras usarlo
	btn_vaciar.visible = false
	btn_borrar.visible = false
	btn_comprobar.visible = false

func _on_btn_siguiente_pressed():
	restaurar_slots_normal()
	indice_palabra += 1
	cargar_palabra()
	btn_vaciar.visible = true
	btn_borrar.visible = true
	btn_comprobar.visible = true

func _on_timer_timeout():
	var tiempo_actual = int(lbl_tiempo.text) - 1
	lbl_tiempo.text = str(tiempo_actual)
	actualizar_color_tiempo(tiempo_actual)
	if tiempo_actual <= 0:
		fin_del_juego()

func actualizar_ui():
	lbl_score.text = str(score)
	lbl_error.text = str(errores)

func fin_del_juego():
	timer.stop()
	# Ocultar HUD
	fondo.visible = false
	panel_score.visible = false
	panel_errores.visible = false
	panel_tiempo.visible = false
	panel_volver.visible = false
	panel_borrar.visible = false
	panel_vaciar.visible = false
	panel_comprobar.visible = false
	panel_siguiente.visible = false
	panel_letras_disp.visible = false
	panel_slots.visible = false
	panel_imagen.visible = false  # ¡Nuevo!
	
	# Mostrar resultados (solo números)
	lbl_final_score.text = str(score)
	lbl_final_error.text = str(errores)
	lbl_final_tiempo.text = str(lbl_tiempo.text)
	panel_resultados.visible = true

# =========================
# Feedback visual
# =========================
func iluminar_slots_verde():
	for i in range(panel_slots.get_child_count()):
		var slot = panel_slots.get_child(i)
		if ResourceLoader.exists(SLOT_VERDE):
			slot.texture = load(SLOT_VERDE)
		else:
			slot.modulate = Color.GREEN

func iluminar_slots_rojo():
	for i in range(panel_slots.get_child_count()):
		var slot = panel_slots.get_child(i)
		if ResourceLoader.exists(SLOT_ROJO):
			slot.texture = load(SLOT_ROJO)
		else:
			slot.modulate = Color.RED

func restaurar_slots_normal():
	for i in range(panel_slots.get_child_count()):
		var slot = panel_slots.get_child(i)
		slot.texture = load(SLOT_TEX)
		slot.modulate = Color.WHITE
		slot.position = Vector2.ZERO

func shake_slots():
	for i in range(panel_slots.get_child_count()):
		var slot = panel_slots.get_child(i)
		var original_pos = slot.position
		var tween = create_tween()
		tween.set_parallel(true)
		tween.tween_property(slot, "position", original_pos + Vector2(-5, -3), 0.05)
		tween.tween_property(slot, "position", original_pos + Vector2(5, 3), 0.05)
		tween.tween_property(slot, "position", original_pos + Vector2(-3, 5), 0.05)
		tween.tween_property(slot, "position", original_pos + Vector2(3, -5), 0.05)
		tween.tween_property(slot, "position", original_pos, 0.05)

func shake_pantalla():
	var original_position = fondo.position
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(fondo, "position", original_position + Vector2(-10, -8), 0.05)
	tween.tween_property(fondo, "position", original_position + Vector2(10, 8), 0.05)
	tween.tween_property(fondo, "position", original_position + Vector2(-8, 10), 0.05)
	tween.tween_property(fondo, "position", original_position + Vector2(8, -10), 0.05)
	tween.tween_property(fondo, "position", original_position, 0.05)
	
	var original_modulate = fondo.modulate
	tween.tween_property(fondo, "modulate", Color(1, 0.8, 0.8, 1), 0.1)
	tween.tween_property(fondo, "modulate", original_modulate, 0.1)

func actualizar_color_tiempo(tiempo_actual: int):
	if tiempo_actual <= 5:
		lbl_tiempo.modulate = Color.RED
	elif tiempo_actual <= 10:
		lbl_tiempo.modulate = Color.YELLOW
	else:
		lbl_tiempo.modulate = Color.WHITE

# =========================
# Botones del panel resultados
# =========================
func _on_btn_volver_menu_pressed():
	get_tree().change_scene_to_file("res://scenes/MenuPrincipal.tscn")

func _on_btn_reintentar_pressed():
	panel_resultados.visible = false
	iniciar_juego()
	mostrar_hud()
