extends Control
class_name UI

@export_group("Currency")
@export var angel_coins_label: Label
@export var devil_coins_label: Label
@export_group("Buttons")
@export var buy_coin_button: TextureButton
@export var sell_coin_button: TextureButton
@export var buy_roomba_button: TextureButton
@export var add_value_button: TextureButton
@export var add_mult_button: TextureButton
@export var add_even_exp_button: TextureButton
@export var add_odd_exp_button: TextureButton
@export var add_x_button: TextureButton
@export var add_luck_button: TextureButton
@export var sine_wave_button: Button
@export var cosine_wave_button: Button
@export_group("Labels")
@export var buy_coin_text: Label
@export var sell_coin_text: Label
@export var buy_roomba_text: Label
@export var add_value_text: Label
@export var mult_value_text: Label
@export var add_even_exp_text: Label
@export var add_odd_exp_text: Label
@export var add_x_text: Label
@export var add_luck_text: Label
@export var sine_wave_text: Label
@export var cosine_wave_text: Label
@export_group("Timers")
@export var sine_wave_timer: Timer
@export var cosine_wave_timer: Timer
@export_group("Progress Bars")
@export var sine_wave_progress: ProgressBar
@export var cosine_wave_progress: ProgressBar
@export_group("Coin Progress")
@export var angel_coin_good: Range
@export var angel_coin_bad: Range
@export var devil_coin_good: Range
@export var devil_coin_bad: Range
@export_group("Nodes")
@export var coin_node: Node3D
@export var roomba_node: Node3D
@export var shop_marker_node: Node
@export_group("Formula")
@export var coin_formula1_text: Label
@export var coin_formula2_text: Label
@export_group("Past Coin Values")
@export var past_coin_values_node: VBoxContainer
var shop_markers: Array:
	get():
		return shop_marker_node.get_children()
var sine_wave_wait: int = 60
var sine_wave_min_wait: int = 10
var sine_wave_push: float = 1
var cosine_wave_wait: int = 120
var cosine_wave_min_wait: int = 20
var cosine_wave_push: float = 1

var max_pushers: int = 10

var chosen_coins: Array[Dictionary]
var original_pos: Array[Vector3]
var original_ang: Array[Vector3]
var original_lin_vel: Array[Vector3]
var original_ang_vel: Array[Vector3]

var in_shop: bool = false
var upgrading: int = -1

const COIN = preload("uid://dl6kji5jonvvm")
const ROOMBA = preload("uid://c5gin700owt52")
const COIN_VALUE = preload("uid://cptx1hhe328e8")


func _ready():
	_reload_money_changed()
	_reload_button_cost()
	_update_sine_text()
	_update_cosine_text()
	Radio.money_changed.connect(_reload_money_changed)
	Radio.on_coin_inspected.connect(_set_coin_formula_text)
	Radio.coin_value_added.connect(_spawn_past_coin_value)
	Radio.unlocks.connect(_unlock)
	
	for i in range(20):
		var coin_value = COIN_VALUE.instantiate()
		past_coin_values_node.add_child(coin_value)
		coin_value.hide()

func _process(_delta: float) -> void:
	sine_wave_progress.value = sine_wave_timer.time_left
	cosine_wave_progress.value = cosine_wave_timer.time_left

func _reload_money_changed() -> void:
	Big.setSuffixSeparator(" ")
	angel_coins_label.text = Globals._angel_coins.toAmericanName(true)
	angel_coin_good.value = Globals.progress_to_next_coin(true)
	angel_coin_bad.value = -Globals.progress_to_next_coin(true)
	devil_coins_label.text = Globals._devil_coins.toAmericanName(true)
	devil_coin_good.value = Globals.progress_to_next_coin(false)
	devil_coin_bad.value = -Globals.progress_to_next_coin(false)
	_reload_button_state()
	_unlock()

func _reload_button_cost() -> void:
	if Globals.bought_coins == -1:
		buy_coin_text.text = "Free"
	else:
		buy_coin_text.text = _new_coin_cost().toAmericanName(true)
	sell_coin_text.text = "Free"
	buy_roomba_text.text = _roomba_cost().toAmericanName(true)
	add_value_text.text = _add_value_cost().toAmericanName(true)
	mult_value_text.text = _mult_value_cost().toAmericanName(true)
	add_even_exp_text.text = _even_exp_cost().toAmericanName(true)
	add_odd_exp_text.text = _odd_exp_cost().toAmericanName(true)
	add_x_text.text = _x_cost().toAmericanName(true)
	add_luck_text.text = _luck_cost().toAmericanName(true)
	sine_wave_text.text = _sine_wave_cost().toAmericanName(true)
	cosine_wave_text.text = _cosine_wave_cost().toAmericanName(true)

func _reload_button_state() -> void:
	buy_coin_button.disabled = not (Globals.can_afford(_new_coin_cost(), true) if Globals.bought_coins >= 0 else Globals.can_afford(_get_cost(0, 0, 0, 0), true)) or in_shop
	sell_coin_button.disabled = in_shop and not upgrading == 0
	buy_roomba_button.disabled = not Globals.can_afford(_roomba_cost(), true) or in_shop or Globals.bought_roombas == max_pushers
	add_value_button.disabled = not (Globals.can_afford(_add_value_cost(), true) or in_shop) or (in_shop and not upgrading == 1)
	add_mult_button.disabled = not ((Globals.can_afford(_mult_value_cost(), false) and _check_upgrade(true, false, false)) or in_shop) or (in_shop and not upgrading == 2)
	add_even_exp_button.disabled = not ((Globals.can_afford(_even_exp_cost(), true) and _check_upgrade(true, false, true)) or in_shop) or (in_shop and not upgrading == 4)
	add_odd_exp_button.disabled = not ((Globals.can_afford(_odd_exp_cost(), false) and _check_upgrade(true, false, true)) or in_shop) or (in_shop and not upgrading == 5)
	add_x_button.disabled = not ((Globals.can_afford(_x_cost(), false) and _check_upgrade(true, true, false)) or in_shop) or (in_shop and not upgrading == 3)
	add_luck_button.disabled = not Globals.can_afford(_luck_cost(), true) or in_shop
	sine_wave_button.disabled = not Globals.can_afford(_sine_wave_cost(), false) or sine_wave_wait == sine_wave_min_wait
	cosine_wave_button.disabled = not Globals.can_afford(_cosine_wave_cost(), true) or cosine_wave_wait == cosine_wave_min_wait

func _unlock():
	buy_roomba_button.get_parent().get_parent().visible = Globals.unlock_roomba

func _spawn_past_coin_value(value: Array):
	for i: Dictionary in value:
		var coin_value: PanelContainer = past_coin_values_node.get_child(0)
		coin_value.handle_showing_value(i)
		Globals.past_coin_values.erase(i)

func _set_coin_formula_text(coin: Coin):
	coin_formula1_text.text = coin.side_eq_written_1
	coin_formula2_text.text = coin.side_eq_written_2

func get_coin_save_data() -> Array[Dictionary]:
	var coins: Array = coin_node.get_children()
	var coin_save_data: Array[Dictionary]
	for coin: Coin in coins:
		coin_save_data.append(
			{
				"transform": var_to_str(coin.transform),
				"linear_velocity": var_to_str(coin.linear_velocity),
				"angular_velocity": var_to_str(coin.angular_velocity),
				"side_eq_1": coin.side_eq_1,
				"side_eq_written_1": coin.side_eq_written_1,
				"side_eq_2": coin.side_eq_2,
				"side_eq_written_2": coin.side_eq_written_2,
				"is_flipped": coin.is_flipped,
				"added_value_1": coin.added_value_1,
				"multiplied_value_1": coin.multiplied_value_1,
				"exponent_value_1": coin.exponent_value_1,
				"added_value_2": coin.added_value_2,
				"multiplied_value_2": coin.multiplied_value_2,
				"exponent_value_2": coin.exponent_value_2,
				"enable_x": coin.enable_x,
				"streak": coin.streak,
				"streak_bonus": coin.streak_bonus
			}
		)
	return coin_save_data

func _get_random_coins(num: int, check_x: bool, exclude_x: bool, check_exp: bool) -> Array[Dictionary]:
	var coins: Array = coin_node.get_children()
	var side: Array[int]
	for i in range(num):
		side.append(randi_range(0, 1))
	if check_x or exclude_x or check_exp:
		var temp_num = 0
		for i: Coin in coins: 
			if not check_exp:
				if i.enable_x and not exclude_x: 
					temp_num += 1
				elif not i.enable_x and exclude_x:
					temp_num += 1
			else:
				if i.exponent_value_1 == 0:
					temp_num += 1
					side[coins.find(i)] = 0
				elif i.exponent_value_2 == 0:
					temp_num += 1
					side[coins.find(i)] = 1
		if temp_num < num: num = temp_num
	else: if coins.size() < num: num = coins.size()
	var final_coins: Array[Dictionary] = []
	for i in range(num):
		var coin: Coin = coins.pick_random()
		if not check_exp:
			if check_x and not exclude_x:
				while not coin.enable_x: 
					coin = coins.pick_random()
					coins.erase(coin)
				if coins.find(coin) != -1: coins.erase(coin)
				final_coins.append({0: coin, 1: side[i]})
			elif check_x and exclude_x:
				while coin.enable_x: 
					coin = coins.pick_random()
					coins.erase(coin)
				if coins.find(coin) != -1: coins.erase(coin)
				final_coins.append({0: coin, 1: side[i]})
			else:
				final_coins.append({0: coin, 1: side[i]})
				coins.erase(coin)
		else:
			if side[i] == 0:
				while coin.exponent_value_1 != 0:
					coin = coins.pick_random()
					coins.erase(coin)
			else:
				while coin.exponent_value_2 != 0:
					coin = coins.pick_random()
					coins.erase(coin)
			if coins.find(coin) != -1: coins.erase(coin)
			final_coins.append({0: coin, 1: side[i]})
	return final_coins

func exit_shop():
	for i: int in range(chosen_coins.size()):
		var coin: Coin = chosen_coins[i].get(0)
		var tween: Tween = create_tween().set_parallel(true)
		tween.tween_property(
			coin,
			"global_position",
			original_pos[i],
			0.3
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(
			coin,
			"rotation",
			original_ang[i],
			0.3
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.finished.connect(
			func():
				tween.kill()
		)
		
		coin.rotation = original_ang[i]
		coin.linear_velocity = original_lin_vel[i]
		coin.angular_velocity = original_ang_vel[i]
		
		coin.shop = false
		coin.freeze = false
	upgrading = -1
	in_shop = false
	_reload_button_state()
	return

func _check_upgrade(check_x: bool, exclude_x: bool, check_exp: bool):
	var temp_coins = _get_random_coins(3, check_x, exclude_x, check_exp)
	if temp_coins.size() == 0:
		return false
	else:
		return true

func _upgrade_picked_coins(added: int, multiplied: float, add_x: bool, added_exponent: float):
	chosen_coins = _get_random_coins(3, multiplied > 0 or added_exponent > 0, add_x, added_exponent > 0)
	if chosen_coins.size() == 0:
		return false
	original_pos.clear()
	original_ang.clear()
	original_lin_vel.clear()
	original_ang_vel.clear()
	
	var tween: Tween = create_tween().set_parallel(true)
	in_shop = true
	
	for i: int in range(chosen_coins.size()):
		var coin: Coin = chosen_coins[i].get(0)
		var side: int = chosen_coins[i].get(1)
		
		original_pos.append(coin.global_position)
		original_ang.append(coin.rotation)
		original_lin_vel.append(coin.linear_velocity)
		original_ang_vel.append(coin.angular_velocity)
		
		coin.handle_shop(side, self, added, multiplied, add_x, added_exponent)
		
		tween.tween_property(
			coin,
			"global_position",
			shop_markers[i].global_position,
			0.3
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

		tween.tween_property(
			coin,
			"rotation_degrees",
			Vector3(0, 0, 180 * side),
			0.3
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		
	tween.finished.connect(
		func():
			tween.kill()
	)
	return true

# Button Costs
func _get_cost(multiplier: float, exponent: float, increaser: float, bought_value: float) -> Big:
	var temp_big: Big = Big.new(bought_value)
	temp_big.powerEquals(exponent).multiplyEquals(multiplier).plusEquals(increaser)
	temp_big = Big.roundDown(temp_big.plus(0.99))
	return temp_big
func _new_coin_cost():
	return _get_cost(0.2, 2.0, 10, Globals.bought_coins)
func _add_value_cost():
	return _get_cost(0.1, 2.0, 50, Globals.bought_value)
func _mult_value_cost():
	return _get_cost(2.4, 2.0, 150, Globals.bought_mult)
func _x_cost():
	return _get_cost(1.0, 2.0, 20, Globals.bought_x)
func _sine_wave_cost():
	return _get_cost(0.8, 3.6, 60, Globals.bought_sine)
func _cosine_wave_cost():
	return _get_cost(0.4, 4.2, 100, Globals.bought_cosine)
func _luck_cost():
	return _get_cost(1.6, 3.0, 30, Globals.luck)
func _roomba_cost():
	return _get_cost(1.6, 3.0, 20, Globals.bought_roombas)
func _even_exp_cost():
	return _get_cost(2.0, 3.0, 200, Globals.bought_even_exponents)
func _odd_exp_cost():
	return _get_cost(1.0, 3.0, 200, Globals.bought_odd_exponents)

# Button Pressed Code
func _on_buy_coin_pressed() -> void:
	if in_shop:
		return
	var cost: Big = _new_coin_cost()
	if Globals.bought_coins == -1:
		cost = _get_cost(0, 0, 0, 0)
	if Globals.try_buy(cost, true):
		Globals.bought_coins += 1
		cost = _new_coin_cost()
		buy_coin_text.text = cost.toAmericanName(true)
		var coin = COIN.instantiate()
		coin_node.add_child(coin)
		coin.global_position = Vector3(randf_range(-4, 4), randf_range(3, 6), randf_range(-4, 4))
		coin.rotation_degrees = Vector3(randf_range(-90, 90), randf_range(-90, 90), randf_range(-90, 90))
		_reload_button_state()

func _on_sell_coin_button_pressed() -> void:
	if in_shop:
		var coin: Coin = chosen_coins.pick_random().get(0)
		coin.sell()
		exit_shop()
		return
	Globals.bought_coins -= 1
	if Globals.bought_coins <= -1:
		Globals.bought_coins = -1
		buy_coin_text.text = "Free"
	_upgrade_picked_coins(0, 0, false, 0)
	upgrading = 0
	_reload_button_state()

func _on_add_one_value_pressed() -> void:
	if in_shop:
		var coin: Coin = chosen_coins.pick_random().get(0)
		coin.force_upgrade()
		exit_shop()
		return
	var cost: Big = _add_value_cost()
	if Globals.try_buy(cost, true):
		Globals.bought_value += 1
		cost = _add_value_cost()
		add_value_text.text = cost.toAmericanName(true)
		_upgrade_picked_coins(1, 0, false, 0)
		upgrading = 1
		_reload_button_state()

func _on_add_multiplier_pressed() -> void:
	if in_shop:
		var coin: Coin = chosen_coins.pick_random().get(0)
		coin.force_upgrade()
		exit_shop()
		return
	var cost: Big = _mult_value_cost()
	if Globals.can_afford(cost, false) and _upgrade_picked_coins(0, 0.5, false, 0):
		Globals.try_buy(cost, false)
		Globals.bought_mult += 1
		cost = _mult_value_cost()
		mult_value_text.text = cost.toAmericanName(true)
		upgrading = 2
		_reload_button_state()

func _on_add_x_pressed() -> void:
	if in_shop:
		var coin: Coin = chosen_coins.pick_random().get(0)
		coin.force_upgrade()
		exit_shop()
		return
	var cost: Big = _x_cost()
	if Globals.can_afford(cost, false) and _upgrade_picked_coins(0, 1, true, 0):
		Globals.try_buy(cost, false)
		Globals.bought_x += 1
		cost = _x_cost()
		add_x_text.text = cost.toAmericanName(true)
		upgrading = 3
		_reload_button_state()

func _update_sine_text():
	if Globals.bought_sine != 0:
		sine_wave_wait = sine_wave_wait - (3 * Globals.bought_sine)
		if sine_wave_wait <= sine_wave_min_wait:
			sine_wave_wait = sine_wave_min_wait
			sine_wave_button.tooltip_text = "Max upgrades reached"
			sine_wave_button.tooltip_text = "Max upgrades reached"
			sine_wave_text.get_parent().get_child(0).hide()
			sine_wave_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			sine_wave_text.text = "MAXED"
		sine_wave_button.tooltip_text = "Reduce the cooldown of the ability \n by 3 seconds (current wait: " + str(sine_wave_wait) + ")"

func _on_sine_wave_ability_pressed() -> void:
	if in_shop:
		return
	var cost: Big = _sine_wave_cost()
	if Globals.can_afford(cost, false):
		Globals.try_buy(cost, false)
		Globals.bought_sine += 1
		if Globals.bought_sine == 1:
			sine_wave_timer.start(sine_wave_wait)
			sine_wave_progress.max_value = sine_wave_wait
			sine_wave_button.tooltip_text = "Reduce the cooldown of the ability \n by 3 seconds (current wait: " + str(sine_wave_wait) + ")"
			_on_sine_wave_timer_timeout()
		else:
			_update_sine_text()
			sine_wave_timer.wait_time = sine_wave_wait
			sine_wave_progress.max_value = sine_wave_wait
			if sine_wave_timer.time_left > sine_wave_progress.max_value:
				sine_wave_timer.start()
		if sine_wave_wait > sine_wave_min_wait:
			cost = _sine_wave_cost()
			sine_wave_text.text = cost.toAmericanName(true)
		_reload_button_state()

func _on_sine_wave_timer_timeout() -> void:
	var coins: Array = coin_node.get_children()
	for coin: Coin in coins:
		get_tree().create_timer((sin(coin.global_position.z / 6) * 0.75) + 0.75).timeout.connect(
			func():
				coin.try_flip(Vector3(0, 0, cos(coin.global_position.z / 6) * sine_wave_push))
		)

func _update_cosine_text() -> void:
	if Globals.bought_cosine != 0:
		cosine_wave_wait = cosine_wave_wait - (5 * Globals.bought_cosine)
		if cosine_wave_wait <= cosine_wave_min_wait:
			cosine_wave_wait = cosine_wave_min_wait
			cosine_wave_button.tooltip_text = "Max upgrades reached"
			cosine_wave_text.get_parent().get_child(0).hide()
			cosine_wave_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			cosine_wave_text.text = "MAXED"
		cosine_wave_push = cosine_wave_push + (0.1 * Globals.bought_cosine)
		cosine_wave_button.tooltip_text = "Reduce the cooldown of the ability \n by 5 seconds (current wait: " + str(cosine_wave_wait) + ")\n
		Also increases the stength of the push by 0.1 \n(current strength: " + str(cosine_wave_push) + ")"

func _on_cosine_wave_ability_pressed() -> void:
	if in_shop:
		return
	var cost: Big = _cosine_wave_cost()
	if Globals.can_afford(cost, true):
		Globals.try_buy(cost, true)
		Globals.bought_cosine += 1
		if Globals.bought_cosine == 1:
			cosine_wave_timer.start(cosine_wave_wait)
			cosine_wave_progress.max_value = cosine_wave_wait
			cosine_wave_button.tooltip_text = "Reduce the cooldown of the ability \n by 5 seconds (current wait: " + str(cosine_wave_wait) + ")\n
			Also increases the stength of the push by 0.1 \n(current strength: " + str(cosine_wave_push) + ")"
			_on_cosine_wave_timer_timeout()
		else:
			_update_cosine_text()
			cosine_wave_timer.wait_time = cosine_wave_wait
			cosine_wave_progress.max_value = cosine_wave_wait
			if cosine_wave_timer.time_left > cosine_wave_progress.max_value:
				cosine_wave_timer.start()
		if cosine_wave_wait > cosine_wave_min_wait:
			cost = _cosine_wave_cost()
			cosine_wave_text.text = cost.toAmericanName(true)
		_reload_button_state()

func _on_cosine_wave_timer_timeout() -> void:
	var coins: Array = coin_node.get_children()
	for coin: Coin in coins:
		get_tree().create_timer((cos(coin.global_position.x / 10) * 0.75) + 0.75).timeout.connect(
			func():
				coin.try_flip(Vector3(-sin(coin.global_position.x / 10) * cosine_wave_push, 0, 0))
		)

func _on_add_luck_button_pressed() -> void:
	if in_shop:
		return
	var cost: Big = _luck_cost()
	if Globals.can_afford(cost, true):
		Globals.try_buy(cost, true)
		Globals.luck += 1
		cost = _luck_cost()
		add_luck_text.text = cost.toAmericanName(true)
		_reload_button_state()

func _on_buy_roomba_button_pressed() -> void:
	if in_shop:
		return
	var cost: Big = _roomba_cost()
	if Globals.can_afford(cost, true) and Globals.bought_roombas != max_pushers:
		Globals.try_buy(cost, true)
		Globals.bought_roombas += 1
		if Globals.bought_roombas == 10:
			buy_roomba_text.text = "MAXED"
		else:
			cost = _roomba_cost()
			buy_roomba_text.text = cost.toAmericanName(true)
		
		var roomba = ROOMBA.instantiate()
		roomba_node.add_child(roomba)
		roomba.global_position = Vector3(randf_range(-18, 18), 0, randf_range(-8, 8))
		_reload_button_state()

func _on_add_even_exponent_button_pressed() -> void:
	if in_shop:
		var coin: Coin = chosen_coins.pick_random().get(0)
		coin.force_upgrade()
		exit_shop()
		return
	var cost: Big = _even_exp_cost()
	if Globals.can_afford(cost, true) and _upgrade_picked_coins(0, 0, false, 2):
		Globals.try_buy(cost, true)
		Globals.bought_even_exponents += 1
		cost = _even_exp_cost()
		add_even_exp_text.text = cost.toAmericanName(true)
		upgrading = 4
		_reload_button_state()

func _on_add_odd_exponent_button_pressed() -> void:
	if in_shop:
		var coin: Coin = chosen_coins.pick_random().get(0)
		coin.force_upgrade()
		exit_shop()
		return
	var cost: Big = _odd_exp_cost()
	if Globals.can_afford(cost, false) and _upgrade_picked_coins(0, 0, false, 1):
		Globals.try_buy(cost, false)
		Globals.bought_odd_exponents += 1
		cost = _odd_exp_cost()
		add_odd_exp_text.text = cost.toAmericanName(true)
		upgrading = 5
		_reload_button_state()
