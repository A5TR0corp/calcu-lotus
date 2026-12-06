extends RigidBody3D

@onready var side1: MeshInstance3D = $"Side 1"
@onready var side2: MeshInstance3D = $"Side 2"
@onready var audio_player: AudioStreamPlayer3D = $AudioPlayer

const COIN_DROP = preload("uid://b7nmohs2m4b01")
const COIN_FLIP = preload("uid://ch1mlqlvky1ym")
const COIN_HIT = preload("uid://ck4bh2kefhe3i")


@export var SideOneEq: String = "1"
@export var SideTwoEq: String = "2"

var stopped = true
var clicked = false
var sideOneValue: int = 1
var sideTwoValue: int = 2

func _ready() -> void:
	solve_equations()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	stopped = angular_velocity.length() <= 0.05 && linear_velocity.length() <= 0.05
	if stopped && clicked: get_side()

func solve_equations():
	var x: float = global_position.x/5
	var constant1: float = 1
	var power1: float = 0
	var constant2: float = 1
	var power2: float = 0
	
	side1.mesh.text = SideOneEq
	side2.mesh.text = SideTwoEq
	
	if SideOneEq.contains("x"): constant1 = SideOneEq.get_slice("x", 0).to_int()
	else: constant1 = SideOneEq.to_int()
	if SideOneEq.contains("^"): power1 = SideOneEq.get_slice("^", 1).to_int()
	var value1: float = constant1*(x**power1)
	if value1 >= 0: sideOneValue = ceil(value1)
	if value1 < 0: sideOneValue = floor(value1)
	
	if SideTwoEq.contains("x"): constant2 = SideTwoEq.get_slice("x", 0).to_int()
	else: constant2 = SideTwoEq.to_int()
	if SideTwoEq.contains("^"): power2 = SideTwoEq.get_slice("^", 1).to_int()
	var value2: float = constant2*(x**power2)
	if value2 >= 0: sideTwoValue = ceil(value2)
	if value2 < 0: sideTwoValue = floor(value2)

func get_side():
	audio_player.stream = COIN_DROP
	audio_player.play()
	
	clicked = false
	var y1 = side1.global_position.y
	var y2 = side2.global_position.y
	
	solve_equations()
	
	if y1 > y2: Globals.coins += sideOneValue
	else: Globals.coins += sideTwoValue

func flip():
	if stopped:
		audio_player.stream = COIN_FLIP
		audio_player.play()
		var force: Vector3 = Vector3(randf_range(-1, 1), 5, randf_range(-1, 1))
		var pos: Vector3 = Vector3(randf_range(-0.2, 0.2), 0, randf_range(-0.2, 0.2))
		linear_velocity = Vector3(0, 0.06, 0)
		apply_impulse(force, pos)
		
		clicked = true
