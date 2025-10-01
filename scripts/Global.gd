extends Node

var nombre_jugador: String = "Jugador"
var puntuacion_topo: int = 0
var puntuacion_palabra: int = 0

func _ready() -> void:
	# Para que no se destruya al cambiar de escena
	# En Godot 4 se usa process_mode en lugar de pause_mode
	process_mode = Node.PROCESS_MODE_ALWAYS

func get_nombre() -> String:
	return nombre_jugador

func set_nombre(nombre: String) -> void:
	nombre_jugador = nombre
