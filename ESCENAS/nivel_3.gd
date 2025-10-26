extends Node2D

var level_finished = false # Asegúrate de tener esta variable al inicio del script

# ===================================================================
# INICIO DE NIVEL - Pantalla "NIVEL 1" que se desvanece
# ===================================================================

func _ready():
	# 1. Pausar el juego al inicio
	get_tree().paused = true

	# 2. Crear el tween principal (Sintaxis de Godot 3)
	var tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)

	# 3. Esperar 1 segundo mostrando "NIVEL 1"
	tween.tween_interval(1.0)

	# 4. Desvanecer la capa de introducción
	if has_node("LevelIntroLayer"):
		var layer = $LevelIntroLayer
		var track = tween.tween_property(layer, "modulate", Color(1, 1, 1, 0), 1.5)
		if track: # Verificamos que tween_property devuelva algo válido
			track.set_trans(Tween.TRANS_SINE)
			track.set_ease(Tween.EASE_IN)
		else:
			print("⚠️ tween_property devolvió null.")
	else:
		print("⚠️ No se encontró el nodo LevelIntroLayer.")

	# 5. Conectar la señal cuando termine la animación
	tween.finished.connect(on_intro_finished)

# ===================================================================
# FIN DE INTRO - Cuando se termina de desvanecer el texto
# ===================================================================

# Esta función es llamada por el tween de _ready()
func on_intro_finished():
	# 1. Quitamos la pausa del juego
	get_tree().paused = false

	# 2. Eliminar la capa de "NIVEL 1"
	if is_instance_valid($LevelIntroLayer):
		$LevelIntroLayer.queue_free()

# ===================================================================
# FINAL DE NIVEL - Animación de la Meta
# (Tu código que ya funcionaba)
# ===================================================================

# Esta función se activa cuando el jugador toca la entrada de la caja.
func _on_meta_body_entered(body):
	# 1. Comprobar si es el jugador Y si no hemos terminado ya
	if not body.is_in_group("player") or level_finished:
		return
		
	level_finished = true # Bloqueamos la función
	
	# 2. Quitarle el control al jugador
	body.set_physics_process(false)
	body.set_process_input(false) # También quita el input del jugador
	
	# 3. Forzar la animación de caminar
	body.animated_sprite.play("walk") 

	# 4. Definir Tiempos y Posiciones
	var anim_duration = 3.0 
	
	var initial_pos = body.global_position

	var final_target_x = initial_pos.x + 290 
	var final_target_y = initial_pos.y # Mantiene la misma altura

	# 5. Crear el TWEEN (Sintaxis de Godot 3)
	var tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	
	# --- TWEEN 1: Caminar un poco (eje X) ---
	var move_track = tween.tween_property(body, "global_position:x", final_target_x, anim_duration)
	if move_track:
		move_track.set_ease(Tween.EASE_IN_OUT)
	
	# --- TWEEN 2: Desvanecerse ---
	var fade_delay = anim_duration * 0.5
	var fade_duration = anim_duration * 0.5
	var fade_track = tween.tween_property(body, "modulate", Color(1,1,1,0), fade_duration)
	if fade_track:
		fade_track.set_delay(fade_delay)
		fade_track.set_ease(Tween.EASE_IN)

	# 6. Conectar la señal de finalización
	tween.finished.connect(on_level_complete)


# Esta función se llama solo cuando la animación de entrada termina.
func on_level_complete():
	GameManager.add_points(1000)
	GameManager.next_level()

# ===================================================================
# LÓGICA DE PAUSA
# (CON CÓDIGO AÑADIDO PARA PAUSAR LA MÚSICA)
# ===================================================================

# Escucha los inputs globales, como la tecla de pausa
func _unhandled_input(event):
	# Si presionamos la acción "pausa" que definimos
	if event.is_action_pressed("pausa"):
		
		# 1. Invertimos el estado de pausa
		var new_pause_state = not get_tree().paused
		get_tree().paused = new_pause_state

		# 2. Mostramos u ocultamos el menú de pausa
		if has_node("PauseLayer"):
			$PauseLayer.visible = new_pause_state
		
		# (LÍNEA AÑADIDA) 3. Pausamos o reanudamos la música manualmente
		if has_node("MusicPlayer"):
			$MusicPlayer.stream_paused = new_pause_state


func _on_button_pressed():
	# 1. Quitamos la pausa
	get_tree().paused = false
	
	# 2. Ocultamos el menú de pausa
	if has_node("PauseLayer"):
		$PauseLayer.visible = false
		
	# (LÍNEA AÑADIDA) 3. Reanudamos la música
	if has_node("MusicPlayer"):
		$MusicPlayer.stream_paused = false
