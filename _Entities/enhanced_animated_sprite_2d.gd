class_name EnhancedAnimatedSprite2D
extends AnimatedSprite2D

# TODO Refactor

@export var original_base_color := Color("99e550")
@export var new_base_color := Color("c2fe0c")
@export var ignore_swap := false

@warning_ignore("unused_private_class_variable")
var _flash_tween: Tween


func _ready() -> void:
	material = material.duplicate()
	if not ignore_swap:
		set_new_base_color(new_base_color)


func set_new_base_color(given_new_color: Color) -> void:
	var mat := material as ShaderMaterial
	mat.set_shader_parameter("color_to_change", original_base_color)
	mat.set_shader_parameter("new_color", given_new_color)
	mat.set_shader_parameter("enabled", true)


#func flash(color := Color.WHITE, duration := 0.08) -> void:
#	if _flash_tween:
#		_flash_tween.kill()
#
#	var mat := material as ShaderMaterial
#	mat.set_shader_parameter("flash_color", color)
#	mat.set_shader_parameter("flash_amount", 0.5)
#
#	_flash_tween = create_tween()
#	_flash_tween.tween_callback(
#			mat.set_shader_parameter.bind("flash_amount", 0.0)).set_delay(duration)
#	print("SHOULD FLASHG")
