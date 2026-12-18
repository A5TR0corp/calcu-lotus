@tool
extends TabContainer
class_name MinSizeTabContainer

func _ready():
	get_tab_bar().custom_minimum_size.y = 18
