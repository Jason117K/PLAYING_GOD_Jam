class_name DashVisuals
extends Node2D
## Parent of the player's sprites. Stretches and shifts them along a world
## direction without moving the CharacterBody2D or its collision shapes.

## Fraction of the stretch kept per frame at 60 FPS.
@export_range(0.5, 0.99, 0.01) var stretch_keep := 0.8
## Fraction of the gun recoil kept per frame at 60 FPS.
@export_range(0.5, 0.99, 0.01) var recoil_keep := 0.8

var _amount := 1.0
var _world_dir := Vector2.RIGHT
var _recoil := Vector2.ZERO


func set_stretch(world_dir: Vector2, amount: float) -> void:
	_world_dir = world_dir
	_amount = amount


## Pushes the sprites away from shot_dir and stretches them along it.
func kick(shot_dir: Vector2, distance: float, amount: float) -> void:
	_recoil = -shot_dir * distance
	# Keep the stronger stretch, so a shot can't cancel the dash stretch.
	if absf(amount - 1.0) > absf(_amount - 1.0):
		set_stretch(shot_dir, amount)


func _process(delta: float) -> void:
	# The player rotates to aim, so convert world directions to local space.
	var parent_rotation := (get_parent() as Node2D).global_rotation
	var angle := _world_dir.angle() - parent_rotation
	var stretch := Vector2(_amount, 2.0 - _amount)
	# Recoil moves in whole pixels.
	transform = (
			Transform2D(0.0, PixelFX.snap(_recoil).rotated(-parent_rotation))
			* Transform2D(angle, Vector2.ZERO)
			* Transform2D(0.0, stretch, 0.0, Vector2.ZERO)
			* Transform2D(-angle, Vector2.ZERO)
	)
	_amount = lerpf(1.0, _amount, pow(stretch_keep, delta * 60.0))
	_recoil *= pow(recoil_keep, delta * 60.0)
