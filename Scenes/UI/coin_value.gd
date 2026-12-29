extends PanelContainer

@onready var sign_texture: TextureRect = $HBoxContainer/SignImage
@onready var coin_image: TextureRect = $HBoxContainer/CoinImage
@onready var coin_text: Label = $HBoxContainer/CoinValue

const NEGATIVE = preload("uid://bebwajj5r0wy6")
const POSITIVE = preload("uid://dvfkrva2ms7p0")
const BACK_SIDE = preload("uid://dfhl51awqkd7g")
const FRONT_SIDE = preload("uid://cerxvpmbwjm1r")

var tween_1: Tween
var tween_2: Tween

func handle_showing_value(info: Dictionary):
	if tween_1: 
		tween_1.stop()
	if tween_2:
		tween_2.stop()
	hide()
	
	var num: Big = info.get(0)
	var int_money: Big = Big.roundDown(num) if num.isGreaterThanOrEqualTo(0.0) else Big.roundDown(num.plus(0.99))
	var float_money: Big = num.minus(int_money)
	
	var tween: Tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween_1 = tween
	
	if num.isGreaterThan(0): sign_texture.texture = POSITIVE
	else: sign_texture.texture = NEGATIVE
	
	if info.get(1) == true: coin_image.texture = FRONT_SIDE
	else: coin_image.texture = BACK_SIDE
	
	modulate = Color(1, 1, 1, 0)
	custom_maximum_size = Vector2(-1, -1)
	coin_text.text = int_money.toAmericanName(true) if int_money.isGreaterThanOrEqualTo(1000) else int_money.toAmericanName(true) + "." + String.num(float_money.toFloat(), 3).split(".")[1]
	move_to_front()
	show()
	
	tween.tween_property(self, "modulate", Color(1, 1, 1, 1), 0.3)
	tween.tween_callback(tween.kill)
	get_tree().create_timer(2.0).timeout.connect(_handle_fading_out)

func _handle_fading_out():
	#var tween: Tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	#tween_2 = tween
	#custom_maximum_size.y = size.y
	#
	#tween.tween_property(self, "modulate", Color(1, 1, 1, 0), 0.3)
	#tween.parallel().tween_property(self, "custom_maximum_size", Vector2(-1, 0), 0.3)
	#tween.tween_callback(hide)
	#tween.parallel().tween_callback(tween.kill)
	hide()
