extends Control

signal game_start_requested
signal quit_requested
signal credits_requested
signal options_requested
signal controls_requested


func _on_start_game_pressed() -> void:
	game_start_requested.emit()
	#AudioManager.create_audio(SoundEffect.SoundEffectType.UI_CLICK_FORWARD)
	#AudioManager.create_audio(SoundEffect.SoundEffectType.UI_CLICK_FORWARD)


func _on_options_pressed() -> void:
	#AudioManager.create_audio(SoundEffect.SoundEffectType.UI_CLICK_FORWARD)
	options_requested.emit()


func _on_credits_pressed() -> void:
	#AudioManager.create_audio(SoundEffect.SoundEffectType.UI_CLICK_FORWARD)
	credits_requested.emit()


func _on_quit_pressed() -> void:
	#AudioManager.create_audio(SoundEffect.SoundEffectType.UI_CLICK_FORWARD)
	quit_requested.emit()


func _on_controls_pressed() -> void:
	#AudioManager.create_audio(SoundEffect.SoundEffectType.UI_CLICK_FORWARD)
	controls_requested.emit()
