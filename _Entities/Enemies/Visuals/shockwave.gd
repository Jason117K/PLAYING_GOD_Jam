extends Sprite2D

const PADDING := 1.25

@export var duration := 0.8
@export var debug := false
@export var art_pixel_size := 4.0

var _quad_half_size := 1.0
var _tween: Tween


func _ready() -> void:
	material = material.duplicate()
	material.set_shader_parameter("progress", 0.0)
	material.set_shader_parameter("seed", randf() * 100.0)

	hide()


#func set_shockwave_size(new_size : float)->void:
	#if debug:
		#print("New Size in Pixels is ",new_size )
	#material.set_shader_parameter("pixels", new_size)
	#texture.width = new_size
	#texture.height = new_size


func set_max_radius(max_radius: float) -> void:
	_quad_half_size = max_radius * PADDING
	var quad_size := _quad_half_size * 2.0
	scale = Vector2.ONE * quad_size / texture.get_size()
	material.set_shader_parameter("pixels", roundi(quad_size / art_pixel_size))


func activate_shockwave() -> void:
	if debug:
		print("Should See Pixel Shockwave")
	update_shockwave(0.0, 0.0)
	show()


func update_shockwave(radius: float, progress: float) -> void:
	material.set_shader_parameter("ring_radius", radius / _quad_half_size)
	material.set_shader_parameter("progress", progress)


func end_shockwave() -> void:
	material.set_shader_parameter("progress", 0.0)
	hide()
