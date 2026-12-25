extends Node3D

@onready var coins_root: Node3D = $Coins
@onready var coins_display: MultiMeshInstance3D = $CoinDisplay
@onready var coins_mesh: MultiMesh = coins_display.multimesh

func _physics_process(_delta):
	coins_mesh.instance_count = coins_root.get_child_count()
	for i: int in range(coins_root.get_child_count()):
		var c: Coin = coins_root.get_child(i)
		coins_mesh.set_instance_transform(i, c.transform)
