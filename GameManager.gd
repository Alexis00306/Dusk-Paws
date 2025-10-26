extends Node

# --- DATOS DEL JUEGO ---
const MAX_LIVES = 3
var current_lives = 0
var current_score = 0 # Variable para el puntaje

# Lista de los niveles de nuestro juego
var levels = ["res://ESCENAS/NIVEl2.tscn", "res://ESCENAS/NIVEL2.tscn", "res://ESCENAS/NIVEL3.tscn"]
var current_level_index = 0

# --- SEÑALES ---
signal lives_updated(new_lives)
signal score_updated(new_score) # Señal para el puntaje

# --- FUNCIONES ---

# Prepara una nueva partida DESDE EL MENÚ.
func new_game():
	current_lives = MAX_LIVES
	lives_updated.emit(current_lives)
	
	current_score = 0
	score_updated.emit(current_score)
	
	current_level_index = 0 # Empezamos en el primer nivel
	get_tree().change_scene_to_file(levels[current_level_index])


# (NUEVO) Añade puntos al marcador.
func add_points(points):
	current_score += points
	score_updated.emit(current_score)


# Carga el siguiente nivel de la lista.
func next_level():
	current_level_index += 1
	
	if current_level_index < levels.size():
		get_tree().change_scene_to_file(levels[current_level_index])
	else:
		get_tree().change_scene_to_file("res://ESCENAS/ESCENA1.tscn")


# Se llama cuando el jugador muere.
func lose_life():
	current_lives -= 1
	lives_updated.emit(current_lives)
	
	if current_lives > 0:
		get_tree().reload_current_scene()
	else:
		# Si perdemos todas las vidas, volvemos al menú.
		get_tree().change_scene_to_file("res://ESCENAS/ESCENA1.tscn")
