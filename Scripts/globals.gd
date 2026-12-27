class_name Globals

static var _angel_coins: float = 500000
static var _devil_coins: float = 500000

static var luck: int = 0
static var roomba_speed_multiplier: float = 1.0

static var bought_coins: int = 0
static var bought_roombas: int = 0
static var bought_value: int = 0
static var bought_x: int = 0
static var bought_mult: int = 0
static var bought_even_exponents: int = 0
static var bought_odd_exponents: int = 0

static var bought_sine: int = 0
static var bought_cosine: int = 0

static var past_coin_values: Array = []

static func progress_to_next_coin(angel: bool) -> float:
	if angel:
		return _angel_coins - get_coins(true)
	else:
		return _devil_coins - get_coins(false)

static func try_buy(cost: int, angel: bool) -> bool:
	if can_afford(cost, angel):
		if angel:
			_angel_coins -= cost
		else:
			_devil_coins -= cost
		Radio.money_changed.emit()
		return true
	return false

static func add_money(moolah: float, angel: bool):
	if angel:
		_angel_coins += moolah
	else:
		_devil_coins += moolah
	Radio.money_changed.emit()

static func can_afford(cost: int, angel: bool) -> bool:
	return cost <= get_coins(angel)

static func get_coins(angel: bool) -> int:
	if angel:
		return floori(_angel_coins) if _angel_coins > 0 else ceili(_angel_coins)
	else:
		return floori(_devil_coins) if _devil_coins > 0 else ceili(_devil_coins)
