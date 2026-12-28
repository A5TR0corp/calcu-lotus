@tool
extends Button
class_name TechTreeNode

var from_node: TechTreeNode
var to_node: Array[TechTreeNode]
var line: Line2D

@export var max_upgrades: int = 10
@export var bought_upgrades: int = 0
@export var upgrade_threshold: float = 0.5

func _refresh_button() -> void:
	if bought_upgrades < float(max_upgrades * upgrade_threshold):
		for node in to_node:
			node.disabled = true
			node.line.modulate = Color(0.392, 0.392, 0.392, 1.0)
	else:
		for node in to_node:
			node.disabled = false
			node.line.modulate = Color(1.0, 1.0, 1.0, 1.0)


func _on_pressed() -> void:
	bought_upgrades += 1
	_refresh_button()
