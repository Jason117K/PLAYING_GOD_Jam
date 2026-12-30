extends Control

signal main_menu_requested


func _ready() -> void:
	hide()
	self.visibility_changed.connect(_switch_menu_music)


func _switch_menu_music() -> void:
	if self.visible == true:
		Global.menu_music_player.volume_db = -20.0
		Global.menu_music_player.play()
	elif self.visible == false:
		Global.menu_music_player.stop()
		Global.menu_music_player.volume_db = 0


func _on_resume_pressed() -> void:
	get_tree().paused = false
	hide()


func _on_return_to_main_pressed() -> void:
	hide()
	get_tree().paused = false
	main_menu_requested.emit()
	print("Emit Return to Main")
