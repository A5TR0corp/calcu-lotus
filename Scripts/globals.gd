@tool
extends Node

var _angel_coins: Big = Big.new(50000)
var _angel_coins_decimals: float = 0.0
var _devil_coins: Big = Big.new(50000)
var _devil_coins_decimals: float = 0.0

var luck: int = 0
var unlock_roomba: bool = false:
	set(value):
		unlock_roomba = value
		Radio.unlocks.emit()
var roomba_ricochet: bool = false:
	set(value):
		roomba_ricochet = value
		Radio.unlocks.emit()
var roomba_ricochet_bounces: int = 3:
	set(value):
		roomba_ricochet_bounces = value
		Radio.unlocks.emit()
var roomba_speed_multiplier: float = 1.0

var bought_coins: int = 0
var bought_roombas: int = 0
var bought_value: int = 0
var bought_x: int = 0
var bought_mult: int = 0
var bought_even_exponents: int = 0
var bought_odd_exponents: int = 0

var bought_sine: int = 0
var bought_cosine: int = 0

var past_coin_values: Array = []

func progress_to_next_coin(angel: bool) -> float:
	if angel:
		return _angel_coins_decimals
	else:
		return _devil_coins_decimals

func try_buy(cost: Big, angel: bool) -> bool:
	if can_afford(cost, angel):
		if angel:
			_angel_coins = Big.subtract(_angel_coins, cost)
		else:
			_devil_coins = Big.subtract(_devil_coins, cost)
		Radio.money_changed.emit()
		return true
	return false

func add_money(moolah: Big, angel: bool):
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

func can_afford(cost: Big, angel: bool) -> bool:
	return _angel_coins.isGreaterThanOrEqualTo(cost) if angel else _devil_coins.isGreaterThanOrEqualTo(cost)
