extends RigidBody3D

@onready var side1: MeshInstance3D = $"Side 1"
@onready var side2: MeshInstance3D = $"Side 2"
@onready var cylinder: CylinderMesh = $Cyl.mesh
@onready var audio_player: AudioStreamPlayer3D = $AudioPlayer

const COIN_DROP = preload("uid://b7nmohs2m4b01")
const COIN_FLIP = preload("uid://ch1mlqlvky1ym")
const COIN_HIT = preload("uid://ck4bh2kefhe3i")


@export var side_eq_1: String = "1"
@export var side_eq_written_1: String = "1"
@export var side_eq_2: String = "1"
@export var side_eq_written_2: String = "1"
#⅟ ¼ ⅓ ⅖ ⅙ ⅛ ⅞ ½ ⅔ ⅗ ⅚ ⅜ ⅑ ¾ ⅕ ⅘ ⅐ ⅝
#∙⨉πτ
#⁻ ⁰ ¹ ² ³ ⁴ ⁵ ⁶ ⁷ ⁸ ⁹ ∕ ₀ ₁ ₂ ₃ ₄ ₅ ₆ ₇ ₈ ₉ ÷

var stopped: bool = true
var clicked: bool = false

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
	stopped = angular_velocity.length() <= 0.05 && linear_velocity.length() <= 0.05
	if stopped && clicked: get_side()

func get_side():
	audio_player.stream = COIN_DROP
	audio_player.play()
	
	clicked = false
	var y1 = side1.global_position.y
	var y2 = side2.global_position.y
	
	var v: float
	
	if y1 > y2:
		v = RPNFormula.from_string(side_eq_1).compute([global_position.x / 5, global_position.z / 5])
	else:
		v = RPNFormula.from_string(side_eq_2).compute([global_position.x / 5, global_position.z / 5])
	Globals.add_money(v)

func flip():
	if stopped:
		audio_player.stream = COIN_FLIP
		audio_player.play()
		var force: Vector3 = Vector3(randf_range(-1, 1), 5, randf_range(-1, 1))
		var pos: Vector3 = Vector3(randf_range(-0.2, 0.2), 0, randf_range(-0.2, 0.2))
		linear_velocity = Vector3(0, 0.06, 0)
		apply_impulse(force, pos)
		
		clicked = true
