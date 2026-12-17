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

var chosen_coins: Array
var original_pos: Array
var original_ang: Array
var original_lin_vel: Array
var original_ang_vel: Array

var in_shop: bool = false

const COIN = preload("uid://dl6kji5jonvvm")

func _ready():
	_reload_coin_label()
	Radio.money_changed.connect(_reload_coin_label)

func _reload_coin_label() -> void:
	coins_label.text = "Coins: " + str(Globals.get_coins())
	coin_good.value = Globals.progress_to_next_coin()
	coin_bad.value = -Globals.progress_to_next_coin()

func _get_random_coins(num: int):
	var coins: Array = coin_node.get_children()
	if coins.size() < num: num = coins.size()
	var final_coins: Array
	while final_coins.size() != num:
		var coin: RigidBody3D = coins.pick_random()
		final_coins.append(coin)
		coins.erase(coin)
	return final_coins

func exit_shop():
	for i: RigidBody3D in chosen_coins:
		var tween: Tween = create_tween().set_parallel(true)
		tween.tween_property(
			i,
			"global_position",
			original_pos[chosen_coins.find(i)],
			0.3
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(
			i,
			"rotation",
			original_ang[chosen_coins.find(i)],
			0.3
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		await tween.finished
		tween.kill()
		
		i.rotation = original_ang[chosen_coins.find(i)]
		i.linear_velocity = original_lin_vel[chosen_coins.find(i)]
		i.angular_velocity = original_ang_vel[chosen_coins.find(i)]
		
		i.shop = false
		i.freeze = false
	
	in_shop = false


func _on_buy_coin_pressed() -> void:
	var cost: int = ceili(0.1*(Globals.bought_coins**3) + 10)
	if Globals.try_buy(cost):
		Globals.bought_coins += 1
		cost = ceili(0.1*(Globals.bought_coins**3) + 10)
		buy_coin_text.text = "Cost: " + str(cost) + " Gold"
		var coin = COIN.instantiate()
		coin_node.add_child(coin)
		coin.global_position = Vector3(randf_range(-4, 4), randf_range(3, 6), randf_range(-4, 4))
		coin.rotation_degrees = Vector3(randf_range(-90, 90), randf_range(-90, 90), randf_range(-90, 90))

func _on_add_one_value_pressed() -> void:
	if in_shop:
		return
	var cost: int = ceili(0.1*(Globals.bought_value**2) + 50)
	if Globals.try_buy(cost):
		Globals.bought_value += 1
		cost = ceili(0.1*(Globals.bought_value**2) + 50)
		add_value_text.text = "Cost: " + str(cost) + " Gold"
		var tween: Tween = create_tween().set_parallel(true)
		
		in_shop = true
		
		chosen_coins = _get_random_coins(3)
		original_pos.clear()
		original_ang.clear()
		original_lin_vel.clear()
		original_ang_vel.clear()
		
		for i: RigidBody3D in chosen_coins:
			var side: int = randi_range(0, 1)
			
			original_pos.append(i.global_position)
			original_ang.append(i.rotation)
			original_lin_vel.append(i.linear_velocity)
			original_ang_vel.append(i.angular_velocity)
			
			i.handle_shop(side, self, 1)
			
			tween.tween_property(
				i,
				"global_position",
				shop_markers[chosen_coins.find(i)].global_position,
				0.3
			).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

			tween.tween_property(
				i,
				"rotation_degrees",
				Vector3(0, 0, 180 * side),
				0.3
			).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			
			await tween.finished
			tween.kill()
