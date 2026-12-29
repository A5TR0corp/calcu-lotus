class_name Globals

static var _angel_coins: Big = Big.new(0)
static var _angel_coins_decimals: float = 0.0
static var _devil_coins: Big = Big.new(0)
static var _devil_coins_decimals: float = 0.0

static var luck: int = 0
static var unlock_roomba: bool = false
static var roomba_ricochet: bool = false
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
		return _angel_coins_decimals
	else:
		return _devil_coins_decimals

static func try_buy(cost: Big, angel: bool) -> bool:
	if can_afford(cost, angel):
		if angel:
			_angel_coins = Big.subtract(_angel_coins, cost)
		else:
			_devil_coins = Big.subtract(_devil_coins, cost)
		Radio.money_changed.emit()
		return true
	return false

static func add_money(moolah: Big, angel: bool):
	var int_money: Big = Big.roundDown(moolah) if moolah.isGreaterThanOrEqualTo(0.0) else Big.roundDown(moolah.plus(0.99))
	var float_money: Big = moolah.minus(int_money)
	if angel:
		_angel_coins.plusEquals(int_money)
		_angel_coins_decimals += float_money.toFloat()
		if _angel_coins_decimals >= 1:
			var temp_int: int = floori(_angel_coins_decimals) if _angel_coins_decimals > 0 else ceili(_angel_coins_decimals)
			_angel_coins.plusEquals(temp_int)
			_angel_coins_decimals = _angel_coins_decimals - temp_int
		if _angel_coins.isLessThan(0):
			_angel_coins.plusEquals(_angel_coins.negate())
		if _angel_coins_decimals < 0: 
			_angel_coins_decimals = 0
	else:
		_devil_coins.plusEquals(int_money)
		_devil_coins_decimals += float_money.toFloat()
		if _devil_coins_decimals >= 1:
			var temp_int: int = floori(_devil_coins_decimals) if _devil_coins_decimals > 0 else ceili(_devil_coins_decimals)
			_devil_coins.plusEquals(temp_int)
			_devil_coins_decimals = _devil_coins_decimals - temp_int
		if _devil_coins.isLessThan(0): 
			_devil_coins.plusEquals(_devil_coins.negate())
		if _devil_coins_decimals < 0: 
			_devil_coins_decimals = 0
	Radio.money_changed.emit()

static func can_afford(cost: Big, angel: bool) -> bool:
	return _angel_coins.isGreaterThanOrEqualTo(cost) if angel else _devil_coins.isGreaterThanOrEqualTo(cost)
