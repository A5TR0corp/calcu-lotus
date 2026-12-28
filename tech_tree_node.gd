@tool
extends Button
class_name TechTreeNode

var from_node: TechTreeNode
var to_node: Array[TechTreeNode]
var line: Line2D

@export var max_upgrades: int = 10
@export var bought_upgrades: int = 0
@export var upgrade_threshold: float = 0.5

## split different stats with "," and the stat name from the stat modifer with ":"
@export_multiline() var changed_stats_name: String = "":
	set(value):
		changed_stats_name = value
		stats.clear()
		var globals: Array = value.split(",")
		for global: String in globals:
			var split_global: PackedStringArray = global.split(":")
			stats.merge({split_global[0].strip_edges(): split_global[1].strip_edges()})
## example {"Globals Name": luck, "Added Value": 1}
@export var stats: Dictionary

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
