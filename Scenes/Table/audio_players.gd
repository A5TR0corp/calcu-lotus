extends Node
class_name SFX

@onready var hit_player: AudioStreamPlayer = $Hit

enum ID {
	BAD,
	COIN_DROP,
	COIN_FLIP,
	HIT
}

static var _instance: SFX
func _ready():
	_instance = self

func _play_sound(id: ID) -> void:
	match id:
		ID.BAD:
			$Bad.play()
		ID.COIN_DROP:
			$CoinDrop.play()
		ID.COIN_FLIP:
			$CoinFlip.play()
		ID.HIT:
			$Hit.play()

static func play_hit_sound(vel: Vector3) -> void:
	_instance._play_hit_sound(vel)

func _play_hit_sound(vel: Vector3) -> void:
	var fall_off: float = 1 / (1 + vel.length() * 0.1)
	hit_player.pitch_scale = randf_range(0.0, 0.05) + fall_off
	hit_player.volume_linear = 1 - fall_off + db_to_linear(-15)
	hit_player.play()

static func play_sound(id: ID) -> void:
	if not is_instance_valid(_instance):
		return
	_instance._play_sound(id)
