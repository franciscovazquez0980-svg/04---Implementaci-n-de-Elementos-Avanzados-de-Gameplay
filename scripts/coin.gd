extends Area3D

# --- Variables para animaciones ---
@export var rotation_speed: float = 2.0  # Velocidad de giro
@export var bob_speed: float = 3.0     # Velocidad de flotación
@export var bob_height: float = 0.15    # Altura de flotación

var time_passed: float = 0.0
var initial_y: float
# ---------------------------------

# _ready() se llama una vez cuando el nodo entra en la escena
func _ready():
	# Guardamos la posición Y inicial de la moneda
	initial_y = position.y

# (Asegúrate de conectar la señal "body_entered" a esta función)
func _on_body_entered(body):
	# Comprueba si el cuerpo que entró es el jugador
	if body.is_in_group("player"):
		
		# ¡Aquí está la magia!
		# Llama al script global "GameManager" y suma 1 a su variable
		GameManager.monedas += 1
		
		# Imprime en la consola para ver que funciona
		print("Total de monedas: ", GameManager.monedas)
		
		# La moneda se destruye
		queue_free()

# Esta función se llama en cada fotograma
func _process(delta):
	# --- Animación de rotación ---
	rotation.y += rotation_speed * delta
	
	# --- Animación de flotación ---
	time_passed += delta
	position.y = initial_y + (sin(time_passed * bob_speed) * bob_height)
