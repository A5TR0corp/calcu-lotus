extends AnimatableBody3D
class_name Roomba

var direction: Vector3

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	direction = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1))
	direction = direction.normalized()
	global_rotation.y = atan2(direction.x, direction.z)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	constant_linear_velocity = direction
	var collision = move_and_collide(direction * delta * Globals.roomba_speed_multiplier)
	if collision:
		direction = direction.bounce(collision.get_normal()).normalized()
		global_rotation.y = atan2(direction.x, direction.z)
		SFX.play_hit_sound(direction)


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("coins"):
		body.try_flip(Vector3(direction.x * 3, -3, direction.y * 3))
