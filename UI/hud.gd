extends CanvasLayer

# Referencias a nuestros nodos de UI
@onready var hearts = [
	$HBoxContainer/TextureRect,
	$HBoxContainer/TextureRect2,
	$HBoxContainer/TextureRect3
]
@onready var score_label = $ScoreLabel # Referencia al nuevo Label

func _ready():
	# Conexión para las vidas (sin cambios)
	GameManager.lives_updated.connect(update_hearts_display)
	update_hearts_display(GameManager.current_lives)
	
	# (NUEVO) Conexión para el puntaje
	GameManager.score_updated.connect(update_score_label)
	update_score_label(GameManager.current_score)

# Función para actualizar las vidas (sin cambios)
func update_hearts_display(new_lives):
	for i in hearts.size():
		if i < new_lives:
			hearts[i].visible = true
		else:
			hearts[i].visible = false

# (NUEVA) Función para actualizar el puntaje
func update_score_label(new_score):
	score_label.text = "Score: %s" % new_score
