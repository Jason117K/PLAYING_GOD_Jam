class_name EnhancedAnimatedSprite2D extends AnimatedSprite2D

@export var original_base_color : Color = Color("99e550")
@export var new_base_color : Color =Color("C2FE0C")
@export var ignore_swap := false

func _ready() -> void:
	material = material.duplicate()
	if ignore_swap:
		pass
	else:
		#print(self.get_name(), " : Ready Called Swapping Color")
		set_new_base_color(new_base_color)


func set_new_base_color(given_new_color: Color)->void:
	var mat := material as ShaderMaterial
	mat.set_shader_parameter("color_to_change", original_base_color)
	mat.set_shader_parameter("new_color", given_new_color)
	mat.set_shader_parameter("enabled", true)
