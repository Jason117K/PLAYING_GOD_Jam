extends Control


signal return_to_main_menu 

func _on_back_button_pressed() -> void:
	#AudioManager.create_audio(SoundEffect.SOUND_EFFECT_TYPE.UI_CLICK_BACKWARD)
	return_to_main_menu.emit()
