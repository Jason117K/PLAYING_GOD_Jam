extends CanvasGroup

var _player: Node2D


func _ready() -> void:
	process_priority = 100
	# Leave room for sprites to be drawn away from their real position
	fit_margin = 2000.0
	clear_margin = 2000.0
	_player = Global.player


func _process(_delta: float) -> void:
	if not is_instance_valid(_player):
		return
	var view_size := get_viewport().get_visible_rect().size
	var screen_pos := _player.get_global_transform_with_canvas().origin
	var mat := material as ShaderMaterial
	mat.set_shader_parameter("center", screen_pos / view_size)
	mat.set_shader_parameter("aspect", view_size.x / view_size.y)
