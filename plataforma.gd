extends AnimatableBody3D

# Exporta variables para ajustarlas desde el Inspector
@export var altura_movimiento = 500.0 # Qué tan alto subirá (en metros)
@export var velocidad = 1.0         # Qué tan rápido se moverá

# variable para rastrear el tiempo
var tiempo = 0.0

func _process(delta):
	# Acumula el tiempo
	tiempo += delta * velocidad
	
	# Usamos sin() para crear un movimiento suave de "vaivén"
	# sin() naturalmente va de -1 a 1.
	position.y = sin(tiempo) * altura_movimiento
