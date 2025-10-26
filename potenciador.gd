extends Area2D

# (LÍNEA NUEVA) Obtenemos el nodo del sprite
@onready var animated_sprite = $AnimatedSprite2D

# (FUNCIÓN NUEVA) Se ejecuta en cuanto el potenciador aparece
func _ready():
	# Forzamos la animación "default" a reproducirse en bucle
	animated_sprite.play("default")


# Esta función se llama cuando algo entra en el área
func _on_body_entered(body):
	# 1. Comprobamos si es el jugador
	if not body.is_in_group("player"):
		return # Si no es el jugador, no hacemos nada

	# 2. Si ES el jugador, llamamos a su función
	if body.has_method("apply_power_up"):
		body.apply_power_up()
	
	# 3. Desaparecemos
	queue_free()
