class_name DashVisuals
extends Node2D
## Parent of the player's sprites. Stretches them along a world direction
## without scaling the CharacterBody2D or its collision shapes.

## Fraction of the stretch kept per frame at 60 FPS.
@export_range(0.5, 0.99, 0.01) var stretch_keep := 0.8

var _amount := 1.0
var _world_dir := Vector2.RIGHT


func set_stretch(world_dir: Vector2, amount: float) -> void:
	_world_dir = world_dir
	_amount = amount


func _process(delta: float) -> void:
	# The player rotates to aim, so convert the dash direction to local space.
	var angle := _world_dir.angle() - (get_parent() as Node2D).global_rotation
	var stretch := Vector2(_amount, 2.0 - _amount)
	transform = Transform2D(angle, Vector2.ZERO) \
			* Transform2D(0.0, stretch, 0.0, Vector2.ZERO) \
			* Transform2D(-angle, Vector2.ZERO)
	_amount = lerpf(1.0, _amount, pow(stretch_keep, delta * 60.0))
