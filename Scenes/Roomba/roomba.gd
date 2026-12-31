extends AnimatableBody3D
class_name Roomba

var direction: Vector3
var bounces: int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	direction = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1))
	direction = direction.normalized()
	global_rotation.y = atan2(direction.x, direction.z)
	
	Radio.save.connect(_save)
	_load()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	constant_linear_velocity = direction
	var collision = move_and_collide(direction * delta * Globals.roomba_speed_multiplier)
	if collision:
		bounces += 1
		if Globals.roomba_ricochet and bounces == Globals.roomba_ricochet_bounces:
			var coin_position: Vector3 = get_parent().get_parent().get_child(3).get_children().pick_random().global_position
			var direction_to: Vector3 = coin_position - global_position
			direction_to.y = 0.0
			direction = direction_to.normalized()
			bounces = 0
		else:
			direction = direction.bounce(collision.get_normal()).normalized()
		global_rotation.y = atan2(direction.x, direction.z)
		SFX.play_hit_sound(direction)


func _save() -> void:
	Saver.pusher_save_data.set(
		ResourceUID.path_to_uid(get_path()),
		{
			"global_position": global_position,
			"rotation": rotation
		}
	)

func _load() -> void:
	if Saver.pusher_save_data.get(ResourceUID.path_to_uid(get_path())):
		var save_data: Dictionary = Saver.pusher_save_data.get(name)
		global_position = save_data.get("global_position")
		rotation = save_data.get("rotation")

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("coins"):
		body.try_flip(Vector3(direction.x * 3, -3, direction.y * 3))
