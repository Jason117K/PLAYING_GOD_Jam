extends ColorRect

@export var player: Node2D


func _ready() -> void:
	# run after the player and camera have moved
	process_priority = 100


func _process(_delta: float) -> void:
	if not is_instance_valid(player):
		return
	var view_size := get_viewport().get_visible_rect().size
	var screen_pos := player.get_global_transform_with_canvas().origin
	material.set_shader_parameter("center", screen_pos / view_size)
	material.set_shader_parameter("aspect", view_size.x / view_size.y)
