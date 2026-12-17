@tool
extends AspectRatioContainer
class_name AspectFitContainer

func _notification(what):
	if what == NOTIFICATION_RESIZED:
		update_minimum_size()

func _get_minimum_size() -> Vector2:
	var o: Vector2 = Vector2.ZERO
	if stretch_mode == STRETCH_HEIGHT_CONTROLS_WIDTH:
		o.x = ratio * size.y
	elif stretch_mode == STRETCH_WIDTH_CONTROLS_HEIGHT:
		o.y = size.x / ratio
	return o
