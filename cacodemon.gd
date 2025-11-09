extends CharacterBody3D

## --- Variables de Patrulla ---
@export var move_speed: float = 40.0
# Define qué tan cerca debe estar para cambiar de punto
@export var arrival_threshold: float = 0.5 

# Arrastra tus nodos Marker3D aquí en el Inspector
@export var point_a_path: NodePath
@export var point_b_path: NodePath

## --- Variables de Flotar ---
@export var hover_speed: float = 2.0  # Qué tan rápido sube y baja
@export var hover_height: float = 0.5 # Qué tanto sube y baja
# IMPORTANTE: Cambia "Ruta/A/Tu/Mesh" por la ruta real a tu nodo MeshInstance3D
@onready var mesh = $Sketchfab_Scene/Sketchfab_model/cacodemon_LOD0_obj_cleaner_materialmerger_gles

# --- Variables Internas ---
var _point_a_pos: Vector3
var _point_b_pos: Vector3
var _current_target_pos: Vector3
var _initial_mesh_y: float = 0.0
var _is_ready: bool = false


func _ready():
	# 1. Configurar los puntos de patrulla
	# Verifica que las rutas no estén vacías
	if point_a_path.is_empty() or point_b_path.is_empty():
		print("ERROR: Faltan las rutas (NodePath) para 'point_a_path' o 'point_b_path' en el Inspector.")
		return # No hacer nada más si faltan los puntos

	# Obtener los nodos
	var node_a = get_node_or_null(point_a_path)
	var node_b = get_node_or_null(point_b_path)

	# Si ambos nodos existen, guarda sus posiciones GLOBALES
	if node_a and node_b:
		_point_a_pos = (node_a as Node3D).global_position
		_point_b_pos = (node_b as Node3D).global_position
		
		# Empezar moviéndose hacia el punto A
		_current_target_pos = _point_a_pos
		_is_ready = true # ¡Listos para patrullar!
	else:
		print("ERROR: No se pudieron encontrar los nodos en las rutas de patrulla. Revisa los NodePath.")

	# 2. Configurar el flote
	if mesh:
		_initial_mesh_y = mesh.position.y
	else:
		print("ERROR: No se encontró el nodo Mesh. Revisa la ruta en @onready var mesh")


func _physics_process(delta):
	# --- 1. Movimiento de Flote ---
	# Esto se ejecuta siempre, sea que se mueva o no
	_handle_hover(delta)

	# --- 2. Movimiento de Patrulla ---
	# Si no está listo (faltan puntos A o B), no te muevas
	if not _is_ready:
		velocity = Vector3.ZERO
		move_and_slide()
		return

	# Obtener posición actual
	var my_position = global_position
	
	# Calcular la distancia al objetivo
	var distance_to_target = my_position.distance_to(_current_target_pos)

	# Si llegamos al objetivo, cambiar al otro objetivo
	if distance_to_target < arrival_threshold:
		if _current_target_pos == _point_a_pos:
			_current_target_pos = _point_b_pos
		else:
			_current_target_pos = _point_a_pos
	
	# Mirar siempre al siguiente punto
	look_at(_current_target_pos, Vector3.UP)
	
	# Calcular la dirección y la velocidad
	var direction = (_current_target_pos - my_position).normalized()
	velocity = direction * move_speed
	
	# Aplicar el movimiento
	move_and_slide()


# Función para manejar el "sube y baja"
func _handle_hover(delta):
	if mesh:
		# Usamos sin() para un movimiento suave
		var time = Time.get_ticks_msec() / 1000.0
		var hover_offset = sin(time * hover_speed) * hover_height
		
		# Aplicamos el offset a la posición Y del mesh
		mesh.position.y = _initial_mesh_y + hover_offset
