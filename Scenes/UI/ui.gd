extends Control

@onready var coins_label: Label = $"Coins Label"
@onready var buy_coin: TextureButton = $Shop/ScrollContainer/VBoxContainer/BuyCoin

const COIN = preload("uid://dl6kji5jonvvm")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	coins_label.text = "Coins: " + str(Globals.coins)


func _on_buy_coin_pressed() -> void:
	var root = get_tree().root
	var cost: int = ceili(0.1*(Globals.boughtCoins**3) + 10)
	if Globals.coins >= cost:
		Globals.coins -= cost
		Globals.boughtCoins += 1
		cost = ceili(0.1*(Globals.boughtCoins**3) + 10)
		buy_coin.tooltip_text = "Buy a Coin: " + str(cost) + " gold"
		var coin = COIN.instantiate()
		root.get_child(0).add_child(coin)
		coin.global_position = Vector3(randf_range(-4, 4), randf_range(3, 6), randf_range(-4, 4))
		coin.rotation_degrees = Vector3(randf_range(-90, 90), randf_range(-90, 90), randf_range(-90, 90))
