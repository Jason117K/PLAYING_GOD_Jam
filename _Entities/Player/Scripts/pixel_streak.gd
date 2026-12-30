class_name PixelStreak
extends Node2D
## A glowing streak drawn on the pixel grid at any angle.
## Used for bullets, bullet trails and dash streaks.

const FADE_STEPS: int = 3

var direction := Vector2.RIGHT
var length: int = 8
var thickness: int = 2
var colors: Array[Color] = [Color.WHITE]

## Seconds until it disappears. 0 = stays until freed.
var lifetime := 0.0
var velocity := Vector2.ZERO
## Speed lost per second.
var damping := 0.0

var _age := 0.0
var _fade_step: int = 0
var _exact_position := Vector2.ZERO


func _ready() -> void:
	material = PixelFX.glow_material()
	set_process(lifetime > 0.0)


## Moves the front of the streak, snapped to the pixel grid.
func place(world_position: Vector2) -> void:
	_exact_position = world_position
	# Ignore the parent's rotation: the angle is drawn, not rotated.
	global_transform = Transform2D(0.0, PixelFX.snap(world_position))


func set_length(value: int) -> void:
	if value != length:
		length = value
		queue_redraw()


func _process(delta: float) -> void:
	_age += delta
	if _age >= lifetime:
		queue_free()
		return
	if velocity != Vector2.ZERO:
		velocity = velocity.move_toward(Vector2.ZERO, damping * delta)
		place(_exact_position + velocity * delta)
	# Fade in clear steps, getting thinner each time.
	var step := int(_age / lifetime * FADE_STEPS)
	if step != _fade_step:
		_fade_step = step
		modulate.a = 1.0 - float(step) / FADE_STEPS
		queue_redraw()


func _draw() -> void:
	PixelFX.draw_pixel_line(self, direction, length, maxi(thickness - _fade_step, 1), colors)
