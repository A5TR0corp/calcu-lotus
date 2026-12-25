extends RigidBody3D
class_name Coin

@onready var side1_text: MeshInstance3D = $"Speen/Side 1"
@onready var side2_text: MeshInstance3D = $"Speen/Side 2"
@onready var spinner: Node3D = $Speen
@onready var spinner_bottom: Node3D = $Speen/Bottom
@onready var cylinder: CylinderMesh = $Cyl.mesh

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

var stopped: bool = false
var is_flipped_by_mouse: bool = false
var shop: bool = false
var UI: Control
var shop_side: int
var requested_value: float = 0.0
var requested_mult: float = 0.0
var requested_x: bool = false
var added_value_1: float = 0.0
var multiplied_value_1: float = 0.0
var added_value_2: float = 0.0
var multiplied_value_2: float = 0.0
var enable_x: bool = false

var streak: Array
var streak_bonus: float = 1.1

var mouse: Vector2 = Vector2()
const DIST: int = 1000

func fit_mesh(v: MeshInstance3D, to_width: float):
	var bounds: AABB = v.get_aabb()
	v.scale.x = to_width / bounds.get_longest_axis_size()
	v.scale.y = to_width / bounds.get_longest_axis_size()

func _ready():
	refresh_text()

func refresh_text(regenerate: bool = false):
	if not is_node_ready():
		return
	if regenerate:
		side_eq_written_1 = RPNFormula.from_string(side_eq_1).to_pretty_string([added_value_1, multiplied_value_1])
		side_eq_written_2 = RPNFormula.from_string(side_eq_2).to_pretty_string([added_value_2, multiplied_value_2])
		#print(multiplied_value_1)
		#print(RPNFormula.from_string(side_eq_1).to_string())
		#print(side_eq_1)
		#print(side_eq_written_1)
	(side1_text.mesh as TextMesh).text = side_eq_written_1
	(side1_text.mesh as TextMesh).request_update()
	(side2_text.mesh as TextMesh).text = side_eq_written_2
	(side2_text.mesh as TextMesh).request_update()
	fit_mesh.call_deferred(side1_text, cylinder.top_radius * sqrt(2))
	fit_mesh.call_deferred(side2_text, cylinder.bottom_radius * sqrt(2))

var _spin_lerp: float = 0
var _lerp_start: float = 0
var _lerp_target: float = 0

func _process(delta: float):
	if stopped or shop:
		if shop:
			_lerp_start = spinner.rotation.y
			_lerp_target = 0
		elif _spin_lerp == 0:
			var dif: Vector3 = spinner_bottom.global_position - spinner.global_position
			var dir: Vector2 = Vector2(dif.x, dif.z).normalized()
			if dir == Vector2.ZERO:
				dir = Vector2.RIGHT
			_lerp_start = spinner.rotation.y
			var side1up: bool = side1_text.global_position.y > side2_text.global_position.y
			var s: int = -1 if side1up else 1
			_lerp_target = spinner.rotation.y - s * (atan2(dir.y, dir.x) - PI * 0.5)
		var d: float = clampf(_spin_lerp / 0.25, 0, 1)
		d = (d - 1) ** 3 + 1
		spinner.rotation.y = lerp_angle(_lerp_start, _lerp_target, d)
		_spin_lerp += delta
	else:
		_spin_lerp = 0

func _physics_process(_delta: float) -> void:
	stopped = angular_velocity.length() <= 0.05 and linear_velocity.length() <= 0.05
	if stopped and is_flipped_by_mouse: cash_out()
	mouse = get_viewport().get_mouse_position()
	get_mouse_world_pos()

func cash_out():
	is_flipped_by_mouse = false
	var y1 = side1_text.global_position.y
	var y2 = side2_text.global_position.y
	var side1 = y1 > y2
	
	var v: float
	
	if side1:
		v = RPNFormula.from_string(side_eq_1).compute(global_position.x / 10, global_position.z / 6, [added_value_1, multiplied_value_1])
	else:
		v = RPNFormula.from_string(side_eq_2).compute(global_position.x / 10, global_position.z / 6, [added_value_2, multiplied_value_2])
	streak.append(side1)
	var streakMult: float = (streak_bonus ** (streak.count(streak[0]) - 1))
	if streak.size() > 0 and streak.count(streak[0]) == streak.size():
		v *= streakMult
	else: 
		streak = [side1]
		streakMult = (streak_bonus ** (streak.count(streak[0]) - 1))
	_make_streak_text(streakMult)
	if side1:
		Globals.add_money(v, side_1_angel)
	else:
		Globals.add_money(v, side_2_angel)
	
	if v >= 0: SFX.play_sound(SFX.ID.COIN_DROP)
	else: SFX.play_sound(SFX.ID.BAD)

func try_flip(bias: Vector3):
	if shop:
		return
	
	var bias_x = bias.x + Globals.luck / 100.0
	var bias_y = bias.y + Globals.luck / 100.0
	var bias_z = bias.z
	
	if stopped:
		SFX.play_sound(SFX.ID.COIN_FLIP)
		var force: Vector3 = Vector3(randf_range(-1, 1) + bias_x, randf_range(6, 10) + bias_y, randf_range(-1, 1) + bias_z)
		var pos: Vector3 = Vector3(randf_range(-0.2, 0.2), 0, randf_range(-0.2, 0.2))
		linear_velocity = Vector3(0, 0.06, 0)
		apply_torque_impulse(Vector3(randf_range(-0.1, 0.1), randf_range(-1, 1), randf_range(-0.1, 0.1)))
		apply_impulse(force, pos)
		
		is_flipped_by_mouse = true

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

func handle_shop(side: int, passed_ui: Control, added: float, multiplied: float, add_x: bool):
	shop = true
	freeze = true
	
	UI = passed_ui
	shop_side = side
	requested_value = added
	requested_mult = multiplied
	requested_x = add_x
	return

func _on_body_entered(_body: Node) -> void:
	SFX.play_hit_sound(linear_velocity)

func get_mouse_world_pos():
	var space = get_world_3d().direct_space_state
	var start = get_viewport().get_camera_3d().project_ray_origin(mouse)
	var end = get_viewport().get_camera_3d().project_position(mouse, DIST)
	var params: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.new()
	params.from = start
	params.to = end
	
	var result = space.intersect_ray(params)
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		if result.is_empty() == false and result.collider == self and shop and (requested_value != 0 or requested_mult != 0 or requested_x):
			if shop_side == 0: 
				added_value_1 += requested_value
				if enable_x: multiplied_value_1 += requested_mult
				if requested_x: enable_x = requested_x
			else: 
				added_value_2 += requested_value
				if enable_x: multiplied_value_2 += requested_mult
			if requested_x: 
				enable_x = requested_x
				multiplied_value_1 = requested_mult
				multiplied_value_2 = requested_mult
			requested_value = 0.0
			requested_mult = 0.0
			refresh_text(true)
			UI.exit_shop()
		elif result.is_empty() == false and result.collider == self:
			try_flip(Vector3.ZERO)
	
	if result.is_empty() == false and result.collider == self:
		Radio.on_coin_inspected.emit(self)
