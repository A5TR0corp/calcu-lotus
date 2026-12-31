extends CanvasLayer

@export var main_settings: VBoxContainer
@export var volume_settings: VBoxContainer
@export var UI_node: UI

func _ready() -> void:
	hide()
	get_tree().paused = false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("escape"):
		if visible and main_settings.visible:
			get_tree().paused = false
			hide()
		elif visible and volume_settings.visible:
			volume_settings.hide()
			main_settings.show()
		else:
			get_tree().paused = true
			show()

func _on_close_button_pressed() -> void:
	get_tree().paused = false
	hide()

func _on_volume_settings_pressed() -> void:
	main_settings.hide()
	volume_settings.show()

func _on_back_button_pressed() -> void:
	volume_settings.hide()
	main_settings.show()

func _on_quit_game_pressed() -> void:
	Radio.save.emit()
	Saver.coin_save_data = UI_node.get_coin_save_data()
	await Saver.save_data()
	get_tree().quit()

func _on_master_volume_slider_value_changed(value: float) -> void:
	Saver.MASTER_VOLUME = value
	AudioServer.set_bus_volume_linear(0, Saver.MASTER_VOLUME)

func _on_music_volume_slider_value_changed(value: float) -> void:
	Saver.MUSIC_VOLUME = value
	AudioServer.set_bus_volume_linear(1, Saver.MUSIC_VOLUME)

func _on_sfx_volume_slider_value_changed(value: float) -> void:
	Saver.SFX_VOLUME = value
	AudioServer.set_bus_volume_linear(2, Saver.SFX_VOLUME)

func _on_reset_save_pressed() -> void:
	Saver.reset_save()
	Radio.load.emit()
	get_tree().reload_current_scene()
