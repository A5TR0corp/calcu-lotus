extends Resource
class_name Saver

const SAVE_GAME_PATH = "user://save_data.json"

static var coin_save_data: Array
static var pusher_save_data: Dictionary
static var tech_tree_save_data: Dictionary

static var MASTER_VOLUME: float = 1.0
static var MUSIC_VOLUME: float = 1.0
static var SFX_VOLUME: float = 1.0

static func reset_save():
	DirAccess.remove_absolute(SAVE_GAME_PATH)
	
	Globals._angel_coins.mantissa = 0
	Globals._angel_coins.exponent = 0
	Globals._angel_coins_decimals = 0
	Globals._devil_coins.mantissa = 0
	Globals._devil_coins.exponent = 0
	Globals._devil_coins_decimals = 0
	
	Globals.luck = 0
	Globals.unlock_roomba = false
	Globals.roomba_ricochet = false
	Globals.roomba_ricochet_bounces = 3
	Globals.roomba_speed_multiplier = 1
	
	Globals.bought_coins = 0
	Globals.bought_roombas = 0
	Globals.bought_value = 0
	Globals.bought_x = 0
	Globals.bought_mult = 0
	Globals.bought_even_exponents = 0
	Globals.bought_odd_exponents = 0
	
	Globals.bought_sine = 0
	Globals.bought_cosine = 0
	
	coin_save_data = []
	pusher_save_data = {}
	tech_tree_save_data = {}
	
	MASTER_VOLUME = 1
	MUSIC_VOLUME = 1
	SFX_VOLUME = 1

static func save_data():
	var file = FileAccess.open(SAVE_GAME_PATH, FileAccess.WRITE)
	
	var saved_data = {}
	
	saved_data["angel_coins_mantissa"] = Globals._angel_coins.mantissa
	saved_data["angel_coins_exponent"] = Globals._angel_coins.exponent
	saved_data["angel_coins_decimals"] = Globals._angel_coins_decimals
	saved_data["devil_coins_mantissa"] = Globals._devil_coins.mantissa
	saved_data["devil_coins_exponent"] = Globals._devil_coins.exponent
	saved_data["devil_coins_decimals"] = Globals._devil_coins_decimals
	
	saved_data["luck"] = Globals.luck
	saved_data["unlock_roomba"] = Globals.unlock_roomba
	saved_data["roomba_ricochet"] = Globals.roomba_ricochet
	saved_data["roomba_ricochet_bounces"] = Globals.roomba_ricochet_bounces
	saved_data["roomba_speed_multiplier"] = Globals.roomba_speed_multiplier
	
	saved_data["bought_coins"] = Globals.bought_coins
	saved_data["bought_roombas"] = Globals.bought_roombas
	saved_data["bought_value"] = Globals.bought_value
	saved_data["bought_x"] = Globals.bought_x
	saved_data["bought_mult"] = Globals.bought_mult
	saved_data["bought_even_exponents"] = Globals.bought_even_exponents
	
	saved_data["bought_odd_exponents"] = Globals.bought_odd_exponents
	saved_data["bought_sine"] = Globals.bought_sine
	saved_data["bought_cosine"] = Globals.bought_cosine
	
	saved_data["coin_save_data"] = coin_save_data
	saved_data["pusher_save_data"] = pusher_save_data
	saved_data["tech_tree_save_data"] = tech_tree_save_data
	
	saved_data["master_volume"] = MASTER_VOLUME
	saved_data["music_volume"] = MUSIC_VOLUME
	saved_data["sfx_volume"] = SFX_VOLUME
	
	var json = JSON.stringify(saved_data)
	
	file.store_string(json)
	file.close()
	
	return

static func load_data():
	if not FileAccess.file_exists(SAVE_GAME_PATH):
		return
	
	var file = FileAccess.open(SAVE_GAME_PATH, FileAccess.READ)
	
	var json = file.get_as_text()
	
	var saved_data = JSON.parse_string(json)
	
	Globals._angel_coins.mantissa = saved_data["angel_coins_mantissa"]
	Globals._angel_coins.exponent = saved_data["angel_coins_exponent"]
	Globals._angel_coins_decimals = saved_data["angel_coins_decimals"]
	Globals._devil_coins.mantissa = saved_data["devil_coins_mantissa"]
	Globals._devil_coins.exponent = saved_data["devil_coins_exponent"]
	Globals._devil_coins_decimals = saved_data["devil_coins_decimals"]
	
	Globals.luck = saved_data["luck"]
	Globals.unlock_roomba = saved_data["unlock_roomba"]
	Globals.roomba_ricochet = saved_data["roomba_ricochet"]
	Globals.roomba_ricochet_bounces = saved_data["roomba_ricochet_bounces"]
	Globals.roomba_speed_multiplier = saved_data["roomba_speed_multiplier"]
	
	Globals.bought_coins = saved_data["bought_coins"]
	Globals.bought_roombas = saved_data["bought_roombas"]
	Globals.bought_value = saved_data["bought_value"]
	Globals.bought_x = saved_data["bought_x"]
	Globals.bought_mult = saved_data["bought_mult"]
	Globals.bought_even_exponents = saved_data["bought_even_exponents"]
	Globals.bought_odd_exponents = saved_data["bought_odd_exponents"]
	
	Globals.bought_sine = saved_data["bought_sine"]
	Globals.bought_cosine = saved_data["bought_cosine"]
	
	coin_save_data = saved_data["coin_save_data"]
	pusher_save_data = saved_data["pusher_save_data"]
	tech_tree_save_data = saved_data["tech_tree_save_data"]
	
	MASTER_VOLUME = saved_data["master_volume"]
	MUSIC_VOLUME = saved_data["music_volume"]
	SFX_VOLUME = saved_data["sfx_volume"]
	
	file.close()
	
	return
