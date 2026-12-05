extends StaticBody3D

var mouse: Vector2 = Vector2()
const DIST: int = 1000

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		mouse = event.position
	if event is InputEventMouseButton:
		if event.pressed == false && event.button_index == MOUSE_BUTTON_LEFT:
			get_mouse_world_pos()
		if event.pressed == false && event.button_index == MOUSE_BUTTON_RIGHT:
			get_mouse_world_pos()

func get_mouse_world_pos():
	var space = get_world_3d().direct_space_state
	var start = get_viewport().get_camera_3d().project_ray_origin(mouse)
	var end = get_viewport().get_camera_3d().project_position(mouse, DIST)
	var params: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.new()
	params.from = start
	params.to = end
	
	var result = space.intersect_ray(params)
	if result.is_empty() == false && result.collider.is_in_group("coins"):
		var coin = result.collider
		coin.flip()
