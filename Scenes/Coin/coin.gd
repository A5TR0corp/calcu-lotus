extends RigidBody3D

@onready var side1: MeshInstance3D = $"Side 1"
@onready var side2: MeshInstance3D = $"Side 2"
@onready var cylinder: CylinderMesh = $Cyl.mesh
@onready var audio_players: Node3D = get_node("/root/Table/AudioPlayers")

const COIN_DROP = preload("uid://b7nmohs2m4b01")
const COIN_FLIP = preload("uid://ch1mlqlvky1ym")
const BAD = preload("uid://dwcaqkan8q813")

@export var side_eq_1: String = "1"
@export var side_eq_written_1: String = "1"
@export var side_eq_2: String = "1"
@export var side_eq_written_2: String = "1"
#⅟ ¼ ⅓ ⅖ ⅙ ⅛ ⅞ ½ ⅔ ⅗ ⅚ ⅜ ⅑ ¾ ⅕ ⅘ ⅐ ⅝
#∙⨉πτ
#⁻ ⁰ ¹ ² ³ ⁴ ⁵ ⁶ ⁷ ⁸ ⁹ ∕ ₀ ₁ ₂ ₃ ₄ ₅ ₆ ₇ ₈ ₉ ÷

var stopped: bool = true
var clicked: bool = false
var shop: bool = false
var shop_side: int
var shop_value: int

func fit_mesh(v: MeshInstance3D, to_width: float):
	var bounds: AABB = v.get_aabb()
	v.scale.x *= to_width / bounds.get_longest_axis_size()
	v.scale.y *= to_width / bounds.get_longest_axis_size()

func _ready():
	(side1.mesh as TextMesh).text = side_eq_written_1
	fit_mesh(side1, cylinder.top_radius * sqrt(2))
	(side2.mesh as TextMesh).text = side_eq_written_2
	fit_mesh(side2, cylinder.bottom_radius * sqrt(2))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	stopped = angular_velocity.length() <= 0.05 and linear_velocity.length() <= 0.05
	if stopped and clicked: get_side()

func get_side():	
	clicked = false
	var y1 = side1.global_position.y
	var y2 = side2.global_position.y
	
	var v: float
	
	if y1 > y2:
		v = RPNFormula.from_string(side_eq_1).compute([global_position.x / 5, global_position.z / 5])
	else:
		v = RPNFormula.from_string(side_eq_2).compute([global_position.x / 5, global_position.z / 5])
	Globals.add_money(v)
	
	if v >= 0: audio_players.get_node("CoinDrop").play()
	else: audio_players.get_node("Bad").play()

func flip():
	if shop:
		return
	
	if stopped:
		audio_players.get_node("CoinFlip").play()
		var force: Vector3 = Vector3(randf_range(-1, 1), 5, randf_range(-1, 1))
		var pos: Vector3 = Vector3(randf_range(-0.2, 0.2), 0, randf_range(-0.2, 0.2))
		linear_velocity = Vector3(0, 0.06, 0)
		apply_impulse(force, pos)
		
		clicked = true

func handle_shop(state: bool, side: int, value: int):
	shop = state
	freeze = state
	
	shop_side = side
	shop_value = value

func _on_body_entered(_body: Node) -> void:
	var hit_player: AudioStreamPlayer = audio_players.get_node("Hit")
	var fall_off: float = 1 / (1 + linear_velocity.length() * 0.1)
	hit_player.pitch_scale = randf_range(0.0, 0.05) + fall_off
	hit_player.volume_linear = 1 - fall_off + db_to_linear(-15)
	hit_player.play()


func _on_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		if (event as InputEventMouseButton).button_index == MouseButton.MOUSE_BUTTON_LEFT:
			pass
