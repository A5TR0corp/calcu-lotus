@tool
extends Button
class_name TechTreeNode

var from_node: Array[TechTreeNode]
var to_node: Array[TechTreeNode]
var line: Line2D

@onready var progress_label: Label = $PanelContainer/Label
@onready var price_label: Label = $PanelContainer2/HBoxContainer/Label
@onready var coin_texture: TextureRect = $PanelContainer2/HBoxContainer/TextureRect

const BACK_SIDE = preload("uid://dfhl51awqkd7g")
const FRONT_SIDE = preload("uid://cerxvpmbwjm1r")

@export var price: int = 0
@export var price_multiplier: float = 1.0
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
				stats.merge({split_global[0].strip_edges(): str_to_var(split_global[1].strip_edges())})
## example {luck: 1}
@export var stats: Dictionary

func _ready() -> void:
	if angel: coin_texture.texture = FRONT_SIDE
	else: coin_texture.texture = BACK_SIDE
	_refresh_button_states()
	_load()
	
	Radio.money_changed.connect(_refresh_button_states)
	Radio.save.connect(_save)


func _save() -> void:
	Saver.tech_tree_save_data.set(
		ResourceUID.path_to_uid(get_path()),
		{
			"price": price,
			"bought_upgrades": bought_upgrades
		}
	)

func _load() -> void:
	if Saver.tech_tree_save_data.get(ResourceUID.path_to_uid(get_path())):
		var save_data: Dictionary = Saver.tech_tree_save_data.get(ResourceUID.path_to_uid(get_path()))
		price = save_data.get("price")
		bought_upgrades = save_data.get("bought_upgrades")
	_refresh_button_states()

func _check_threshold_reached(parent: TechTreeNode):
	return parent.bought_upgrades >= roundi(parent.max_upgrades * parent.upgrade_threshold)

func try_enable():
	var all_reached_threshold: bool = from_node.all(_check_threshold_reached)
	
	if all_reached_threshold and Globals.can_afford(Big.new(price), angel):
		line.modulate = Color(1.0, 1.0, 1.0, 1.0)
		disabled = false
	else:
		line.modulate = Color(0.476, 0.476, 0.476, 1.0)
		disabled = true

func refresh_button() -> void:
	for node: TechTreeNode in to_node:
		node.try_enable()

func _match_variables():
	for stat in stats:
		if stats.get(stat) is bool:
			Globals.set(stat, stats.get(stat))
		else:
			var temp_stat = Globals.get(stat)
			Globals.set(stat, stats.get(stat) + temp_stat)

func _refresh_button_states() -> void:
	if bought_upgrades == max_upgrades:
		price_label.text = "MAXED"
		price_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		coin_texture.hide()
	else:
		price_label.text = str(price)
	progress_label.text = str(bought_upgrades) + "/" + str(max_upgrades)
	disabled = not Globals.can_afford(Big.new(price), angel) or not from_node.all(_check_threshold_reached)
	if bought_upgrades == max_upgrades:
		disabled = true
		

func _on_pressed() -> void:
	if Globals.try_buy(Big.new(price), angel) and bought_upgrades != max_upgrades:
		price = ceili(price * price_multiplier)
		bought_upgrades += 1
		_refresh_button_states()
		_match_variables()
		refresh_button()
