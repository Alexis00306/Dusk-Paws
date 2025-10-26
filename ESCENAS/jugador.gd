extends CharacterBody2D

# --- VARIABLES ---
@export var SPEED = 220.0
@export var JUMP_VELOCITY = -400.0

@export var max_jumps = 2
var jumps_left = 0

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

@onready var animated_sprite = $AnimatedSprite2D
@onready var power_up_timer = $PowerUpTimer
@onready var power_up_bar = $CanvasLayer/PowerUpBar # <-- NUEVO

# Variables para guardar tus stats normales
var normal_speed = 0.0
var normal_jump = 0.0

var is_dead = false
var start_position_x = 0.0


# --- FUNCIONES DE GODOT ---

func _ready():
	animated_sprite.animation_finished.connect(_on_animation_finished)
	add_to_group("player")
	start_position_x = global_position.x

	# Guardamos los stats iniciales
	normal_speed = SPEED
	normal_jump = JUMP_VELOCITY
	
	# (NUEVO) Configurar la barra de poder
	power_up_bar.max_value = power_up_timer.wait_time # El máximo de la barra es el tiempo del timer
	power_up_bar.value = 0 # Empezamos con la barra vacía
	power_up_bar.visible = false # La ocultamos


# (NUEVA FUNCIÓN) Se llama cada frame (para la UI)
func _process(delta):
	# Si el timer del poder está corriendo...
	if not power_up_timer.is_stopped():
		# ...actualizamos el valor de la barra para que coincida con el tiempo restante
		power_up_bar.value = power_up_timer.time_left
	

func _physics_process(delta):
	if is_dead:
		velocity.y += gravity * delta
		move_and_slide()
		return

	# APLICAR GRAVEDAD
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		jumps_left = max_jumps

	# MANEJAR EL SALTO
	if Input.is_action_just_pressed("ui_accept") and jumps_left > 0:
		velocity.y = JUMP_VELOCITY
		jumps_left -= 1

	# MANEJAR MOVIMIENTO HORIZONTAL
	var direction = Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	# Lógica de colisión en un solo sentido para enemigos
	if velocity.y > 0:
		set_collision_mask_value(3, false)
	else:
		set_collision_mask_value(3, true)

	move_and_slide()
	
	# Límite izquierdo de la pantalla
	global_position.x = max(global_position.x, start_position_x)
	
	update_animation()


# --- LÓGICA DE ANIMACIÓN ---
func update_animation():
	if is_dead:
		return

	if not is_on_floor():
		animated_sprite.play("jump")
	else:
		if velocity.x != 0:
			animated_sprite.play("walk")
		else:
			animated_sprite.play("idle")

	if velocity.x < 0:
		animated_sprite.flip_h = true
	elif velocity.x > 0:
		animated_sprite.flip_h = false


# --- FUNCIONES PERSONALIZADAS ---

func morir(body):
	if is_dead:
		return
	
	is_dead = true
	animated_sprite.play("death")
	velocity.y = JUMP_VELOCITY * 0.5


func _on_animation_finished():
	if animated_sprite.animation == "death":
		GameManager.lose_life()


func bounce():
	velocity.y = JUMP_VELOCITY * 1.0


func play_walk_animation():
	if is_dead:
		return
	animated_sprite.play("walk")

# ===================================================================
# LÓGICA DEL POTENCIADOR (MODIFICADA)
# ===================================================================

func apply_power_up():
	print("¡Potenciador activado!")
	
	# Aumentamos los stats
	SPEED = normal_speed * 1.5
	JUMP_VELOCITY = normal_jump * 1.25
	
	# (NUEVO) Cambiamos el color del sprite (ej. dorado)
	animated_sprite.modulate = Color(1.0, 0.84, 0.0) 
	
	# (NUEVO) Mostramos la barra
	power_up_bar.visible = true
	
	# Reiniciamos el timer
	power_up_timer.start()


func _on_power_up_timer_timeout():
	print("Potenciador desactivado.")
	
	# Revertimos los stats a la normalidad
	SPEED = normal_speed
	JUMP_VELOCITY = normal_jump
	
	# (NUEVO) Revertimos el color del sprite a normal (blanco)
	animated_sprite.modulate = Color(1.0, 1.0, 1.0)
	
	# (NUEVO) Ocultamos la barra
	power_up_bar.visible = false
