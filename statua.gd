extends Node3D

# Preparamos una variable para el nodo de partículas
# Escribe la ruta correcta. Si se llama "GPUParticles3D", es así:
@onready var particulas_fuego = $GPUParticles3D

# Esta función se creará sola en el siguiente paso
func _on_timer_timeout():
	# Le decimos a las partículas que se disparen
	particulas_fuego.emitting = true
