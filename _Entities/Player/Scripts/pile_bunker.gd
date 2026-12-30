extends EnhancedAnimatedSprite2D

@export var return_tween_duration: float = 1

var hit_successful := false
var _stab_positions := [
	Vector2(0, 0),
	Vector2(-4, -28),
	Vector2(-11, -27),
	Vector2(10, -17),
	Vector2(10, -17),
	Vector2(10, -17),
	Vector2(10, -17),
]
var _stab_rotations := [180.0, 180.0, 174.7, -160.0, -160.0, -160.0, -160.0] # -141.8,-141.8
var _tween: Tween

@onready var _default_position := Vector2(-4, -28) #position
@onready var _default_rotation: float = deg_to_rad(180)
@onready var _impact_fx := $ImpactFX
@onready var _hitbox := $"../PB_Hitbox"
@onready var _disable_hitbox_timer: Timer = $DisableHitbox


func _ready() -> void:
	super()
	_default_rotation = rad_to_deg(_default_rotation)
	_impact_fx.hide()
	_disable_hitbox_timer.timeout.connect(_deactivate_hitbox)
	material = material.duplicate()


func _activate_hitbox() -> void:
	_hitbox.monitoring = true
	_hitbox.monitorable = true

	_disable_hitbox_timer.start()


func _deactivate_hitbox() -> void:
	_hitbox.monitoring = false
	_hitbox.monitorable = false


func _set_tween() -> void:
	_tween = create_tween()
	_tween.set_parallel(true)
	_tween.set_trans(Tween.TRANS_SINE)
	_tween.set_ease(Tween.EASE_IN_OUT)


func _on_frame_changed() -> void:
	if animation != "stab":
		return

	position = _stab_positions[frame]
	rotation_degrees = _stab_rotations[frame]

	if _tween:
		_tween.kill()

	if frame == 4:
		_activate_hitbox()
	if frame == 5:
		if hit_successful:
			_impact_fx.show()

	if frame == 6:
		#print("non impact frame was , " , frame)
		_impact_fx.hide()
		hit_successful = false

	var next: int = frame + 1
	#print("Next Is ", next, " stab_positions.size is ", _stab_positions.size(),
			#" frame is ", frame)
	if next >= _stab_positions.size():
		var return_duration := return_tween_duration
		_set_tween()
		_tween.tween_property(self, "position", _default_position, return_duration)
		var return_delta := wrapf(_default_rotation - rotation_degrees, -180.0, 180.0)
		_tween.tween_property(
				self, "rotation_degrees", rotation_degrees + return_delta, return_duration)
		play("idle")
		_impact_fx.hide()
		hit_successful = false
		return

	var duration: float = _frame_time(frame)

	_set_tween()

	_tween.tween_property(self, "position", _stab_positions[next], duration)

	# Rotate the short way round (e.g. 174.7 -> -141.8 is +43.5°, not -316.5°)
	var delta := wrapf(_stab_rotations[next] - rotation_degrees, -180.0, 180.0)
	_tween.tween_property(self, "rotation_degrees", rotation_degrees + delta, duration)


# How long the given frame stays on screen, in seconds
func _frame_time(f: int) -> float:
	var fps := sprite_frames.get_animation_speed(animation)
	var relative := sprite_frames.get_frame_duration(animation, f)
	return relative / (fps * absf(speed_scale))
