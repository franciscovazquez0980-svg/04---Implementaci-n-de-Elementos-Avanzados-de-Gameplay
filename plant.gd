extends CharacterBody3D

@export var move_speed: float = 4.0
@export var damage: int = 1
@export var max_health: int = 3
var current_health: int
var player: Node3D = null
var is_chasing: bool = false
@onready var detection_area: Area3D = $DetectionArea
@export var projectile_scene: PackedScene
@export var shooting_range: float = 10.0
@export var fire_rate: float = 2.0
@onready var spawn_point: Marker3D = $SpawnPoint
var fire_timer: float = 0.0

func _ready():
	current_health = max_health
	player = get_tree().get_first_node_in_group("player")
	move_speed = 3.0
	if detection_area:
		detection_area.body_entered.connect(_on_detection_area_body_entered)
		detection_area.body_exited.connect(_on_detection_area_body_exited)
func _physics_process(delta):
	if not player: return
	if not is_on_floor():
		velocity.y -= 9.8 * delta

	if is_chasing:
		var dist_to_player = global_position.distance_to(player.global_position)
		var body_look_target = Vector3(player.global_position.x, global_position.y, player.global_position.z)
		look_at(body_look_target, Vector3.UP)
		var aim_target = player.global_position + Vector3(0, 1.0, 0)
		spawn_point.look_at(aim_target, Vector3.UP)

		if dist_to_player > shooting_range:
			var direction = (player.global_position - global_position).normalized()
			velocity.x = direction.x * move_speed
			velocity.z = direction.z * move_speed
		else:
			velocity.x = move_toward(velocity.x, 0, move_speed * delta)
			velocity.z = move_toward(velocity.z, 0, move_speed * delta)
			
			fire_timer += delta
			if fire_timer >= fire_rate:
				shoot()
				fire_timer = 0.0
	else:
		velocity.x = move_toward(velocity.x, 0, move_speed * delta)
		velocity.z = move_toward(velocity.z, 0, move_speed * delta)

	move_and_slide()
func _on_detection_area_body_entered(body):
	if body.is_in_group("player"):
		is_chasing = true

func _on_detection_area_body_exited(body):
	if body.is_in_group("player"):
		is_chasing = false


func take_damage(amount: int):
	current_health -= amount
	if current_health <= 0:
		die()

func die():
	queue_free()


func attack_player(player_node):
	pass

func shoot():
	if not projectile_scene: return
	var projectile = projectile_scene.instantiate()
	get_parent().add_child(projectile)
	projectile.global_transform = spawn_point.global_transform
