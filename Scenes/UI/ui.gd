extends Control

@onready var coins_label: Label = $CoinsZone/CoinsLabel
@onready var buy_coin: TextureButton = $Shop/ScrollContainer/VBoxContainer/BuyCoin
@onready var coin_good: Range = $CoinsZone/PanelContainer/MarginContainer/GoodProgress
@onready var coin_bad: Range = $CoinsZone/PanelContainer/MarginContainer/BadProgress

const COIN = preload("uid://dl6kji5jonvvm")

func _ready():
	_reload_coin_label()
	Radio.money_changed.connect(_reload_coin_label)

func _reload_coin_label() -> void:
	coins_label.text = "Coins: " + str(Globals.get_coins())
	coin_good.value = Globals.progress_to_next_coin()
	coin_bad.value = -Globals.progress_to_next_coin()

func _on_buy_coin_pressed() -> void:
	var root = get_tree().root
	var cost: int = ceili(0.1*(Globals.bought_coins**3) + 10)
	if Globals.try_buy(cost):
		Globals.bought_coins += 1
		cost = ceili(0.1*(Globals.bought_coins**3) + 10)
		buy_coin.tooltip_text = "Buy a Coin: " + str(cost) + " gold"
		var coin = COIN.instantiate()
		root.get_child(0).add_child(coin)
		coin.global_position = Vector3(randf_range(-4, 4), randf_range(3, 6), randf_range(-4, 4))
		coin.rotation_degrees = Vector3(randf_range(-90, 90), randf_range(-90, 90), randf_range(-90, 90))
