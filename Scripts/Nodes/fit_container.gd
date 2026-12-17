@tool
extends Container
class_name FitContainer

enum FitMode {
	WIDTH_CONTROLS_HEIGHT,
	HEIGHT_CONTROLS_WIDTH
}

@export var mode: FitMode = FitMode.WIDTH_CONTROLS_HEIGHT

func _notification(what):
	if what == NOTIFICATION_RESIZED:
		update_minimum_size()
	if what == NOTIFICATION_CHILD_ORDER_CHANGED:
		update_configuration_warnings()

func _get_configuration_warnings() -> PackedStringArray:
	if get_child_count() != 1:
		return ["Should only have 1 child"]
	return []

func _get_minimum_size() -> Vector2:
	var space: Vector2 = get_parent_area_size()
	var child_size: Vector2 = (get_child(0) as Control).size
	var o: Vector2 = Vector2.ZERO
	if mode == FitMode.HEIGHT_CONTROLS_WIDTH:
		o.x = child_size.x / child_size.y * size.y
	elif mode == FitMode.WIDTH_CONTROLS_HEIGHT:
		o.y = child_size.y / child_size.x * space.x
	return o
