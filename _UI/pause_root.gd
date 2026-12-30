extends Control


signal return_to_main_menu 

func _ready() -> void:
	hide()
	self.visibility_changed.connect(switch_menu_music)

func switch_menu_music()->void:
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
	return_to_main_menu.emit()
	print("Emit Return to Main")
