class_name Globals

static var _coins: float = 500

static func progress_to_next_coin() -> float:
	return _coins - get_coins()

static func try_buy(cost: int) -> bool:
	if can_afford(cost):
		_coins -= cost
		Radio.money_changed.emit()
		return true
	return false

static func add_money(moolah: float):
	_coins += moolah
	Radio.money_changed.emit()

static func can_afford(cost: int) -> bool:
	return cost <= get_coins()

static func get_coins() -> int:
	return floori(_coins) if _coins > 0 else ceili(_coins)

static var bought_coins: int = 0
static var bought_value: int = 0
static var bought_x: int = 0
static var bought_mult: int = 0
