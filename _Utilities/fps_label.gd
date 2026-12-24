extends Label

@export var debug := true 



func _process(_delta: float) -> void:
	text = str(Engine.get_frames_per_second())
