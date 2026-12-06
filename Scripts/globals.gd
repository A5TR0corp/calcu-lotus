extends Resource
class_name Globals

static var coins: float = 0

static func try_buy(cost: int) -> bool:
	if can_afford(cost):
		coins -= cost
		return true
	return false

static func can_afford(cost: int) -> bool:
	return cost <= get_coins()

static func get_coins() -> int:
	return floori(coins) if coins > 0 else ceili(coins)

static var boughtCoins: int = 0
