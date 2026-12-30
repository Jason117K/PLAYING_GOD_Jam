class_name ShellCasing
extends Node2D
## A top-down shell casing. It pops up, spins, bounces, slides to a stop,
## then fades out. Purely visual: it has no collision.

const GRAVITY := 500.0
const FADE_STEPS: int = 3

## Length and thickness in art pixels.
var size := Vector2i(5, 2)
var color := Color("efc04b")
var rest_time := 6.0
var fade_time := 0.6

var _velocity := Vector2.ZERO
var _spin := 0.0
var _angle := 0.0
var _height := 0.0
var _rise_speed := 0.0
var _exact_position := Vector2.ZERO
var _drawn_angle: int = 0
var _drawn_high := false


func _process(delta: float) -> void:
	_exact_position += _velocity * delta
	_angle += _spin * delta
	_height += _rise_speed * delta
	_rise_speed -= GRAVITY * delta

	if _height <= 0.0:
		_height = 0.0
		if _rise_speed < -40.0:
			# Bounce, losing speed each time.
			_rise_speed *= -0.4
			_velocity *= 0.6
			_spin *= 0.6
		else:
			# On the floor: slide to a stop.
			_rise_speed = 0.0
			var keep := pow(0.85, delta * 60.0)
			_velocity *= keep
			_spin *= keep
			if _velocity.length() < 3.0:
				_rest()

	global_position = PixelFX.snap(_exact_position)

	# Spin in 45 degree steps, and draw one pixel bigger while high up.
	var angle_step := posmod(roundi(_angle / (PI / 4.0)), 8)
	var high := _height > 6.0
	if angle_step != _drawn_angle or high != _drawn_high:
		_drawn_angle = angle_step
		_drawn_high = high
		queue_redraw()


func _draw() -> void:
	var grow: int = 1 if _drawn_high else 0
	var bands: Array[Color] = [color, color, color.darkened(0.4)]
	PixelFX.draw_pixel_line(
			self, Vector2.from_angle(_drawn_angle * PI / 4.0),
			size.x + grow, size.y + grow, bands)


## Call after adding it to the scene.
func launch(from: Vector2, velocity: Vector2) -> void:
	_exact_position = from
	_velocity = velocity
	_rise_speed = randf_range(90.0, 130.0)
	_spin = randf_range(12.0, 25.0) * (1.0 if randf() < 0.5 else -1.0)
	_angle = randf() * TAU
	global_position = PixelFX.snap(from)


func _rest() -> void:
	set_process(false)
	var tween := create_tween()
	tween.tween_interval(rest_time)
	for i in FADE_STEPS:
		tween.tween_property(self, "modulate:a", 1.0 - float(i + 1) / FADE_STEPS, 0.0)
		tween.tween_interval(fade_time / FADE_STEPS)
	tween.tween_callback(queue_free)
