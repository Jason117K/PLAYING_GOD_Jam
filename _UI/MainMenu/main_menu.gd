extends Control

signal start_game 
signal quit 
signal credits 
signal options 
signal go_to_controls

func _on_start_game_pressed() -> void:
	start_game.emit()
	#AudioManager.create_audio(SoundEffect.SOUND_EFFECT_TYPE.UI_CLICK_FORWARD)
	#AudioManager.create_audio(SoundEffect.SOUND_EFFECT_TYPE.UI_CLICK_FORWARD)

func _on_options_pressed() -> void:
	#AudioManager.create_audio(SoundEffect.SOUND_EFFECT_TYPE.UI_CLICK_FORWARD)
	options.emit()


func _on_credits_pressed() -> void:
	#AudioManager.create_audio(SoundEffect.SOUND_EFFECT_TYPE.UI_CLICK_FORWARD)
	credits.emit()
	

func _on_quit_pressed() -> void:
	#AudioManager.create_audio(SoundEffect.SOUND_EFFECT_TYPE.UI_CLICK_FORWARD)
	quit.emit()


func _on_controls_pressed() -> void:
	#AudioManager.create_audio(SoundEffect.SOUND_EFFECT_TYPE.UI_CLICK_FORWARD)
	go_to_controls.emit()
