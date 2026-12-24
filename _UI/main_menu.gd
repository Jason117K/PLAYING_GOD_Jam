extends Control

signal start_game 
signal quit 
signal credits 
signal options 

func _on_start_game_pressed() -> void:
	start_game.emit()


func _on_options_pressed() -> void:
	options.emit()


func _on_credits_pressed() -> void:
	credits.emit()
	

func _on_quit_pressed() -> void:
	quit.emit()
