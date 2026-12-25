extends Control


signal return_to_main_menu 


func _ready() -> void:
	hide()
	

func _on_resume_pressed() -> void:
	get_tree().paused = false 
	hide()


func _on_return_to_main_pressed() -> void:
	hide()
	get_tree().paused = false 
	return_to_main_menu.emit()
	print("Emit Return to Main")
