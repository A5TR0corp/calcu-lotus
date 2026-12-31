extends Node3D

@export var coin_node: Node3D
@export var pusher_node: Node3D

const COIN = preload("uid://dl6kji5jonvvm")
const ROOMBA = preload("uid://c5gin700owt52")


func _ready() -> void:
	Saver.load_data()
	_spawn_coins()
	_spawn_pushers()

func _spawn_coins() -> void:
	if Saver.coin_save_data.size() != 0 or Globals.bought_coins == -1:
		coin_node.get_child(0).queue_free()
	for coin_data in Saver.coin_save_data:
		var coin: Coin = COIN.instantiate()
		coin_node.add_child(coin)
		coin.transform = str_to_var(coin_data.get("transform"))
		coin.linear_velocity = str_to_var(coin_data.get("linear_velocity"))
		coin.angular_velocity = str_to_var(coin_data.get("angular_velocity"))
		coin.side_eq_1 = coin_data.get("side_eq_1")
		coin.side_eq_written_1 = coin_data.get("side_eq_written_1")
		coin.side_eq_2 = coin_data.get("side_eq_2")
		coin.side_eq_written_2 = coin_data.get("side_eq_written_2")
		coin.is_flipped = coin_data.get("is_flipped")
		coin.added_value_1 = coin_data.get("added_value_1")
		coin.multiplied_value_1 = coin_data.get("multiplied_value_1")
		coin.exponent_value_1 = coin_data.get("exponent_value_1")
		coin.added_value_2 = coin_data.get("added_value_2")
		coin.multiplied_value_2 = coin_data.get("multiplied_value_2")
		coin.exponent_value_2 = coin_data.get("exponent_value_2")
		coin.enable_x = coin_data.get("enable_x")
		coin.streak = coin_data.get("streak")
		coin.streak_bonus = coin_data.get("streak_bonus")

func _spawn_pushers():
	if pusher_node.get_children().size() != 0:
		for i: int in range(pusher_node.get_children().size(), 0, -1):
			pusher_node.get_child(i).queue_free()
	for pusher_data in Saver.pusher_save_data:
		var pusher: Roomba = ROOMBA.instantiate()
		pusher_node.add_child(pusher)
