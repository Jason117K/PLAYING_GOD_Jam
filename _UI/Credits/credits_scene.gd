extends Control

signal main_menu_requested


func _on_back_button_pressed() -> void:
	#AudioManager.create_audio(SoundEffect.SoundEffectType.UI_CLICK_BACKWARD)
	main_menu_requested.emit()
