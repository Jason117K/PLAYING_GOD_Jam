class_name CityBackdrop
extends ColorRect

const GROUP := &"city_backdrop"
const MAX_RIPPLES := 16

@export var flight_velocity := Vector2(0.0, -150.0)
@export_range(0.0, 1.0) var camera_parallax := 0.15
@export var ripple_lifetime := 1.2

var _ripples: Array[Ripple] = []

@onready var _shader_material := material as ShaderMaterial
@onready var _map_size: Vector2 = _shader_material.get_shader_parameter(&"heights").get_size()
@onready var _flight_offset := _map_size * 0.25


func _ready() -> void:
	add_to_group(GROUP)


func _process(delta: float) -> void:
	_flight_offset += flight_velocity * delta
	_age_ripples(delta)
	_update_shader()


func ripple(world_position: Vector2, strength := 1.0) -> void:
	if _ripples.size() == MAX_RIPPLES:
		_ripples.pop_front()
	_ripples.append(Ripple.new(world_position, strength, ripple_lifetime * strength))


func _age_ripples(delta: float) -> void:
	for active_ripple in _ripples:
		active_ripple.age += delta
	_ripples.assign(_ripples.filter(func(r: Ripple) -> bool: return r.age < r.lifetime))


func _update_shader() -> void:
	var world_to_screen := get_viewport().get_canvas_transform()
	var camera_position := world_to_screen.affine_inverse().origin
	var scroll := _flight_offset + camera_position * camera_parallax
	_shader_material.set_shader_parameter(&"scroll", scroll.posmodv(_map_size * 2.0).floor())
	_shader_material.set_shader_parameter(&"ripple_count", _ripples.size())
	_shader_material.set_shader_parameter(&"ripples", _pack_ripples(world_to_screen))


func _pack_ripples(world_to_screen: Transform2D) -> PackedVector4Array:
	var packed := PackedVector4Array()
	packed.resize(MAX_RIPPLES)
	for i in _ripples.size():
		var active_ripple := _ripples[i]
		var screen_position := world_to_screen * active_ripple.world_position
		packed[i] = Vector4(screen_position.x, screen_position.y, active_ripple.age, active_ripple.faded_strength())
	return packed


class Ripple:
	var world_position: Vector2
	var strength: float
	var lifetime: float
	var age := 0.0

	func _init(at: Vector2, with_strength: float, lasting: float) -> void:
		world_position = at
		strength = with_strength
		lifetime = lasting

	func faded_strength() -> float:
		return strength * (1.0 - age / lifetime)
