extends CharacterBody2D

@export var SPEED = 50.0
var direction = -1 # Empieza yendo a la izquierda

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

@onready var animated_sprite = $AnimatedSprite2D
# (CORREGIDO) El nombre del nodo ahora está en minúsculas para coincidir con tu escena.
@onready var stompbox = $stompbox


# La función _ready se ejecuta una sola vez al iniciar.
func _ready():
	animated_sprite.play("walk")


# La función de físicas se ejecuta constantemente para el movimiento.
func _physics_process(delta):
	# Aplicar gravedad para que no flote
	if not is_on_floor():
		velocity.y += gravity * delta
	
	# Moverse en la dirección actual
	velocity.x = direction * SPEED
	
	# Voltear el sprite según la dirección
	if direction > 0:
		animated_sprite.flip_h = false # Mirando a la derecha
	else:
		animated_sprite.flip_h = true # Mirando a la izquierda
		
	# Mover el cuerpo y manejar colisiones con el suelo
	move_and_slide()
	
	# Si choca contra una pared, cambia de dirección
	if is_on_wall():
		direction *= -1

# --- SEÑALES (Lógica de Interacción) ---

# Esta función se activa cuando algo entra en la zona de daño (Hurtbox).
func _on_hurtbox_body_entered(body):
	# Primero, comprobamos si el cuerpo que entró es el jugador.
	if body.is_in_group("player"):
		
		# ¡CONDICIÓN DE PRIORIDAD!
		# Revisamos si el jugador también está tocando el stompbox al mismo tiempo.
		if stompbox.get_overlapping_bodies().has(body):
			# Si es así, no hacemos nada aquí. Dejamos que el stompbox actúe.
			return
		
		# Si el jugador NO está tocando el stompbox, entonces sí le hacemos daño.
		body.morir(body)
# Esta función se activa cuando algo entra en la zona de pisotón (Stompbox).
func _on_stompbox_body_entered(body):
	if body.is_in_group("player"):
		body.bounce()
		# (NUEVO) Añadimos 100 puntos al marcador.
		GameManager.add_points(100)
		queue_free()
