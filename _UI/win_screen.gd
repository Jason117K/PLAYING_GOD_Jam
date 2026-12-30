extends Control


func _on_play_again_pressed() -> void:
	Global.game_controller.start_level_1()


func _on_main_pressed() -> void:
	Global.game_controller.return_to_main_menu()
