extends Control

@onready var coins_label: Label = $"Coins Label"
const COIN = preload("uid://dl6kji5jonvvm")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	coins_label.text = "Coins: " + str(globals.coins)


func _on_buy_coin_pressed() -> void:
	var root = get_tree().root
	var coin = COIN.instantiate()
	root.get_child(0).add_child(coin)
	coin.global_position = Vector3(randf_range(-4, 4), randf_range(3, 6), randf_range(-4, 4))
	coin.rotation_degrees = Vector3(randf_range(-90, 90), randf_range(-90, 90), randf_range(-90, 90))
