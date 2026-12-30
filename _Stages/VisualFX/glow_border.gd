@tool
class_name GlowBorder
extends ColorRect

const GLOW_SHADER := preload("res://_Assets/Shaders/glow_border.gdshader")
var _flash_tween: Tween

@onready var _resting_strength := strength
@onready var _resting_color := color

@export_range(0.0, 4.0, 0.01, "or_greater") var strength := 1.0:
	set(value):
		strength = value
		_update_shader()

@export_range(1.0, 256.0, 1.0, "or_greater", "suffix:px") var thickness := 32.0:
	set(value):
		thickness = value
		_update_shader()

@export_range(1.0, 16.0, 1.0, "suffix:px") var pixel_size := 1.0:
	set(value):
		pixel_size = value
		_update_shader()

@export var default_flash_color: Color = Color.WHITE

var _shader_material := ShaderMaterial.new()


func _ready() -> void:
	_shader_material.shader = GLOW_SHADER
	material = _shader_material
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(_update_shader)
	_update_shader()


func _update_shader() -> void:
	_shader_material.set_shader_parameter(&"rect_size", size)
	_shader_material.set_shader_parameter(&"strength", strength)
	_shader_material.set_shader_parameter(&"thickness", thickness)
	_shader_material.set_shader_parameter(&"pixel_size", pixel_size)


func flash_border(
		flash_color: Color = default_flash_color, peak_strength := 15.0, duration := 0.5
) -> void:
	if _flash_tween:
		_flash_tween.kill()
	_flash_tween = create_tween().set_parallel()
	_flash_tween.tween_property(self, "strength", _resting_strength, duration).from(peak_strength)
	_flash_tween.tween_property(self, "color", _resting_color, duration).from(flash_color)
