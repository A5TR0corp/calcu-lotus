@tool
extends Button
class_name TechTreeNode

var from_node: Array[TechTreeNode]
var to_node: Array[TechTreeNode]
var line: Line2D

@export var price: int = 0
@export var angel: bool = false
@export var max_upgrades: int = 10
@export var bought_upgrades: int = 0
@export var upgrade_threshold: float = 0.5
@export var extra_node_connection: TechTreeNode

## split different stats with "," and the stat name from the stat modifer with ":"
@export_multiline() var changed_stats_name: String = "":
	set(value):
		changed_stats_name = value
		stats.clear()
		var globals: Array = value.split(",")
		for global: String in globals:
			var split_global: PackedStringArray = global.split(":")
			if split_global.size() == 2:
				stats.merge({split_global[0].strip_edges(): split_global[1].strip_edges()})
## example {"Globals Name": luck, "Added Value": 1}
@export var stats: Dictionary

func _check_threshold_reached(parent: TechTreeNode):
	return parent.bought_upgrades >= float(parent.max_upgrades * parent.upgrade_threshold)

func try_enable():
	var all_reached_threshold: bool = from_node.all(_check_threshold_reached)

	if all_reached_threshold:
		line.modulate = Color(1.0, 1.0, 1.0, 1.0)
		disabled = false
	else:
		line.modulate = Color(0.476, 0.476, 0.476, 1.0)
		disabled = true

func refresh_button() -> void:
	for node: TechTreeNode in to_node:
		node.try_enable()


func _on_pressed() -> void:
	if Globals.try_buy(Big.new(price), angel):
		bought_upgrades += 1
		refresh_button()
