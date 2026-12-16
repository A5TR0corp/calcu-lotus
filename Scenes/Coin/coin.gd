extends RigidBody3D

@onready var side1: MeshInstance3D = $"Side 1"
@onready var side2: MeshInstance3D = $"Side 2"
@onready var cylinder: CylinderMesh = $Cyl.mesh

const COIN_DROP = preload("uid://b7nmohs2m4b01")
const COIN_FLIP = preload("uid://ch1mlqlvky1ym")
const BAD = preload("uid://dwcaqkan8q813")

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

var stopped: bool = true
var clicked: bool = false
var shop: bool = false
var UI: Control
var shop_side: int
var requested_value: int = 0
var added_value_1: int = 0
var added_value_2: int = 0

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
		side_eq_written_1 = RPNFormula.from_string(side_eq_1).to_pretty_string([null, null, added_value_1])
		side_eq_written_2 = RPNFormula.from_string(side_eq_2).to_pretty_string([null, null, added_value_2])
	(side1.mesh as TextMesh).text = side_eq_written_1
	(side1.mesh as TextMesh).request_update()
	(side2.mesh as TextMesh).text = side_eq_written_2
	(side2.mesh as TextMesh).request_update()
	fit_mesh.call_deferred(side1, cylinder.top_radius * sqrt(2))
	fit_mesh.call_deferred(side2, cylinder.bottom_radius * sqrt(2))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	stopped = angular_velocity.length() <= 0.05 and linear_velocity.length() <= 0.05
	if stopped and clicked: get_side()
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		mouse = get_viewport().get_mouse_position()
		get_mouse_world_pos()

func get_side():
	clicked = false
	var y1 = side1.global_position.y
	var y2 = side2.global_position.y
	
	var v: float
	
	if y1 > y2:
		v = RPNFormula.from_string(side_eq_1).compute([global_position.x / 5, global_position.z / 5, added_value_1])
	else:
		v = RPNFormula.from_string(side_eq_2).compute([global_position.x / 5, global_position.z / 5, added_value_2])
	streak.append(v)
	var streakMult: float = (streak_bonus ** (streak.count(streak[0]) - 1))
	if streak.size() > 0 and streak.count(streak[0]) == streak.size():
		v *= streakMult
	else: 
		streak = [v]
		streakMult = (streak_bonus ** (streak.count(streak[0]) - 1))
	_streak_text(streakMult)
	Globals.add_money(v)
	
	if v >= 0: SFX.play_sound(SFX.ID.COIN_DROP)
	else: SFX.play_sound(SFX.ID.BAD)

func flip():
	if shop:
		return
	
	if stopped:
		SFX.play_sound(SFX.ID.COIN_FLIP)
		var force: Vector3 = Vector3(randf_range(-1, 1), randf_range(6, 10), randf_range(-1, 1))
		var pos: Vector3 = Vector3(randf_range(-0.2, 0.2), 0, randf_range(-0.2, 0.2))
		linear_velocity = Vector3(0, 0.06, 0)
		apply_torque_impulse(Vector3(randf_range(-0.1, 0.1), randf_range(-1, 1), randf_range(-0.1, 0.1)))
		apply_impulse(force, pos)
		
		clicked = true

func _streak_text(streakMult: float):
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
	
	label.free()
	return

func handle_shop(side: int, passed_ui: Control, value: int):
	shop = true
	freeze = true
	
	UI = passed_ui
	shop_side = side
	requested_value = value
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
	if result.is_empty() == false and result.collider == self and shop and requested_value != 0:
		if shop_side == 0: added_value_1 += requested_value
		else: added_value_2 += requested_value
		requested_value = 0
		refresh_text(true)
		UI.exit_shop()
	elif result.is_empty() == false and result.collider == self:
		flip()
