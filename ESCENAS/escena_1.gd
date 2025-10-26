extends Control

# --- VARIABLES ---
# Vamos a obtener una referencia DIRECTA al nodo que queremos hacer parpadear.
# Su nombre en la escena es "FondoConTexto".
@onready var imagen_con_texto = $FondoConTexto
@onready var temporizador_parpadeo = $TemporizadorParpadeo


# --- FUNCIONES DE GODOT ---

func _ready():
	# Nos aseguramos de que el timer empiece a funcionar.
	temporizador_parpadeo.start()


func _input(event):
	if event.is_action_pressed("ui_accept"):
		# (NUEVO) Reseteamos las vidas a 3 antes de empezar el nivel.
		GameManager.new_game()
		# Cambiamos a la escena del nivel 1.
# --- SEÑALES ---

# Esta es la función conectada al Timer.
# Ahora usará la variable correcta para hacer el parpadeo.
func _on_temporizador_parpadeo_timeout():
	# Usamos la variable para hacer visible/invisible el nodo correcto.
	imagen_con_texto.visible = not imagen_con_texto.visible
