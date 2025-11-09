extends CharacterBody3D

# --- ¡Valores ajustados! ---
# Estos son los valores correctos para un movimiento normal
const SPEED = 500.0
const JUMP_VELOCITY = 40.5
# -------------------------

# --- Variables ---
@onready var spring_arm: SpringArm3D = $SpringArm3D
@export var MOUSE_SENSITIVITY: float = 0.2
@onready var model: Node3D = $AuxScene
@onready var anim_player: AnimationPlayer = $AuxScene/AnimationPlayer

# Variable para contar monedas
var coin_count: int = 0
var initial_position: Vector3

# --- Nombres de Animaciones ---
const ANIM_IDLE = "LookingDown"
const ANIM_RUN = "Running"
const ANIM_JUMP = "Jumping"
# ---------------------------------------------------

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	initial_position = global_position

func _unhandled_input(event: InputEvent):
	if event is InputEventMouseMotion:
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			spring_arm.rotate_y(deg_to_rad(-event.relative.x * MOUSE_SENSITIVITY))
			
	if event.is_action_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _physics_process(delta: float) -> void:
	
	# 1. Aplicar gravedad SIEMPRE (si no está en el piso)
	if not is_on_floor():
		velocity += get_gravity() * delta

	# 2. Manejar Salto (Solo si está en el piso)
	if Input.is_action_just_pressed("salto") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		play_animation(ANIM_JUMP)

	# 3. Obtener input (SIEMPRE, para control aéreo)
	var input_dir := Input.get_vector("izquierda", "derecha", "adelante", "atras")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	# 4. Aplicar movimiento horizontal
	if direction:
		# Hay input, aplicar velocidad
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		
		# Rotar el modelo para que mire hacia donde se mueve
		model.look_at(global_position - direction)
		
		# Poner animación de correr SÓLO si está en el piso
		if is_on_floor():
			play_animation(ANIM_RUN)
	else:
		# No hay input, frenar SÓLO si está en el piso (fricción)
		if is_on_floor():
			velocity.x = move_toward(velocity.x, 0, SPEED)
			velocity.z = move_toward(velocity.z, 0, SPEED)
			
			# Poner animación IDLE SÓLO si está en el piso
			play_animation(ANIM_IDLE)

	# 5. Mover el personaje (SIEMPRE)
	move_and_slide()


# --- Función para Reproducir Animación ---
func play_animation(anim_name: String):
	# Comprobamos si anim_player existe antes de usarlo (evita crasheos)
	if anim_player and anim_player.current_animation != anim_name:
		anim_player.play(anim_name)


# --- Función Recolectar Moneda ---
func add_coin():
	coin_count += 1
	print("Monedas recolectadas: ", coin_count)
	# Aquí puedes añadir un sonido, actualizar una UI, etc.
