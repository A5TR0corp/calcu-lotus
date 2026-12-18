extends Control

@export var coins_label: Label
@export var buy_coin: TextureButton
@export var add_value: TextureButton
@export var buy_coin_text: Label
@export var add_value_text: Label
@export var coin_good: Range
@export var coin_bad: Range
@export var coin_node: Node3D
@export var shop_marker_node: Node
var shop_markers:
	get():
		return shop_marker_node.get_children()

var chosen_coins: Array[Coin]
var original_pos: Array[Vector3]
var original_ang: Array[Vector3]
var original_lin_vel: Array[Vector3]
var original_ang_vel: Array[Vector3]

var in_shop: bool = false

const COIN = preload("uid://dl6kji5jonvvm")

func _ready():
	_reload_money_changed()
	Radio.money_changed.connect(_reload_money_changed)

func _reload_money_changed() -> void:
	coins_label.text = "Coins: " + str(Globals.get_coins())
	coin_good.value = Globals.progress_to_next_coin()
	coin_bad.value = -Globals.progress_to_next_coin()
	buy_coin.disabled = not Globals.can_afford(_new_coin_cost())
	add_value.disabled = not Globals.can_afford(_add_value_cost())

func _get_random_coins(num: int) -> Array[Coin]:
	var coins: Array = coin_node.get_children()
	if coins.size() < num: num = coins.size()
	var final_coins: Array[Coin] = []
	for i in range(num):
		var coin: Coin = coins.pick_random()
		final_coins.append(coin)
		coins.erase(coin)
	return final_coins

func exit_shop():
	for i: int in range(chosen_coins.size()):
		var coin: Coin = chosen_coins[i]
		var tween: Tween = create_tween().set_parallel(true)
		tween.tween_property(
			coin,
			"global_position",
			original_pos[chosen_coins[i]],
			0.3
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(
			coin,
			"rotation",
			original_ang[chosen_coins[i]],
			0.3
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		await tween.finished
		tween.kill()
		
		coin.rotation = original_ang[chosen_coins[i]]
		coin.linear_velocity = original_lin_vel[chosen_coins[i]]
		coin.angular_velocity = original_ang_vel[chosen_coins[i]]
		
		coin.shop = false
		coin.freeze = false
	
	in_shop = false

func _new_coin_cost() -> int:
	return ceili(0.1*(Globals.bought_coins**3) + 10)

func _on_buy_coin_pressed() -> void:
	var cost: int = _new_coin_cost()
	if Globals.try_buy(cost):
		Globals.bought_coins += 1
		cost = _new_coin_cost()
		buy_coin_text.text = "Cost: " + str(cost) + " Gold"
		var coin = COIN.instantiate()
		coin_node.add_child(coin)
		coin.global_position = Vector3(randf_range(-4, 4), randf_range(3, 6), randf_range(-4, 4))
		coin.rotation_degrees = Vector3(randf_range(-90, 90), randf_range(-90, 90), randf_range(-90, 90))

func _add_value_cost() -> int:
	return ceili(0.1*(Globals.bought_value**2) + 50)

func _on_add_one_value_pressed() -> void:
	if in_shop:
		return
	var cost: int = _add_value_cost()
	if Globals.try_buy(cost):
		Globals.bought_value += 1
		cost = _add_value_cost()
		add_value_text.text = "Cost: " + str(cost) + " Gold"
		var tween: Tween = create_tween().set_parallel(true)
		
		in_shop = true
		
		chosen_coins = _get_random_coins(3)
		original_pos.clear()
		original_ang.clear()
		original_lin_vel.clear()
		original_ang_vel.clear()
		
		for i: int in range(chosen_coins.size()):
			var coin: Coin = chosen_coins[i]
			var side: int = randi_range(0, 1)
			
			original_pos.append(coin.global_position)
			original_ang.append(coin.rotation)
			original_lin_vel.append(coin.linear_velocity)
			original_ang_vel.append(coin.angular_velocity)
			
			coin.handle_shop(side, self, 1)
			
			tween.tween_property(
				coin,
				"global_position",
				shop_markers[chosen_coins[i]].global_position,
				0.3
			).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

			tween.tween_property(
				coin,
				"rotation_degrees",
				Vector3(0, 0, 180 * side),
				0.3
			).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			
			await tween.finished
			tween.kill()
