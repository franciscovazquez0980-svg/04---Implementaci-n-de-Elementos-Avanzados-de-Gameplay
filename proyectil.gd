extends Area3D

@export var speed: float = 10.0
@export var damage: int = 1

func _ready():
	$Timer.timeout.connect(queue_free)
	body_entered.connect(_on_body_entered)

func _physics_process(delta):
	global_position -= transform.basis.z * speed * delta

func _on_body_entered(body):
	if body.is_in_group("player"):
		if body.has_method("take_damage"):
			body.take_damage(damage, false)
		queue_free()
	elif body is StaticBody3D or body is CSGShape3D:
		queue_free()
