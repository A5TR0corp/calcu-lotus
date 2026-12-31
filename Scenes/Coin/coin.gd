extends RigidBody3D
class_name Coin

@onready var side1_text: Label3D = $"Side 1"
@onready var side2_text: Label3D = $"Side 2"

@export var side_eq_1: String = "1":
	set(v):
		side_eq_1 = v
		if is_node_ready():
			await get_tree().physics_frame
			refresh_text(true)
@export var side_eq_written_1: String = "1"
@export var side_eq_2: String = "1":
	set(v):
		side_eq_2 = v
		if is_node_ready():
			await get_tree().physics_frame
			refresh_text(true)
@export var side_eq_written_2: String = "1"
#⅟ ¼ ⅓ ⅖ ⅙ ⅛ ⅞ ½ ⅔ ⅗ ⅚ ⅜ ⅑ ¾ ⅕ ⅘ ⅐ ⅝
#∙⨉πτ
#⁻ ⁰ ¹ ² ³ ⁴ ⁵ ⁶ ⁷ ⁸ ⁹ ∕ ₀ ₁ ₂ ₃ ₄ ₅ ₆ ₇ ₈ ₉ ÷

var side_1_angel: bool = true
var side_2_angel: bool = false

var is_flipped: bool = false
var shop: bool = false
var UI_node: Control
var shop_side: int
var requested_value: float = 0.0
var requested_mult: float = 0.0
var requested_exp: float = 0.0
var requested_x: bool = false
var added_value_1: float = 0.0
var multiplied_value_1: float = 0.0
var exponent_value_1: float = 0.0
var added_value_2: float = 0.0
var multiplied_value_2: float = 0.0
var exponent_value_2: float = 0.0
var enable_x: bool = false

var streak: Array
var streak_bonus: float = 1.1

const DIST: int = 50

func fit_mesh(v: Label3D, to_width: float):
	var bounds: AABB = v.get_aabb()
	var length: float = sqrt(bounds.size.x ** 2 + (bounds.size.y * 0.6) ** 2)
	v.scale.x = to_width / length
	v.scale.y = to_width / length

func _ready():
	refresh_text()

func _on_sleeping_state_changed() -> void:
	if sleeping and is_flipped: cash_out()

func refresh_text(regenerate: bool = false):
	if not is_node_ready():
		return
	if regenerate:
		side_eq_written_1 = RPNFormula.from_string(side_eq_1).to_pretty_string([added_value_1, multiplied_value_1, exponent_value_1])
		side_eq_written_2 = RPNFormula.from_string(side_eq_2).to_pretty_string([added_value_2, multiplied_value_2, exponent_value_2])
	side1_text.text = side_eq_written_1
	side2_text.text = side_eq_written_2
	fit_mesh.call_deferred(side1_text, 0.8)
	fit_mesh.call_deferred(side2_text, 0.8)

func _input(_event: InputEvent) -> void:
	get_mouse_world_pos()

func cash_out() -> void:
	is_flipped = false
	var y1 = side1_text.global_position.y
	var y2 = side2_text.global_position.y
	var side1 = y1 > y2
	
	var v: Big
	
	if side1:
		v = RPNFormula.from_string(side_eq_1).compute(global_position.x / 10, global_position.z / 6, [added_value_1, multiplied_value_1, exponent_value_1])
	else:
		v = RPNFormula.from_string(side_eq_2).compute(global_position.x / 10, global_position.z / 6, [added_value_2, multiplied_value_2, exponent_value_2])
	streak.append(side1)
	var streakMult: float = (streak_bonus ** (streak.count(streak[0]) - 1))
	if streak.size() > 0 and streak.count(streak[0]) == streak.size():
		v.multiplyEquals(streakMult)
	else: 
		streak = [side1]
		streakMult = (streak_bonus ** (streak.count(streak[0]) - 1))
	_make_streak_text(streakMult)
	if side1:
		Globals.add_money(v, side_1_angel)
		Globals.past_coin_values.append({0: v, 1: side_1_angel})
	else:
		Globals.add_money(v, side_2_angel)
		Globals.past_coin_values.append({0: v, 1: side_2_angel})
	Radio.coin_value_added.emit(Globals.past_coin_values)
	
	if v.isGreaterThanOrEqualTo(0): SFX.play_sound(SFX.ID.COIN_DROP)
	else: SFX.play_sound(SFX.ID.BAD)

func try_flip(bias: Vector3 = Vector3.ZERO) -> void:
	if shop:
		return
	
	var luck_power_fast: float = 1 - (0.95 ** Globals.luck)
	var luck_power_slow: float = 1 - (0.975 ** Globals.luck)
	var bias_x := bias.x
	if randf() < luck_power_fast:
		bias_x += luck_power_fast
		if randf() < luck_power_slow:
			bias_x += luck_power_fast
	var bias_y := bias.y
	var bias_z := bias.z
	if randf() < luck_power_fast:
		bias_z -= luck_power_fast
		if randf() < luck_power_slow:
			bias_z -= luck_power_fast
	if is_flipped == false:
		SFX.play_sound(SFX.ID.COIN_FLIP)
		var force: Vector3 = Vector3(randf_range(-1, 1) + bias_x, randf_range(6, 10) + bias_y, randf_range(-1, 1) + bias_z)
		var pos: Vector3 = Vector3(randf_range(-0.2, 0.2), 0, randf_range(-0.2, 0.2))
		linear_velocity = Vector3(0, 0.06, 0)
		apply_torque_impulse(Vector3(randf_range(-0.1, 0.1), randf_range(-1, 1), randf_range(-0.1, 0.1)))
		apply_impulse(force, pos)
		
		is_flipped = true

func _make_streak_text(streakMult: float):
	var label: Label3D = Label3D.new()
	var tween: Tween = create_tween()
	
	add_child(label)
	label.global_position = global_position + Vector3(0, 2, -0.5)
	label.top_level = true
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = roundi(64 * streakMult)
	label.modulate = lerp(Color.WHITE, Color.GOLD, (streakMult/5) - 0.2)
	label.text = "x" + String.num(streakMult, 2)
	
	tween.tween_property(
		label,
		"global_position",
		label.global_position + Vector3(0, randf_range(1, 2), 0),
		1.0
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	tween.tween_property(
		label,
		"font_size",
		1,
		0.5
	).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	
	await tween.finished
	
	tween.kill()
	label.queue_free()
	return

func handle_shop(side: int, passed_ui: Control, added: float, multiplied: float, add_x: bool, added_exponent: float):
	shop = true
	freeze = true
	
	UI_node = passed_ui
	shop_side = side
	requested_value = added
	requested_mult = multiplied
	requested_exp = added_exponent
	requested_x = add_x
	return

func _on_body_entered(_body: Node) -> void:
	SFX.play_hit_sound(linear_velocity)

func force_upgrade():
	if shop_side == 0: 
		added_value_1 += requested_value
		if enable_x: 
			multiplied_value_1 += requested_mult
			var to_even = fmod(exponent_value_1 + 1.0, 2.0)
			if to_even == 0 and requested_exp == 2:
				exponent_value_1 += 2
			elif requested_exp == 2:
				exponent_value_1 += to_even 
			elif requested_exp == 1:
				exponent_value_1 += to_even + 1
	else: 
		added_value_2 += requested_value
		if enable_x: 
			multiplied_value_2 += requested_mult
			var to_even = fmod(exponent_value_2 + 1.0, 2.0)
			if to_even == 0 and requested_exp == 2:
				exponent_value_2 += 2
			elif requested_exp == 2:
				exponent_value_2 += to_even 
			elif requested_exp == 1:
				exponent_value_2 += to_even + 1
	if requested_x: 
		enable_x = requested_x
		multiplied_value_1 = requested_mult
		multiplied_value_2 = requested_mult
	requested_value = 0.0
	requested_mult = 0.0
	requested_exp = 0.0
	refresh_text(true)
	return

func sell():
	var value_angel: Big
	var value_devil: Big
	if added_value_1 + multiplied_value_1 + exponent_value_1 == 0:
		value_angel = Big.new(0)
	else:
		value_angel = RPNFormula.from_string(side_eq_1).compute(1, 1, [added_value_1, multiplied_value_1, exponent_value_1])
	if added_value_2 + multiplied_value_2 + exponent_value_2 == 0:
		value_devil = Big.new(0)
	else:
		value_devil = RPNFormula.from_string(side_eq_2).compute(1, 1, [added_value_1, multiplied_value_1, exponent_value_1])
	Globals.add_money(value_angel, true)
	Globals.add_money(value_devil, false)
	Globals.past_coin_values.append({0: value_angel, 1: true})
	Radio.coin_value_added.emit(Globals.past_coin_values)
	Globals.past_coin_values.append({0: value_devil, 1: false})
	Radio.coin_value_added.emit(Globals.past_coin_values)
	SFX.play_sound(SFX.ID.COIN_DROP)
	UI_node.exit_shop()
	queue_free()
	

func get_mouse_world_pos() -> void:
	var mouse = get_viewport().get_mouse_position()
	var space = get_world_3d().direct_space_state
	var start = get_viewport().get_camera_3d().project_ray_origin(mouse)
	var end = get_viewport().get_camera_3d().project_position(mouse, DIST)
	var params: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.new()
	params.from = start
	params.to = end
	
	var result = space.intersect_ray(params)
	if result.is_empty() == false and result.collider == self:
		Radio.on_coin_inspected.emit(self)
		
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			if shop and requested_value == 0 and requested_mult == 0 and not requested_x and requested_exp == 0:
				sell()
			if shop and (requested_value != 0 or requested_mult != 0 or requested_x or requested_exp != 0):
				if shop_side == 0: 
					added_value_1 += requested_value
					if enable_x: multiplied_value_1 += requested_mult
					var to_even = fmod(exponent_value_1 + 1.0, 2.0)
					if to_even == 0 and requested_exp == 2:
						exponent_value_1 += 2
					elif requested_exp == 2:
						exponent_value_1 += to_even 
					elif requested_exp == 1:
						exponent_value_1 += to_even + 1
				else: 
					added_value_2 += requested_value
					if enable_x: multiplied_value_2 += requested_mult
					var to_even = fmod(exponent_value_2 + 1.0, 2.0)
					if to_even == 0 and requested_exp == 2:
						exponent_value_2 += 2
					elif requested_exp == 2:
						exponent_value_2 += to_even 
					elif requested_exp == 1:
						exponent_value_2 += to_even + 1
				if requested_x: 
					enable_x = requested_x
					multiplied_value_1 = requested_mult
					multiplied_value_2 = requested_mult
				requested_value = 0.0
				requested_mult = 0.0
				requested_exp = 0.0
				refresh_text(true)
				UI_node.exit_shop()
			else:
				try_flip()
