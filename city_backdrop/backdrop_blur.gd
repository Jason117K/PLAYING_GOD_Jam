class_name BackdropBlur
extends Control

@export_range(0.0, 8.0, 0.1) var strength := 1.5:
	set(value):
		strength = clampf(value, 0.0, 8.0)
		if is_node_ready():
			_apply_strength()

@onready var _passes: Array[ColorRect] = [$Horizontal, $Vertical]


func _ready() -> void:
	_apply_strength()


func _apply_strength() -> void:
	for blur_pass in _passes:
		(blur_pass.material as ShaderMaterial).set_shader_parameter(&"strength", strength)
