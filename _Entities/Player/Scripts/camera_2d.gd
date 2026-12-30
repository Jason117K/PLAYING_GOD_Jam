class_name PlayerCamera extends Camera2D

@export_range(0.5, 0.99, 0.01) var bump_keep := 0.85
@export_range(0.5, 0.99, 0.01) var zoom_keep := 0.9


@export var shake_intensity : float = 2.0
@export var active_shake_time : float = 0.0
@export var shake_decay : float = 5.0
@export var shake_time : float = 0.0
@export var shake_time_speed : float = 20.0
@export var noise := FastNoiseLite.new()

@onready var _base_offset := offset
@onready var _base_zoom := zoom

var _bump := Vector2.ZERO
var _shake := Vector2.ZERO
var _zoom_bump := 0.0


func _ready() -> void:
	add_to_group("game_camera")
	Global.register_camera(self)


func screen_shake(intensity: int, time: float)->void:
	randomize()
	noise.seed = randi()
	noise.frequency = 2.0
	
	shake_intensity = intensity
	active_shake_time = time 
	shake_time = 0.0


func bump(amount: Vector2) -> void:
	_bump += amount


func punch_zoom(amount: float) -> void:
	# Keep the stronger punch, so a weak one can't cancel it.
	if absf(amount) > absf(_zoom_bump):
		_zoom_bump = amount


func _process(delta: float) -> void:
	_update_shake(delta)
	_bump *= pow(bump_keep, delta * 60.0)
	_zoom_bump *= pow(zoom_keep, delta * 60.0)
	
	# The only place that writes to offset and zoom. Whole pixels only.
	offset = PixelFX.snap(_base_offset + _bump + _shake)
	zoom = _base_zoom * (1.0 + _zoom_bump)


func _update_shake(delta: float) -> void:
	if active_shake_time > 0:
		shake_time += delta * shake_time_speed
		active_shake_time -= delta
		
		_shake = Vector2(
			noise.get_noise_2d(shake_time,0) * shake_intensity,
			noise.get_noise_2d(0,shake_time) * shake_intensity
		)
		
		shake_intensity = max(shake_intensity - shake_decay * delta,0)
	else:
		_shake = _shake.lerp(Vector2.ZERO, minf(10.5 * delta, 1.0))
