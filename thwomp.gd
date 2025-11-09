extends CharacterBody3D

@export var jump_force: float = 100.0
@export var jump_horizontal_speed: float = 80.0
@export var time_between_jumps: float = 1.0
@export var ground_friction: float = 4.0

var jump_timer: float = 0.0
var gravity: float = 25.0

# --- FIX 1: Declarar la variable 'player' ---
var player: Node3D = null

func _ready():
	# --- FIX 2: Eliminar 'super._ready()' y buscar al jugador ---
	# Asegúrate de que tu nodo jugador esté en el grupo "player"
	player = get_tree().get_first_node_in_group("player")
	if not player:
		print("ERROR: El enemigo no pudo encontrar al jugador. Revisa el grupo 'player'.")

func _physics_process(delta):
	# Si no se encontró al jugador, no hacer nada.
	if not player: 
		# Frenar si no hay jugador
		if is_on_floor():
			velocity.x = move_toward(velocity.x, 0, ground_friction * delta)
			velocity.z = move_toward(velocity.z, 0, ground_friction * delta)
		move_and_slide()
		return

	# Aplicar gravedad si no está en el suelo
	if not is_on_floor():
		velocity.y -= gravity * delta

	# Lógica de salto si ESTÁ en el suelo
	if is_on_floor():
		# Frenar horizontalmente
		velocity.x = move_toward(velocity.x, 0, ground_friction * delta)
		velocity.z = move_toward(velocity.z, 0, ground_friction * delta)

		# --- FIX 3: Se eliminó la variable 'is_chasing' ---
		# Ahora asumimos que siempre persigue al jugador si existe.
		
		# Mirar al jugador (solo en el eje Y)
		var look_target = Vector3(player.global_position.x, global_position.y, player.global_position.z)
		look_at(look_target, Vector3.UP)
		
		# Contar tiempo para el siguiente salto
		jump_timer += delta
		if jump_timer >= time_between_jumps:
			jump()
			jump_timer = 0.0

	move_and_slide()
	check_collision_attack()

func jump():
	velocity.y = jump_force
	
	# Solo saltar horizontalmente si el jugador todavía existe
	if player:
		var direction = (player.global_position - global_position).normalized()
		velocity.x = direction.x * jump_horizontal_speed
		velocity.z = direction.z * jump_horizontal_speed

func check_collision_attack():
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		if not collision:
			continue
			
		var collider = collision.get_collider()
		# Comprobar si el collider existe y está en el grupo "player"
		if collider and collider.is_in_group("player"):
			attack_player(collider)
			break # Atacar solo una vez

func attack_player(player_node):
	if player_node.has_method("take_damage"):
		player_node.take_damage(1, false)
	
	die() # Llamar a la función 'die' que ahora sí existe

# --- FIX 4: Añadir la función 'die()' ---
func die():
	# Destruye el nodo del enemigo
	queue_free()
