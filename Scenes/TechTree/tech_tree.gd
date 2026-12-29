@tool
extends Control

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var all_nodes: Array
	var unchecked_nodes: Array = get_children()
	while unchecked_nodes.any(_check_for_child):
		for node: Node in unchecked_nodes:
			var temp_array: Array
			if node.get_children():
				temp_array.append_array(node.get_children())
			temp_array = temp_array.filter(_is_graph_element)
			unchecked_nodes.append_array(temp_array)
			unchecked_nodes.erase(node)
			if _is_graph_element(node): all_nodes.append(node)
	var all_connections: Array[Dictionary]
	for node: TechTreeNode in all_nodes:
		var children: Array
		var temp_connections: Array[Dictionary]
		if node.get_child_count() != 0:
			children = node.get_children()
		if children.filter(_is_graph_element):
			for child in children.filter(_is_graph_element):
				temp_connections.append(
					{
						"from_node": node,
						"to_node": child,
					}
				)
			all_connections.append_array(temp_connections)
	
	_draw_lines(all_connections)

func _is_graph_element(element: Node):
	return element is TechTreeNode

func _check_for_child(node: Node):
	return node.get_child_count() > 0

func _draw_lines(connections: Array[Dictionary]):
	for connection: Dictionary in connections:
		var from_node: TechTreeNode = connection.get("from_node")
		var to_node: TechTreeNode = connection.get("to_node")
		var right_side: bool = from_node.global_position.x < to_node.global_position.x
		
		from_node.to_node.append(to_node)
		to_node.from_node.append(from_node)
		if to_node.extra_node_connection:
			to_node.from_node.append(to_node.extra_node_connection)
			to_node.extra_node_connection.to_node.append(to_node)
		
		var line: Line2D = Line2D.new()
		to_node.add_child(line)
		line.z_as_relative = false
		line.global_position = Vector2.ZERO
		if to_node: 
			to_node.line = line
		if from_node:
			from_node.refresh_button()
		line.width = 4
		if right_side:
			line.add_point(Vector2(from_node.global_position.x + from_node.size.x - line.width, from_node.global_position.y + (from_node.size.y / 2)), 0)
			line.add_point(Vector2(to_node.global_position.x + line.width, to_node.global_position.y + (to_node.size.y / 2)), 1)
			if to_node.extra_node_connection:
				line.add_point(Vector2(to_node.from_node[1].global_position.x + to_node.from_node[1].size.x - line.width, to_node.from_node[1].global_position.y + (to_node.from_node[1].size.y / 2)), 2)
		else:
			line.add_point(Vector2(from_node.global_position.x + line.width, from_node.global_position.y + (from_node.size.y / 2)), 0)
			line.add_point(Vector2(to_node.global_position.x + to_node.size.x - line.width, to_node.global_position.y + (to_node.size.y / 2)), 1)
			if to_node.extra_node_connection:
				line.add_point(Vector2(to_node.from_node[1].global_position.x + line.width, to_node.from_node[1].global_position.y + (to_node.from_node[1].size.y / 2)), 2)
